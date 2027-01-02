-- =============================================================================
-- Runepath Atlas // PathEngine (A* Terrain Router + Line-of-Sight Smoother)
-- Computes smooth, obstacle-avoiding curved polylines in world yards:
--   * Uses binary-heap A* over Runepath Atlas's embedded walkable terrain tiles
--   * Applies Bresenham line-of-sight string-pulling so paths bend cleanly
--     around cliffs, rivers, walls & mountains without zig-zagging
--   * Automatically falls back to a clean direct line if a zone has no mesh yet
-- =============================================================================

local _, WF = ...

local Path = {}
WF.PathEngine = Path

Path.waypoints  = nil -- array of { wx, wy } in world yards (from start -> goal)
Path.totalDist  = nil
Path.lastKey    = nil
Path.lastCalcAt = 0

local nav3DRequested = false
local nav3DContRequested = {} -- [instID] = true once continent LoadOnDemand pack has been requested
local polyContRequested = {}  -- [instID] = true once Runepath_PolyEK/KAL has been requested
local active3DJob = nil
local active3DToken = 0
local activePolyJob = nil
local polyFrame = CreateFrame("Frame")
polyFrame:Hide()
polyFrame:SetScript("OnUpdate", function()
    local job = activePolyJob
    if not job or job.cancelled or job.done or not job.co then
        activePolyJob = nil
        polyFrame:Hide()
        return
    end
    local ok, err = coroutine.resume(job.co)
    if not ok then
        activePolyJob = nil
        polyFrame:Hide()
        if WF.Log then WF.Log("NAV", "poly_async_err=" .. tostring(err)) end
        if (not job.done) and job.onError then job.onError() end
        return
    end
    if job.done or job.cancelled or coroutine.status(job.co) == "dead" then
        if activePolyJob == job then
            activePolyJob = nil
            polyFrame:Hide()
        end
        -- Deliver callback OUTSIDE coroutine.resume so downstream UI errors can never trigger onError()
        -- and wipe out a freshly computed valid 3D route!
        if job.done and (not job.cancelled) and job.deliver then
            local deliver = job.deliver
            job.deliver = nil
            deliver()
        end
    end
end)

-- Custom WoW Forever maps where the legacy 2D Classic fallback mesh does NOT match terrain
local CUSTOM_FOREVER_MAPS = {
    [2548] = true, -- Riverglades
    [2482] = true,
    [2652] = true,
}

function Path.IsCustomForeverMap(mapID)
    return (mapID and CUSTOM_FOREVER_MAPS[mapID]) and true or false
end

local function EnsurePolyLoaded(instID)
    if type(instID) ~= "number" or polyContRequested[instID] then return end
    if InCombatLockdown and InCombatLockdown() then return end
    local polyAddon = (instID == 0 and "Runepath_PolyEK")
        or ((instID == 1 or instID == 2991) and "Runepath_PolyKAL")
        or nil
    if not polyAddon then return end
    local loader = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
    local isLoadedFn = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
    polyContRequested[instID] = true
    local t0p = debugprofilestop and debugprofilestop() or 0
    local okP, loadedP, reasonP = false, false, "no_loader"
    if loader then
        okP, loadedP, reasonP = pcall(loader, polyAddon)
    end
    local loadedNow = (isLoadedFn and isLoadedFn(polyAddon)) and true or false
    local tilesN = (WF.PolyNav and WF.PolyNav.TileCount) and WF.PolyNav.TileCount(instID) or -1
    if _G.RunepathDB then
        _G.RunepathDB._polyStatus = _G.RunepathDB._polyStatus or {}
        _G.RunepathDB._polyStatus[instID] = {
            addon = polyAddon,
            pcallOk = okP,
            loaded = loadedP,
            reason = reasonP,
            loadedNow = loadedNow,
            tiles = tilesN,
            at = date and date("%H:%M:%S") or "",
        }
    end
    if WF.PerfMark then
        WF.PerfMark("LOAD_POLY_CONT", (debugprofilestop and debugprofilestop() - t0p) or 0,
            "inst=" .. tostring(instID) .. " ok=" .. tostring(okP) .. " r=" .. tostring(reasonP) .. " n=" .. tostring(tilesN))
    end
end

