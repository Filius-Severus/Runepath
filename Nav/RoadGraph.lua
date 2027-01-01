-- =============================================================================
-- Runepath // RoadGraph (Lightweight Highway/Road Centerline Backbone)
--   * Lazy-parses RG._raw[instID] built from Runepath's own area==2 road polys.
--   * Provides instant nearest-road lookup and fast road-polyline path queries.
-- =============================================================================

local _, WF = ...
local RG = WF.RoadGraph or {}
WF.RoadGraph = RG

local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local tonumber, gmatch = tonumber, string.gmatch

local GRID = 96.0
local parsed = {}

local function EnsureParsed(instID)
    local p = parsed[instID]
    if p ~= nil then return p or nil end
    local raw = RG._raw and RG._raw[instID]
    if not (raw and raw.n and raw.e) then
        parsed[instID] = false
        return nil
    end
    local rx, ry, rz, buckets = {}, {}, {}, {}
    local nCount = 0
    for x, y, z in gmatch(raw.n, "(%-?%d+),(%-?%d+),(%-?%d+)") do
        nCount = nCount + 1
        local xn, yn, zn = tonumber(x), tonumber(y), tonumber(z)
        rx[nCount], ry[nCount], rz[nCount] = xn, yn, zn
        local k = floor(xn / GRID) * 4096 + floor(yn / GRID)
        local b = buckets[k]
        if not b then b = {}; buckets[k] = b end
        b[#b + 1] = nCount
    end
    local deg = {}
    for i = 1, nCount do deg[i] = 0 end
    local eu, ev, eCount = {}, {}, 0
    for u, v in gmatch(raw.e, "(%d+),(%d+)") do
        local un, vn = tonumber(u), tonumber(v)
        if un and vn and un <= nCount and vn <= nCount then
            eCount = eCount + 1
            eu[eCount], ev[eCount] = un, vn
            deg[un] = deg[un] + 1
            deg[vn] = deg[vn] + 1
        end
    end
    local head, cur = {}, 1
    for i = 1, nCount do head[i] = cur; cur = cur + deg[i] end
    head[nCount + 1] = cur
    local adjTo, fill = {}, {}
    for i = 1, nCount do fill[i] = head[i] end
    for i = 1, eCount do
        local u, v = eu[i], ev[i]
        local pu = fill[u]; adjTo[pu] = v; fill[u] = pu + 1
        local pv = fill[v]; adjTo[pv] = u; fill[v] = pv + 1
    end
    RG._raw[instID] = nil
    p = { nCount = nCount, x = rx, y = ry, z = rz, head = head, to = adjTo, buckets = buckets }
    parsed[instID] = p
    return p
end

function RG.FindNearest(instID, wx, wy, wz, maxDist)
    local p = EnsureParsed(instID)
    if not p then return nil end
    local rad = maxDist or 180
    local cx, cy = floor(wx / GRID), floor(wy / GRID)
    local span = math.ceil(rad / GRID)
    local best, bestD2 = nil, rad * rad
    local rx, ry, rz, bks = p.x, p.y, p.z, p.buckets
    for dx = -span, span do
        for dy = -span, span do
            local b = bks[(cx + dx) * 4096 + (cy + dy)]
            if b then
                for i = 1, #b do
                    local id = b[i]
                    if wz == nil or abs(rz[id] - wz) <= 18 then
                        local ex, ey = rx[id] - wx, ry[id] - wy
                        local d2 = ex * ex + ey * ey
                        if d2 < bestD2 then best, bestD2 = id, d2 end
                    end
                end
            end
        end
    end
    if not best then return nil end
    return best, sqrt(bestD2), rx[best], ry[best], rz[best]
end

-- Instant highway centerline query between two world points (returns polyline or nil)
function RG.FindPath(instID, sx, sy, sz, gx, gy, gz, snapDist)
    local p = EnsureParsed(instID)
    if not p then return nil end
    local snap = snapDist or 160
    local sId = RG.FindNearest(instID, sx, sy, sz, snap)
    local gId = RG.FindNearest(instID, gx, gy, gz, snap)
    if not (sId and gId) or sId == gId then return nil end
    local rx, ry, rz, head, adjTo = p.x, p.y, p.z, p.head, p.to
    local gwx, gwy = rx[gId], ry[gId]
    local gScore, came, closed = { [sId] = 0 }, { [sId] = -1 }, {}
    local hN, hF, hn = { sId }, { sqrt((gwx - rx[sId]) ^ 2 + (gwy - ry[sId]) ^ 2) }, 1
    local function Push(n, f)
        hn = hn + 1; hN[hn] = n; hF[hn] = f
        local i = hn
        while i > 1 do
            local par = floor(i / 2)
            if hF[par] <= hF[i] then break end
            hN[par], hN[i] = hN[i], hN[par]; hF[par], hF[i] = hF[i], hF[par]; i = par
        end
    end
    local function Pop()
        if hn == 0 then return nil end
        local top = hN[1]; hN[1], hF[1] = hN[hn], hF[hn]; hN[hn], hF[hn] = nil, nil; hn = hn - 1
        local i = 1
        while true do
            local l, r = i * 2, i * 2 + 1; local s = i
            if l <= hn and hF[l] < hF[s] then s = l end
            if r <= hn and hF[r] < hF[s] then s = r end
            if s == i then break end
            hN[s], hN[i] = hN[i], hN[s]; hF[s], hF[i] = hF[i], hF[s]; i = s
        end
        return top
    end
    local exp, hit = 0, nil
    while hn > 0 do
        local cur = Pop()
        if not cur then break end
        if not closed[cur] then
            if cur == gId then hit = cur; break end
            closed[cur] = true
            exp = exp + 1
            if exp > 3500 then break end
            local cg = gScore[cur]
            local cx1, cy1 = rx[cur], ry[cur]
            for e = head[cur], head[cur + 1] - 1 do
                local nb = adjTo[e]
                if not closed[nb] then
                    local step = sqrt((rx[nb] - cx1) ^ 2 + (ry[nb] - cy1) ^ 2)
                    local ng = cg + step
                    local prev = gScore[nb]
                    if not prev or ng < prev then
                        gScore[nb] = ng; came[nb] = cur
                        Push(nb, ng + sqrt((gwx - rx[nb]) ^ 2 + (gwy - ry[nb]) ^ 2))
                    end
                end
            end
        end
    end
    if not hit then return nil end
    local rev, k = {}, hit
    while k and k ~= -1 do rev[#rev + 1] = k; k = came[k] end
    local pts = {}
    for i = #rev, 1, -1 do
        local id = rev[i]
        pts[#pts + 1] = { wx = rx[id], wy = ry[id], wz = rz[id], road = true }
    end
    return pts, gScore[hit]
end
