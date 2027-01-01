-- =============================================================================
-- Runepath // MacroGraph v2 (Flat CSR Arrays + O(1) compRoot + Road Corridors)
--   * Lazy-parses each continent ONCE using flat numeric arrays (cuts Lua RAM
--     from ~7-9 MB down to ~1.5-2.5 MB and parse time to a few ms).
--   * Size-aware PickTileNodes guarantees seam slivers never crowd out the
--     main landmass component (fixes XR -> Ratchet and split mountain tiles).
--   * O(1) compRoot reachability check skips doomed dead-end A* expansions.
-- =============================================================================

local _, WF = ...
local MG = WF.MacroGraph or {}
WF.MacroGraph = MG

local floor, sqrt = math.floor, math.sqrt
local tonumber, gmatch = tonumber, string.gmatch

local ROAD_MACRO_BIAS = 0.65
local parsed = {} -- [instID] = flat CSR struct

local function EnsureParsed(instID)
    local p = parsed[instID]
    if p ~= nil then return p or nil end
    local raw = MG._raw and MG._raw[instID]
    if not (raw and raw.n and raw.e) then
        parsed[instID] = false
        return nil
    end

    local ntk, nx, ny, nz, nsize, nroad, nroot, ncsz = {}, {}, {}, {}, {}, {}, {}, {}
    local byTile = {}
    local nCount = 0
    for tk, cx, cy, cz, sz, r, rt, csz in gmatch(raw.n, "(%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+),(%d+),(%d+)") do
        nCount = nCount + 1
        local tkn = tonumber(tk)
        ntk[nCount]   = tkn
        nx[nCount]    = tonumber(cx)
        ny[nCount]    = tonumber(cy)
        nz[nCount]    = tonumber(cz)
        nsize[nCount] = tonumber(sz)
        nroad[nCount] = (r == "1")
        nroot[nCount] = tonumber(rt)
        ncsz[nCount]  = tonumber(csz)
        local lst = byTile[tkn]
        if not lst then lst = {}; byTile[tkn] = lst end
        lst[#lst + 1] = nCount
    end

    -- Build flat CSR adjacency arrays in two fast passes (zero per-edge Lua tables!)
    local deg = {}
    for i = 1, nCount do deg[i] = 0 end
    local eu, ev, ew, er = {}, {}, {}, {}
    local eCount = 0
    for u, v, w, r in gmatch(raw.e, "(%d+),(%d+),(%d+),(%d+)") do
        local un, vn, wn = tonumber(u), tonumber(v), tonumber(w)
        if un and vn and un <= nCount and vn <= nCount then
            eCount = eCount + 1
            eu[eCount] = un
            ev[eCount] = vn
            ew[eCount] = (r == "1") and (wn * (ROAD_MACRO_BIAS / 0.65)) or wn
            er[eCount] = (r == "1")
            deg[un] = deg[un] + 1
            deg[vn] = deg[vn] + 1
        end
    end

    local head = {}
    local cur = 1
    for i = 1, nCount do
        head[i] = cur
        cur = cur + deg[i]
    end
    head[nCount + 1] = cur

    local adjTo, adjWt, adjRd = {}, {}, {}
    local fill = {}
    for i = 1, nCount do fill[i] = head[i] end
    for i = 1, eCount do
        local u, v, w, r = eu[i], ev[i], ew[i], er[i]
        local pu = fill[u]; adjTo[pu] = v; adjWt[pu] = w; adjRd[pu] = r; fill[u] = pu + 1
        local pv = fill[v]; adjTo[pv] = u; adjWt[pv] = w; adjRd[pv] = r; fill[v] = pv + 1
    end

    MG._raw[instID] = nil
    p = {
        nCount = nCount,
        tk = ntk, x = nx, y = ny, z = nz, size = nsize, road = nroad, root = nroot, csz = ncsz,
        head = head, to = adjTo, wt = adjWt, rd = adjRd,
        byTile = byTile,
    }
    parsed[instID] = p
    return p
end

function MG.HasInstance(instID)
    return (parsed[instID] and true) or (MG._raw and MG._raw[instID] ~= nil) or false
end

-- Size-aware node picker: always includes closest nodes AND the largest connected
-- component on the tile within 450 yd so seam slivers never crowd out the mainland!
local function PickTileNodes(p, tk, x, y, z)
    local lst = p.byTile[tk]
    if not lst or #lst == 0 then return nil end
    if #lst == 1 then return lst end
    local px, py, pz, pcsz = p.x, p.y, p.z, p.csz
    local scored = {}
    local bestBig, bestBigCs, bestBigD2 = nil, 0, 1e30
    for i = 1, #lst do
        local nid = lst[i]
        local dx, dy = px[nid] - x, py[nid] - y
        local dz = (z and pz[nid]) and ((pz[nid] - z) * 2.5) or 0
        local d2 = dx * dx + dy * dy + dz * dz
        scored[#scored + 1] = { nid = nid, d2 = d2 }
        if d2 <= 450 * 450 then
            local cs = pcsz[nid] or 0
            if cs > bestBigCs or (cs == bestBigCs and d2 < bestBigD2) then
                bestBig, bestBigCs, bestBigD2 = nid, cs, d2
            end
        end
    end
    table.sort(scored, function(a, b) return a.d2 < b.d2 end)
    local out = { scored[1].nid }
    local seen = { [scored[1].nid] = true }
    local baseDist = sqrt(scored[1].d2)
    local maxD2 = (baseDist + 420) * (baseDist + 420)
    local lim = (#scored < 4) and #scored or 4
    for i = 2, lim do
        local id = scored[i].nid
        if scored[i].d2 <= maxD2 and not seen[id] then
            out[#out + 1] = id
            seen[id] = true
        end
    end
    if bestBig and not seen[bestBig] then
        out[#out + 1] = bestBig
    end
    return out
end

-- Exact O(1) root intersection check before launching A*
local function IntersectMatchingRoots(p, startNodes, goalNodes)
    local proot = p.root
    local gRoots = {}
    for i = 1, #goalNodes do gRoots[proot[goalNodes[i]]] = true end
    local sMatch, gMatch = {}, {}
    local sSeen = {}
    for i = 1, #startNodes do
        local sn = startNodes[i]
        local r = proot[sn]
        if gRoots[r] then
            sMatch[#sMatch + 1] = sn
            sSeen[r] = true
        end
    end
    if #sMatch == 0 then return nil, nil end
    for i = 1, #goalNodes do
        local gn = goalNodes[i]
        if sSeen[proot[gn]] then gMatch[#gMatch + 1] = gn end
    end
    return sMatch, gMatch
end

local function RunMacroAStar(p, startNodes, goalNodes, maxExpand)
    local sUse, gUse = IntersectMatchingRoots(p, startNodes, goalNodes)
    if not sUse then return nil end

    local px, py, head, adjTo, adjWt, adjRd = p.x, p.y, p.head, p.to, p.wt, p.rd
    local goalSet = {}
    local gCoords = {}
    for i = 1, #gUse do
        local gn = gUse[i]
        goalSet[gn] = true
        gCoords[#gCoords + 1] = gn
    end

    -- Admissible min-distance heuristic across all matching goal nodes
    local function MinH(nid)
        local x1, y1 = px[nid], py[nid]
        local best = 1e30
        for i = 1, #gCoords do
            local gn = gCoords[i]
            local dx, dy = px[gn] - x1, py[gn] - y1
            local d2 = dx * dx + dy * dy
            if d2 < best then best = d2 end
        end
        return sqrt(best) * ROAD_MACRO_BIAS
    end

    local gScore, came, closed = {}, {}, {}
    local hN, hF, hn = {}, {}, 0
    local function Push(nid, f)
        hn = hn + 1; hN[hn] = nid; hF[hn] = f
        local i = hn
        while i > 1 do
            local par = floor(i / 2)
            if hF[par] <= hF[i] then break end
            hN[par], hN[i] = hN[i], hN[par]
            hF[par], hF[i] = hF[i], hF[par]
            i = par
        end
    end
    local function Pop()
        if hn == 0 then return nil end
        local top = hN[1]
        hN[1], hF[1] = hN[hn], hF[hn]
        hN[hn], hF[hn] = nil, nil
        hn = hn - 1
        local i = 1
        while true do
            local l, r = i * 2, i * 2 + 1
            local s = i
            if l <= hn and hF[l] < hF[s] then s = l end
            if r <= hn and hF[r] < hF[s] then s = r end
            if s == i then break end
            hN[s], hN[i] = hN[i], hN[s]
            hF[s], hF[i] = hF[i], hF[s]
            i = s
        end
        return top
    end

    for i = 1, #sUse do
        local sn = sUse[i]
        gScore[sn] = 0
        came[sn] = -1
        Push(sn, MinH(sn))
    end

    local limit = maxExpand or 4500
    local expanded = 0
    local hit = nil
    while hn > 0 do
        local cur = Pop()
        if not cur then break end
        if not closed[cur] then
            if goalSet[cur] then hit = cur; break end
            closed[cur] = true
            expanded = expanded + 1
            if expanded > limit then break end
            local cg = gScore[cur]
            local h0, h1 = head[cur], head[cur + 1] - 1
            for e = h0, h1 do
                local nb = adjTo[e]
                if not closed[nb] then
                    local ng = cg + adjWt[e]
                    local prev = gScore[nb]
                    if not prev or ng < prev then
                        gScore[nb] = ng
                        came[nb] = cur
                        Push(nb, ng + MinH(nb))
                    end
                end
            end
        end
    end
    if not hit then return nil end
    local rev, k, roadSteps = {}, hit, 0
    while k and k ~= -1 do
        rev[#rev + 1] = k
        local prev = came[k]
        if prev and prev ~= -1 then
            local h0, h1 = head[prev], head[prev + 1] - 1
            for e = h0, h1 do
                if adjTo[e] == k and adjRd[e] then roadSteps = roadSteps + 1; break end
            end
        end
        k = prev
    end
    local path = {}
    for i = #rev, 1, -1 do path[#path + 1] = rev[i] end
    return path, roadSteps
end

function MG.BuildCorridor(instID, sKey, sx, sy, sz, gKey, gx, gy, gz, map)
    if not map then return nil end
    local p = EnsureParsed(instID)
    if not p then return nil end
    local sn = PickTileNodes(p, sKey, sx, sy, sz)
    local gn = PickTileNodes(p, gKey, gx, gy, gz)
    if not (sn and gn) then return nil end
    local path, roadSteps = RunMacroAStar(p, sn, gn, 4500)
    if not path then return nil end
    local allowed = {}
    local ptk = p.tk
    for i = 1, #path do
        local tk = ptk[path[i]]
        local cx, cy = tk % 64, floor(tk / 64)
        for dy = -1, 1 do
            for dx = -1, 1 do
                local nx, ny = cx + dx, cy + dy
                if nx >= 0 and nx <= 63 and ny >= 0 and ny <= 63 then
                    local nk = ny * 64 + nx
                    if map[nk] then allowed[nk] = true end
                end
            end
        end
    end
    allowed[sKey] = true
    allowed[gKey] = true
    return allowed, #path, roadSteps
end

-- Continent-wide road-weighted macro polyline (used by chunked >4200 yd routing & flight ETA)
function MG.FindMacroRoute(instID, sKey, sx, sy, sz, gKey, gx, gy, gz)
    local p = EnsureParsed(instID)
    if not p then return nil end
    local sn = PickTileNodes(p, sKey, sx, sy, sz)
    local gn = PickTileNodes(p, gKey, gx, gy, gz)
    if not (sn and gn) then return nil end
    local path, roadSteps = RunMacroAStar(p, sn, gn, 9000)
    if not path then return nil end
    local px, py, pz, prd = p.x, p.y, p.z, p.road
    local pts = { { wx = sx, wy = sy, wz = sz or pz[path[1]] } }
    local dist = 0
    for i = 2, #path - 1 do
        local nid = path[i]
        local x, y, z = px[nid], py[nid], pz[nid]
        local prev = pts[#pts]
        dist = dist + sqrt((x - prev.wx) ^ 2 + (y - prev.wy) ^ 2)
        pts[#pts + 1] = { wx = x, wy = y, wz = z, road = prd[nid] or nil }
    end
    local last = pts[#pts]
    dist = dist + sqrt((gx - last.wx) ^ 2 + (gy - last.wy) ^ 2)
    pts[#pts + 1] = { wx = gx, wy = gy, wz = gz or pz[path[#path]] }
    return pts, dist, roadSteps
end

function MG.Stats(instID)
    local p = EnsureParsed(instID)
    if not p then return nil end
    return { nodes = p.nCount }
end
