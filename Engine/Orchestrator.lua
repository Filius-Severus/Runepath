-- =============================================================================
-- Runepath // Orchestrator (Clean XP/Min Cross-Zone Autopilot Director)
-- Modeled on Polestar_FreeMode's proven data-driven architecture:
--   * Zero magic bonus soup: scores every zone by REAL estimated XP/minute
--     using takeable-NOW quests (prereqs met), real XP scaling, dense hubs
--     (180 yd radius), real world-yard geometry, and real Flight/Boat ETAs
--   * Strict playability tiers: chained-only (availNow=0, active=0, ready=0)
--     or no-coordinate dead ends NEVER trap the player
--   * Continent stay-value blocks + guarded 2-button cross-continent advisor
--   * Simple 1.20x hold hysteresis (zero flip-flopping)
--   * Recalculates ONLY on macro events (never per frame or while walking)
-- =============================================================================

local _, WF = ...

local Orch = {}
WF.Orchestrator = Orch

Orch.roadmap        = {}
Orch.allScored      = {}
Orch.byMap          = {}
Orch.blocks         = {}
Orch.suggestion     = nil
Orch.lastTransition = nil
Orch.pendingAdvice  = nil
Orch.lastCalcAt     = 0
local lastTurnInAt  = -100

-- Tuned physical constants (Polestar_FreeMode calibrated style)
local HUB_RADIUS_YD  = 180   -- givers within 180 yd count as one hub
local YARDS_PER_PCT  = 40    -- fallback only when MapToWorld is unavailable
local WALK_WEIGHT    = 1.65  -- travel seconds weighted slightly heavier than combat/quest work
local HOLD_RATIO     = 1.20  -- current healthy zone holds unless rival beats by >= 20%
local MAX_LEFTOVER   = 4     -- zone counts as winding down at <= 4 remaining quests
local HARD_LEFTOVER  = 2     -- always eligible to leave at <= 2 remaining quests
local WIND_DOWN_MAX  = 2     -- show discreet "NextZone" pre-notice only when <= 2 total local quests/turn-ins remain
local NEAR_DONE_PCT  = 0.70  -- hold off jumping if an active field quest is >= 70% complete
local SPREAD_YD      = 780   -- avg centroid spread above which leftovers are scattered
local READY_EFFORT_S = 10    -- seconds per ready turn-in stop
local SAME_CAP_SEC   = 540   -- 9m cap travel sec in denominator so far rich zones stay reachable
local CROSS_CAP_SEC  = 750   -- 12.5m cap cross-continent travel sec (with noFp inside cap!)
local DEFAULT_CROSS_S = 600  -- 10m fallback boat ETA matching label

local function EffortPerQuestSec(playerLvl)
    local lvl = tonumber(playerLvl) or 1
    if lvl < 10 then return 135
    elseif lvl < 20 then return 165
    elseif lvl < 30 then return 190
    elseif lvl < 40 then return 215
    elseif lvl < 50 then return 235
    else return 255 end
end

local function ExpectedQuestXP(playerLvl)
    if WF.Engine and WF.Engine.ExpectedQuestXP then
        return WF.Engine.ExpectedQuestXP(playerLvl)
    end
    local lvl = tonumber(playerLvl) or 1
    return math.max(150, lvl * 95 - 200)
end

function Orch.IsEnabled()
    if WF.GetGuideMode then
        return WF.GetGuideMode() == "orch"
    end
    return (not WF.db) or (WF.db.orchestrator ~= false)
end

function Orch.ClearTransientState()
    Orch.suggestion     = nil
    Orch.lastTransition = nil
    Orch.pendingAdvice  = nil
    Orch.windingDown    = nil
    if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then
        WF.OrchestratorPopup.Hide()
    end
end

function Orch.GetContinents()
    local c = (WF.db and WF.db.orchestratorContinents) or "both"
    if c ~= "ek" and c ~= "kal" then return "both" end
    return c
end

local function IsContinentAllowed(cKey, filter)
    if filter == "both" then return true end
    if filter == "ek" then return cKey == "EK" end
    if filter == "kal" then return cKey == "KAL" end
    return true
end

local function FormatContinentName(cKey)
    if cKey == "EK" then return WF.L("Eastern Kingdoms", "Reinos del Este")
    elseif cKey == "KAL" then return WF.L("Kalimdor", "Kalimdor")
    else return tostring(cKey or "?") end
end

local function IsActionableZone(e)
    if not e then return false end
    local openNow = (e.availNow ~= nil) and e.availNow or (e.avail or e.comfyAvail or 0)
    return openNow > 0 or (e.ready or 0) > 0 or (e.activeLocal or e.active or 0) > 0
end