function Path.Ensure3DLoaded(instID)
    if InCombatLockdown and InCombatLockdown() then return false end
    EnsurePolyLoaded(instID)
    -- Standalone PolyNav: once baked DotRecast tiles are loaded for this continent,
    -- do NOT load legacy Runepath_Nav* meshes at all!
    if WF.PolyNav and WF.PolyNav.HasAnyTiles and WF.PolyNav.HasAnyTiles(instID) then
        return true
    end
    local loader = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
    if not _G.RunepathNav3D then
        if not nav3DRequested then
            nav3DRequested = true
            if loader then
                local t0 = debugprofilestop and debugprofilestop() or 0
                local ok = pcall(loader, "Runepath_Nav")
                if WF.PerfMark then
                    WF.PerfMark("LOAD_NAV_BASE", (debugprofilestop and debugprofilestop() - t0) or 0, "ok=" .. tostring(ok))
                end
            end
        end
        if not _G.RunepathNav3D then
            return false
        end
    end
    if type(instID) == "number" then
        local N3 = _G.RunepathNav3D
        if N3 and N3.HasMap and N3.HasMap(instID) then
            return true
        end
        if not nav3DContRequested[instID] and N3 and N3.EnsureMapLoaded then
            nav3DContRequested[instID] = true
            local t0 = debugprofilestop and debugprofilestop() or 0
            local ok = N3.EnsureMapLoaded(instID) == true
            if WF.PerfMark then
                WF.PerfMark("LOAD_NAV_CONT", (debugprofilestop and debugprofilestop() - t0) or 0, "inst=" .. tostring(instID) .. " ok=" .. tostring(ok))
            end
            if WF._perfMeta then
                local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
                if isLoaded then
                    WF._perfMeta.navBase = isLoaded("Runepath_Nav") and "on" or "off"
                    WF._perfMeta.navEK   = isLoaded("Runepath_NavEK") and "on" or "off"
                    WF._perfMeta.navKAL  = isLoaded("Runepath_NavKAL") and "on" or "off"
                end
            end
            return ok
        end
        return false
    end
    return true
end

-- Pure non-blocking check so NavCore uses PolyNav standalone (or legacy Runepath_Nav if present)
function Path.Is3DReady(instID)
    if WF.PolyNav and WF.PolyNav.HasAnyTiles and WF.PolyNav.HasAnyTiles(instID) then
        return true
    end
    local N3 = _G.RunepathNav3D
    if not (N3 and N3.HasMap) then return false end
    return N3.HasMap(instID) == true
end

function Path.CancelAsync()
    active3DToken = active3DToken + 1
    if activePolyJob then
        activePolyJob.cancelled = true
        activePolyJob = nil
        polyFrame:Hide()
    end
    if active3DJob and _G.RunepathNav3D and _G.RunepathNav3D.Cancel then
        _G.RunepathNav3D.Cancel(active3DJob)
    end
    active3DJob = nil
end

