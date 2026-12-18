-- =============================================================================
-- Runepath // NavCore
-- Pure vector geometry in world yards: computes live bearing, distance, ETA,
-- and active target selection (respects "Auto-aim Here" & manual focus).
-- =============================================================================

local _, WF = ...

local Nav = {}
WF.Nav = Nav

Nav.target       = nil -- { mapID, x, y, title, kind, questID, npcName }
Nav.manualTarget = nil -- user-clicked quest focus override
Nav.distance     = nil -- live route yards to target
Nav.angle        = nil -- relative bearing in radians toward next curve bend
Nav.polyline     = nil -- curved waypoints { { wx, wy }, ... } from Runepath Atlas
Nav.arrived      = false
Nav.sameMap      = false
Nav.targetZ      = nil -- 3D target height (wz) from Runepath_Nav
Nav.targetDeltaZ = nil -- targetZ - player trackedZ (+ = above you, - = below you)
Nav.targetSpatial = nil -- { groundRel = "up"|"down"|nil, ceilingKind = "terrain"|"structure"|nil }

local TWO_PI = math.pi * 2
local sharedVec = CreateVector2D and CreateVector2D(0, 0) or nil

-- Zero-allocation (mapID, x%, y%) -> world yards conversion
function Nav.MapToWorld(mapID, xPct, yPct)
    if not (mapID and xPct and yPct and C_Map and C_Map.GetWorldPosFromMapPos) then
        return nil, nil, nil
    end
    if not sharedVec and CreateVector2D then
        sharedVec = CreateVector2D(0, 0)
    end
    if not sharedVec then return nil, nil, nil end
    sharedVec:SetXY(xPct / 100, yPct / 100)
    local ok, instID, worldPos = pcall(C_Map.GetWorldPosFromMapPos, mapID, sharedVec)
    if ok and instID and not WF.IsSecret(instID) and worldPos then
        local wx, wy = worldPos:GetXY()
        if wx and wy and not WF.IsSecret(wx) and not WF.IsSecret(wy) then
            return instID, wx, wy
        end
    end
    return nil, nil, nil
end

function Nav.GetPlayerWorldPos()
    local mapID, px, py = WF.Engine.GetPlayerPosition()
    if not (mapID and px and py) then return nil, nil, nil, nil end
    local instID, wx, wy = Nav.MapToWorld(mapID, px, py)
    return instID, wx, wy, mapID
end

function Nav.SetManualTarget(step)
    Nav.manualTarget = step
    Nav.ResolveTarget()
end

function Nav.ClearManualTarget()
    Nav.manualTarget = nil
    Nav.ResolveTarget()
end

local cachedTargetInst, cachedTargetWX, cachedTargetWY = nil, nil, nil
local pathComplete = false
local is3DPath = false
local asyncInFlight = false
local origCorridor = nil -- immutable copy of computed polyline so stray distance is ALWAYS accurate!
local trackedZ = nil     -- remembered player Z height along 3D bridges/floors/caves
local trackedZInst = nil
local lastPlayerWX, lastPlayerWY = nil, nil
local lastRecomputeAt = -100

function Nav.GetTrackedZ()
    return trackedZ
end