local function CollectActivePointsByMap()
    local byMap = {}
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
        return byMap
    end
    local idx = WF.ZoneIndex
    local DB = WF.Data
    if not (idx and idx.questMap) then return byMap end

    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
            local qId = info.questID
            local mId = idx.questMap[qId]
            local z = mId and idx.zones and idx.zones[mId]
            local entry = z and z.questById and z.questById[qId]
            local pt = nil
            if entry then
                pt = entry.finishPt or entry.startPt
            elseif mId and DB and DB.GetQuest and DB.ResolveEntityPoint then
                local q = DB.GetQuest(qId)
                pt = q and q.finish and DB.ResolveEntityPoint(q.finish, mId)
            end
            if mId and pt and pt.x and pt.y then
                local list = byMap[mId]
                if not list then list = {}; byMap[mId] = list end
                list[#list + 1] = pt
            end
        end
    end
    return byMap
end

-- Find the zone's densest real hub (giver with most other takeable quests within HUB_RADIUS_YD)
-- and compute real world-yard centroid/spread via MapToWorld (falling back cleanly to YARDS_PER_PCT).
local function AnalyzeZoneHub(ev, activeMapPoints, mapID)
    local pts = {}
    local n = 0
    local hasChain = (ev.availChain or 0) > 0
    local canCheckPre = (WF.Engine and WF.Engine.ArePrereqsMet) and true or false

    local function PushPoint(pt, isOpenNow, qMetaEntry)
        if not (pt and pt.x and pt.y) then return end
        n = n + 1
        pts[n] = {
            x          = pt.x,
            y          = pt.y,
            mapID      = pt.mapID or mapID,
            open       = isOpenNow and true or false,
            depth      = (qMetaEntry and qMetaEntry.depth) or (isOpenNow and 0 or 99),
            toughGated = (qMetaEntry and qMetaEntry.toughGated) or false,
            extGated   = (qMetaEntry and qMetaEntry.extGated) or false,
        }
    end

    if ev.reachable then
        for qId, entry in pairs(ev.reachable) do
            local m = ev.qMeta and ev.qMeta[qId]
            local isOpen
            if m then
                isOpen = (m.depth == 0) and (not m.extGated)
            else
                isOpen = (not canCheckPre) or (entry.prereqs == nil) or WF.Engine.ArePrereqsMet(entry.prereqs, nil)
            end
            PushPoint(entry.startPt or entry.finishPt, isOpen, m)
        end
    end
    if activeMapPoints then
        for i = 1, #activeMapPoints do
            PushPoint(activeMapPoints[i], true, nil)
        end
    end

    if n == 0 then
        return 0.85, 0, 50, 50, hasChain, nil, nil, nil, 0
    end

    local sumX, sumY = 0, 0
    for i = 1, n do
        sumX = sumX + pts[i].x
        sumY = sumY + pts[i].y
    end
    local cx, cy = sumX / n, sumY / n

    -- Project to real world yards (pick dominant continent/instance)
    local cInst, cwx, cwy = nil, nil, nil
    local wpts, wn = {}, 0
    local canWorld = (WF.Nav and WF.Nav.MapToWorld) and true or false
    if canWorld then
        local instCount, bestInst, bestCnt = {}, nil, 0
        local tmp = {}
        for i = 1, n do
            local p = pts[i]
            if p.mapID then
                local inst, wx, wy = WF.Nav.MapToWorld(p.mapID, p.x, p.y)
                if inst and wx and wy then
                    tmp[i] = {
                        inst       = inst,
                        wx         = wx,
                        wy         = wy,
                        x          = p.x,
                        y          = p.y,
                        open       = p.open,
                        depth      = p.depth,
                        toughGated = p.toughGated,
                        extGated   = p.extGated,
                    }
                    local cnt = (instCount[inst] or 0) + 1
                    instCount[inst] = cnt
                    if cnt > bestCnt then bestCnt, bestInst = cnt, inst end
                end
            end
        end
        if bestInst then
            local swx, swy = 0, 0
            for i = 1, n do
                local t = tmp[i]
                if t and t.inst == bestInst then
                    wn = wn + 1
                    wpts[wn] = t
                    swx = swx + t.wx
                    swy = swy + t.wy
                end
            end
            cInst, cwx, cwy = bestInst, swx / wn, swy / wn
        end
    end

    -- Two-stage hub detection: ONLY open/active/ready-unlocked nodes may be hub anchors (valid travel target!),
    -- while unblocked depth 1-2 chained follow-ups contribute +0.50 density credit.
    local bestHubN, bestHubX, bestHubY, bestHubWX, bestHubWY = 0, cx, cy, cwx, cwy
    local bestHubWeight = 0
    local useWorld = (wn >= 2 and cwx and cwy)
    local src = useWorld and wpts or pts
    local cnt = useWorld and wn or n
    for i = 1, cnt do
        local a = src[i]
        if a.open then
            local localW, localRaw = 0, 0
            for j = 1, cnt do
                local b = src[j]
                local d
                if useWorld then
                    d = math.sqrt((a.wx - b.wx) ^ 2 + (a.wy - b.wy) ^ 2)
                else
                    d = math.sqrt(((a.x - b.x) * YARDS_PER_PCT) ^ 2 + ((a.y - b.y) * YARDS_PER_PCT) ^ 2)
                end
                if d <= HUB_RADIUS_YD then
                    localRaw = localRaw + 1
                    if b.open then
                        localW = localW + 1.00
                    elseif (not b.extGated) and (not b.toughGated) and (b.depth or 99) <= 2 then
                        localW = localW + 0.50
                    end
                end
            end
            if localW > bestHubWeight then
                bestHubWeight = localW
                bestHubN = math.max(1, math.floor(localW + 0.5))
                bestHubX, bestHubY = a.x, a.y
                if useWorld then bestHubWX, bestHubWY = a.wx, a.wy end
            end
        end
    end

    if cnt == 1 then
        return 0.78, 0, bestHubX, bestHubY, hasChain, cInst, bestHubWX, bestHubWY, bestHubN
    end

    -- Spread around dominant hub (if strong hub >= 3) or centroid
    local refWX, refWY = (bestHubN >= 3 and bestHubWX) or cwx, (bestHubN >= 3 and bestHubWY) or cwy
    local refX, refY = (bestHubN >= 3 and bestHubX) or cx, (bestHubN >= 3 and bestHubY) or cy
    local sumDist, nearHub = 0, 0
    for i = 1, cnt do
        local p = src[i]
        local d
        if useWorld then
            d = math.sqrt((p.wx - refWX) ^ 2 + (p.wy - refWY) ^ 2)
        else
            d = math.sqrt(((p.x - refX) * YARDS_PER_PCT) ^ 2 + ((p.y - refY) * YARDS_PER_PCT) ^ 2)
        end
        sumDist = sumDist + d
        if d <= 520 then nearHub = nearHub + 1 end
    end
    local avgSpread = sumDist / cnt
    local hubFrac = nearHub / cnt

    local density
    if avgSpread <= 360 then density = 1.24
    elseif avgSpread <= 600 then density = 1.12
    elseif avgSpread <= 900 then density = 0.96
    elseif avgSpread <= 1250 then density = 0.78
    else density = 0.62 end
    if cnt >= 6 and hubFrac >= 0.65 then
        density = math.min(1.30, density + 0.08)
    elseif cnt <= 4 and avgSpread >= 850 then
        density = math.max(0.58, density - 0.12)
    end

    return density, math.floor(avgSpread + 0.5), bestHubX, bestHubY, hasChain, cInst, bestHubWX, bestHubWY, bestHubN
end

-- Real travel estimator using Services.EstimateTravelSeconds (Flight Masters + Boat/Zeppelin ports)
local function EstimateTravel(zone, cx, cy, pMap, pCont, pInst, pwx, pwy, cInst, cwx, cwy)
    if pMap and zone.mapID == pMap then
        return 0, 0, "here", WF.L("Here", "Aquí")
    end

    local zCont = zone.continent
    local sameCont = (pCont ~= nil and zCont ~= nil and pCont == zCont)
    local distYd = nil
    local zInst, zwx, zwy = cInst, cwx, cwy

    if pInst and pwx and pwy then
        if not (zInst and zwx and zwy) and WF.Nav and WF.Nav.MapToWorld then
            zInst, zwx, zwy = WF.Nav.MapToWorld(zone.mapID, cx or 50, cy or 50)
        end
        if zInst and zwx and zwy then
            if zInst == pInst then
                sameCont = true
                distYd = math.sqrt((zwx - pwx) ^ 2 + (zwy - pwy) ^ 2)
            else
                sameCont = false
            end
        end
    end

    if pInst and pwx and pwy and zInst and zwx and zwy and WF.Services and WF.Services.EstimateTravelSeconds then
        local netSec, netMode, info = WF.Services.EstimateTravelSeconds(pInst, pwx, pwy, zInst, zwx, zwy)
        if netSec and netMode == "same" then
            if distYd and distYd < 1200 then
                return 25, math.floor(netSec + 0.5), "same", WF.L("Nearby", "Cerca")
            end
            local mins = math.max(0.5, math.min(14.0, netSec / 60))
            local eta
            if info and info.hasNearFP == false then
                eta = string.format(WF.L("~%dm (no FP)", "~%dm (sin vuelo)"), math.floor(mins + 0.5))
            elseif info and info.usedFlight then
                eta = (mins < 1.2)
                    and WF.L("~1m flight", "~1m vuelo")
                    or  string.format(WF.L("~%dm flight", "~%dm vuelo"), math.floor(mins + 0.5))
            else
                eta = string.format(WF.L("~%dm ride", "~%dm ruta"), math.floor(mins + 0.5))
            end
            local effSec = math.min(SAME_CAP_SEC, netSec) + ((info and info.hasNearFP == false) and 45 or 0)
            return effSec, math.floor(netSec + 0.5), "same", eta
        elseif netSec and netMode == "cross" then
            local mins = math.max(1.5, math.min(18.0, netSec / 60))
            local isZepp = info and info.portKind == "zeppelin"
            local noFp = (info and info.hasNearFP == false)
            local eta
            if noFp then
                eta = isZepp
                    and string.format(WF.L("Zeppelin ~%dm (no FP)", "Zepelín ~%dm (sin vuelo)"), math.floor(mins + 0.5))
                    or  string.format(WF.L("Boat ~%dm (no FP)", "Barco ~%dm (sin vuelo)"), math.floor(mins + 0.5))
            else
                eta = isZepp
                    and string.format(WF.L("Zeppelin ~%dm", "Zepelín ~%dm"), math.floor(mins + 0.5))
                    or  string.format(WF.L("Boat ~%dm", "Barco ~%dm"), math.floor(mins + 0.5))
            end
            local effSec = math.min(CROSS_CAP_SEC, netSec + (noFp and 45 or 0))
            return effSec, math.floor(netSec + 0.5), "cross", eta
        end
    end

    if sameCont then
        local d = distYd or 2400
        if d < 1200 then
            return 25, math.floor(d / 11 + 0.5), "same", WF.L("Nearby", "Cerca")
        end
        local mins = math.max(0.8, math.min(7.5, (d / 1600) + 0.6))
        local sec = math.floor(mins * 60 + 0.5)
        local eta = (mins < 1.2)
            and WF.L("~1m flight", "~1m vuelo")
            or  string.format(WF.L("~%dm flight", "~%dm vuelo"), math.floor(mins + 0.5))
        if pInst and WF.Services and WF.Services.HasSeenContinentFlights
            and WF.Services.HasSeenContinentFlights(pInst) and WF.Services.byKind and WF.Services.byKind["flight"]
            and WF.Nav and WF.Nav.MapToWorld and zInst == pInst and zwx and zwy then
            local hasNearKnownFP = false
            local flights = WF.Services.byKind["flight"]
            for fi = 1, #flights do
                local f = flights[fi]
                if f.id and WF.Services.IsFlightKnown and WF.Services.IsFlightKnown(f.id, pInst) then
                    if not f.instID then
                        f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
                    end
                    if f.instID == pInst and f.wx and f.wy and ((f.wx - zwx) ^ 2 + (f.wy - zwy) ^ 2) <= (1400 * 1400) then
                        hasNearKnownFP = true
                        break
                    end
                end
            end
            if not hasNearKnownFP then
                sec = sec + 45
                eta = string.format(WF.L("~%dm (no FP)", "~%dm (sin vuelo)"), math.floor(mins + 1.0))
            end
        end
        return math.min(SAME_CAP_SEC, sec), sec, "same", eta
    else
        return DEFAULT_CROSS_S, DEFAULT_CROSS_S, "cross", WF.L("Boat ~10m", "Barco ~10m")
    end
end

local function ClassifyVerdict(entry)
    if entry.ready > 0 and (entry.ready >= 2 or entry.totalRem <= 5) then
        return "ready", WF.L("Ready!", "Listas"), { 0.30, 0.94, 0.56 }
    end
    if not IsActionableZone(entry) then
        return "skip", WF.L("Skip / Low", "No compensa"), { 0.92, 0.44, 0.40 }
    end
    local openNow = entry.availNow or 0
    local stayDepth = openNow + (entry.availUnlockedByActive or 0) + (entry.availChain or 0)
    -- Never label a thin cross-continent stop (few effective/total quests) as "Good Pick"!
    if entry.score < 120 or (entry.travelTier == "cross" and (entry.effective or 0) < 6 and stayDepth < 8) then
        return "skip", WF.L("Skip / Low", "No compensa"), { 0.92, 0.44, 0.40 }
    end
    if (entry.comfyAvail == nil or entry.comfyAvail >= 8) and stayDepth >= 6 and entry.score >= 380 then
        return "prime", WF.L("Prime Zone", "Muy rentable"), { 0.96, 0.78, 0.30 }
    end
    if entry.score >= 220 and (entry.effective >= 4.5 or openNow >= 4 or stayDepth >= 7) then
        return "good", WF.L("Good Pick", "Buena opción"), { 0.38, 0.88, 0.84 }
    end
    if entry.travelTier ~= "cross" and entry.totalRem >= 1 and entry.totalRem <= 6 and entry.score >= 120 then
        return "quick", WF.L("Quick Stop", "De paso"), { 0.68, 0.80, 0.96 }
    end
    return "good", WF.L("Good Pick", "Buena opción"), { 0.38, 0.88, 0.84 }
end

local function EvaluateSingleZone(zone, ev, activePts, playerLvl, pMap, pCont, pInst, pwx, pwy)
    local active = ev.active or 0
    local activeLocal = ev.activeLocal or math.max(0, active - (ev.ready or 0))
    local ready  = ev.ready or 0
    local avail  = ev.avail or 0
    local availNow = (ev.availNow ~= nil) and ev.availNow or avail
    local orange = ev.orange or 0
    local yellow = ev.yellow or 0
    local green  = ev.green or 0
    local grey   = ev.grey or 0
    local chain  = ev.availChain or math.max(0, avail - availNow - (ev.availUnlockedByActive or 0))
    local totalRem = active + avail
    if totalRem <= 0 and zone.mapID ~= pMap then
        return nil
    end

    local density, avgSpread, hx, hy, hasChain, hInst, hwx, hwy, hubCount = AnalyzeZoneHub(ev, activePts, zone.mapID)
    local travelEffSec, travelSec, travelTier, travelLabel = EstimateTravel(zone, hx, hy, pMap, pCont, pInst, pwx, pwy, hInst, hwx, hwy)

    local comfyAvail = ev.comfyAvail
    local toughAvail = ev.toughAvail
    local weightedAvail
    if comfyAvail ~= nil and toughAvail ~= nil then
        local comfyYellow = math.max(0, comfyAvail - green)
        weightedAvail = (comfyYellow * 1.10) + (green * 0.82) + (toughAvail * 0.35) + (grey * 0.15)
    else
        weightedAvail = (yellow * 1.10) + (orange * 1.00) + (green * 0.78) + (grey * 0.15)
    end
    local activeNotReady = math.max(0, activeLocal)
    local effective = weightedAvail + (activeNotReady * 0.90) + (ready * 1.35)

    -- Real XP/minute engine (Polestar_FreeMode Order.lua style)
    local baseXP = ExpectedQuestXP(playerLvl)
    local xpRatio = (ev.xpRatio and ev.xpRatio > 0) and ev.xpRatio or 1.0
    local qEffort = EffortPerQuestSec(playerLvl)
    local minL = zone.minLevel or 1
    local maxL = zone.maxLevel or 60

    local unlockedByReady = ev.availUnlockedByActive or 0
    local actionable = (availNow > 0) or (ready > 0) or (activeNotReady > 0) or (unlockedByReady > 0)
    local score = 0
    local expiringSoon = false
    if actionable then
        -- Single canonical BFS depth-weighted stay value from Engine.EvaluateZone (zero unit mismatch, zero double-count!)
        local usableAvail = (ev.usableAvail ~= nil) and ev.usableAvail or math.min(weightedAvail, availNow + unlockedByReady)
        local hubMult = 1.0 + math.min(0.45, math.max(0, hubCount - 1) * 0.08)
        local densityMult = math.max(0.70, math.min(1.25, density))

        -- Gentle expiration cadence factor: avoid letting tiny green cleanup stops outrank fresh yellow hubs!
        local expireMult = 1.0
        if ev.medianLevel and ev.medianLevel > 0 then
            local delta = playerLvl - ev.medianLevel
            if (comfyAvail == nil or comfyAvail >= 6) and delta >= 2 and delta <= 7 then
                if delta == 2 then expireMult = 1.04
                elseif delta == 3 then expireMult = 1.06
                elseif delta == 4 then expireMult = 1.08
                elseif delta == 5 then expireMult = 1.10
                elseif delta == 6 then expireMult = 1.12
                else expireMult = 1.14 end
                expiringSoon = (delta >= 5)
            elseif delta < -1 then
                expireMult = math.max(0.60, 1.0 - ((-delta - 1) * 0.14))
            end
        end

        local totalValXP = ((usableAvail * baseXP * xpRatio * hubMult * densityMult * expireMult)
            + (ready * baseXP * 1.15)
            + (activeNotReady * baseXP * xpRatio * 0.72))

        local workCount = math.max(0, usableAvail)
        local effortSec = (workCount * qEffort) + (ready * READY_EFFORT_S) + (activeNotReady * qEffort * 0.55)
        local denomMin = math.max(0.5, (travelEffSec * WALK_WEIGHT + effortSec) / 60)

        local xpPerMin = totalValXP / denomMin
        score = math.max(1, math.floor((xpPerMin / math.max(1, baseXP * 0.0005)) + 0.5))
        -- Canonical stay-depth metric (no double-count of unlockedByReady!)
        local stayEff = usableAvail
        if ready == 0 and activeNotReady < 2 then
            if stayEff < 1.5 then
                score = math.floor(score * 0.62 + 0.5)
            elseif stayEff < 2.8 then
                score = math.floor(score * 0.80 + 0.5)
            elseif stayEff < 4.0 then
                score = math.floor(score * 0.92 + 0.5)
            end
        end
        -- Keep fresh rich hubs preferred over dying 1-2 leftover stops when XP/min is close
        local totalQ = ev.total or 0
        local doneFrac = (totalQ > 0) and ((ev.done or 0) / totalQ) or 0
        if stayEff >= 6.0 and doneFrac < 0.35 then
            score = math.floor(score * 1.12 + 0.5)
        end
        -- Tough-only (+2/+3) zone penalty so comfortable zones always rank ahead
        if ready == 0 and comfyAvail ~= nil and comfyAvail == 0 and toughAvail ~= nil and toughAvail > 0 then
            score = math.floor(score * 0.45 + 0.5)
        end
    end

    local tier = 0
    if not actionable then
        tier = 1
    elseif ready == 0 and comfyAvail ~= nil and comfyAvail == 0 and toughAvail ~= nil and toughAvail > 0 then
        tier = 1
    end

    local item = {
        mapID        = zone.mapID,
        name         = zone.name or (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(zone.mapID)) or ("Zone #" .. tostring(zone.mapID)),
        continent    = zone.continent,
        minLevel     = minL,
        maxLevel     = maxL,
        active       = active,
        activeLocal  = activeLocal,
        activeTough  = ev.activeTough or 0,
        ready        = ready,
        avail        = avail,
        availNow              = availNow,
        availUnlockedByActive = unlockedByReady,
        comfyUnlockedByActive = ev.comfyUnlockedByActive or 0,
        availChain            = chain,
        comfyOpenNow          = ev.comfyOpenNow,
        comfyChainUnblocked   = ev.comfyChainUnblocked,
        usableAvail           = ev.usableAvail,
        done         = ev.done or 0,
        total        = ev.total or 0,
        orange       = orange,
        yellow       = yellow,
        green        = green,
        grey         = grey,
        comfyAvail   = comfyAvail,
        toughAvail   = toughAvail,
        xpRatio      = math.floor(xpRatio * 100 + 0.5) / 100,
        estXpTotal   = ev.estXpTotal or 0,
        xpKnownCount = ev.xpKnownCount or 0,
        expiringSoon = expiringSoon,
        hubCount     = hubCount,
        totalRem     = totalRem,
        effective    = math.floor(effective * 10 + 0.5) / 10,
        density      = math.floor(density * 100 + 0.5) / 100,
        avgSpread    = avgSpread,
        hasChain     = hasChain or (chain >= 1),
        travelCost   = math.floor(travelEffSec + 0.5),
        travelSec    = travelSec,
        travelTier   = travelTier,
        travelLabel  = travelLabel,
        tier         = tier,
        score        = score,
        cx           = hx,
        cy           = hy,
        ev           = ev,
    }
    item.verdict, item.verdictLabel, item.verdictColor = ClassifyVerdict(item)
    return item
end

local function ComputeContinentBlocks(scored, playerLvl)
    local blocks = {}
    local minBand = playerLvl - 2
    local maxBand = playerLvl + 5

    for i = 1, #scored do
        local e = scored[i]
        local ck = e.continent
        if ck then
            local b = blocks[ck]
            if not b then
                b = {
                    continent      = ck,
                    goodZones      = 0,
                    effectiveTotal = 0,
                    totalRem       = 0,
                    zones          = {},
                    topNames       = {},
                    blockReady     = false,
                }
                blocks[ck] = b
            end
            local medLvl = e.ev and e.ev.medianLevel
            local inBand = ((e.comfyAvail or 0) >= 4)
                or (medLvl ~= nil and medLvl >= (playerLvl - 7) and medLvl <= (playerLvl + 2))
                or ((e.minLevel <= maxBand) and (e.maxLevel >= minBand))
            local isGood = IsActionableZone(e) and (e.verdict == "prime" or e.verdict == "good" or e.verdict == "ready"
                or ((e.comfyAvail or 0) >= 6 and (e.availNow or 0) >= 4))
            if inBand and isGood and (e.totalRem or 0) > 0 then
                b.goodZones = b.goodZones + 1
                b.effectiveTotal = b.effectiveTotal + (e.effective or 0)
                b.totalRem = b.totalRem + (e.totalRem or 0)
                b.zones[#b.zones + 1] = e
            end
        end
    end

    for _, b in pairs(blocks) do
        table.sort(b.zones, function(a, x) return (a.score or 0) > (x.score or 0) end)
        for j = 1, math.min(3, #b.zones) do
            b.topNames[j] = b.zones[j].name
        end
        b.effectiveTotal = math.floor(b.effectiveTotal + 0.5)
        b.blockReady = (b.goodZones >= 2) or (b.effectiveTotal >= 28)
    end
    return blocks
end

local function BuildTimeline(sorted, activeMapID, blocks, pCont, contFilter)
    local plan = {}
    local used = {}
    local curEntry = activeMapID and Orch.byMap[activeMapID] or nil

    if curEntry and curEntry.totalRem > 0 then
        plan[#plan + 1] = curEntry
        used[curEntry.mapID] = true
    end

    local homeCont = (curEntry and curEntry.continent) or pCont
    local homeBlock = (homeCont and blocks) and blocks[homeCont] or nil
    local homeHasWork = (homeBlock and (homeBlock.goodZones or 0) >= 1) or false

    for i = 1, #sorted do
        if #plan >= 4 then break end
        local e = sorted[i]
        if not used[e.mapID] and IsActionableZone(e) and e.verdict ~= "skip" and IsContinentAllowed(e.continent, contFilter) then
            local isCross = (e.travelTier == "cross")
            local otherBlock = (isCross and e.continent and blocks) and blocks[e.continent] or nil
            if (not isCross) or (not homeHasWork) or (otherBlock and otherBlock.blockReady) then
                plan[#plan + 1] = e
                used[e.mapID] = true
            end
        end
    end
    if #plan < 4 then
        for i = 1, #sorted do
            if #plan >= 4 then break end
            local e = sorted[i]
            if not used[e.mapID] and IsActionableZone(e) and IsContinentAllowed(e.continent, contFilter) then
                plan[#plan + 1] = e
                used[e.mapID] = true
            end
        end
    end
    return plan
end

local function FormatJumpReason(cur, target)
    if (not cur) or (cur.totalRem or 0) <= 0 then
        return string.format(
            WF.L("No quests left here. Next stop: %s (%d open, %s).",
                 "No quedan misiones aquí. Siguiente: %s (%d abiertas, %s)."),
            target.name, target.availNow or target.avail or 0, target.travelLabel
        )
    end
    if (cur.availNow or 0) == 0 and (cur.activeLocal or cur.active or 0) == 0 and (cur.ready or 0) == 0 then
        return string.format(
            WF.L("No startable quests left here. Moving to %s (%d open, %s).",
                 "No quedan misiones empezables aquí. Pasamos a %s (%d abiertas, %s)."),
            target.name, target.availNow or target.avail or 0, target.travelLabel
        )
    end
    local isMostlyGrey = ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0 and (cur.grey or 0) > 0
    if isMostlyGrey then
        return string.format(
            WF.L("Only grey quests left here. Moving to %s (%s).",
                 "Solo quedan grises aquí. Pasamos a %s (%s)."),
            target.name, target.travelLabel
        )
    end
    if (cur.comfyAvail ~= nil) and cur.comfyAvail == 0 and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0) then
        return string.format(
            WF.L("Only +2/+3 tough quests left here. Moving to %s (%d comfortable, %s).",
                 "Solo quedan +2/+3 aquí. Pasamos a %s (%d cómodas, %s)."),
            target.name, target.comfyAvail or target.avail or 0, target.travelLabel
        )
    end
    return string.format(
        WF.L("Next hub: %s (%d open now, %s).",
             "Siguiente zona: %s (%d abiertas ya, %s)."),
        target.name, target.availNow or target.avail or 0, target.travelLabel
    )
end

local function IsRouterUnplayable(activeZoneMap)
    local R = WF.Router
    if not (R and R.activeMapID == activeZoneMap and R.steps and #R.steps > 0) then
        return false
    end
    local s1 = R.steps[1]
    if s1.kind == "done" then return true end
    -- Every step has NO coordinates (e.g. passive fetch/escort with missing DB spawns) -> no chevrons possible!
    for i = 1, #R.steps do
        local st = R.steps[i]
        if st and st.kind ~= "done" and st.x and st.y then
            return false
        end
    end
    return true
end

local function HasNearlyDoneQuest(activeZoneMap)
    local R = WF.Router
    if not (R and R.activeMapID == activeZoneMap and type(R.steps) == "table") then
        return nil
    end
    for i = 1, #R.steps do
        local st = R.steps[i]
        if st and st.kind == "objective" and not st.isPassiveGather and st.questID and not st.crossMapTurnIn then
            local objs = st.objs or (WF.Data and WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(st.questID))
            if type(objs) == "table" and #objs > 0 then
                local got, req = 0, 0
                for j = 1, #objs do
                    local o = objs[j]
                    local nr = o and tonumber(o.numRequired) or 0
                    local nf = o and tonumber(o.numFulfilled) or 0
                    if nr > 0 then
                        req = req + nr
                        got = got + math.min(nf, nr)
                    end
                end
                if req > 0 and got > 0 and (got / req) >= NEAR_DONE_PCT then
                    return st.title or (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(st.questID)) or ""
                end
            end
        end
    end
    return nil
end

local function EvaluateTransition(sorted, curMapID, blocks, pCont, contFilter)
    if not Orch.IsEnabled() then return nil end
    if WF.db and WF.db.routePaused then return nil end
    if WF.WelcomeFrame and WF.WelcomeFrame.IsShown and WF.WelcomeFrame.IsShown() then return nil end
    if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return nil
    end
    if WF.Auto and WF.Auto.IsQuestAccepting and WF.Auto.IsQuestAccepting(4.0) then
        return nil
    end

    local activeZoneMap = (WF.Router and WF.Router.activeMapID) or curMapID
    if not activeZoneMap then return nil end

    if WF.char and WF.char.orchPinnedMap == activeZoneMap then
        local pe = Orch.byMap[activeZoneMap]
        if pe and IsActionableZone(pe) then
            return nil
        end
        WF.char.orchPinnedMap = nil
    end

    local cur = Orch.byMap[activeZoneMap]

    -- Protect Lv 1-10 players inside their starting zone: never whisk a brand-new character
    -- off to another race's starting hub while actionable quests remain right here.
    local pLvl = (UnitLevel and UnitLevel("player")) or 1
    if pLvl <= 10 and cur and IsActionableZone(cur) and not IsRouterUnplayable(activeZoneMap) then
        if contFilter == "both" or (cur.continent and IsContinentAllowed(cur.continent, contFilter)) then
            return nil
        end
    end

    local homeCont = (cur and cur.continent) or pCont
    local homeBlock = (homeCont and blocks) and blocks[homeCont] or nil
    local homeHasWork = (homeBlock and (homeBlock.goodZones or 0) >= 1) or false

    local bestAlt, crossBlockInfo = nil, nil
    for i = 1, #sorted do
        local e = sorted[i]
        if e.mapID ~= activeZoneMap and IsActionableZone(e) and e.verdict ~= "skip" and IsContinentAllowed(e.continent, contFilter) then
            local isCross = (e.travelTier == "cross")
            local otherBlock = (isCross and e.continent and blocks) and blocks[e.continent] or nil
            if (not isCross) or (not homeHasWork) or (otherBlock and otherBlock.blockReady) then
                bestAlt = e
                if isCross and otherBlock then crossBlockInfo = otherBlock end
                break
            end
        end
    end
    if not bestAlt then
        for i = 1, #sorted do
            local e = sorted[i]
            if e.mapID ~= activeZoneMap and IsActionableZone(e) and IsContinentAllowed(e.continent, contFilter) then
                bestAlt = e
                if e.travelTier == "cross" and e.continent and blocks then crossBlockInfo = blocks[e.continent] end
                break
            end
        end
    end
    if not bestAlt then return nil end

    local unplayable = IsRouterUnplayable(activeZoneMap)
    local shouldJump = false
    if (not cur) or (not IsActionableZone(cur)) or (unplayable and (cur.ready or 0) == 0) then
        shouldJump = true
    elseif contFilter ~= "both" and cur.continent and not IsContinentAllowed(cur.continent, contFilter) then
        shouldJump = true
    elseif ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0
        and (cur.grey or 0) > 0
        and ((bestAlt.yellow or 0) + (bestAlt.orange or 0) + (bestAlt.ready or 0)) >= 5 then
        shouldJump = true
    elseif (cur.ready or 0) == 0
        and (cur.comfyAvail ~= nil) and cur.comfyAvail == 0
        and ((cur.activeLocal or cur.active or 0) <= (cur.activeTough or 0))
        and ((cur.activeLocal or cur.active or 0) <= 2)
        and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0)
        and (bestAlt.comfyAvail or 0) >= 5 then
        shouldJump = true
    elseif (cur.ready or 0) == 0 and (cur.activeLocal or cur.active or 0) <= 2 then
        local rem = (cur.avail or 0) + (cur.activeLocal or cur.active or 0)
        local comfyActiveLocal = math.max(0, (cur.activeLocal or 0) - (cur.activeTough or 0))
        local hasLiveRoot = ((cur.comfyOpenNow or cur.availNow or 0) + (cur.comfyUnlockedByActive or 0) + comfyActiveLocal) >= 1
        local hasLiveChain = hasLiveRoot
            and (cur.comfyAvail or 0) >= 3
            and (cur.comfyChainUnblocked or cur.availChain or 0) >= 2
            and not IsRouterUnplayable(activeZoneMap)
        local isDepleted = (rem <= HARD_LEFTOVER)
            or (rem <= MAX_LEFTOVER and (cur.avgSpread or 0) >= SPREAD_YD)
            or (rem <= MAX_LEFTOVER and (cur.availNow or 0) <= 2 and not hasLiveChain)
            or ((not hasLiveChain) and (cur.comfyAvail ~= nil) and cur.comfyAvail <= 2 and (bestAlt.comfyAvail or 0) >= 8 and (bestAlt.availNow or 0) >= 4)
        if isDepleted and not HasNearlyDoneQuest(activeZoneMap) then
            local curScore = math.max(1, cur.score or 1)
            if (bestAlt.score or 0) >= (curScore * HOLD_RATIO) then
                shouldJump = true
            end
        end
    end

    if not shouldJump then return nil end

    local isCrossJump = (bestAlt.travelTier == "cross")
    local blockSummary = nil
    local reason = FormatJumpReason(cur, bestAlt)
    if isCrossJump and crossBlockInfo then
        local cName = FormatContinentName(bestAlt.continent)
        local names = (#crossBlockInfo.topNames > 0) and table.concat(crossBlockInfo.topNames, ", ") or bestAlt.name
        blockSummary = string.format(
            WF.L("%s: %d zones (%s · ~%d quests)",
                 "%s: %d zonas (%s · ~%d misiones)"),
            cName, crossBlockInfo.goodZones, names, crossBlockInfo.totalRem
        )
        if crossBlockInfo.blockReady then
            reason = string.format(
                WF.L("Crossing to %s: %d zones (%d quests, %s).",
                     "Cruzamos a %s: %d zonas (%d misiones, %s)."),
                cName, crossBlockInfo.goodZones, crossBlockInfo.totalRem, bestAlt.travelLabel
            )
        end
    end

    return {
        from             = cur,
        fromMap          = activeZoneMap,
        fromName         = (cur and cur.name) or (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(activeZoneMap)) or WF.L("Current Zone", "Zona actual"),
        target           = bestAlt,
        reason           = reason,
        isCrossContinent = isCrossJump,
        blockSummary     = blockSummary,
    }
end

local function ComputeWindingDown(sorted, activeZoneMap, blocks, pCont, contFilter)
    if not Orch.IsEnabled() then return nil end
    if WF.db and WF.db.routePaused then return nil end
    if WF.WelcomeFrame and WF.WelcomeFrame.IsShown and WF.WelcomeFrame.IsShown() then return nil end
    if WF.db and WF.db.guideMode == "manual" then return nil end
    if WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive() then return nil end
    if not activeZoneMap then return nil end
    if WF.char and WF.char.orchPinnedMap == activeZoneMap then return nil end
    local cur = Orch.byMap[activeZoneMap]
    if not (cur and IsActionableZone(cur)) then return nil end

    local homeBlock = (pCont and blocks) and blocks[pCont] or nil
    local homeHasWork = (homeBlock and (homeBlock.goodZones or 0) >= 1) or false
    local nextZone = nil
    for i = 1, #sorted do
        local e = sorted[i]
        if e.mapID ~= activeZoneMap and IsActionableZone(e) and e.verdict ~= "skip" and IsContinentAllowed(e.continent, contFilter) then
            local isCross = (e.travelTier == "cross")
            local otherBlock = (isCross and e.continent and blocks) and blocks[e.continent] or nil
            if (not isCross) or (not homeHasWork) or (otherBlock and otherBlock.blockReady) then
                nextZone = e
                break
            end
        end
    end
    if not nextZone then return nil end

    local ready = cur.ready or 0
    local act = cur.activeLocal or cur.active or 0
    local avail = cur.avail or 0
    local otherRem = avail + act
    local rem = ready + otherRem
    local nearTitle = HasNearlyDoneQuest(activeZoneMap)
    local show = (rem <= WIND_DOWN_MAX)
        or (nearTitle ~= nil and rem <= (WIND_DOWN_MAX + 1))
    if not show then return nil end

    local title
    if ready > 0 and otherRem > 0 then
        title = string.format(
            WF.L("Almost done: %d turn-in%s + %d left", "Casi listo: %d entrega%s + %d más"),
            ready, (ready == 1) and "" or "s", otherRem
        )
    elseif ready > 0 then
        title = string.format(
            WF.L("Almost done: %d turn-in%s left", "Casi listo: queda%s %d entrega%s"),
            (ready == 1) and "" or "n", ready, (ready == 1) and "" or "s"
        )
    elseif nearTitle then
        title = WF.L("Almost done with this zone", "Casi terminas este mapa")
    else
        title = string.format(
            WF.L("Almost done: %d %s left", "Casi listo: %d %s"),
            rem, (rem == 1) and WF.L("quest left", "misión restante") or WF.L("quests left", "misiones restantes")
        )
    end
    local travelTxt = (nextZone.travelLabel and nextZone.travelLabel ~= "") and (" (" .. nextZone.travelLabel .. ")") or ""
    local sub = string.format(WF.L("Finish calmly — next: %s%s", "Termina tranquilo — luego: %s%s"), nextZone.name or "?", travelTxt)
    if nearTitle then
        sub = string.format(WF.L("Finish %s — next: %s", "Remata %s — luego: %s"), nearTitle, nextZone.name or "?")
    end

    return {
        fromMap   = activeZoneMap,
        fromName  = cur.name,
        rem       = rem,
        ready     = ready,
        active    = act,
        avail     = avail,
        nearTitle = nearTitle,
        target    = nextZone,
        title     = title,
        sub       = sub,
    }
end

local function EvaluateCrossContAdvice(sorted, curMapID, blocks, contFilter, playerLvl)
    if not Orch.IsEnabled() then return nil end
    if contFilter ~= "ek" and contFilter ~= "kal" then return nil end
    if WF.db and WF.db.routePaused then return nil end
    if WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive() then return nil end
    if InCombatLockdown and InCombatLockdown() then return nil end
    if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return nil
    end
    if WF.Auto and WF.Auto.IsQuestAccepting and WF.Auto.IsQuestAccepting(4.0) then
        return nil
    end
    if IsInInstance and select(1, IsInInstance()) then return nil end
    if not curMapID then return nil end

    local cur = Orch.byMap[curMapID]
    local isDryOrTough = false
    if (not cur) or (not IsActionableZone(cur)) or IsRouterUnplayable(curMapID) then
        isDryOrTough = true
    elseif (cur.ready or 0) == 0 then
        local isMostlyGrey = ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0 and (cur.grey or 0) > 0
        local locAct = cur.activeLocal or cur.active or 0
        local isStuckTough = (cur.comfyAvail ~= nil) and cur.comfyAvail == 0
            and locAct <= (cur.activeTough or 0)
            and locAct <= 2
            and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0)
        local isDepleted = locAct <= 2 and ((cur.availNow or cur.avail or 0) + locAct) <= MAX_LEFTOVER
        if isMostlyGrey or isStuckTough or isDepleted then
            isDryOrTough = true
        end
    end
    if not isDryOrTough then return nil end

    for i = 1, #sorted do
        local e = sorted[i]
        if e.mapID ~= curMapID and IsContinentAllowed(e.continent, contFilter)
            and IsActionableZone(e) and e.verdict ~= "skip" and (e.comfyAvail or 0) >= 5 then
            return nil
        end
    end

    local target = nil
    for i = 1, #sorted do
        local e = sorted[i]
        if e.continent and not IsContinentAllowed(e.continent, contFilter)
            and IsActionableZone(e) and e.verdict ~= "skip" and (e.comfyAvail or 0) >= 5 then
            target = e
            break
        end
    end
    if not target then return nil end

    local declined = WF.char and WF.char.orchCrossContDeclined
    if declined and declined.cont == target.continent and declined.level == playerLvl then
        return nil
    end

    local block = blocks and blocks[target.continent]
    if not block or ((block.goodZones or 0) < 2 and (target.comfyAvail or 0) < 12) then
        return nil
    end

    local cName = FormatContinentName(target.continent)
    local names = (#block.topNames > 0) and table.concat(block.topNames, ", ") or target.name
    local blockSummary = string.format(
        WF.L("%s: %d zones (%s · ~%d quests)",
             "%s: %d zonas (%s · ~%d misiones)"),
        cName, block.goodZones, names, block.totalRem
    )
    local reason = string.format(
        WF.L("Few comfortable quests left on this continent. Cross to %s (%d comfortable, %s)?",
             "Apenas quedan misiones cómodas aquí. ¿Cruzamos a %s (%d cómodas, %s)?"),
        target.name, target.comfyAvail or target.avail or 0, target.travelLabel
    )
    return {
        isCrossAdvice = true,
        fromMap       = curMapID,
        fromName      = (cur and cur.name) or (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(curMapID)) or "",
        target        = target,
        targetCont    = target.continent,
        targetContNm  = cName,
        blockSummary  = blockSummary,
        reason        = reason,
        playerLvl     = playerLvl,
    }
end

local function ApplyZoneSwitch(mapID, silent)
    if WF.Router and WF.Router.SetActiveMap then
        WF.Router.SetActiveMap(mapID, silent)
    end
    if WF.db then WF.db.guideShown = true end
    if _G.RunepathGuideFrame then _G.RunepathGuideFrame:Show() end
    if WF.Services and WF.Services.AutoRouteIfFar and WF.Router and WF.Router.steps and WF.Router.steps[1] then
        WF.Services.AutoRouteIfFar(WF.Router.steps[1])
    end
end

local function RunRecalculate(force, yieldFn)
    if not (WF.ZoneIndex and WF.ZoneIndex.ready and WF.ZoneIndex.zoneList) then
        return Orch.roadmap
    end
    local now = (GetTime and GetTime()) or 0
    if (not force) and Orch.lastCalcAt > 0 and (now - Orch.lastCalcAt) < 1.2 then
        return Orch.roadmap
    end
    Orch.lastCalcAt = now

    if Orch.IsEnabled() and WF.db and WF.db.guideMode ~= "auto" then
        WF.db.guideMode = "auto"
    end

    local cfg       = WF.db or {}
    local playerLvl = (UnitLevel and UnitLevel("player")) or 1
    local mode      = cfg.mode or "normal"
    local elites    = cfg.elites == true
    local escorts   = (cfg.escorts ~= false)

    local pMap = WF.Engine and WF.Engine.GetPlayerPosition and WF.Engine.GetPlayerPosition() or nil
    local pCont = (pMap and WF.Data and WF.Data.GetContinentKey and WF.Data.GetContinentKey(pMap)) or nil
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end

    local activePtsByMap = CollectActivePointsByMap()
    local globalReadyIds = (WF.Engine and WF.Engine.BuildGlobalReadyActiveSet) and WF.Engine.BuildGlobalReadyActiveSet() or nil
    local scored, byMap = {}, {}

    local sliceT0 = (yieldFn and debugprofilestop) and debugprofilestop() or 0
    for idx, zone in ipairs(WF.ZoneIndex.zoneList) do
        local ev = WF.Engine.EvaluateZone(zone, playerLvl, mode, elites, escorts, globalReadyIds)
        if ev then
            local entry = EvaluateSingleZone(zone, ev, activePtsByMap[zone.mapID], playerLvl, pMap, pCont, pInst, pwx, pwy)
            if entry then
                scored[#scored + 1] = entry
                byMap[entry.mapID] = entry
            end
        end
        if yieldFn and (idx % 2 == 0) then
            local tNow = debugprofilestop and debugprofilestop() or sliceT0
            if (tNow - sliceT0) >= 2.2 then
                yieldFn()
                sliceT0 = debugprofilestop and debugprofilestop() or 0
            end
        end
    end

    table.sort(scored, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        if a.score ~= b.score then return a.score > b.score end
        if a.ready ~= b.ready then return a.ready > b.ready end
        if (a.availNow or 0) ~= (b.availNow or 0) then return (a.availNow or 0) > (b.availNow or 0) end
        return (a.name or "") < (b.name or "")
    end)

    Orch.byMap = byMap
    local activeMapID = (WF.Router and WF.Router.activeMapID) or pMap
    local contFilter = Orch.GetContinents()

    local blocks = ComputeContinentBlocks(scored, playerLvl)
    Orch.blocks = blocks

    if contFilter == "both" then
        Orch.allScored = scored
    else
        local filtered = {}
        for i = 1, #scored do
            if IsContinentAllowed(scored[i].continent, contFilter) then
                filtered[#filtered + 1] = scored[i]
            end
        end
        Orch.allScored = filtered
    end

    Orch.roadmap = BuildTimeline(scored, activeMapID, blocks, pCont, contFilter)

    if lastTurnInAt > 0 and (now - lastTurnInAt) < 2.8 then
        WF.Emit("ORCH_UPDATED", Orch.lastTransition)
        return Orch.roadmap
    end

    local advice = EvaluateCrossContAdvice(scored, activeMapID, blocks, contFilter, playerLvl)
    if WF.Log then
        local cur = Orch.byMap[activeMapID]
        Orch._lastDiag = string.format(
            "v2 cont=%s map=%s(on=%s c=%s t=%s r=%s a=%s s=%s tier=%s) adv=%s",
            tostring(contFilter), tostring(activeMapID),
            tostring(cur and cur.availNow), tostring(cur and cur.comfyAvail),
            tostring(cur and cur.toughAvail), tostring(cur and cur.ready),
            tostring(cur and cur.active), tostring(cur and cur.score),
            tostring(cur and cur.tier),
            tostring(advice and advice.target and advice.target.name or "nil")
        )
        WF.Log("ORCH", Orch._lastDiag)
    end

    if advice then
        local prevAdv = Orch.pendingAdvice
        Orch.pendingAdvice = advice
        Orch.suggestion = advice
        if (not prevAdv) or prevAdv.target.mapID ~= advice.target.mapID or prevAdv.playerLvl ~= advice.playerLvl then
            WF.Emit("ORCH_CROSS_ADVICE", advice)
        end
        WF.Emit("ORCH_UPDATED", Orch.lastTransition)
        return Orch.roadmap
    elseif Orch.pendingAdvice then
        Orch.pendingAdvice = nil
        if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then
            WF.OrchestratorPopup.Hide()
        end
    end

    local tr = EvaluateTransition(scored, activeMapID, blocks, pCont, contFilter)
    Orch.suggestion = tr
    Orch.windingDown = (not tr) and ComputeWindingDown(scored, activeMapID, blocks, pCont, contFilter) or nil
    if tr and tr.target and tr.target.mapID and tr.target.mapID ~= activeMapID
        and not (InCombatLockdown and InCombatLockdown()) then
        Orch.lastTransition = {
            fromMap      = tr.fromMap,
            fromName     = tr.fromName,
            target       = tr.target,
            reason       = tr.reason,
            blockSummary = tr.blockSummary,
            at           = now,
        }
        ApplyZoneSwitch(tr.target.mapID, true)
        WF.Print(string.format(
            WF.L("Wayfinder -> |cFFFFE04A%s|r (%s)", "Wayfinder -> |cFFFFE04A%s|r (%s)"),
            tr.target.name or "?", tr.target.travelLabel or ""
        ))
        Orch.roadmap = BuildTimeline(scored, tr.target.mapID, blocks, pCont, contFilter)
        Orch.suggestion = nil
        Orch.windingDown = ComputeWindingDown(scored, tr.target.mapID, blocks, pCont, contFilter)
        WF.Emit("ORCH_TRANSITION", Orch.lastTransition)
    end

    WF.Emit("ORCH_UPDATED", Orch.lastTransition)
    return Orch.roadmap
end

function Orch.GetRoadmap() return Orch.roadmap end
function Orch.GetZoneEvalMap() return Orch.byMap end
function Orch.GetContinentBlock(cKey) return (cKey and Orch.blocks and Orch.blocks[cKey]) or nil end
function Orch.GetLastTransition() return Orch.lastTransition end
function Orch.GetWindingDown() return Orch.windingDown end

function Orch.GetDiagString()
    Orch.Recalculate(true)
    return Orch._lastDiag or "no data"
end

function Orch.JumpToZone(mapID, abandonFromMapID)
    if not mapID then return false end
    if abandonFromMapID and abandonFromMapID ~= mapID and WF.Auto and WF.Auto.AbandonIncompleteQuestsInMap then
        local abandoned, keptReady = WF.Auto.AbandonIncompleteQuestsInMap(abandonFromMapID)
        local fromName = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(abandonFromMapID)) or tostring(abandonFromMapID)
        if abandoned > 0 then
            local keptNote = (keptReady > 0)
                and string.format(WF.L(" (kept %d ready turn-in(s))", " (se conservan %d lista(s) para entregar)"), keptReady)
                or ""
            WF.Print(string.format(
                WF.L("Cleaned %d unfinished quest(s) from |cFFFFFFFF%s|r%s.",
                     "Limpiadas %d misión(es) sin terminar de |cFFFFFFFF%s|r%s."),
                abandoned, fromName, keptNote
            ))
        end
    end
    if WF.char then WF.char.orchPinnedMap = mapID end
    if WF.Services and WF.Services.DismissAllCityTurnIns and WF.Data and WF.Data.CITY_MAPS then
        local pMap = WF.Engine and WF.Engine.GetPlayerPosition and WF.Engine.GetPlayerPosition() or nil
        if pMap and WF.Data.CITY_MAPS[pMap] then
            WF.Services.DismissAllCityTurnIns(pMap)
        end
    end
    Orch.suggestion = nil
    ApplyZoneSwitch(mapID, false)
    Orch.Recalculate(true)
    return true
end

function Orch.UndoLastTransition()
    local tr = Orch.lastTransition
    local prevMap = tr and tr.fromMap
    if not prevMap then return false end
    if WF.char then WF.char.orchPinnedMap = prevMap end
    Orch.lastTransition = nil
    Orch.suggestion = nil
    ApplyZoneSwitch(prevMap, true)
    WF.Print(string.format(
        WF.L("Wayfinder pinned |cFFFFFFFF%s|r until you finish it.",
             "Wayfinder fijó |cFFFFFFFF%s|r hasta que la termines."),
        (tr and tr.fromName) or tostring(prevMap)
    ))
    Orch.Recalculate(true)
    return true
end

function Orch.AcceptCrossAdvice()
    local adv = Orch.pendingAdvice
    if not (adv and adv.target and adv.target.mapID) then return false end
    Orch.pendingAdvice = nil
    Orch.suggestion = nil
    if WF.db then WF.db.orchestratorContinents = "both" end
    if WF.char then WF.char.orchCrossContDeclined = nil end
    Orch.lastTransition = {
        fromMap      = adv.fromMap,
        fromName     = adv.fromName,
        target       = adv.target,
        reason       = adv.reason,
        blockSummary = adv.blockSummary,
        at           = (GetTime and GetTime()) or 0,
    }
    ApplyZoneSwitch(adv.target.mapID, true)
    WF.Print(string.format(
        WF.L("Wayfinder enabled both continents -> |cFFFFE04A%s|r (%s)",
             "Wayfinder activó ambos continentes -> |cFFFFE04A%s|r (%s)"),
        adv.target.name or "?", adv.target.travelLabel or ""
    ))
    Orch.Recalculate(true)
    WF.Emit("ORCH_TRANSITION", Orch.lastTransition)
    return true
end

function Orch.DeclineCrossAdvice()
    local adv = Orch.pendingAdvice
    if not adv then return false end
    Orch.pendingAdvice = nil
    Orch.suggestion = nil
    if WF.char then
        WF.char.orchCrossContDeclined = {
            cont  = adv.targetCont,
            level = adv.playerLvl or ((UnitLevel and UnitLevel("player")) or 1),
        }
    end
    WF.Print(string.format(
        WF.L("Staying on this continent (won't suggest %s again until next level).",
             "Seguimos en este continente (no volveré a sugerir %s hasta que subas de nivel)."),
        adv.targetContNm or adv.targetCont or ""
    ))
    Orch.Recalculate(true)
    return true
end

function Orch.UnpinCurrentZone()
    if WF.char then WF.char.orchPinnedMap = nil end
    Orch.Recalculate(true)
end

function Orch.SetEnabled(on, opts)
    if not WF.db then return end
    opts = opts or {}
    local enable = on and true or false
    WF.db.orchestrator = enable
    if enable then
        WF.db.guideMode = "auto"
        if (not opts.preservePin) and WF.char then
            WF.char.orchPinnedMap = nil
        end
        if not opts.skipRebuild then
            if WF.Router and WF.Router.ResetDecisionState then WF.Router.ResetDecisionState() end
            if WF.Router and WF.Router.Rebuild then WF.Router.Rebuild() end
            Orch.Recalculate(true)
        end
    else
        Orch.ClearTransientState()
        WF.Emit("ORCH_UPDATED", nil)
    end
end

function Orch.SetContinents(contId)
    if not WF.db then return end
    if contId ~= "both" and contId ~= "ek" and contId ~= "kal" then return end
    WF.db.orchestratorContinents = contId
    Orch.pendingAdvice = nil
    if WF.char then
        WF.char.orchCrossContDeclined = nil
        WF.char.orchPinnedMap = nil
    end
    Orch.Recalculate(true)
end

Orch._test = {
    AnalyzeZoneGeometry     = AnalyzeZoneHub,
    AnalyzeZoneHub          = AnalyzeZoneHub,
    EvaluateSingleZone      = EvaluateSingleZone,
    ClassifyVerdict         = ClassifyVerdict,
    EvaluateTransition      = EvaluateTransition,
    ComputeWindingDown      = ComputeWindingDown,
    EvaluateCrossContAdvice = EvaluateCrossContAdvice,
    BuildTimeline           = BuildTimeline,
    ComputeContinentBlocks  = ComputeContinentBlocks,
}

local firstOrchDone = false
local orchDeferPending = false
local orchSliceCo = nil
local orchSliceT0 = 0
local orchSliceFrame = CreateFrame and CreateFrame("Frame") or nil
if orchSliceFrame then
    orchSliceFrame:Hide()
    orchSliceFrame:SetScript("OnUpdate", function()
        if not orchSliceCo then
            orchSliceFrame:Hide()
            return
        end
        local ok, err = coroutine.resume(orchSliceCo)
        if (not ok) or coroutine.status(orchSliceCo) == "dead" then
            orchSliceCo = nil
            orchSliceFrame:Hide()
            if (not ok) and WF.Log then
                WF.Log("ORCH", "slice_err=" .. tostring(err))
            end
            if not firstOrchDone then
                firstOrchDone = true
                if WF.PerfMark then
                    WF.PerfMark("FIRST_ORCH_DONE", (debugprofilestop and debugprofilestop() - orchSliceT0) or 0)
                end
            end
        end
    end)
end

function Orch.Recalculate(force)
    orchSliceCo = nil
    if orchSliceFrame then orchSliceFrame:Hide() end
    return RunRecalculate(force, nil)
end

local function StartSlicedOrch(force)
    if not (WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled()) then return end
    if orchSliceFrame and coroutine and coroutine.create then
        orchSliceT0 = debugprofilestop and debugprofilestop() or 0
        orchSliceCo = coroutine.create(function()
            RunRecalculate(force, coroutine.yield)
        end)
        orchSliceFrame:Show()
    else
        local t0 = debugprofilestop and debugprofilestop() or 0
        Orch.Recalculate(force)
        if not firstOrchDone then
            firstOrchDone = true
            if WF.PerfMark then
                WF.PerfMark("FIRST_ORCH_DONE", (debugprofilestop and debugprofilestop() - t0) or 0)
            end
        end
    end
end

local function ScheduleOrchRecalc(force, delay)
    if delay and delay > 0 and C_Timer and C_Timer.After then
        if orchDeferPending then return end
        orchDeferPending = true
        C_Timer.After(delay, function()
            orchDeferPending = false
            StartSlicedOrch(force)
        end)
    else
        StartSlicedOrch(force)
    end
end

WF.On("INDEX_READY", function()
    -- Defer the full 43-zone Orchestrator scan by 0.6s so Router.Rebuild() + minimap chevrons
    -- appear immediately with zero main-thread freeze (and avoid running twice from ROUTE_UPDATED!).
    if Orch.IsEnabled() then
        ScheduleOrchRecalc(true, 0.6)
    end
end)

WF.On("OPTIONS_CHANGED", function()
    if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then Orch.Recalculate(true) end
end)

WF.On("ROUTE_UPDATED", function(meta)
    if meta and meta.proximity then return end
    if not (WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled()) then return end
    if not firstOrchDone then
        ScheduleOrchRecalc(true, 0.6)
        return
    end
    -- Defer 43-zone Orchestrator scan off the Router.Rebuild frame so both never stack into a single-frame freeze
    ScheduleOrchRecalc(false, 0.35)
end)

WF.On("ZONE_CHANGED", function()
    if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then ScheduleOrchRecalc(false, 0.25) end
end)

local macroEv = CreateFrame and CreateFrame("Frame") or nil
if macroEv and macroEv.RegisterEvent then
    macroEv:RegisterEvent("PLAYER_LEVEL_UP")
    macroEv:RegisterEvent("QUEST_TURNED_IN")
    macroEv:SetScript("OnEvent", function(_, event)
        if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then
            if event == "QUEST_TURNED_IN" then
                lastTurnInAt = (GetTime and GetTime()) or 0
                ScheduleOrchRecalc(true, 3.0)
            else
                ScheduleOrchRecalc(true, 0.6)
            end
        end
    end)
end