-- Request an asynchronous 3D multi-floor route (frame-sliced coroutine <= 5 ms/frame, 0 stutter!)
-- Returns true if an async 3D search was started, false if unavailable (use fallback).
function Path.RequestAsync(instID, swx, swy, gwx, gwy, onDone, fromZ, opts)
    local directDist = math.sqrt((gwx - swx) ^ 2 + (gwy - swy) ^ 2)
    EnsurePolyLoaded(instID)

    local function FinishFallback(polyReason)
        -- Only shortcut < 24 yd when sightline is verified clear on a known Classic mesh (prevents cutting through walls/caves or custom Forever maps!).
        if directDist < 24 and (not Path.Is3DReady(instID)) and not (opts and opts.mapID and CUSTOM_FOREVER_MAPS[opts.mapID]) and Path.HasWorldSight(instID, swx, swy, gwx, gwy) then
            if onDone then
                onDone({ { wx = swx, wy = swy, wz = fromZ }, { wx = gwx, wy = gwy, wz = fromZ } }, directDist, true, false, 0)
            end
            return true
        end
        local N3 = _G.RunepathNav3D
        if not (N3 and N3.HasMap and N3.HasMap(instID)) then
            -- Standalone PolyNav fallback: NEVER run synchronous legacy 2D A* on huge (>1200 yd), failed,
            -- or uncovered ocean/boat queries (prevents micro-freezes!). Return a clean direct pointer.
            local cPts, cDist, cComp, cFb = nil, directDist, false, 2
            local skip2DAStar = (directDist > 1200)
                or (polyReason == "x_too_long") or (polyReason == "x_timeout") or (polyReason == "no_x_path")
                or (polyReason == "no_sp") or (polyReason == "no_gp") or (polyReason == "no_tile") or (polyReason == "no_path")
                or (polyReason == nil and Path.Is3DReady(instID))
            if (not skip2DAStar) and Path.Compute then
                local p2, d2, comp2, fb2 = Path.Compute(instID, swx, swy, gwx, gwy, false, opts and opts.mapID)
                if p2 and #p2 >= 2 then
                    cPts, cDist, cComp, cFb = p2, d2, comp2, fb2 or 1
                end
            end
            if not cPts and WF.RoadGraph and WF.RoadGraph.FindPath and directDist >= 120 then
                local rPts, rDist = WF.RoadGraph.FindPath(instID, swx, swy, fromZ, gwx, gwy, opts and opts.goalZ, 180)
                if rPts and #rPts >= 2 then
                    local gz = (opts and opts.goalZ) or rPts[#rPts].wz or fromZ
                    local out = { { wx = swx, wy = swy, wz = fromZ or rPts[1].wz } }
                    for i = 1, #rPts do out[#out + 1] = rPts[i] end
                    out[#out + 1] = { wx = gwx, wy = gwy, wz = gz }
                    local dHead = math.sqrt((rPts[1].wx - swx) ^ 2 + (rPts[1].wy - swy) ^ 2)
                    local dTail = math.sqrt((gwx - rPts[#rPts].wx) ^ 2 + (gwy - rPts[#rPts].wy) ^ 2)
                    cPts = out
                    cDist = (rDist or 0) + dHead + dTail
                    cComp = false
                    cFb = 1
                end
            end
            if not cPts then
                local gz = (opts and opts.goalZ) or fromZ
                cPts = { { wx = swx, wy = swy, wz = fromZ }, { wx = gwx, wy = gwy, wz = gz } }
                cDist, cComp, cFb = directDist, false, 2
            end
            if onDone then onDone(cPts, cDist, cComp, false, cFb) end
            return true
        end
        return false
    end

    -- Try DotRecast 3D convex-polygon NavMesh first wherever covered (capitals + baked world tiles!)
    if WF.PolyNav and (WF.PolyNav.FindAsync or WF.PolyNav.Find) then
        local hasCov = (not WF.PolyNav.HasCoverage) or WF.PolyNav.HasCoverage(instID, swx, swy, gwx, gwy)
        if (opts and opts.isCity) or hasCov then
            local goalZ = (opts and opts.goalZ ~= nil) and opts.goalZ or nil
            local softZ = (opts and opts.softZ ~= nil) and opts.softZ or nil
            local preferLowGoal = (opts and opts.preferLowGoal == true) and true or false
            if WF.PolyNav.FindAsync then
                Path.CancelAsync()
                local myToken = active3DToken
                local function StartPoly(fz, isRetry)
                    local job
                    job = WF.PolyNav.FindAsync(instID, swx, swy, gwx, gwy, fz, goalZ, softZ, function(pPts, pDist, pMeta, reason)
                        if myToken ~= active3DToken then return end
                        if activePolyJob == job then activePolyJob = nil; polyFrame:Hide() end
                        if (not pPts) and reason == "no_sp" and (not isRetry) and fz ~= nil then
                            StartPoly(nil, true)
                            return
                        end
                        if pPts and #pPts >= 2 then
                            local pFb = (pMeta and pMeta.waterPassUsed) and 1 or 0
                            if WF.NavSmooth and WF.NavSmooth.Apply and #pPts >= 3 then
                                local isCity = (opts and opts.isCity) and true or false
                                local smPts, smDist = WF.NavSmooth.Apply(instID, pPts, true, {
                                    skipFunnel   = true,
                                    maxCornerDev = isCity and 0 or 2.2,
                                })
                                if smPts and #smPts >= 2 then pPts, pDist = smPts, smDist end
                            end
                            if onDone then onDone(pPts, pDist, true, true, pFb) end
                            return
                        end
                        if not FinishFallback(reason) then
                            if onDone then onDone(nil, directDist, false, false, 2) end
                        end
                    end, 2.0, preferLowGoal)
                    if job then
                        job.onError = function()
                            if myToken == active3DToken and onDone then
                                onDone(nil, directDist, false, false, 2)
                            end
                        end
                        activePolyJob = job
                        polyFrame:Show()
                    end
                end
                StartPoly(fromZ, false)
                return true
            else
                local pPts, pDist, pMeta = WF.PolyNav.Find(instID, swx, swy, gwx, gwy, fromZ, goalZ, softZ, preferLowGoal)
                if (not pPts) and WF.PolyNav.lastReason == "no_sp" and fromZ ~= nil then
                    pPts, pDist, pMeta = WF.PolyNav.Find(instID, swx, swy, gwx, gwy, nil, goalZ, softZ, preferLowGoal)
                end
                if pPts and #pPts >= 2 then
                    Path.CancelAsync()
                    local pFb = (pMeta and pMeta.waterPassUsed) and 1 or 0
                    if WF.NavSmooth and WF.NavSmooth.Apply and #pPts >= 3 then
                        local isCity = (opts and opts.isCity) and true or false
                        local smPts, smDist = WF.NavSmooth.Apply(instID, pPts, true, {
                            skipFunnel   = true,
                            maxCornerDev = isCity and 0 or 2.2,
                        })
                        if smPts and #smPts >= 2 then pPts, pDist = smPts, smDist end
                    end
                    if onDone then
                        onDone(pPts, pDist, true, true, pFb)
                    end
                    return true
                end
                Path.CancelAsync()
                if FinishFallback(WF.PolyNav.lastReason) then return true end
            end
        end
    end
    Path.CancelAsync()
    if FinishFallback(nil) then return true end
    local N3 = _G.RunepathNav3D
    local myToken = active3DToken
    -- If player is already swimming in water, avoid penalizing water so we swim straight across to the target shore
    local inWater = (IsSwimming and IsSwimming()) and true or false
    local function handleResult(pts, cost, retryStage)
        if myToken ~= active3DToken then return end
        active3DJob = nil
        if type(pts) == "table" and #pts >= 2 then
            local total = 0
            local isCity = (opts and opts.isCity) and true or false
            if WF.NavSmooth and WF.NavSmooth.Apply then
                -- Runepath_Nav already ran road/water/hazard/wall-aware PathGrid.smooth;
                -- skip FunnelPull so we don't hug walls at 0 yd clearance, and disable corner
                -- rounding inside cities so minimap chevrons don't slide under overhanging roofs.
                pts, total = WF.NavSmooth.Apply(instID, pts, true, {
                    skipFunnel   = true,
                    maxCornerDev = isCity and 0 or 1.8,
                })
            else
                for i = 1, #pts - 1 do
                    if not pts[i].jump then
                        local dx = pts[i + 1].wx - pts[i].wx
                        local dy = pts[i + 1].wy - pts[i].wy
                        total = total + math.sqrt(dx * dx + dy * dy)
                    end
                end
            end
            local fallbackLevel = (retryStage == 1) and 0 or 1
            if onDone then onDone(pts, total, true, true, fallbackLevel) end
        elseif retryStage == 1 and fromZ ~= nil then
            -- If strict floor height Z failed to snap, retry once with auto-height while keeping surface preferences
            active3DJob = N3.Find(instID, swx, swy, gwx, gwy, function(pts2, cost2)
                handleResult(pts2, cost2, opts and 2 or 3)
            end, inWater, nil, opts)
        elseif retryStage <= 2 and opts ~= nil then
            -- Final safety retry with fully unconstrained surface selection (e.g. unusual indoor/submerged targets)
            active3DJob = N3.Find(instID, swx, swy, gwx, gwy, function(pts3, cost3)
                handleResult(pts3, cost3, 3)
            end, inWater, nil, nil)
        else
            -- Off-mesh or unreachable point: do NOT draw a straight fallback line across mountains/terrain
            local d = math.sqrt((gwx - swx) ^ 2 + (gwy - swy) ^ 2)
            if onDone then
                onDone(nil, d, false, false, 2)
            end
        end
        if cost then return end
    end
    active3DJob = N3.Find(instID, swx, swy, gwx, gwy, function(pts, cost)
        handleResult(pts, cost, 1)
    end, inWater, fromZ, opts)
    return true
end

-- Batch real walking distance query for Router step-ordering (async, 0 frame stutter)
local activeBatchJob = nil
local activeBatchToken = 0
function Path.CancelBatch()
    activeBatchToken = activeBatchToken + 1
    if activeBatchJob and _G.RunepathNav3D and _G.RunepathNav3D.Cancel then
        _G.RunepathNav3D.Cancel(activeBatchJob)
    end
    activeBatchJob = nil
end

function Path.FindManyAsync(instID, swx, swy, targets, onDone, fromZ)
    if not (Path.Is3DReady(instID) and type(targets) == "table" and #targets > 0) then
        return false
    end
    local N3 = _G.RunepathNav3D
    if not (N3 and N3.FindMany) then return false end
    Path.CancelBatch()
    local myToken = activeBatchToken
    activeBatchJob = N3.FindMany(instID, swx, swy, targets, function(costs, reason)
        if myToken ~= activeBatchToken then return end
        activeBatchJob = nil
        if onDone then onDone(costs, reason) end
    end, fromZ)
    return true
end

-- Preload Runepath_Nav + ONLY the player's current continent pack (EK or KAL) gently after world enter,
-- letting instant 2D/direct chevrons appear first so login/reload feels snappy!
local function PreloadCurrentContinent()
    local instID = nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        instID = select(1, WF.Nav.GetPlayerWorldPos())
    end
    if type(instID) ~= "number" and GetInstanceInfo then
        local ok, _, _, _, _, _, _, _, iId = pcall(GetInstanceInfo)
        if ok and type(iId) == "number" then instID = iId end
    end
    Path.Ensure3DLoaded(instID)
    if WF.Nav and WF.Nav.RequestRecompute and type(instID) == "number" and Path.Is3DReady(instID) then
        WF.Nav.RequestRecompute()
    end
end

local navPreload = CreateFrame("Frame")
navPreload:RegisterEvent("PLAYER_ENTERING_WORLD")
navPreload:SetScript("OnEvent", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.35, PreloadCurrentContinent)
    end
end)

local sqrt, abs, floor = math.sqrt, math.abs, math.floor

-- 8-directional neighbor offsets (dx, dy, baseCost)
local DIRS = {
    {  1,  0, 1.000 }, { -1,  0, 1.000 }, {  0,  1, 1.000 }, {  0, -1, 1.000 },
    {  1,  1, 1.414 }, { -1,  1, 1.414 }, {  1, -1, 1.414 }, { -1, -1, 1.414 },
}

local CELL_COST = {
    [1] = 1.00, -- normal walkable terrain
    [2] = 0.88, -- road / bridge (follows roads in your direction, never backtracks in a V)
    [3] = 2.40, -- steep hillside / cliff (avoid climbing mountains!)
}

-- Lightweight min-heap for fast A* in Lua
local function HeapPush(h, key, f)
    local n = h.n + 1
    h.n = n
    local keys, fs = h.k, h.f
    keys[n], fs[n] = key, f
    while n > 1 do
        local p = floor(n * 0.5)
        if fs[p] <= fs[n] then break end
        keys[p], keys[n] = keys[n], keys[p]
        fs[p], fs[n]     = fs[n], fs[p]
        n = p
    end
end

local function HeapPop(h)
    local n = h.n
    if n == 0 then return nil end
    local keys, fs = h.k, h.f
    local top = keys[1]
    keys[1], fs[1] = keys[n], fs[n]
    h.n = n - 1
    local i = 1
    while true do
        local l = i * 2
        local r = l + 1
        local best = i
        if l <= h.n and fs[l] < fs[best] then best = l end
        if r <= h.n and fs[r] < fs[best] then best = r end
        if best == i then break end
        keys[i], keys[best] = keys[best], keys[i]
        fs[i], fs[best]     = fs[best], fs[i]
        i = best
    end
    return top
end

-- Snap a blocked/empty/steep start/goal cell to the nearest walkable ground cell (1 or 2) within radius 4
local function SnapWalkable(Atlas, instID, gx, gy)
    local c = Atlas.GetCell(instID, gx, gy)
    if c == 1 or c == 2 then return gx, gy end
    for r = 1, 4 do
        for dx = -r, r do
            for dy = -r, r do
                if abs(dx) == r or abs(dy) == r then
                    local nc = Atlas.GetCell(instID, gx + dx, gy + dy)
                    if nc == 1 or nc == 2 then
                        return gx + dx, gy + dy
                    end
                end
            end
        end
    end
    return gx, gy
end

-- Line-of-sight check on the grid (Supercover Bresenham) for smooth string-pulling
-- Empty/missing cells (nil), blocked cells (0), and steep slopes (3) are all treated as blocked.
local function HasLineOfSight(Atlas, instID, x0, y0, x1, y1, checkBlocked)
    local dx = abs(x1 - x0)
    local dy = abs(y1 - y0)
    local sx = (x0 < x1) and 1 or -1
    local sy = (y0 < y1) and 1 or -1
    local err = dx - dy
    local x, y = x0, y0
    local cost = 0
    local prevX, prevY = x, y
    local penFn = (checkBlocked and WF.NavTelemetry and WF.NavTelemetry.GetBlockedPenalty) or nil

    while true do
        local c = Atlas.GetCell(instID, x, y)
        if c == nil or c == 0 or c == 3 then return false, 999999 end
        if x ~= prevX or y ~= prevY then
            local stepLen = (x ~= prevX and y ~= prevY) and 1.414 or 1.0
            local hazPen = 0
            if penFn then
                local wx, wy = Atlas.CellToWorld(x, y)
                hazPen = penFn(instID, wx, wy) or 0
            end
            cost = cost + stepLen * ((CELL_COST[c] or 1.0) + hazPen)
            prevX, prevY = x, y
        end
        if x == x1 and y == y1 then return true, cost end
        local e2 = 2 * err
        if e2 > -dy then
            err = err - dy
            x = x + sx
        end
        if e2 < dx then
            err = err + dx
            y = y + sy
        end
    end
end

-- Public helper for NavCore open-ground forward look-ahead (zero table allocation)
function Path.HasWorldSight(instID, wx1, wy1, wx2, wy2)
    local Atlas = WF.Atlas
    if not (Atlas and Atlas.HasDataForInstance(instID)) then return false end
    local x0, y0 = Atlas.WorldToCell(wx1, wy1)
    local x1, y1 = Atlas.WorldToCell(wx2, wy2)
    local ok = HasLineOfSight(Atlas, instID, x0, y0, x1, y1)
    return ok
end

-- Save a compact diagnostic snapshot into RunepathDB._diag (readable from SavedVariables\Runepath.lua)
local function SaveDiag(info)
    if not WF.db then return end
    WF.db._diag = info
end

local function SampleAsciiGrid(Atlas, instID, cx, cy, r)
    local rows = {}
    for dy = -r, r do
        local chars = {}
        for dx = -r, r do
            local c = Atlas.GetCell(instID, cx + dx, cy + dy)
            if dx == 0 and dy == 0 then chars[#chars + 1] = "P"
            elseif c == nil then chars[#chars + 1] = "?"
            elseif c == 0 then chars[#chars + 1] = "#"
            elseif c == 3 then chars[#chars + 1] = "~"
            else chars[#chars + 1] = "." end
        end
        rows[#rows + 1] = table.concat(chars)
    end
    return rows
end

-- Reusable A* scratch tables (zero per-search GC table allocations!)
local heapKeys = {}
local heapF    = {}
local heapObj  = { n = 0, k = heapKeys, f = heapF }
local gScore   = {}
local cameFrom = {}
local closed   = {}
local rawPts   = {}
local smoothPts = {}

-- Compute A* polyline in world yards from (swx, swy) to (gwx, gwy)
function Path.Compute(instID, swx, swy, gwx, gwy, recordDiag, mapIDHint)
    local Atlas = WF.Atlas
    local directDist = sqrt((gwx - swx) ^ 2 + (gwy - swy) ^ 2)

    -- Custom Forever map without 3D nav, or no Atlas mesh: do NOT draw a fake straight line across the map
    if (mapIDHint and CUSTOM_FOREVER_MAPS[mapIDHint]) or not (Atlas and Atlas.HasDataForInstance(instID)) then
        if recordDiag then
            SaveDiag({
                reason = "no_data_for_instance",
                instID = instID,
                tileCount = Atlas and Atlas.tileCount or 0,
                directDist = floor(directDist),
            })
        end
        return nil, directDist, false, 2
    end

    -- Very short distance: only shortcut straight if line of sight is verified
    if directDist < 32 and Path.HasWorldSight(instID, swx, swy, gwx, gwy) then
        if recordDiag then
            SaveDiag({
                reason = "too_close",
                instID = instID,
                tileCount = Atlas and Atlas.tileCount or 0,
                directDist = floor(directDist),
            })
        end
        return { { wx = swx, wy = swy }, { wx = gwx, wy = gwy } }, directDist, true, 0
    end

    local sgx, sgy = Atlas.WorldToCell(swx, swy)
    local ggx, ggy = Atlas.WorldToCell(gwx, gwy)

    -- If there is a clear line of sight (no cliffs/walls `c == 0` or steep mountains `c == 3`) within 95 yd,
    -- go straight to the target; otherwise let A* route cleanly around mountains & rivers.
    if directDist < 95 and HasLineOfSight(Atlas, instID, sgx, sgy, ggx, ggy) then
        if recordDiag then
            SaveDiag({
                reason = "los_clear",
                instID = instID,
                tileCount = Atlas.tileCount,
                directDist = floor(directDist),
                sgx = sgx, sgy = sgy, ggx = ggx, ggy = ggy,
                grid = SampleAsciiGrid(Atlas, instID, sgx, sgy, 5),
            })
        end
        return { { wx = swx, wy = swy }, { wx = gwx, wy = gwy } }, directDist, true, 0
    end

    sgx, sgy = SnapWalkable(Atlas, instID, sgx, sgy)
    ggx, ggy = SnapWalkable(Atlas, instID, ggx, ggy)

    local STRIDE = 8192
    local startKey = sgx * STRIDE + sgy
    local goalKey  = ggx * STRIDE + ggy

    heapObj.n = 0
    wipe(gScore)
    wipe(cameFrom)
    wipe(closed)
    gScore[startKey] = 0

    local function H(x, y)
        local dx, dy = abs(ggx - x), abs(ggy - y)
        -- Strictly admissible for CELL_COST[2] = 0.88 (0.85 < 0.88)
        return ((dx + dy) - 0.586 * math.min(dx, dy)) * 0.85
    end

    HeapPush(heapObj, startKey, H(sgx, sgy))

    local MAX_EXPAND = 4500 -- completes almost any in-zone path on 1st pass (~2ms cached)
    local hasBlocked = WF.db and WF.db.navTelemetry and WF.db.navTelemetry.blocked and next(WF.db.navTelemetry.blocked) ~= nil
    local blockedFn = (hasBlocked and WF.NavTelemetry and WF.NavTelemetry.GetBlockedPenalty) or nil
    local expanded = 0
    local bestNode = startKey
    local bestH = H(sgx, sgy)
    local found = false

    while heapObj.n > 0 and expanded < MAX_EXPAND do
        local cur = HeapPop(heapObj)
        if not closed[cur] then
            if cur == goalKey then
                found = true
                bestNode = cur
                break
            end
            closed[cur] = true
            expanded = expanded + 1

            local cx = floor(cur / STRIDE)
            local cy = cur - cx * STRIDE
            local curG = gScore[cur]

            local ch = H(cx, cy)
            if ch < bestH then
                bestH = ch
                bestNode = cur
            end

            for i = 1, 8 do
                local d = DIRS[i]
                local nx, ny = cx + d[1], cy + d[2]
                local nKey = nx * STRIDE + ny
                if not closed[nKey] then
                    local cell = Atlas.GetCell(instID, nx, ny)
                    if cell == 1 or cell == 2 then
                        local mult = CELL_COST[cell] or 1.00
                        local diagOk = true
                        if d[1] ~= 0 and d[2] ~= 0 then
                            local c1 = Atlas.GetCell(instID, cx + d[1], cy)
                            local c2 = Atlas.GetCell(instID, cx, cy + d[2])
                            if (c1 ~= 1 and c1 ~= 2) or (c2 ~= 1 and c2 ~= 2) then
                                diagOk = false
                            end
                        end
                        if diagOk then
                            local hazPen = 0
                            if blockedFn then
                                local nwx, nwy = Atlas.CellToWorld(nx, ny)
                                hazPen = blockedFn(instID, nwx, nwy) or 0
                            end
                            local tentG = curG + d[3] * (mult + hazPen)
                            local oldG = gScore[nKey]
                            if not oldG or tentG < oldG then
                                gScore[nKey] = tentG
                                cameFrom[nKey] = cur
                                HeapPush(heapObj, nKey, tentG + H(nx, ny))
                            end
                        end
                    end
                end
            end
        end
    end

    -- Reconstruct raw grid path into reusable scratch table
    wipe(rawPts)
    local n = 0
    local cur = bestNode
    while cur do
        n = n + 1
        rawPts[n] = cur
        cur = cameFrom[cur]
    end

    for i = 1, floor(n / 2) do
        rawPts[i], rawPts[n - i + 1] = rawPts[n - i + 1], rawPts[i]
    end

    if n < 2 then
        return nil, directDist, false, 2
    end

    -- Cost-aware walkable string-pulling (pure cost parity, zero magic ratio):
    -- Follows Classic roads naturally up to +13.6% length (1 / 0.88) and cuts straight ONLY when
    -- the off-road straight chord is genuinely cheaper than the road sub-path!
    local cumCost = { 0 }
    local penFn = (WF.NavTelemetry and WF.NavTelemetry.GetBlockedPenalty) or nil
    for i = 2, n do
        local px0 = floor(rawPts[i - 1] / STRIDE)
        local py0 = rawPts[i - 1] - px0 * STRIDE
        local px1 = floor(rawPts[i] / STRIDE)
        local py1 = rawPts[i] - px1 * STRIDE
        local stepLen = (px0 ~= px1 and py0 ~= py1) and 1.414 or 1.0
        local c = Atlas.GetCell(instID, px1, py1)
        local mult = CELL_COST[c] or 1.00
        local hazPen = 0
        if penFn then
            local nwx, nwy = Atlas.CellToWorld(px1, py1)
            hazPen = penFn(instID, nwx, nwy) or 0
        end
        cumCost[i] = cumCost[i - 1] + stepLen * (mult + hazPen)
    end

    wipe(smoothPts)
    local sn = 1
    smoothPts[1] = rawPts[1]
    local anchor = 1
    while anchor < n do
        local ax = floor(rawPts[anchor] / STRIDE)
        local ay = rawPts[anchor] - ax * STRIDE
        local furthest = anchor + 1
        for probe = n, anchor + 2, -1 do
            local px = floor(rawPts[probe] / STRIDE)
            local py = rawPts[probe] - px * STRIDE
            local clear, chordCost = HasLineOfSight(Atlas, instID, ax, ay, px, py, true)
            local rawCost = cumCost[probe] - cumCost[anchor]
            if clear and chordCost < rawCost then
                furthest = probe
                break
            end
        end
        sn = sn + 1
        smoothPts[sn] = rawPts[furthest]
        anchor = furthest
    end

    local pts = {}
    do
        local s0x = floor(smoothPts[1] / STRIDE)
        local s0y = smoothPts[1] - s0x * STRIDE
        local r0x, r0y = Atlas.WorldToCell(swx, swy)
        if HasLineOfSight(Atlas, instID, r0x, r0y, s0x, s0y) then
            pts[1] = { wx = swx, wy = swy }
        else
            local wx0, wy0 = Atlas.CellToWorld(s0x, s0y)
            pts[1] = { wx = wx0, wy = wy0 }
        end
    end
    for i = 2, sn - 1 do
        local sx = floor(smoothPts[i] / STRIDE)
        local sy = smoothPts[i] - sx * STRIDE
        local wx, wy = Atlas.CellToWorld(sx, sy)
        pts[#pts + 1] = { wx = wx, wy = wy }
    end
    do
        local sLx = floor(smoothPts[sn] / STRIDE)
        local sLy = smoothPts[sn] - sLx * STRIDE
        local rGx, rGy = Atlas.WorldToCell(gwx, gwy)
        if HasLineOfSight(Atlas, instID, sLx, sLy, rGx, rGy) then
            pts[#pts + 1] = { wx = gwx, wy = gwy }
        else
            local wxL, wyL = Atlas.CellToWorld(sLx, sLy)
            pts[#pts + 1] = { wx = wxL, wy = wyL }
        end
    end

    -- Anti-backtrack & smooth joining guard:
    -- Drop the 1st snapped vertex if player has clear sight straight to pts[3]
    -- and pts[2] either causes an awkward short dog-leg OR sends the player backwards away from pts[3]
    while #pts >= 3 do
        local vx12, vy12 = pts[2].wx - pts[1].wx, pts[2].wy - pts[1].wy
        local vx13, vy13 = pts[3].wx - pts[1].wx, pts[3].wy - pts[1].wy
        local d12 = sqrt(vx12 * vx12 + vy12 * vy12)
        local d13 = sqrt(vx13 * vx13 + vy13 * vy13)
        local dot = (d12 > 0.1 and d13 > 0.1) and ((vx12 * vx13 + vy12 * vy13) / (d12 * d13)) or 1
        local isDogLeg = (d12 < 35 and d13 < 180)
        local isBacktrack = (dot < 0.25 and d13 < 350)
        if isDogLeg or isBacktrack then
            local ax, ay = Atlas.WorldToCell(pts[1].wx, pts[1].wy)
            local bx, by = Atlas.WorldToCell(pts[3].wx, pts[3].wy)
            local clear = HasLineOfSight(Atlas, instID, ax, ay, bx, by)
            if clear then
                table.remove(pts, 2)
            else
                break
            end
        else
            break
        end
    end

    local total = 0
    if WF.NavSmooth and WF.NavSmooth.Apply then
        pts, total = WF.NavSmooth.Apply(instID, pts, false)
    else
        for i = 1, #pts - 1 do
            local dx = pts[i + 1].wx - pts[i].wx
            local dy = pts[i + 1].wy - pts[i].wy
            total = total + sqrt(dx * dx + dy * dy)
        end
    end

    if recordDiag then
        SaveDiag({
            reason = found and "astar_found" or "astar_partial",
            instID = instID,
            tileCount = Atlas.tileCount,
            directDist = floor(directDist),
            routeDist = floor(total),
            expanded = expanded,
            rawPts = n,
            smoothPts = #pts,
            sgx = sgx, sgy = sgy, ggx = ggx, ggy = ggy,
            grid = SampleAsciiGrid(Atlas, instID, sgx, sgy, 5),
        })
    end

    return pts, total, found, found and 1 or 2
end

-- Unified steering point (single source of truth for NavCore & Arrow):
-- Stops before the first elevation corner (cumulative |dz| >= stopOnZDelta or per-step |dz| >= 2.5)
-- so arrows never cut across spiral ramps, cliffs, towers, or cave mouths.
function Path.GetSteeringPoint(pts, lookAheadYd, stopOnZDelta)
    if not pts or #pts < 2 then return nil end
    local minAhead = lookAheadYd or 18
    local zLim = stopOnZDelta or 3.5
    local p0 = pts[1]
    local z0 = p0.wz
    local prevZ = z0
    for i = 2, #pts do
        local p = pts[i]
        if i > 2 and p.wz then
            if (z0 and abs(p.wz - z0) >= zLim) or (prevZ and abs(p.wz - prevZ) >= 2.5) then
                return pts[i - 1].wx, pts[i - 1].wy
            end
        end
        if p.wz then prevZ = p.wz end
        local d = sqrt((p.wx - p0.wx) ^ 2 + (p.wy - p0.wy) ^ 2)
        if d >= minAhead or i == #pts then
            return p.wx, p.wy
        end
    end
    return pts[#pts].wx, pts[#pts].wy
end

function Path.Invalidate()
    Path.CancelAsync()
    Path.waypoints = nil
    Path.lastKey   = nil
end