function Nav.ResolveTarget()
    local R = WF.Router
    local cfg = WF.db or {}
    local chosen = nil

    -- 0. Corpse Run always takes top priority when dead or ghost!
    if WF.Services and WF.Services.GetCorpseTarget then
        local corpse = WF.Services.GetCorpseTarget()
        if corpse then
            chosen = corpse
        end
    end

    -- 1. If user manually focused a quest/service and it's still active/relevant, keep it
    if not chosen and Nav.manualTarget then
        local qId = Nav.manualTarget.questID
        if qId and (WF.Engine.IsCompleted(qId) or (Nav.manualTarget.kind == "accept" and WF.Engine.IsOnQuest(qId))) then
            Nav.manualTarget = nil
        else
            chosen = Nav.manualTarget
        end
    end

    -- 2. Auto-aim "While you're here" ONLY if the nearby NPC is actually closer than our active field objective
    --    (never pull the player away from mobs they are literally standing right on top of!)
    if not chosen and cfg.autoAimHere ~= false and R and R.nearby and #R.nearby > 0 then
        local nb = R.nearby[1]
        local firstStep = R.steps and R.steps[1]
        local allowNearby = true
        if firstStep and firstStep.kind == "objective" and firstStep.mapID == nb.mapID and firstStep.x and firstStep.y then
            local pMap, px, py = WF.Engine.GetPlayerPosition()
            if pMap == firstStep.mapID and px and py then
                local dx, dy = (firstStep.x - px) * 28, (firstStep.y - py) * 19
                local objDist = math.sqrt(dx * dx + dy * dy)
                if objDist <= 95 or objDist < (nb.distYards or 9999) then
                    allowNearby = false
                end
            end
        end
        if allowNearby then
            chosen = nb
        end
    end

    -- 3. Default to current active step in Router (skip steps without coords if another routable step exists)
    if not chosen and R and R.steps then
        for i = 1, #R.steps do
            local st = R.steps[i]
            if st and st.kind ~= "done" and st.mapID and st.x and st.y then
                chosen = st
                break
            end
        end
    end

    if chosen and chosen.mapID and chosen.x and chosen.y then
        local sameTarget = Nav.target and Nav.target.mapID == chosen.mapID
            and Nav.target.x == chosen.x and Nav.target.y == chosen.y
            and Nav.target.questID == chosen.questID and Nav.target.kind == chosen.kind
        Nav.target = chosen
        if not sameTarget then
            Nav.polyline = nil
            origCorridor = nil
            pathComplete = false
            is3DPath = false
            asyncInFlight = false
            Nav.targetZ = nil
            Nav.targetDeltaZ = nil
            Nav.targetSpatial = nil
            lastRecomputeAt = -100
            cachedTargetInst, cachedTargetWX, cachedTargetWY = Nav.MapToWorld(chosen.mapID, chosen.x, chosen.y)
            if WF.PathEngine then WF.PathEngine.Invalidate() end
        end
    else
        Nav.target = nil
        Nav.polyline = nil
        origCorridor = nil
        is3DPath = false
        asyncInFlight = false
        Nav.targetZ = nil
        Nav.targetDeltaZ = nil
        Nav.targetSpatial = nil
        cachedTargetInst, cachedTargetWX, cachedTargetWY = nil, nil, nil
        if WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
    end

    WF.Emit("NAV_TARGET_CHANGED", Nav.target)
end

-- Project (px, py) onto polyline pts and return (bestSegIdx, projDistSq, projX, projY)
local function ProjectOntoPolyline(px, py, pts)
    local bestSeg, bestDistSq = 1, math.huge
    local bestPX, bestPY = pts[1].wx, pts[1].wy

    for i = 1, #pts - 1 do
        local ax, ay = pts[i].wx, pts[i].wy
        local bx, by = pts[i + 1].wx, pts[i + 1].wy
        local dx, dy = bx - ax, by - ay
        local lenSq = dx * dx + dy * dy
        local t = 0
        if lenSq > 0.001 then
            t = ((px - ax) * dx + (py - ay) * dy) / lenSq
            if t < 0 then t = 0 elseif t > 1 then t = 1 end
        end
        local cx, cy = ax + t * dx, ay + t * dy
        local dSq = (px - cx) ^ 2 + (py - cy) ^ 2
        -- Slight forward tie-breaker (HYST: 4yd) so passing a corner advances cleanly without flipping!
        if dSq < bestDistSq - 16 or (i == 1 and bestSeg == 1 and dSq < bestDistSq) then
            bestDistSq = dSq
            bestSeg = i
            bestPX, bestPY = cx, cy
        end
    end
    return bestSeg, bestDistSq, bestPX, bestPY
end

