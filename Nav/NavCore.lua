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

local lastGoodInst, lastGoodWX, lastGoodWY, lastGoodMap = nil, nil, nil, nil
function Nav.GetPlayerWorldPos()
    local mapID, px, py = WF.Engine.GetPlayerPosition()
    if mapID and px and py then
        local instID, wx, wy = Nav.MapToWorld(mapID, px, py)
        if instID and wx and wy then
            lastGoodInst, lastGoodWX, lastGoodWY, lastGoodMap = instID, wx, wy, mapID
            return instID, wx, wy, mapID
        end
    end
    -- Fallback when C_Map.GetPlayerMapPosition returns nil/secret during open-world combat:
    -- try UnitPosition("player") and self-verify axis order against the last known world position.
    if UnitPosition and lastGoodInst and not (IsInInstance and select(1, IsInInstance())) then
        local ok, a, b, _, uInst = pcall(UnitPosition, "player")
        if ok and type(a) == "number" and type(b) == "number" and type(uInst) == "number"
            and not WF.IsSecret(a) and not WF.IsSecret(b) and not WF.IsSecret(uInst)
            and uInst == lastGoodInst then
            local dAB = math.abs(a - lastGoodWX) + math.abs(b - lastGoodWY)
            local dBA = math.abs(b - lastGoodWX) + math.abs(a - lastGoodWY)
            if dAB <= dBA and dAB < 600 then
                lastGoodWX, lastGoodWY = a, b
                return uInst, a, b, mapID or lastGoodMap
            elseif dBA < 600 then
                lastGoodWX, lastGoodWY = b, a
                return uInst, b, a, mapID or lastGoodMap
            end
        end
    end
    return nil, nil, nil, mapID
end

function Nav.SetManualTarget(step)
    Nav.manualTarget = step
    Nav.ResolveTarget()
end

function Nav.ClearManualTarget(skipAutoTravel)
    local j = WF.Services and WF.Services.journey
    local wasAutoJourney = (j and j.isAuto) and true or false
    local finSvc = j and j.finalStep and j.finalStep.service
    local wasPlaceOrService = (not wasAutoJourney) and (
        finSvc == "place" or finSvc == "ally" or (WF.Places and (WF.Places.tempTravel or WF.Places.allyUnit ~= nil))
    )
    if not skipAutoTravel and WF.Places and WF.Places.ClearState then
        WF.Places.ClearState()
    end
    if WF.Services and WF.Services.journey and not skipAutoTravel then
        if wasAutoJourney and WF.Services.DismissAutoTravel then
            WF.Services.DismissAutoTravel()
        end
        WF.Services.journey = nil
    end
    Nav.manualTarget = nil
    Nav.ResolveTarget()
    if not skipAutoTravel and not wasAutoJourney and WF.Services then
        if wasPlaceOrService and WF.Services.ResetDismissed then
            WF.Services.ResetDismissed()
        end
        if WF.Services.AutoRouteIfFar then
            local st = (WF.Services.GetRoutableTargetStep and WF.Services.GetRoutableTargetStep())
                or (WF.Router and WF.Router.steps and WF.Router.steps[1])
            if st then
                WF.Services.AutoRouteIfFar(st)
            end
        end
    end
end

local cachedTargetInst, cachedTargetWX, cachedTargetWY = nil, nil, nil
local pathComplete = false
local is3DPath = false
local isProvisional = false -- true while instant 2D/direct chevrons are shown waiting for 3D load
local routeFallbackLevel = 0
local asyncInFlight = false
local asyncStartedAt = 0
local reqGen = 0
local failCount = 0
local provWaitSince = nil
local lastProvTryAt = -100
local fullRoute = nil     -- immutable computed polyline { { wx, wy, wz, turnDeg? }, ... }
local progressSeg = 1     -- monotonic active segment index along fullRoute
local progressT = 0       -- interpolation factor [0..1] along progressSeg -> progressSeg+1
local lastSliceKey = nil  -- avoid rebuilding Nav.polyline when player barely moved along segment
local trackedZ = nil      -- remembered player Z height from real SampleFloor only
local trackedZInst = nil
local lastOutdoors = nil
local lastPlayerWX, lastPlayerWY = nil, nil
local lastRecomputeAt = -100
local retryState = { wx = nil, wy = nil, z = nil, fwx = nil, fwy = nil, fz = nil }
local offMeshConn = nil   -- temporary re-entry target { wx, wy, wz } when far off-route and 3D Find returns nil
local forceRecompute = false
local loggedFirstProv = false
local loggedFirst3DReq = false
local loggedFirst3DDone = false
local first3DReqT0 = 0
local hazardBridgeReady = false