-- Smooth corridor follower (~16 Hz): true segment projection + open-ground forward look-ahead + instant stray recovery!
local acc = 0
local partialAcc = 0
local proxAcc = 0
local lastProxWX, lastProxWY = nil, nil
local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    partialAcc = partialAcc + dt
    proxAcc = proxAcc + dt
    if acc < 0.06 then return end
    acc = 0

    local t = Nav.target
    if not (t and t.mapID and t.x and t.y) or (IsInInstance and select(1, IsInInstance())) then
        Nav.distance = nil
        Nav.angle    = nil
        Nav.polyline = nil
        Nav.arrived  = false
        Nav.sameMap  = false
        return
    end

    local pInst, pwx, pwy, pMap = Nav.GetPlayerWorldPos()
    -- Reset remembered Z floor height on continent change or teleport (>120 yd jump)
    if pInst ~= trackedZInst then
        trackedZ = nil
        trackedZInst = pInst
    elseif lastPlayerWX and lastPlayerWY and pwx and pwy then
        if ((pwx - lastPlayerWX) ^ 2 + (pwy - lastPlayerWY) ^ 2) > 14400 then
            trackedZ = nil
        end
    end
    lastPlayerWX, lastPlayerWY = pwx, pwy
    if not cachedTargetInst then
        cachedTargetInst, cachedTargetWX, cachedTargetWY = Nav.MapToWorld(t.mapID, t.x, t.y)
    end
    local tInst, twx, twy = cachedTargetInst, cachedTargetWX, cachedTargetWY

    if not (pInst and pwx and pwy and tInst and twx and twy and pInst == tInst) then
        Nav.distance = nil
        Nav.angle    = nil
        Nav.polyline = nil
        Nav.arrived  = false
        Nav.sameMap  = (pMap == t.mapID)
        return
    end

    local now = GetTime and GetTime() or 0
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
    if onTaxi then
        -- Airborne on a Flight Path: draw a clean, direct aerial line from the gryphon to the destination
        -- (never stretch a 3D ground road path backwards from the sky!). Clears corridor so landing triggers a fresh 3D path.
        origCorridor = nil
        is3DPath = false
        pathComplete = false
        if Nav.polyline and #Nav.polyline == 2 then
            Nav.polyline[1].wx, Nav.polyline[1].wy = pwx, pwy
            Nav.polyline[2].wx, Nav.polyline[2].wy = twx, twy
        else
            Nav.polyline = { { wx = pwx, wy = pwy }, { wx = twx, wy = twy } }
        end
        Nav.distance = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        local dx, dy = twx - pwx, twy - pwy
        local facing = GetPlayerFacing and GetPlayerFacing() or 0
        if WF.IsSecret(facing) then facing = 0 end
        local rel = math.atan2(dy, dx) - facing
        while rel > math.pi do rel = rel - TWO_PI end
        while rel < -math.pi do rel = rel + TWO_PI end
        Nav.angle   = rel
        Nav.arrived = false
        Nav.sameMap = (pMap == t.mapID)
        return
    end

    local needRecompute = (Nav.polyline == nil) or (origCorridor == nil and not asyncInFlight)

    if not needRecompute and Nav.polyline and #Nav.polyline >= 2 then
        -- 1. Measure TRUE stray distance against the immutable original corridor (never the elastic pts[1]!)
        local trueOffDistSq = 0
        if origCorridor and #origCorridor >= 2 then
            local _, dSq = ProjectOntoPolyline(pwx, pwy, origCorridor)
            trueOffDistSq = dSq
        end

        -- 2. Advance past any corner pts[2] the player has already passed or bypassed:
        --    NOTE: never project against synthetic segment 1 ([player -> pts[2]]) because its distSq is always ~0!
        --    Instead, check real route segments [pts[2]->pts[3]], [pts[3]->pts[4]]... and hairpin/past-corner tests.
        if #Nav.polyline >= 3 then
            local bestRealSeg, bestRealDistSq = nil, math.huge
            for i = 2, #Nav.polyline - 1 do
                local ax, ay = Nav.polyline[i].wx, Nav.polyline[i].wy
                local bx, by = Nav.polyline[i + 1].wx, Nav.polyline[i + 1].wy
                local dx, dy = bx - ax, by - ay
                local lenSq = dx * dx + dy * dy
                local u = 0
                if lenSq > 0.001 then
                    u = ((pwx - ax) * dx + (pwy - ay) * dy) / lenSq
                    if u < 0 then u = 0 elseif u > 1 then u = 1 end
                end
                local cx, cy = ax + u * dx, ay + u * dy
                local dSq = (pwx - cx) ^ 2 + (pwy - cy) ^ 2
                if dSq <= bestRealDistSq then
                    bestRealDistSq = dSq
                    bestRealSeg = i
                end
            end
            -- If player is close to a later real segment (<= 28 yd), drop all earlier passed corners!
            if bestRealSeg and bestRealDistSq <= 784 then
                local dropCount = bestRealSeg - 1
                for _ = 1, dropCount do
                    if #Nav.polyline > 2 then
                        table.remove(Nav.polyline, 2)
                    end
                end
            end
        end

        -- Advance past reached or hairpin-backtrack pts[2] (within 20 yd OR obtuse turn back toward player)
        while #Nav.polyline > 2 do
            local p2 = Nav.polyline[2]
            local p3 = Nav.polyline[3]
            local d2Sq = (p2.wx - pwx) ^ 2 + (p2.wy - pwy) ^ 2
            local v1x, v1y = p2.wx - pwx, p2.wy - pwy
            local v2x, v2y = p3.wx - p2.wx, p3.wy - p2.wy
            -- Hairpin: going to p2 and then immediately turning >105 deg back toward p3 while p3 is close!
            local isHairpin = ((v1x * v2x + v1y * v2y) < 0) and (d2Sq <= 2500)
                and (((p3.wx - pwx) ^ 2 + (p3.wy - pwy) ^ 2) <= ((p3.wx - p2.wx) ^ 2 + (p3.wy - p2.wy) ^ 2) + 400)
            if d2Sq <= 400 or isHairpin then
                table.remove(Nav.polyline, 2)
            else
                break
            end
        end

        -- Track player's 3D floor height (Z) smoothly along the active 3D corridor
        if is3DPath and Nav.polyline and #Nav.polyline >= 2 then
            local p1, p2 = Nav.polyline[1], Nav.polyline[2]
            if p1.wz and p2.wz then
                local dx, dy = p2.wx - p1.wx, p2.wy - p1.wy
                local lSq = dx * dx + dy * dy
                local u = (lSq > 0.01) and (((pwx - p1.wx) * dx + (pwy - p1.wy) * dy) / lSq) or 0
                if u < 0 then u = 0 elseif u > 1 then u = 1 end
                trackedZ = p1.wz + (p2.wz - p1.wz) * u
            elseif p2.wz then
                trackedZ = p2.wz
            elseif p1.wz then
                trackedZ = p1.wz
            end
        end

        Nav.polyline[1].wx = pwx
        Nav.polyline[1].wy = pwy
        if trackedZ then Nav.polyline[1].wz = trackedZ end
        local offDistSq = trueOffDistSq

        -- 2. Open-ground forward look-ahead (ONLY for legacy 2D paths — never override 3D multi-floor bridges/caves!)
        local didSightCut = false
        if (not is3DPath) and #Nav.polyline >= 3 and WF.PathEngine and WF.PathEngine.HasWorldSight then
            local maxProbe = math.min(#Nav.polyline, 7)
            for k = maxProbe, 3, -1 do
                local pk = Nav.polyline[k]
                local d2 = (pk.wx - pwx) ^ 2 + (pk.wy - pwy) ^ 2
                if d2 <= 25600 and WF.PathEngine.HasWorldSight(pInst, pwx, pwy, pk.wx, pk.wy) then
                    for _ = 1, k - 2 do
                        table.remove(Nav.polyline, 2)
                    end
                    didSightCut = true
                    break
                end
            end
        end

        -- 3. Check stray off original corridor -> recompute fresh 3D/2D path cleanly!
        local p2 = Nav.polyline[2]
        local dotGoal = (p2.wx - pwx) * (twx - pwx) + (p2.wy - pwy) * (twy - pwy)
        local straySq = 324 -- >18 yd off original corridor triggers snappy fresh recompute (no rubber-band!)
        local offTooFar = (not didSightCut) and (offDistSq > straySq)
        local backwardV = (not is3DPath) and (not didSightCut) and (#Nav.polyline > 2) and (dotGoal < 0) and (offDistSq > 196)

        local minGap = is3DPath and 0.65 or 0.55
        if (offTooFar or backwardV) and (now - lastRecomputeAt) >= minGap and not asyncInFlight then
            needRecompute = true
        elseif not pathComplete and not asyncInFlight and (partialAcc >= 2.2 or (#Nav.polyline >= 2 and ((Nav.polyline[#Nav.polyline].wx - pwx) ^ 2 + (Nav.polyline[#Nav.polyline].wy - pwy) ^ 2) < 160 * 160)) then
            needRecompute = true
        end
    end

    if needRecompute and WF.PathEngine then
        partialAcc = 0
        lastRecomputeAt = now
        if WF.PathEngine.RequestAsync and WF.PathEngine.Is3DReady and WF.PathEngine.Is3DReady(pInst) then
            -- Keep existing polyline or clean direct sketch while async 3D HPA* finishes in ~2-4 frames
            if not Nav.polyline then
                Nav.polyline = { { wx = pwx, wy = pwy }, { wx = twx, wy = twy } }
                Nav.distance = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
                is3DPath = false
            end
            asyncInFlight = true
            local reqTarget = t
            WF.PathEngine.RequestAsync(pInst, pwx, pwy, twx, twy, function(pts, totalDist, complete, used3D)
                asyncInFlight = false
                if Nav.target ~= reqTarget then return end
                if UnitOnTaxi and UnitOnTaxi("player") then return end
                -- Snapshot immutable corridor BEFORE elastic pts[1] updates
                origCorridor = nil
                if pts and #pts >= 2 then
                    origCorridor = {}
                    for i = 1, #pts do
                        origCorridor[i] = { wx = pts[i].wx, wy = pts[i].wy, wz = pts[i].wz }
                    end
                    if pts[1].wz then trackedZ = pts[1].wz end
                end
                -- Catch up to player's live position if they walked while the 3D search ran
                local cInst, cwx, cwy = Nav.GetPlayerWorldPos()
                if cInst == pInst and cwx and cwy and pts and #pts >= 2 then
                    local bestS = ProjectOntoPolyline(cwx, cwy, pts)
                    if bestS > 1 then
                        for _ = 1, bestS - 1 do
                            if #pts > 2 then table.remove(pts, 1) end
                        end
                    end
                    pts[1].wx = cwx
                    pts[1].wy = cwy
                    if pts[1].wz then trackedZ = pts[1].wz end
                end
                Nav.polyline = pts
                Nav.distance = totalDist
                pathComplete = complete
                is3DPath = used3D and true or false
                if used3D and pts and #pts >= 2 then
                    local lastPt = pts[#pts]
                    Nav.targetZ = lastPt.wz
                    if Nav.targetZ and trackedZ then
                        Nav.targetDeltaZ = Nav.targetZ - trackedZ
                    else
                        Nav.targetDeltaZ = nil
                    end
                    local nav3D = _G.RunepathNav3D
                    if nav3D and nav3D.InspectPoint then
                        Nav.targetSpatial = nav3D.InspectPoint(pInst, lastPt.wx, lastPt.wy, lastPt.wz)
                    else
                        Nav.targetSpatial = nil
                    end
                    if WF.GuideFrame and WF.GuideFrame.Refresh then
                        WF.GuideFrame.Refresh()
                    end
                end
                if WF.WorldMapTrail and WF.WorldMapTrail.Draw then
                    WF.WorldMapTrail.Draw()
                end
            end, trackedZ)
        else
            local pts, totalDist, complete = WF.PathEngine.Compute(pInst, pwx, pwy, twx, twy, false, pMap or t.mapID)
            origCorridor = nil
            if pts and #pts >= 2 then
                origCorridor = {}
                for i = 1, #pts do
                    origCorridor[i] = { wx = pts[i].wx, wy = pts[i].wy }
                end
            end
            Nav.polyline = pts
            Nav.distance = totalDist
            pathComplete = complete
            is3DPath = false
        end
    elseif Nav.polyline and #Nav.polyline >= 2 then
        -- Recompute remaining distance cheaply along existing polyline
        local rem = 0
        for i = 1, #Nav.polyline - 1 do
            local a, b = Nav.polyline[i], Nav.polyline[i + 1]
            rem = rem + math.sqrt((b.wx - a.wx) ^ 2 + (b.wy - a.wy) ^ 2)
        end
        Nav.distance = rem
    end

    local directDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
    if not Nav.distance then Nav.distance = directDist end

    local steerX, steerY = twx, twy
    if WF.PathEngine and Nav.polyline and #Nav.polyline >= 2 then
        local sx, sy = WF.PathEngine.GetSteeringPoint(Nav.polyline)
        if sx and sy then steerX, steerY = sx, sy end
    end

    local dx = steerX - pwx
    local dy = steerY - pwy
    local facing = GetPlayerFacing and GetPlayerFacing() or 0
    if WF.IsSecret(facing) then facing = 0 end

    local bearing = math.atan2(dy, dx)
    local rel = bearing - facing
    while rel > math.pi do rel = rel - TWO_PI end
    while rel < -math.pi do rel = rel + TWO_PI end

    if Nav.targetZ and trackedZ then
        Nav.targetDeltaZ = Nav.targetZ - trackedZ
    end
    local zOff = (Nav.targetDeltaZ and math.abs(Nav.targetDeltaZ) >= 6)
    Nav.angle    = rel
    Nav.arrived  = (directDist <= 14) and (not zOff)
    Nav.sameMap  = (pMap == t.mapID)

    -- Live proximity auto-switch (every ~55 yd walked): re-snap active quests without twitchy flip-flopping
    if proxAcc >= 1.8 then
        proxAcc = 0
        local movedSq = (lastProxWX and lastProxWY) and ((pwx - lastProxWX) ^ 2 + (pwy - lastProxWY) ^ 2) or 99999
        if movedSq >= 3025 and not Nav.manualTarget and WF.Router and WF.Router.activeMapID == pMap
            and WF.Router.steps and #WF.Router.steps >= 2 then
            lastProxWX, lastProxWY = pwx, pwy
            WF.Router.Rebuild()
        end
    end
end)

WF.On("ROUTE_UPDATED", function()
    Nav.ResolveTarget()
end)