-- Public route provenance & dirty-checking contract (consumed by Arrow, MinimapTrail & WorldMapTrail)
Nav.routeKind     = nil   -- "3d" | "atlas" | "direct" | "reentry" | "unreachable" | "computing" | "taxi" | nil
Nav.isProvisional = false -- true when waiting for a higher-fidelity tier (e.g. 3D upgrade)
Nav.fallbackLevel = 0     -- 0 = 3d/taxi, 1 = atlas/relaxed 3d, 2 = direct/reentry/unreachable/computing
Nav.complete      = false -- true ONLY when pathComplete and endpointGapYd <= 20
Nav.polylineRev   = 0     -- monotonic int bumped on every polyline/slice/state change
Nav.endpointGapYd = nil   -- real 2D gap from fullRoute[#fullRoute] to target (never fabricated!)

local function BumpRev()
    Nav.polylineRev = (Nav.polylineRev or 0) + 1
end

-- Zero-CPU event-driven Nav Watchdog (black box): runs ONLY when routeKind transitions!
local activeWatchInc = nil
local WATCH_MAX = 60

local function Round1(v)
    return (type(v) == "number") and (math.floor(v * 10 + 0.5) * 0.1) or nil
end

local function WatchTileStr(wx, wy)
    if type(wx) ~= "number" or type(wy) ~= "number" then return nil end
    local ax = math.floor((17066.6666667 - wy) / 533.3333333333334)
    local ay = math.floor((17066.6666667 - wx) / 533.3333333333334)
    return ax .. "," .. ay
end

local function OnNavWatchTransition(prevKind, newKind, isComp, gapYd)
    if not (WF.db and WF.db.navWatch and _G.RunepathDB) then
        activeWatchInc = nil
        return
    end
    if IsInInstance and select(1, IsInInstance()) then
        activeWatchInc = nil
        return
    end
    if newKind == "taxi" or newKind == "computing" or newKind == nil then
        return
    end
    local now = (GetTime and GetTime()) or 0
    local isPartial3D = (newKind == "3d") and (isComp == false) and ((gapYd or 0) > 20)
        and (WF.PolyNav and WF.PolyNav.lastReason == "ok_partial")
    -- Close open dropout incident the moment a complete 3D route recovers!
    if newKind == "3d" and not isPartial3D then
        if activeWatchInc then
            local _, pwx, pwy = Nav.GetPlayerWorldPos()
            activeWatchInc.recAt = (date and date("%H:%M:%S")) or ""
            activeWatchInc.recWX = Round1(pwx)
            activeWatchInc.recWY = Round1(pwy)
            activeWatchInc.recWZ = Round1(trackedZ)
            activeWatchInc.recTile = WatchTileStr(pwx, pwy)
            activeWatchInc.durationSec = Round1(now - (activeWatchInc._t0 or now))
            if pwx and pwy and activeWatchInc.wx and activeWatchInc.wy then
                activeWatchInc.movedYd = Round1(math.sqrt((pwx - activeWatchInc.wx) ^ 2 + (pwy - activeWatchInc.wy) ^ 2))
            end
            activeWatchInc._t0 = nil
            activeWatchInc = nil
        end
        return
    end
    -- Open a new incident when dropping from 3d (or failing to get 3d) into a fallback, cross-continent blank, or partial stall
    local effKind = isPartial3D and "3d_partial" or newKind
    local isFallback = isPartial3D
        or (newKind == "direct" or newKind == "reentry" or newKind == "unreachable" or newKind == "atlas" or newKind == "cross_cont")
    if isFallback and (prevKind == "3d" or prevKind == "computing" or prevKind == nil or isPartial3D) and not activeWatchInc then
        if retryState and retryState.onTransport then return end
        local pInst, pwx, pwy, pMap = Nav.GetPlayerWorldPos()
        if not (pInst and pwx and pwy) then return end
        local t = Nav.target
        local outRaw = IsOutdoors and IsOutdoors()
        local isOut = (outRaw ~= nil and not WF.IsSecret(outRaw)) and (outRaw and true or false) or nil
        local swimRaw = IsSwimming and IsSwimming()
        local isSwim = (swimRaw ~= nil and not WF.IsSecret(swimRaw)) and (swimRaw and true or false) or false
        local fallRaw = IsFalling and IsFalling()
        local isFall = (fallRaw ~= nil and not WF.IsSecret(fallRaw)) and (fallRaw and true or false) or false
        local inc = {
            at       = (date and date("%Y-%m-%d %H:%M:%S")) or "",
            _t0      = now,
            fromKind = prevKind or "none",
            toKind   = effKind,
            reason   = (effKind == "cross_cont") and "cross_continent_unrouted"
                or ((WF.PolyNav and WF.PolyNav.lastReason) or "unknown"),
            gapYd    = gapYd and Round1(gapYd) or nil,
            zone     = (GetZoneText and GetZoneText()) or "",
            subzone  = (GetSubZoneText and GetSubZoneText()) or "",
            instID   = pInst,
            mapID    = pMap,
            wx       = Round1(pwx),
            wy       = Round1(pwy),
            wz       = Round1(trackedZ),
            tile     = WatchTileStr(pwx, pwy),
            outdoors = isOut,
            swimming = isSwim,
            falling  = isFall,
            mounted  = (IsMounted and IsMounted()) and true or false,
            target   = t and {
                title   = t.title,
                kind    = t.kind,
                questID = t.questID,
                mapID   = t.mapID,
                wx      = Round1(cachedTargetWX),
                wy      = Round1(cachedTargetWY),
                dist    = Round1(Nav.distance),
            } or nil,
        }
        local db = _G.RunepathDB
        if type(db._navWatch) ~= "table" then db._navWatch = {} end
        db._navWatch[#db._navWatch + 1] = inc
        while #db._navWatch > WATCH_MAX do
            table.remove(db._navWatch, 1)
        end
        activeWatchInc = inc
    end
end

local function SetRouteState(kind, prov, fbLevel, comp, gap)
    local compBool = comp and true or false
    if Nav.routeKind ~= kind or Nav.isProvisional ~= prov or Nav.fallbackLevel ~= fbLevel
        or Nav.complete ~= compBool or Nav.endpointGapYd ~= gap then
        local prevKind = Nav.routeKind
        local prevComp = Nav.complete
        Nav.routeKind     = kind
        Nav.isProvisional = prov and true or false
        Nav.fallbackLevel = fbLevel or 0
        Nav.complete      = compBool
        Nav.endpointGapYd = gap
        if prevKind ~= kind or prevComp ~= compBool then
            OnNavWatchTransition(prevKind, kind, compBool, gap)
        end
        BumpRev()
    end
end

-- Player vector-intent state (exponentially smoothed velocity)
local velX, velY, velSpd = 0, 0, 0
local lastVelWX, lastVelWY, lastVelAt = nil, nil, nil
local awaySince = nil
local floorDiffSince = nil

function Nav.RequestRecompute()
    forceRecompute = true
    retryState.wx, retryState.wy, retryState.z = nil, nil, nil
    failCount = 0
end

local function ResetRouteState()
    reqGen = reqGen + 1
    Nav.polyline = nil
    fullRoute = nil
    progressSeg = 1
    progressT = 0
    lastSliceKey = nil
    pathComplete = false
    is3DPath = false
    isProvisional = false
    routeFallbackLevel = 0
    asyncInFlight = false
    failCount = 0
    provWaitSince = nil
    lastProvTryAt = -100
    retryState.wx, retryState.wy, retryState.z = nil, nil, nil
    retryState.fwx, retryState.fwy, retryState.fz = nil, nil, nil
    offMeshConn = nil
    awaySince = nil
    floorDiffSince = nil
    Nav.targetZ = nil
    Nav.targetDeltaZ = nil
    Nav.targetSpatial = nil
    activeWatchInc = nil
    SetRouteState(nil, false, 0, false, nil)
    BumpRev()
end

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
        local mt = Nav.manualTarget
        local qId = mt.questID
        local inGroupNow = (IsInGroup and IsInGroup()) or (IsInRaid and IsInRaid())
        local isStaleFlight = (mt.kind == "service" and mt.service == "flight"
            and (UnitOnTaxi and UnitOnTaxi("player")) and not (WF.Services and WF.Services.journey))
        local isStaleAlly = (mt.kind == "service" and mt.service == "ally"
            and ((not inGroupNow) or (WF.Places and not WF.Places.allyUnit)))
        local isSkipped = (qId and WF.char and WF.char.skippedQuests and WF.char.skippedQuests[qId]) and true or false
        local isCompleted = (qId and WF.Engine.IsCompleted(qId)) and true or false
        local isAcceptAlreadyOn = (qId and mt.kind == "accept" and WF.Engine.IsOnQuest(qId)) and true or false
        local isLostQuest = (qId and (mt.kind == "objective" or mt.kind == "turnin")
            and (C_QuestLog and C_QuestLog.IsOnQuest) and not WF.Engine.IsOnQuest(qId)) and true or false
        local isObjNowReady = (qId and mt.kind == "objective"
            and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(qId)) and true or false
        local firstStep = R and R.steps and R.steps[1]
        local isStaleSpot = (mt.isSpotOverride and (
            not firstStep or firstStep.questID ~= qId or firstStep.kind ~= mt.kind
        )) and true or false
        if isStaleFlight or isStaleAlly or isSkipped or isCompleted or isAcceptAlreadyOn
            or isLostQuest or isObjNowReady or isStaleSpot then
            if WF.Log then
                WF.Log("NAV", string.format("clear_stale_manual kind=%s svc=%s q=%s reason=%s",
                    tostring(mt.kind), tostring(mt.service), tostring(qId),
                    isStaleFlight and "flight" or isStaleAlly and "ally" or isSkipped and "skipped"
                        or isCompleted and "done" or isAcceptAlreadyOn and "onQuest"
                        or isObjNowReady and "readyToTurnIn" or isStaleSpot and "spotChanged" or "lostQuest"))
            end
            Nav.manualTarget = nil
        else
            chosen = mt
        end
    end

    -- 2. Ready turn-in right inside the player's current capital city (dismissible, skips skippedQuests, nearest first)
    if not chosen and WF.Services and WF.Services.GetCityTurnIn then
        local pMap = WF.Engine and WF.Engine.GetPlayerPosition and WF.Engine.GetPlayerPosition() or nil
        if pMap and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[pMap] then
            local cityTI = WF.Services.GetCityTurnIn(pMap)
            if cityTI then
                chosen = cityTI
            end
        end
    end

    -- 3. Auto-aim "While you're here" ONLY if the NPC is literally right beside you (<= 65 yd)
    --    and NEVER hijack you away from an active step you're already locked onto!
    if not chosen and cfg.autoAimHere ~= false and R and R.nearby and #R.nearby > 0 then
        local nb = R.nearby[1]
        local firstStep = R.steps and R.steps[1]
        local allowNearby = (nb.distYards and nb.distYards <= 65) and (not firstStep or firstStep.kind == "done"
            or (nb.questID == firstStep.questID and nb.kind == firstStep.kind))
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
            ResetRouteState()
            lastRecomputeAt = -100
            cachedTargetInst, cachedTargetWX, cachedTargetWY = Nav.MapToWorld(chosen.mapID, chosen.x, chosen.y)
            if WF.PathEngine then WF.PathEngine.Invalidate() end
        end
    else
        Nav.target = nil
        ResetRouteState()
        cachedTargetInst, cachedTargetWX, cachedTargetWY = nil, nil, nil
        if WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
    end

    if WF.SPFBridge then WF.SPFBridge.Submit(Nav.target) end
    WF.Emit("NAV_TARGET_CHANGED", Nav.target)
end

-- Project (px, py) onto an immutable corridor route starting near minSeg.
-- Uses a soft Z penalty (never a hard lock!) so multi-floor bridges/caves pick the
-- right surface while open terrain/ramps can NEVER freeze vertex advancement.
-- Returns: bestSeg, bestT, bestDistSq, projX, projY, projZ, bothZ, segSlopeZ
local Z_MISMATCH_PENALTY = 1600 -- ~40 yd^2 soft preference for matching floor
local function ProjectOntoCorridor(px, py, curZ, route, minSeg, use3D, zTol)
    local n = #route
    local startIdx = math.max(1, math.min(n - 1, minSeg or 1))
    local bestSlopeZ = (route[startIdx].wz ~= nil and route[startIdx + 1] ~= nil and route[startIdx + 1].wz ~= nil)
        and math.abs(route[startIdx + 1].wz - route[startIdx].wz) or 0
    local matchTol = zTol or 6.0

    -- Bounded forward scan window (<= 24 segments) prevents jumping across switchbacks/hairpin loops;
    -- falls back to full remaining corridor ONLY when genuinely far off-path (> 30 yd).
    local function ScanRange(iStart, iEnd)
        local bSeg, bT = startIdx, 0
        local bDistSq, bScore = math.huge, math.huge
        local bPX, bPY, bPZ = route[startIdx].wx, route[startIdx].wy, route[startIdx].wz
        local bBothZ = (route[startIdx].wz ~= nil and route[startIdx + 1] ~= nil and route[startIdx + 1].wz ~= nil)
        local bSlopeZ = bestSlopeZ
        for i = iStart, iEnd do
            local a, b = route[i], route[i + 1]
            local dx, dy = b.wx - a.wx, b.wy - a.wy
            local lenSq = dx * dx + dy * dy
            local t = 0
            if lenSq > 0.001 then
                t = ((px - a.wx) * dx + (py - a.wy) * dy) / lenSq
                if t < 0 then t = 0 elseif t > 1 then t = 1 end
            end
            local cx = a.wx + t * dx
            local cy = a.wy + t * dy
            local bothZ = (a.wz ~= nil and b.wz ~= nil)
            local cz = bothZ and (a.wz + t * (b.wz - a.wz)) or (a.wz or b.wz)
            local slopeZ = bothZ and math.abs(b.wz - a.wz) or 0
            local dSq = (px - cx) ^ 2 + (py - cy) ^ 2

            local score = dSq
            if use3D and curZ and cz then
                local dz = math.abs(cz - curZ)
                if dz > matchTol then
                    score = score + Z_MISMATCH_PENALTY
                end
            end
            if score < bScore - 16 or (i == iStart and score < bScore) then
                bScore, bDistSq, bSeg, bT = score, dSq, i, t
                bPX, bPY, bPZ = cx, cy, cz
                bBothZ, bSlopeZ = bothZ, slopeZ
            end
        end
        return bSeg, bT, bDistSq, bPX, bPY, bPZ, bBothZ, bSlopeZ, bScore
    end

    local winEnd = math.min(n - 1, startIdx + 24)
    local bestSeg, bestT, bestDistSq, bestPX, bestPY, bestPZ, bestBothZ, bestScore
    bestSeg, bestT, bestDistSq, bestPX, bestPY, bestPZ, bestBothZ, bestSlopeZ, bestScore = ScanRange(startIdx, winEnd)
    if winEnd < (n - 1) and bestDistSq > (use3D and 900 or 225) then
        local fSeg, fT, fDistSq, fPX, fPY, fPZ, fBothZ, fSlopeZ, fScore = ScanRange(winEnd + 1, n - 1)
        if fScore + 16 < bestScore then
            bestSeg, bestT, bestDistSq, bestPX, bestPY, bestPZ, bestBothZ, bestSlopeZ =
                fSeg, fT, fDistSq, fPX, fPY, fPZ, fBothZ, fSlopeZ
        end
    end
    return bestSeg, bestT, bestDistSq, bestPX, bestPY, bestPZ, bestBothZ, bestSlopeZ
end

-- Build a clean forward-only polyline starting AT the projected point on `route`
-- (NEVER rubber-banded sideways or backwards to the player's raw position!).
local function BuildAheadPolyline(route, seg, t, projX, projY, projZ)
    if not (route and #route >= 2) then return nil, 0 end
    local n = #route
    if seg >= n then seg = n - 1; t = 1 end
    local out = { { wx = projX, wy = projY, wz = projZ, jump = (t < 0.995) and route[seg].jump or nil } }
    local startNext = (t >= 0.995 and seg + 2 <= n) and (seg + 2) or (seg + 1)
    for i = startNext, n do
        local p = route[i]
        out[#out + 1] = { wx = p.wx, wy = p.wy, wz = p.wz, turnDeg = p.turnDeg, jump = p.jump }
    end
    if #out < 2 then
        local last = route[n]
        out[2] = { wx = last.wx, wy = last.wy, wz = last.wz }
    end
    local rem = 0
    for i = 1, #out - 1 do
        local a, b = out[i], out[i + 1]
        if not a.jump then
            rem = rem + math.sqrt((b.wx - a.wx) ^ 2 + (b.wy - a.wy) ^ 2)
        end
    end
    return out, rem
end

-- Helper: smooth line-of-sight look-ahead for 3D paths (SPF-style SightAim + PassesBends + BeforeCave)
-- Only skips bends outdoors on matching floor height Z with verified clear terrain line-of-sight.
local SIGHT_AIM_AHEAD = 4
local SIGHT_REACH_SQ  = 25 * 25
local function FindSightAim3D(nav3D, pInst, pwx, pwy, curZ, pts)
    if not (nav3D and nav3D.Sight and curZ and pts and #pts >= 3) then return nil, nil end
    local outdoors = IsOutdoors and IsOutdoors()
    if not (outdoors and not WF.IsSecret(outdoors)) then return nil, nil end

    -- Never skip past a cave mouth transition (open sky -> under terrain)
    local p2 = pts[2]
    local p2IsCave = (p2.wz and nav3D.IsCavePoint) and nav3D.IsCavePoint(pInst, p2.wx, p2.wy, p2.wz) or false
    if p2IsCave then return nil, nil end

    local last = 2
    local limit = math.min(#pts, 2 + SIGHT_AIM_AHEAD)
    for i = 3, limit do
        local pi = pts[i]
        if not pi.wz or math.abs(pi.wz - curZ) > 3.5 then break end
        if nav3D.IsCavePoint and nav3D.IsCavePoint(pInst, pi.wx, pi.wy, pi.wz) then break end
        last = i
    end
    for i = last, 3, -1 do
        local pi = pts[i]
        -- PassesBends: ensure straight line stays within 25 yd of every intermediate bend in order
        local dx, dy = pi.wx - pwx, pi.wy - pwy
        local lenSq = dx * dx + dy * dy
        if lenSq > 1 then
            local okBends, prevT = true, 0
            for j = 2, i - 1 do
                local pj = pts[j]
                local bx, by = pj.wx - pwx, pj.wy - pwy
                local t = (bx * dx + by * dy) / lenSq
                if t < prevT or t > 1 or ((bx - t * dx) ^ 2 + (by - t * dy) ^ 2) > SIGHT_REACH_SQ then
                    okBends = false
                    break
                end
                prevT = t
            end
            if okBends and nav3D.Sight(pInst, pwx, pwy, curZ, pi.wx, pi.wy, pi.wz) then
                return pi.wx, pi.wy
            end
        end
    end
    return nil, nil
end

-- Smooth corridor follower (~16 Hz): true segment projection + real 3D floor tracking + SightAim!
local acc = 0
local partialAcc = 0
local proxAcc = 0
local corpseAcc = 0
local lastProxWX, lastProxWY = nil, nil
-- Throttle SightAim3D: cave/LOS probes stay crisp without hammering every single tick!
local lastSightAimAt = -100
local lastSightX, lastSightY = nil, nil
local lastSightSeg = -1
local lastSightRoute = nil
local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    partialAcc = partialAcc + dt
    proxAcc = proxAcc + dt
    corpseAcc = corpseAcc + dt
    if acc < 0.08 then return end
    acc = 0

    -- Failsafe: if dead/ghost and Nav.target isn't pointing at the corpse yet (e.g. died while paused
    -- or released spirit slowly), re-resolve immediately every ~0.6s until corpse coords are ready!
    if corpseAcc >= 0.6 then
        corpseAcc = 0
        local isDead = (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) and true or false
        local curT = Nav.target
        if isDead and (not curT or curT.kind ~= "corpse") then
            Nav.ResolveTarget()
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        elseif (not isDead) and curT and curT.kind == "corpse" then
            Nav.ResolveTarget()
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        end
    end

    local t = Nav.target
    if not (t and t.mapID and t.x and t.y) or (IsInInstance and select(1, IsInInstance())) then
        local hadPoly = (Nav.polyline ~= nil)
        Nav.distance = nil
        Nav.angle    = nil
        Nav.polyline = nil
        Nav.arrived  = false
        Nav.sameMap  = false
        if hadPoly then BumpRev() end
        return
    end

    local pInst, pwx, pwy, pMap = Nav.GetPlayerWorldPos()
    -- Reset remembered Z floor height on continent change or teleport (>120 yd jump)
    local nav3DFloor = _G.RunepathNav3D
    local polyFloor = WF.PolyNav
    if pInst ~= trackedZInst then
        trackedZ = nil
        trackedZInst = pInst
        if polyFloor and polyFloor.ResetFloor then polyFloor.ResetFloor() end
        if nav3DFloor and nav3DFloor.ResetFloor then nav3DFloor.ResetFloor() end
    elseif lastPlayerWX and lastPlayerWY and pwx and pwy then
        if ((pwx - lastPlayerWX) ^ 2 + (pwy - lastPlayerWY) ^ 2) > 14400 then
            trackedZ = nil
            if polyFloor and polyFloor.ResetFloor then polyFloor.ResetFloor() end
            if nav3DFloor and nav3DFloor.ResetFloor then nav3DFloor.ResetFloor() end
        end
    end
    lastPlayerWX, lastPlayerWY = pwx, pwy

    -- Real 3D connected-floor sampling (reads already-decoded clusters only; zero frame stutter!)
    local outRaw = IsOutdoors and IsOutdoors()
    local isOut = (outRaw ~= nil and not WF.IsSecret(outRaw)) and (outRaw and true or false) or nil
    local swimRaw = IsSwimming and IsSwimming()
    local isSwim = (swimRaw ~= nil and not WF.IsSecret(swimRaw)) and (swimRaw and true or false) or false
    local fallRaw = IsFalling and IsFalling()
    local falling = (fallRaw ~= nil and not WF.IsSecret(fallRaw)) and (fallRaw and true or false) or false

    -- Reset trackedZ when airborne or crossing an outdoors/indoors threshold (prevents carrying a stale
    -- upper-tower or sub-floor Z across floors in ANY stacked city/building/cave!).
    if falling or (isOut ~= nil and lastOutdoors ~= nil and isOut ~= lastOutdoors) then
        trackedZ = nil
    end
    if isOut ~= nil then
        lastOutdoors = isOut
    end

    local liveFloorZ = nil
    local isMultiFloor = true -- strict default when SampleFloor omits 2nd return (legacy/mock)
    local isWetFloor = false
    -- Underground capitals (Ironforge=1455, Undercity=1458) report IsOutdoors()==true inside open caverns,
    -- which caused SampleFloor to snap to the mountain/ruins roof (e.g. z=770 above The Great Forge z=502).
    local sampleOut = (pMap == 1455 or pMap == 1458) and false or isOut
    local softZFloor = (pMap == 1455 and 502.0) or (pMap == 1458 and -42.0) or nil
    if pInst and pwx and pwy and polyFloor and polyFloor.SampleFloor and polyFloor.HasAnyTiles and polyFloor.HasAnyTiles(pInst) then
        local floorZ, multiFlag, wetFlag = polyFloor.SampleFloor(pInst, pwx, pwy, falling, sampleOut, isSwim, softZFloor)
        if type(floorZ) == "number" then
            liveFloorZ = floorZ
            trackedZ = floorZ
            isMultiFloor = (multiFlag ~= false)
            isWetFloor = (wetFlag == true)
        elseif multiFlag ~= nil then
            isMultiFloor = (multiFlag == true)
        end
    elseif pInst and pwx and pwy and nav3DFloor and nav3DFloor.SampleFloor then
        local floorZ, multiFlag = nav3DFloor.SampleFloor(pInst, pwx, pwy, falling, sampleOut, isSwim)
        if type(floorZ) == "number" then
            liveFloorZ = floorZ
            trackedZ = floorZ
            isMultiFloor = (multiFlag ~= false)
        elseif multiFlag ~= nil then
            isMultiFloor = (multiFlag == true)
        end
    end
    -- Anchor to real NPC spawn Z (Runepath_Data) when SampleFloor is ambiguous OR strongly disagrees (>12 yd)
    if (not falling) and pInst and pwx and pwy and WF.NpcFloor and WF.NpcFloor.GetHint then
        local isCity = (pMap and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[pMap]) and true or false
        local hintZ = WF.NpcFloor.GetHint(pInst, pwx, pwy, isCity)
        if type(hintZ) == "number" and (liveFloorZ == nil or math.abs(hintZ - liveFloorZ) > 12) then
            liveFloorZ = hintZ
            trackedZ = hintZ
            -- Preserve multi-floor flag inside cities or when SampleFloor actually saw stacked geometry;
            -- avoid forcing tight 7 yd multi-floor checks on single-surface outdoor hills.
            if isCity then
                isMultiFloor = true
            end
        end
    end
    if not cachedTargetInst then
        cachedTargetInst, cachedTargetWX, cachedTargetWY = Nav.MapToWorld(t.mapID, t.x, t.y)
    end
    local tInst, twx, twy = cachedTargetInst, cachedTargetWX, cachedTargetWY

    -- Shortest Path Forever route (opt-in via /rp spf): follow SPF's planned walk for the current leg
    if pInst and pwx and pwy and WF.SPFBridge and WF.SPFBridge.Enabled()
        and not (UnitOnTaxi and UnitOnTaxi("player")) then
        local spts, ax, ay, legZ, isFinalLeg = WF.SPFBridge.GetPolyline(pInst, pwx, pwy)
        if spts then
            if asyncInFlight and WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
            asyncInFlight = false
            fullRoute = nil
            progressSeg = 1
            progressT = 0
            lastSliceKey = nil
            is3DPath = true
            local prevPoly = Nav.polyline
            Nav.polyline = spts
            if prevPoly ~= spts then BumpRev() end
            local rem = 0
            for i = 1, #spts - 1 do
                local a, b = spts[i], spts[i + 1]
                rem = rem + math.sqrt((b.wx - a.wx) ^ 2 + (b.wy - a.wy) ^ 2)
            end
            local sameInst = (tInst == pInst and twx and twy)
            local last = spts[#spts]
            -- Only add final tail distance when SPF's current leg actually ends at our destination;
            -- on multi-leg flight/boat journeys, show the accurate distance to the current leg's boarding point!
            if isFinalLeg and sameInst then
                rem = rem + math.sqrt((twx - last.wx) ^ 2 + (twy - last.wy) ^ 2)
            end
            Nav.distance = rem
            if legZ then
                Nav.targetZ = legZ
                local refZ = trackedZ or (spts[2] and spts[2].wz)
                Nav.targetDeltaZ = refZ and (legZ - refZ) or nil
            else
                Nav.targetZ = nil
                Nav.targetDeltaZ = nil
            end
            local steerX, steerY = ax or spts[2].wx, ay or spts[2].wy
            local facing = GetPlayerFacing and GetPlayerFacing() or 0
            if WF.IsSecret(facing) then facing = 0 end
            local rel = math.atan2(steerY - pwy, steerX - pwx) - facing
            while rel > math.pi do rel = rel - TWO_PI end
            while rel < -math.pi do rel = rel + TWO_PI end
            local directDist = (isFinalLeg and sameInst) and math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2) or rem
            Nav.angle   = rel
            Nav.arrived = (isFinalLeg and sameInst and directDist <= 14) or false
            Nav.sameMap = (pMap == t.mapID)
            if proxAcc >= 3.5 then
                proxAcc = 0
                local movedSq = (lastProxWX and lastProxWY) and ((pwx - lastProxWX) ^ 2 + (pwy - lastProxWY) ^ 2) or 99999
                if movedSq >= 12100 and not Nav.manualTarget and WF.Router and WF.Router.activeMapID == pMap
                    and WF.Router.steps and #WF.Router.steps >= 2 then
                    lastProxWX, lastProxWY = pwx, pwy
                    WF.Router.Rebuild(false, false, true)
                end
            end
            return
        end
    end

    if not (pInst and pwx and pwy and tInst and twx and twy and pInst == tInst) then
        -- Never wipe an active route during open-world combat if player position is momentarily unavailable/secret!
        local inCombatNow = (InCombatLockdown and InCombatLockdown())
            or (UnitAffectingCombat and UnitAffectingCombat("player"))
        if inCombatNow and not (pInst and pwx and pwy) and Nav.polyline
            and not (IsInInstance and select(1, IsInInstance())) then
            return
        end
        local hadPoly = (Nav.polyline ~= nil)
        Nav.distance = nil
        Nav.angle    = nil
        Nav.polyline = nil
        Nav.arrived  = false
        Nav.sameMap  = (pMap == t.mapID)
        if pInst and tInst and pInst ~= tInst then
            -- Only flag cross_cont in Black Box once Services has finished its async boot index
            if WF.Services and WF.Services.indexReady then
                SetRouteState("cross_cont", false, 2, false, nil)
            end
        end
        if hadPoly then BumpRev() end
        return
    end

    local now = GetTime and GetTime() or 0
    -- Update live smoothed movement velocity vector (Innovation 5: Vector-Intent Following)
    if lastVelWX and lastVelWY and lastVelAt and (now - lastVelAt) >= 0.08 then
        local dtV = now - lastVelAt
        local dvx, dvy = pwx - lastVelWX, pwy - lastVelWY
        local stepD = math.sqrt(dvx * dvx + dvy * dvy)
        if stepD >= 0.35 and stepD <= 30.0 then
            local ivx, ivy = dvx / dtV, dvy / dtV
            velX = velX * 0.65 + ivx * 0.35
            velY = velY * 0.65 + ivy * 0.35
            velSpd = math.sqrt(velX * velX + velY * velY)
        elseif stepD > 30.0 then
            velX, velY, velSpd = 0, 0, 0
            awaySince = nil
        else
            velX, velY = velX * 0.5, velY * 0.5
            velSpd = math.sqrt(velX * velX + velY * velY)
        end
        lastVelWX, lastVelWY, lastVelAt = pwx, pwy, now
    elseif not lastVelAt then
        lastVelWX, lastVelWY, lastVelAt = pwx, pwy, now
    end

    -- Lazily register combat/telemetry hazard bridge once Runepath_Nav finishes loading
    if not hazardBridgeReady and WF.NavHazards and WF.NavHazards.RegisterBridge then
        hazardBridgeReady = WF.NavHazards.RegisterBridge()
    end

    local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
    if onTaxi then
        -- Airborne on a Flight Path: draw a clean, direct aerial line from the gryphon to the ACTUAL destination
        -- (never back toward the departure Flight Master!). Clears corridor so landing triggers a fresh 3D path.
        local airX, airY, airMap = twx, twy, t.mapID
        local j = WF.Services and WF.Services.journey
        if j and t.kind == "service" and t.service == "flight" then
            local dest = (j.stage == "flight_to_port" and j.port) or j.finalStep
            if dest and dest.mapID and dest.x and dest.y then
                local dInst, dwx, dwy = Nav.MapToWorld(dest.mapID, dest.x, dest.y)
                if dInst == pInst and dwx and dwy then
                    airX, airY, airMap = dwx, dwy, dest.mapID
                end
            end
        end
        fullRoute = nil
        offMeshConn = nil
        progressSeg = 1
        progressT = 0
        lastSliceKey = nil
        is3DPath = false
        pathComplete = false
        if Nav.polyline and #Nav.polyline == 2 then
            local moved = math.abs(Nav.polyline[1].wx - pwx) + math.abs(Nav.polyline[1].wy - pwy)
            Nav.polyline[1].wx, Nav.polyline[1].wy = pwx, pwy
            Nav.polyline[2].wx, Nav.polyline[2].wy = airX, airY
            if moved >= 1 then BumpRev() end
        else
            Nav.polyline = { { wx = pwx, wy = pwy }, { wx = airX, wy = airY } }
            BumpRev()
        end
        SetRouteState("taxi", false, 0, true, 0)
        Nav.distance = math.sqrt((airX - pwx) ^ 2 + (airY - pwy) ^ 2)
        local dx, dy = airX - pwx, airY - pwy
        local facing = GetPlayerFacing and GetPlayerFacing() or 0
        if WF.IsSecret(facing) then facing = 0 end
        local rel = math.atan2(dy, dx) - facing
        while rel > math.pi do rel = rel - TWO_PI end
        while rel < -math.pi do rel = rel + TWO_PI end
        Nav.angle   = rel
        Nav.arrived = false
        Nav.sameMap = (pMap == airMap)
        return
    end

    local uSpd = (GetUnitSpeed and GetUnitSpeed("player")) or 0
    if WF.IsSecret and WF.IsSecret(uSpd) then uSpd = 0 end
    local fastMove = (IsMounted and IsMounted()) or uSpd >= 9.0 or velSpd >= 9.0
    -- Detect moving transports (boats, zeppelins, trams, elevators): world coords move while relative unit speed is ~0!
    -- Also detect standing dry on a boat/ship deck hovering above deep water (seabed < -4 yd, not swimming, not falling).
    local onBoatDeck = isWetFloor and (not isSwim) and (not falling) and (liveFloorZ ~= nil and liveFloorZ < -4.0)
    if (not falling) and (not isSwim) and uSpd < 1.5 and velSpd >= 4.0 then
        if not retryState.tSince then retryState.tSince = now end
        local needWait = (velSpd >= 6.0) and 0.35 or 0.8
        if (now - retryState.tSince) >= needWait then retryState.onTransport = true end
    elseif velSpd < 2.0 or uSpd >= 2.0 or falling then
        retryState.tSince = nil
        retryState.onTransport = false
    end
    if retryState.onTransport or onBoatDeck then
        -- Aboard a boat, zeppelin, or moving transport: pause 3D seabed pathing and hide noisy chevrons cleanly
        -- until the player steps back onto dry land/pier (arrow still points calmly toward destination).
        if asyncInFlight and WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
        asyncInFlight = false
        fullRoute = nil
        offMeshConn = nil
        progressSeg = 1
        progressT = 0
        lastSliceKey = nil
        is3DPath = false
        pathComplete = false
        local hadPoly = (Nav.polyline ~= nil)
        Nav.polyline = nil
        Nav.targetDeltaZ = nil
        local trDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        SetRouteState("taxi", false, 0, true, 0)
        if hadPoly then BumpRev() end
        Nav.distance = trDist
        local dx, dy = twx - pwx, twy - pwy
        local facing = GetPlayerFacing and GetPlayerFacing() or 0
        if WF.IsSecret(facing) then facing = 0 end
        local rel = math.atan2(dy, dx) - facing
        while rel > math.pi do rel = rel - TWO_PI end
        while rel < -math.pi do rel = rel + TWO_PI end
        Nav.angle = rel
        Nav.arrived = (trDist <= 14)
        Nav.sameMap = (pMap == t.mapID)
        return
    end
    if isSwim and liveFloorZ == nil then
        if asyncInFlight and WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
        asyncInFlight = false
        fullRoute = nil
        offMeshConn = nil
        progressSeg = 1
        progressT = 0
        lastSliceKey = nil
        is3DPath = false
        pathComplete = false
        if Nav.polyline and #Nav.polyline == 2 then
            local moved = math.abs(Nav.polyline[1].wx - pwx) + math.abs(Nav.polyline[1].wy - pwy)
            Nav.polyline[1].wx, Nav.polyline[1].wy = pwx, pwy
            Nav.polyline[2].wx, Nav.polyline[2].wy = twx, twy
            if moved >= 1 then BumpRev() end
        else
            Nav.polyline = { { wx = pwx, wy = pwy }, { wx = twx, wy = twy } }
            BumpRev()
        end
        local trDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        SetRouteState("direct", true, 2, false, trDist)
        Nav.distance = trDist
        local dx, dy = twx - pwx, twy - pwy
        local facing = GetPlayerFacing and GetPlayerFacing() or 0
        if WF.IsSecret(facing) then facing = 0 end
        local rel = math.atan2(dy, dx) - facing
        while rel > math.pi do rel = rel - TWO_PI end
        while rel < -math.pi do rel = rel + TWO_PI end
        Nav.angle = rel
        Nav.arrived = (trDist <= 14)
        Nav.sameMap = (pMap == t.mapID)
        return
    end

    local needRecompute = forceRecompute
    if asyncInFlight and (now - asyncStartedAt) > 12.0 then
        if WF.PathEngine and WF.PathEngine.CancelAsync then WF.PathEngine.CancelAsync() end
        asyncInFlight = false
        reqGen = reqGen + 1 -- invalidate any slow stale callback still in flight!
    end
    if not asyncInFlight then
        if forceRecompute then
            forceRecompute = false
        end
        if fullRoute == nil or #fullRoute < 2 then
            local provActive = (Nav.routeKind == "computing" or Nav.routeKind == "direct") and isProvisional
            -- Exponential backoff on unreachable targets: 1.5 -> 3 -> 6 -> 12 s (reset on >= 12 yd move!)
            if retryState.wx and retryState.wy then
                local movedFromFailSq = (pwx - retryState.wx) ^ 2 + (pwy - retryState.wy) ^ 2
                local backoff = provActive and 0.6 or math.min(12.0, 1.5 * (2 ^ math.min(3, math.max(0, failCount - 1))))
                if movedFromFailSq >= 144 and (now - lastRecomputeAt) >= 0.6 then
                    if not provActive then failCount = 0 end
                    needRecompute = true
                elseif (now - lastRecomputeAt) >= backoff then
                    needRecompute = true
                end
            else
                needRecompute = true
            end
        elseif isProvisional and WF.PathEngine and WF.PathEngine.Is3DReady and WF.PathEngine.Is3DReady(pInst) then
            needRecompute = true
        end
    end

    local curOffDistSq = 0
    local curProjX, curProjY, curProjZ = pwx, pwy, trackedZ
    local curBothZ = false
    local curSegSlopeZ = 0
    local segFloorZ = trackedZ

    if not needRecompute and fullRoute and #fullRoute >= 2 then
        -- 1. Project player onto the immutable corridor starting from progressSeg (with 1-seg grace backwards).
        --    Apply 3D Z_MISMATCH_PENALTY ONLY on stacked multi-floor geometry (cities, towers, caves);
        --    on single-surface mountains/hillsides use pure 2D corridor distance so steep slopes NEVER
        --    snap progress backwards or trigger fake offTooFar recomputes!
        local minScan = math.max(1, progressSeg - 1)
        local bestSeg, bestT, offDistSq, projX, projY, projZ, bothZ, slopeZ =
            ProjectOntoCorridor(pwx, pwy, trackedZ, fullRoute, minScan, is3DPath and isMultiFloor, 6.0)
        curOffDistSq = offDistSq
        curProjX, curProjY, curProjZ = projX, projY, projZ
        curBothZ, curSegSlopeZ = bothZ, slopeZ or 0
        if not segFloorZ then segFloorZ = projZ end

        -- 2. Advance progress monotonically along fullRoute (never snap back across already-walked segments,
        --    and NEVER freeze forward advancement when cutting > 25 yd across open terrain!).
        if bestSeg > progressSeg or (bestSeg == progressSeg and bestT > progressT) then
            progressSeg = bestSeg
            progressT = bestT
        elseif offDistSq <= 625 and bestSeg == progressSeg and bestT < progressT - 0.15 and (projX - pwx) ^ 2 + (projY - pwy) ^ 2 <= 100 then
            -- Allow gentle slight back-step within the same segment if player truly backed up on the path
            progressT = bestT
        end

        -- 3. Vector-Intent Forward Slide (0 ms CPU — no A* recompute!): if player takes a shortcut
        --    (>= 6 yd off path) moving directly toward a future vertex on the same floor with clear sight,
        --    slide progressSeg forward smoothly.
        local didSightCut = false
        if velSpd >= 4.0 and offDistSq >= 36 and offDistSq <= 625 and (progressSeg + 2) <= #fullRoute then
            local vux, vuy = velX / velSpd, velY / velSpd
            local nav3D = _G.RunepathNav3D
            local maxSlide = math.min(#fullRoute, progressSeg + 8)
            for k = maxSlide, progressSeg + 2, -1 do
                local pk = fullRoute[k]
                local bx, by = pk.wx - pwx, pk.wy - pwy
                local bd = math.sqrt(bx * bx + by * by)
                if bd >= 8 and bd <= 110 then
                    local align = (bx * vux + by * vuy) / bd
                    local slideZTol = isMultiFloor and 4.0 or 14.0
                    local sameF = (not is3DPath) or (not segFloorZ) or (not pk.wz) or (math.abs(pk.wz - segFloorZ) <= slideZTol)
                    if align >= 0.72 and sameF then
                        local okSight = false
                        if is3DPath then
                            if nav3D and nav3D.Sight and segFloorZ and pk.wz then
                                local cA = nav3D.IsCavePoint and nav3D.IsCavePoint(pInst, pwx, pwy, segFloorZ) or false
                                local cB = nav3D.IsCavePoint and nav3D.IsCavePoint(pInst, pk.wx, pk.wy, pk.wz) or false
                                if cA == cB then
                                    okSight = nav3D.Sight(pInst, pwx, pwy, segFloorZ, pk.wx, pk.wy, pk.wz) == true
                                end
                            end
                        elseif WF.PathEngine and WF.PathEngine.HasWorldSight then
                            okSight = WF.PathEngine.HasWorldSight(pInst, pwx, pwy, pk.wx, pk.wy) == true
                        end
                        if okSight then
                            progressSeg = k - 1
                            progressT = 1.0
                            curProjX, curProjY, curProjZ = pk.wx, pk.wy, pk.wz
                            didSightCut = true
                            awaySince = nil
                            break
                        end
                    end
                end
            end
        end

        -- 4. Rebuild forward-only Nav.polyline slice whenever player moves >= ~1 yd along active segment
        --    (If far off-mesh and the last 3D recompute failed, keep a live re-entry connector so minimap never goes blank.)
        if offMeshConn then
            if curOffDistSq > 225 then -- matches MISS reentry threshold (15 yd) so 25 yd minimaps stay connected
                if Nav.polyline and #Nav.polyline == 2 then
                    local moved = math.abs(Nav.polyline[1].wx - pwx) + math.abs(Nav.polyline[1].wy - pwy)
                    Nav.polyline[1].wx, Nav.polyline[1].wy, Nav.polyline[1].wz = pwx, pwy, trackedZ
                    Nav.polyline[2].wx, Nav.polyline[2].wy, Nav.polyline[2].wz = offMeshConn.wx, offMeshConn.wy, offMeshConn.wz
                    if moved >= 1 then BumpRev() end
                else
                    Nav.polyline = {
                        { wx = pwx, wy = pwy, wz = trackedZ },
                        { wx = offMeshConn.wx, wy = offMeshConn.wy, wz = offMeshConn.wz },
                    }
                    BumpRev()
                end
                Nav.distance = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
                SetRouteState("reentry", false, 2, false, Nav.endpointGapYd)
            else
                offMeshConn = nil
                lastSliceKey = nil
                SetRouteState(is3DPath and "3d" or "atlas", isProvisional, routeFallbackLevel, pathComplete and ((Nav.endpointGapYd or 0) <= 20), Nav.endpointGapYd)
            end
        end
        if not offMeshConn then
            local aPt, bPt = fullRoute[progressSeg], fullRoute[progressSeg + 1]
            local segLen = (aPt and bPt) and math.sqrt((bPt.wx - aPt.wx) ^ 2 + (bPt.wy - aPt.wy) ^ 2) or 1
            local sKey = progressSeg .. ":" .. math.floor((progressT * segLen) + 0.5)
            if sKey ~= lastSliceKey or not Nav.polyline then
                lastSliceKey = sKey
                local ax, ay, az = curProjX, curProjY, curProjZ
                -- Keep anchor synced strictly to (progressSeg, progressT) when projection was ignored/behind
                if (not didSightCut) and (bestSeg ~= progressSeg or bestT ~= progressT) and aPt and bPt then
                    ax = aPt.wx + progressT * (bPt.wx - aPt.wx)
                    ay = aPt.wy + progressT * (bPt.wy - aPt.wy)
                    az = (aPt.wz and bPt.wz) and (aPt.wz + progressT * (bPt.wz - aPt.wz)) or (aPt.wz or bPt.wz)
                end
                local slice, rem = BuildAheadPolyline(fullRoute, progressSeg, progressT, ax, ay, az)
                if didSightCut then
                    rem = (rem or 0) + math.sqrt((ax - pwx) ^ 2 + (ay - pwy) ^ 2)
                end
                Nav.polyline = slice
                Nav.distance = rem
                BumpRev()
            end
        end

        -- 5. Decide if player genuinely strayed off the corridor or deliberately walked away -> recompute from live pos
        --    Ramp-safe across all stacked cities/towers: skip tight heading-away inside steep hairpin ramps.
        local aimPt = (Nav.polyline and Nav.polyline[2]) or fullRoute[#fullRoute]
        local s2x, s2y = aimPt.wx - pwx, aimPt.wy - pwy
        local s2d = math.sqrt(s2x * s2x + s2y * s2y)
        local onRampSeg = (curSegSlopeZ >= 3.0)
        local headingAway = false
        local awayMinOffSq = fastMove and 324 or 49
        if (not didSightCut) and (not onRampSeg or offDistSq >= 225)
            and velSpd >= 3.0 and s2d > 1 and offDistSq >= awayMinOffSq then
            local moveAlign = (s2x * (velX / velSpd) + s2y * (velY / velSpd)) / s2d
            local awayThresh = (offDistSq >= 144) and 0.25 or 0.0
            local awayDelay  = fastMove and 1.2 or ((offDistSq >= 144) and 0.85 or 0.45)
            if moveAlign < awayThresh then
                if not awaySince then awaySince = now end
                if (now - awaySince) >= awayDelay then
                    headingAway = true
                end
            else
                awaySince = nil
            end
        else
            awaySince = nil
        end

        -- Multi-floor drop/stair transition (universal across all stacked cities, towers, docks & ledges):
        -- fire ONLY on truly stacked multi-floor cells (never on single-surface mountain slopes!),
        -- require BOTH segment endpoints to carry real Z, allow extra headroom on ramps, and wait >= 0.55 s.
        local floorTol = onRampSeg and math.max(7.0, curSegSlopeZ + 3.0) or 7.0
        local ledgeTol = onRampSeg and math.max(12.0, curSegSlopeZ + 5.0) or 10.5
        local hasZPair = is3DPath and isMultiFloor and curBothZ and (liveFloorZ ~= nil) and (curProjZ ~= nil)
        local zGapNow = hasZPair and math.abs(liveFloorZ - curProjZ) or 0
        -- Multi-floor cities keep tight 7 yd tolerance; single-surface outdoors recomputes only on real
        -- cliff/ledge snaps (> 10.5 yd) and ignores stationary slope wobble via floorRecompWX/WY.
        local outdoorLedge = (not isMultiFloor) and is3DPath and curBothZ and (liveFloorZ ~= nil) and (curProjZ ~= nil)
            and (math.abs(liveFloorZ - curProjZ) > ledgeTol)
        local isFloorDiff = (hasZPair and zGapNow > floorTol) or outdoorLedge
        local floorChanged = false
        local nearLastFloorRecomp = (retryState.fwx and retryState.fwy)
            and (((pwx - retryState.fwx) ^ 2 + (pwy - retryState.fwy) ^ 2) < 16)
            and (retryState.fz == nil or liveFloorZ == nil or math.abs(liveFloorZ - retryState.fz) <= 6.0)
        if isFloorDiff and (not nearLastFloorRecomp or isMultiFloor) then
            if not floorDiffSince then floorDiffSince = now end
            if (now - floorDiffSince) >= (fastMove and 1.0 or 0.55) then
                floorChanged = true
            end
        else
            floorDiffSince = nil
        end

        -- Single-surface outdoor roads tighten stray recompute to 11 yd on foot (19 yd mounted to stay silky);
        -- stacked multi-floor cities keep 15 yd (225) to preserve hairpin ramp stability.
        local straySq = isMultiFloor and 225 or (fastMove and 361 or 121)
        local offTooFar = (not didSightCut) and (offDistSq > straySq)
        local minGap = fastMove and 1.4 or (floorChanged and 0.55 or 0.65)
        local movedFailSq = (retryState.wx and retryState.wy) and ((pwx - retryState.wx) ^ 2 + (pwy - retryState.wy) ^ 2) or math.huge
        local distSqTgt = (tInst == pInst and twx and twy) and ((twx - pwx) ^ 2 + (twy - pwy) ^ 2) or 0
        local straightLong = (distSqTgt > 4200 * 4200)
        -- Frame-sliced async PolyNav has zero main-thread freeze, so recover fast from cold/transient direct fallbacks!
        local farUnreach = (not is3DPath) and (failCount >= 1) and (distSqTgt > 1200 * 1200)
        local failBackoff = straightLong and 15.0
            or (farUnreach and math.min(10.0, 3.0 * (2 ^ math.min(2, failCount - 1))))
            or math.min(8.0, 1.8 * (2 ^ math.min(2, math.max(0, failCount - 1))))
        local failZChanged = (retryState.z ~= nil and liveFloorZ ~= nil
            and math.abs(liveFloorZ - retryState.z) > ((straightLong or farUnreach) and 12.0 or 6.0)
            and (now - lastRecomputeAt) >= math.min(3.5, failBackoff))
        local failMoveSq = straightLong and (120 * 120)
            or (farUnreach and (60 * 60)
            or ((failCount >= 2 or retryState.isDirectFb) and (45 * 45)
            or (fastMove and (35 * 35) or 144)))
        local failRetryOk = (not retryState.wx or not retryState.wy)
            or (movedFailSq >= failMoveSq)
            or failZChanged
            or ((now - lastRecomputeAt) >= failBackoff)
        if (offTooFar or headingAway or floorChanged) and failRetryOk and (now - lastRecomputeAt) >= minGap and not asyncInFlight then
            if floorChanged and not isMultiFloor then
                retryState.fwx, retryState.fwy, retryState.fz = pwx, pwy, liveFloorZ
            end
            awaySince = nil
            floorDiffSince = nil
            needRecompute = true
        elseif not pathComplete and not asyncInFlight and failRetryOk and (now - lastRecomputeAt) >= minGap then
            -- Never bypass backoff on a non-3D fallback whose endpoint sits < 160 yd away (prevents 12.5 Hz A* loops!).
            -- Allow retrying a 2-point direct fallback as soon as player moves >= failMoveSq (45-60 yd).
            local nearEnd = is3DPath
                and (((fullRoute[#fullRoute].wx - pwx) ^ 2 + (fullRoute[#fullRoute].wy - pwy) ^ 2) < 160 * 160)
                and (partialAcc >= math.min(4.0, failBackoff))
            if partialAcc >= failBackoff or failZChanged or (movedFailSq >= failMoveSq and retryState.wx ~= nil) or nearEnd then
                needRecompute = true
            end
        end
    end

    if needRecompute and WF.PathEngine then
        partialAcc = 0
        lastRecomputeAt = now
        if WF.NavHazards and WF.NavHazards.Rebuild then
            WF.NavHazards.Rebuild(pMap or t.mapID, pInst, t.questID, t.mapID)
        end
        if WF.PathEngine.RequestAsync and WF.PathEngine.Is3DReady and WF.PathEngine.Is3DReady(pInst) then
            -- Never draw a straight fallback sketch while async 3D calculates: keep existing points or draw nothing
            asyncInFlight = true
            asyncStartedAt = now
            local reqWX, reqWY = pwx, pwy
            -- On deviation, airborne, or floor-change recompute, only pass liveFloorZ sampled RIGHT NOW (never stale Z!)
            local mismatchTol = isMultiFloor
                and ((curSegSlopeZ >= 3.0) and math.max(7.0, curSegSlopeZ + 3.0) or 7.0)
                or ((curSegSlopeZ >= 3.0) and math.max(12.0, curSegSlopeZ + 5.0) or 10.5)
            local floorMismatchNow = is3DPath and curBothZ and (liveFloorZ ~= nil) and (curProjZ ~= nil)
                and (math.abs(liveFloorZ - curProjZ) > mismatchTol)
            local reqFromZ
            if falling then
                reqFromZ = nil
            elseif fullRoute ~= nil and (curOffDistSq > (isMultiFloor and 225 or 121) or floorMismatchNow) then
                reqFromZ = liveFloorZ -- intentionally may be nil (never leak stale trackedZ on deviations!)
            else
                reqFromZ = liveFloorZ or trackedZ
            end
            local softZ = (pMap == 1455 and 502.0) or (pMap == 1458 and -42.0) or nil
            local tgtZ = (type(t.wz) == "number") and t.wz or nil
            if tgtZ == nil and t.npcId and WF.NpcFloor and WF.NpcFloor.GetTargetZ then
                tgtZ = WF.NpcFloor.GetTargetZ(t.npcId, pInst, twx, twy)
            end
            local preferLowGoal = (tgtZ == nil) and t.questID
                and WF.Data and WF.Data.IsUndergroundQuest and WF.Data.IsUndergroundQuest(t.questID) or false
            local navOpts = {
                isOutdoors = isOut,
                isFlight   = (t.kind == "service" and t.service == "flight"),
                isDry      = (t.kind == "service" or t.kind == "accept" or t.kind == "turnin"),
                isCity     = (pMap and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[pMap]) and true or false,
                goalZ      = tgtZ,
                softZ      = softZ,
                preferLowGoal = preferLowGoal,
                mapID      = pMap or t.mapID,
            }
            if not loggedFirst3DReq then
                loggedFirst3DReq = true
                first3DReqT0 = (debugprofilestop and debugprofilestop()) or 0
                if WF.PerfMark then WF.PerfMark("FIRST_3D_REQ", nil, "d=" .. tostring(math.floor(math.sqrt((twx-pwx)^2+(twy-pwy)^2)))) end
            end
            reqGen = reqGen + 1
            local myGen = reqGen
            WF.PathEngine.RequestAsync(pInst, pwx, pwy, twx, twy, function(pts, totalDist, complete, used3D, fbLevel)
                if myGen ~= reqGen then return end
                if not loggedFirst3DDone then
                    loggedFirst3DDone = true
                    if WF.PerfMark then
                        WF.PerfMark("FIRST_3D_DONE", (debugprofilestop and debugprofilestop() - first3DReqT0) or 0,
                            "pts=" .. tostring(pts and #pts or 0) .. " 3D=" .. tostring(used3D))
                    end
                end
                asyncInFlight = false
                -- Guard by reqGen (incremented on every target change in ResetRouteState), NOT table identity,
                -- so ROUTE_UPDATED re-allocating the same target mid-coroutine never drops a valid async route!
                if not Nav.target then return end
                if UnitOnTaxi and UnitOnTaxi("player") then return end
                -- Store immutable corridor; NEVER overwrite pts[1] or weld an unverified final segment!
                if pts and #pts >= 2 then
                    -- Never overwrite a nearby valid 3D corridor with a transient 2-point direct fallback;
                    -- allow replacing it if the player has drifted > 30 yd off so we never freeze an old origin!
                    local isDirectFallback = (not used3D) and (fbLevel == 2) and (#pts == 2)
                    if isDirectFallback and fullRoute and #fullRoute >= 2 and is3DPath and (curOffDistSq or 0) <= 900 then
                        retryState.wx, retryState.wy, retryState.z = reqWX, reqWY, reqFromZ
                        failCount = failCount + 1
                        return
                    end
                    local lastPt = pts[#pts]
                    local gapYd = math.sqrt((lastPt.wx - twx) ^ 2 + (lastPt.wy - twy) ^ 2)
                    local isComp = (complete == true) and (gapYd <= 20)
                    -- Only clear failure backoff on a COMPLETE route; keep backoff active on
                    -- partial 3D (ok_partial) and 2D fallback routes so off-mesh docks/upper floors never spam A*!
                    if isComp then
                        retryState.wx, retryState.wy, retryState.z, retryState.isDirectFb = nil, nil, nil, false
                        failCount = 0
                    else
                        retryState.wx, retryState.wy, retryState.z, retryState.isDirectFb = reqWX, reqWY, reqFromZ, isDirectFallback
                        failCount = failCount + 1
                    end
                    provWaitSince = nil
                    offMeshConn = nil
                    isProvisional = false
                    routeFallbackLevel = fbLevel or (used3D and 0 or 1)
                    fullRoute = pts
                    progressSeg = 1
                    progressT = 0
                    lastSliceKey = nil
                    local cInst, cwx, cwy = Nav.GetPlayerWorldPos()
                    local sx, sy = (cInst == pInst and cwx and cwy) and cwx or reqWX,
                                   (cInst == pInst and cwx and cwy) and cwy or reqWY
                    local bSeg, bT, _, px, py, pz =
                        ProjectOntoCorridor(sx, sy, trackedZ, fullRoute, 1, (used3D == true) and isMultiFloor, 6.0)
                    progressSeg = bSeg
                    progressT = bT
                    local aPt2, bPt2 = fullRoute[bSeg], fullRoute[bSeg + 1]
                    local sLen2 = (aPt2 and bPt2) and math.sqrt((bPt2.wx - aPt2.wx) ^ 2 + (bPt2.wy - aPt2.wy) ^ 2) or 1
                    lastSliceKey = bSeg .. ":" .. math.floor((bT * sLen2) + 0.5)
                    local slice, rem = BuildAheadPolyline(fullRoute, bSeg, bT, px, py, pz)
                    Nav.polyline = slice
                    Nav.distance = rem
                    SetRouteState(used3D and "3d" or (isDirectFallback and "direct" or "atlas"), false, routeFallbackLevel, isComp, gapYd)
                    BumpRev()
                    if WF.Log then
                        local p1, p2, pN = fullRoute[1], fullRoute[2], fullRoute[#fullRoute]
                        WF.Log("NAV", string.format(
                            "3D=%s fb=%s n=%d seg=%d gap=%.0f start=(%.0f,%.0f) p1=(%.0f,%.0f) p2=(%.0f,%.0f) end=(%.0f,%.0f) rem=%.0f",
                            tostring(used3D), tostring(fbLevel), #fullRoute, bSeg, gapYd, sx, sy, p1.wx, p1.wy, p2.wx, p2.wy, pN.wx, pN.wy, rem or 0
                        ))
                    end
                else
                    retryState.wx, retryState.wy, retryState.z = reqWX, reqWY, reqFromZ
                    failCount = failCount + 1
                    local cInst, cwx, cwy = Nav.GetPlayerWorldPos()
                    local sx = (cInst == pInst and cwx) or reqWX
                    local sy = (cInst == pInst and cwy) or reqWY
                    local hasRoute = (fullRoute ~= nil and #fullRoute >= 2)
                    if WF.Log then
                        WF.Log("NAV", string.format(
                            "MISS fail=%d start=(%.0f,%.0f) goal=(%.0f,%.0f) off=%.0f hasRoute=%s",
                            failCount, sx, sy, twx, twy, math.sqrt(curOffDistSq or 0), tostring(hasRoute)
                        ))
                    end
                    -- Z-aware forward-biased re-entry connector (prefers matching floor & target-ward direction)
                    if hasRoute then
                        local bestX, bestY, bestZ, bestDSq = nil, nil, nil, math.huge
                        local kStart = math.max(1, progressSeg)
                        local kEnd = math.min(#fullRoute, kStart + 32)
                        local gdx, gdy = twx - sx, twy - sy
                        for k = kStart, kEnd do
                            local pk = fullRoute[k]
                            local zOk = (not isMultiFloor) or (not trackedZ) or (not pk.wz) or (math.abs(pk.wz - trackedZ) <= 8)
                            local fwdOk = ((pk.wx - sx) * gdx + (pk.wy - sy) * gdy) >= 0
                            if zOk and fwdOk then
                                local dSq = (pk.wx - sx) ^ 2 + (pk.wy - sy) ^ 2
                                if dSq < bestDSq then
                                    bestDSq, bestX, bestY, bestZ = dSq, pk.wx, pk.wy, pk.wz
                                end
                            end
                        end
                        if not bestX then
                            for k = kStart, kEnd do
                                local pk = fullRoute[k]
                                local zOk = (not isMultiFloor) or (not trackedZ) or (not pk.wz) or (math.abs(pk.wz - trackedZ) <= 8)
                                if zOk then
                                    local dSq = (pk.wx - sx) ^ 2 + (pk.wy - sy) ^ 2
                                    if dSq < bestDSq then
                                        bestDSq, bestX, bestY, bestZ = dSq, pk.wx, pk.wy, pk.wz
                                    end
                                end
                            end
                        end
                        if not bestX then
                            for k = kStart, #fullRoute do
                                local pk = fullRoute[k]
                                local dSq = (pk.wx - sx) ^ 2 + (pk.wy - sy) ^ 2
                                if dSq < bestDSq then
                                    bestDSq, bestX, bestY, bestZ = dSq, pk.wx, pk.wy, pk.wz
                                end
                            end
                        end
                        if bestX and bestDSq > 225 then -- > 15 yd off old corridor (never blank a 25 yd minimap!)
                            offMeshConn = { wx = bestX, wy = bestY, wz = bestZ }
                            Nav.polyline = {
                                { wx = sx, wy = sy, wz = trackedZ },
                                { wx = bestX, wy = bestY, wz = bestZ },
                            }
                            SetRouteState("reentry", false, 2, false, Nav.endpointGapYd)
                            BumpRev()
                            if WF.WorldMapTrail and WF.WorldMapTrail.Draw then
                                WF.WorldMapTrail.Draw()
                            end
                        end
                        return
                    end
                    offMeshConn = nil
                    fullRoute = nil
                    routeFallbackLevel = 2
                    Nav.polyline = nil
                    local realDist = (type(totalDist) == "number" and totalDist > 0) and totalDist
                        or math.sqrt((twx - sx) ^ 2 + (twy - sy) ^ 2)
                    Nav.distance = realDist
                    Nav.targetZ = nil
                    Nav.targetDeltaZ = nil
                    Nav.targetSpatial = nil
                    SetRouteState((failCount >= 2) and "unreachable" or "computing", false, 2, false, nil)
                end
                pathComplete = complete
                is3DPath = used3D and true or false
                if used3D and fullRoute and #fullRoute >= 2 then
                    local lastPt = fullRoute[#fullRoute]
                    Nav.targetZ = lastPt.wz
                    if Nav.targetZ and trackedZ then
                        Nav.targetDeltaZ = Nav.targetZ - trackedZ
                    else
                        Nav.targetDeltaZ = nil
                    end
                    local nav3D = _G.RunepathNav3D
                    if WF.PolyNav and WF.PolyNav.InspectPoint and lastPt.wz then
                        Nav.targetSpatial = WF.PolyNav.InspectPoint(pInst, lastPt.wx, lastPt.wy, lastPt.wz)
                    elseif nav3D and nav3D.InspectPoint then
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
            end, reqFromZ, navOpts)
        else
            local isCustom = WF.PathEngine.IsCustomForeverMap and WF.PathEngine.IsCustomForeverMap(pMap or t.mapID)
            local pts, totalDist, complete, fbLevel = nil, nil, false, 2
            local movedSinceProv = (not retryState.wx or not retryState.wy) or (((pwx - retryState.wx) ^ 2 + (pwy - retryState.wy) ^ 2) >= 144)
            if (not isCustom) and (movedSinceProv or (now - lastProvTryAt) >= 1.5) then
                lastProvTryAt = now
                pts, totalDist, complete, fbLevel = WF.PathEngine.Compute(pInst, pwx, pwy, twx, twy, false, pMap or t.mapID)
            end
            offMeshConn = nil
            is3DPath = false
            isProvisional = true
            if pts and #pts >= 2 then
                retryState.wx, retryState.wy, retryState.z = nil, nil, nil
                provWaitSince = nil
                routeFallbackLevel = fbLevel or 1
                fullRoute = pts
                local lastPt = fullRoute[#fullRoute]
                local gapYd = math.sqrt((lastPt.wx - twx) ^ 2 + (lastPt.wy - twy) ^ 2)
                local bSeg, bT, _, px, py, pz = ProjectOntoCorridor(pwx, pwy, nil, fullRoute, 1, false)
                progressSeg = bSeg
                progressT = bT
                local ap3, bp3 = fullRoute[bSeg], fullRoute[bSeg + 1]
                local sl3 = (ap3 and bp3) and math.sqrt((bp3.wx - ap3.wx) ^ 2 + (bp3.wy - ap3.wy) ^ 2) or 1
                lastSliceKey = bSeg .. ":" .. math.floor((bT * sl3) + 0.5)
                local slice, rem = BuildAheadPolyline(fullRoute, bSeg, bT, px, py, pz)
                Nav.polyline = slice
                Nav.distance = rem or totalDist
                pathComplete = complete
                SetRouteState("atlas", true, routeFallbackLevel, (complete == true) and (gapYd <= 20), gapYd)
                BumpRev()
            else
                -- Throttle retries via retryState so Compute() NEVER spams at 12.5 Hz while 3D loads!
                retryState.wx, retryState.wy, retryState.z = pwx, pwy, liveFloorZ
                routeFallbackLevel = 2
                local d2 = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
                if not provWaitSince then provWaitSince = now end
                local showDirect = isCustom or ((now - provWaitSince) >= 3.0)
                fullRoute = nil
                progressSeg, progressT, lastSliceKey = 1, 0, nil
                Nav.distance = d2
                pathComplete = false
                if showDirect then
                    if Nav.polyline and #Nav.polyline == 2 then
                        Nav.polyline[1].wx, Nav.polyline[1].wy, Nav.polyline[1].wz = pwx, pwy, trackedZ
                        Nav.polyline[2].wx, Nav.polyline[2].wy = twx, twy
                    else
                        Nav.polyline = { { wx = pwx, wy = pwy, wz = trackedZ }, { wx = twx, wy = twy } }
                    end
                    SetRouteState("direct", true, 2, false, d2)
                    BumpRev()
                else
                    Nav.polyline = nil
                    SetRouteState("computing", true, 2, false, nil)
                end
            end
            if not loggedFirstProv then
                loggedFirstProv = true
                if WF.PerfMark then WF.PerfMark("FIRST_PROV_CHEVRONS", nil, "custom=" .. tostring(isCustom)) end
            end
        end
    end

    local directDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
    if not Nav.distance then Nav.distance = directDist end

    local steerX, steerY = twx, twy
    local activeAimZ = segFloorZ or trackedZ
    -- Single steering owner: PathEngine.GetSteeringPoint respects elevation jumps & spiral ramps!
    local lookAhead = (directDist >= 28) and 28 or 18
    if is3DPath and (not offMeshConn) and Nav.polyline and #Nav.polyline >= 2 then
        local nav3D = _G.RunepathNav3D
        local sx, sy
        if (now - lastSightAimAt) >= 0.22 or lastSightRoute ~= fullRoute or lastSightSeg ~= progressSeg then
            lastSightAimAt = now
            lastSightRoute = fullRoute
            lastSightSeg = progressSeg
            sx, sy = FindSightAim3D(nav3D, pInst, pwx, pwy, activeAimZ, Nav.polyline)
            lastSightX, lastSightY = sx, sy
        else
            sx, sy = lastSightX, lastSightY
        end
        if not sx and WF.PathEngine then
            sx, sy = WF.PathEngine.GetSteeringPoint(Nav.polyline, lookAhead, 3.5)
        end
        if sx and sy then steerX, steerY = sx, sy end
    elseif WF.PathEngine and Nav.polyline and #Nav.polyline >= 2 then
        local sx, sy = WF.PathEngine.GetSteeringPoint(Nav.polyline, lookAhead, 3.5)
        if sx and sy then steerX, steerY = sx, sy end
    end
    -- Only pull the arrow sideways back onto the old corridor when genuinely far off (> 45 yd),
    -- without an active re-entry connector, AND the projection actually lies ahead toward the target
    -- (never yank the player backwards into a hairpin behind them!).
    if fullRoute and (not offMeshConn) and curOffDistSq > 2025 and curProjX and curProjY
        and ((curProjX - pwx) * (twx - pwx) + (curProjY - pwy) * (twy - pwy)) > 0 then
        steerX, steerY = curProjX, curProjY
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

    -- Live self-healing navigation telemetry (records confirmed walkable edges & stuck cells)
    if WF.NavTelemetry and WF.NavTelemetry.Update then
        WF.NavTelemetry.Update(pInst, pwx, pwy, now, true, Nav.arrived)
    end

    -- Live proximity auto-switch (every ~110 yd walked): re-snap active quests without twitchy flip-flopping or Orchestrator stalls
    if proxAcc >= 3.5 then
        proxAcc = 0
        local movedSq = (lastProxWX and lastProxWY) and ((pwx - lastProxWX) ^ 2 + (pwy - lastProxWY) ^ 2) or 99999
        if movedSq >= 12100 and not Nav.manualTarget and WF.Router and WF.Router.activeMapID == pMap
            and WF.Router.steps and #WF.Router.steps >= 2 then
            lastProxWX, lastProxWY = pwx, pwy
            WF.Router.Rebuild(false, false, true)
        end
    end
end)

WF.On("ROUTE_UPDATED", function()
    Nav.ResolveTarget()
end)
