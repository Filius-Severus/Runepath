-- =============================================================================
-- Runepath // Orchestrator (Pure Autopilot Cross-Zone Director)
-- Always-AUTO leveling director with a single tuned Balanced pace:
--   * Zero configuration except continents: Both | EK Only | Kalimdor Only
--   * Evaluates every zone's real profitability (weighted XP, hub density,
--     chains, ready turn-ins, level fit, and flight/boat travel cost)
--   * Continent Stay-Value ("Bloque de Continente"): never crosses continents
--     on a boat for a single lone zone while the current continent still has
--     good work available
--   * Automatically transitions to the next optimal stop when a zone is
--     depleted and fires a sleek non-blocking toast with 1-click "Stay here"
--   * Recalculates ONLY on macro events, never per frame or while walking
-- =============================================================================

local _, WF = ...

local Orch = {}
WF.Orchestrator = Orch

Orch.roadmap        = {}  -- ordered journey stops (up to 4: Now -> Next -> Later)
Orch.allScored      = {}  -- all allowed scored zones sorted by profitability
Orch.byMap          = {}  -- [mapID] = enriched entry
Orch.blocks         = {}  -- [continentKey] = { goodZones, effectiveTotal, topNames, blockReady }
Orch.suggestion     = nil -- latest transition candidate (nil when optimal)
Orch.lastTransition = nil -- last automatic jump info (for toast + 1-click undo)
Orch.lastCalcAt     = 0
local lastTurnInAt  = -100 -- grace window so handing in a quest never jumps away before follow-up chains unlock

-- Single tuned Balanced profile (always used — zero pace toggles to confuse users)
local PACE = {
    id           = "balanced",
    en           = "Balanced",
    es           = "Equilibrado",
    maxLeftover  = 4,     -- zone counts as depleted at <= 4 scattered leftover quests
    hardLeftover = 2,     -- always depleted even if clustered at <= 2
    spreadYd     = 800,   -- avg centroid spread above which leftovers feel scattered
    ratio        = 1.50,  -- target must score >= 1.50x current zone (avoids nervous hopping)
    minDiff      = 155,   -- balanced gap: leaves dead/dry zones cleanly, stays in rich ones
    travelMult   = 1.00,
}
Orch.PACE = PACE

local YARDS_PER_PCT = 40

function Orch.IsEnabled()
    return (not WF.db) or (WF.db.orchestrator ~= false)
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

local function AnalyzeZoneGeometry(ev, activeMapPoints, mapID)
    local xs, ys = {}, {}
    local ptMaps = {}
    local n = 0
    local hasChain = (ev.availChain or 0) > 0

    if ev.reachable then
        for _, entry in pairs(ev.reachable) do
            local pt = entry.startPt or entry.finishPt
            if pt and pt.x and pt.y then
                n = n + 1
                xs[n] = pt.x
                ys[n] = pt.y
                ptMaps[n] = pt.mapID or mapID
            end
        end
    end
    if activeMapPoints then
        for i = 1, #activeMapPoints do
            local pt = activeMapPoints[i]
            if pt and pt.x and pt.y then
                n = n + 1
                xs[n] = pt.x
                ys[n] = pt.y
                ptMaps[n] = pt.mapID or mapID
            end
        end
    end

    if n == 0 then
        return 0.85, 0, 50, 50, hasChain, nil, nil, nil
    end

    local sumX, sumY = 0, 0
    for i = 1, n do
        sumX = sumX + xs[i]
        sumY = sumY + ys[i]
    end
    local cx, cy = sumX / n, sumY / n

    -- True world-yard centroid & spread via MapToWorld (eliminates map-scale distortion!)
    local cInst, cwx, cwy = nil, nil, nil
    local wxs, wys, wn = {}, {}, 0
    local canWorld = (WF.Nav and WF.Nav.MapToWorld) and true or false
    if canWorld then
        local instCount = {}
        local rawInst, rawWX, rawWY = {}, {}, {}
        local bestInst, bestCount = nil, 0
        for i = 1, n do
            local m = ptMaps[i]
            if m then
                local inst, wx, wy = WF.Nav.MapToWorld(m, xs[i], ys[i])
                if inst and wx and wy then
                    rawInst[i], rawWX[i], rawWY[i] = inst, wx, wy
                    local cnt = (instCount[inst] or 0) + 1
                    instCount[inst] = cnt
                    if cnt > bestCount then
                        bestCount = cnt
                        bestInst = inst
                    end
                end
            end
        end
        if bestInst and bestCount >= 1 then
            local swx, swy = 0, 0
            for i = 1, n do
                if rawInst[i] == bestInst then
                    wn = wn + 1
                    wxs[wn] = rawWX[i]
                    wys[wn] = rawWY[i]
                    swx = swx + rawWX[i]
                    swy = swy + rawWY[i]
                end
            end
            cInst = bestInst
            cwx = swx / wn
            cwy = swy / wn
        end
    end

    if n == 1 then
        return 0.72, 0, cx, cy, hasChain, cInst, cwx, cwy
    end

    local sumDist = 0
    local nearHub = 0
    local denom = n
    if wn >= 2 and cwx and cwy then
        denom = wn
        for i = 1, wn do
            local dx = wxs[i] - cwx
            local dy = wys[i] - cwy
            local d = math.sqrt(dx * dx + dy * dy)
            sumDist = sumDist + d
            if d <= 520 then
                nearHub = nearHub + 1
            end
        end
    else
        for i = 1, n do
            local dx = (xs[i] - cx) * YARDS_PER_PCT
            local dy = (ys[i] - cy) * YARDS_PER_PCT
            local d = math.sqrt(dx * dx + dy * dy)
            sumDist = sumDist + d
            if d <= 520 then
                nearHub = nearHub + 1
            end
        end
    end
    local avgSpread = sumDist / denom
    local hubFrac = nearHub / denom

    local density = 1.0
    if avgSpread <= 360 then
        density = 1.26
    elseif avgSpread <= 600 then
        density = 1.12
    elseif avgSpread <= 900 then
        density = 0.96
    elseif avgSpread <= 1250 then
        density = 0.76
    else
        density = 0.60
    end
    if denom >= 6 and hubFrac >= 0.65 then
        density = math.min(1.30, density + 0.08)
    elseif denom <= 4 and avgSpread >= 850 then
        density = math.max(0.55, density - 0.14)
    end

    return density, math.floor(avgSpread + 0.5), cx, cy, hasChain, cInst, cwx, cwy
end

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

    local tMult = PACE.travelMult

    -- Network-aware travel cost using real Flight Masters (known + recorded flight times) and Boat/Zeppelin ports
    if pInst and pwx and pwy and zInst and zwx and zwy and WF.Services and WF.Services.EstimateTravelSeconds then
        local netSec, netMode, info = WF.Services.EstimateTravelSeconds(pInst, pwx, pwy, zInst, zwx, zwy)
        if netSec and netMode == "same" then
            local mins = math.max(0.5, math.min(10.0, netSec / 60))
            if distYd and distYd < 1200 then
                return 12 * tMult, math.floor(netSec + 0.5), "same", WF.L("Nearby", "Cerca")
            end
            local cost = math.min(135, (16 + mins * 14) * tMult)
            local eta
            if info and info.hasNearFP == false then
                cost = cost + 18 * tMult
                eta = string.format(WF.L("~%dm (no FP)", "~%dm (sin vuelo)"), math.floor(mins + 0.5))
            elseif info and info.usedFlight then
                eta = (mins < 1.2)
                    and WF.L("~1m flight", "~1m vuelo")
                    or  string.format(WF.L("~%dm flight", "~%dm vuelo"), math.floor(mins + 0.5))
            else
                eta = string.format(WF.L("~%dm ride", "~%dm ruta"), math.floor(mins + 0.5))
            end
            return cost, math.floor(netSec + 0.5), "same", eta
        elseif netSec and netMode == "cross" then
            local mins = math.max(1.5, math.min(12.0, netSec / 60))
            local cost = math.min(225, (45 + mins * 19) * tMult)
            local isZepp = info and info.portKind == "zeppelin"
            local eta = isZepp
                and string.format(WF.L("Zeppelin ~%dm", "Zepelín ~%dm"), math.floor(mins + 0.5))
                or  string.format(WF.L("Boat ~%dm", "Barco ~%dm"), math.floor(mins + 0.5))
            return cost, math.floor(netSec + 0.5), "cross", eta
        end
    end

    if sameCont then
        local d = distYd or 2400
        local mins = math.max(0.5, math.min(7.5, (d / 1600) + 0.6))
        local cost = (22 + mins * 26) * tMult
        local eta = (mins < 1.2)
            and WF.L("~1m flight", "~1m vuelo")
            or  string.format(WF.L("~%dm flight", "~%dm vuelo"), math.floor(mins + 0.5))
        if d < 1200 then
            eta = WF.L("Nearby", "Cerca")
            cost = 12 * tMult
        elseif pInst and WF.Services and WF.Services.HasSeenContinentFlights
            and WF.Services.HasSeenContinentFlights(pInst) and WF.Services.byKind and WF.Services.byKind["flight"]
            and WF.Nav and WF.Nav.MapToWorld then
            if zInst == pInst and zwx and zwy then
                local hasNearKnownFP = false
                local flights = WF.Services.byKind["flight"]
                for fi = 1, #flights do
                    local f = flights[fi]
                    if f.id and WF.Services.IsFlightKnown and WF.Services.IsFlightKnown(f.id, pInst) then
                        if not f.instID then
                            f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
                        end
                        if f.instID == pInst and f.wx and f.wy then
                            local fdSq = (f.wx - zwx) ^ 2 + (f.wy - zwy) ^ 2
                            if fdSq <= (1400 * 1400) then
                                hasNearKnownFP = true
                                break
                            end
                        end
                    end
                end
                if not hasNearKnownFP then
                    cost = cost + 25 * tMult
                    eta = string.format(WF.L("~%dm (no FP)", "~%dm (sin vuelo)"), math.floor(mins + 1.0))
                end
            end
        end
        return cost, math.floor(mins * 60 + 0.5), "same", eta
    else
        -- Cross-continent requires flight + boat/zeppelin + new flight master setup
        local mins = 5.5
        local cost = 245 * tMult
        return cost, math.floor(mins * 60 + 0.5), "cross", WF.L("Boat ~5m", "Barco ~5m")
    end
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
            local inBand = (e.minLevel <= maxBand) and (e.maxLevel >= minBand)
            -- Judge a zone's block value by its INTRINSIC score inside that continent (you only pay the boat ONCE
            -- per continent, NOT once per zone — subtracting 245 from every Kalimdor zone falsely hid Desolace/Feralas!).
            local intrinsicScore = (e.score or 0) + ((e.travelTier == "cross") and (e.travelCost or 0) or 0)
            local isGood = (e.verdict == "prime" or e.verdict == "good" or e.verdict == "ready")
                or (e.travelTier == "cross" and (e.effective or 0) >= 6 and intrinsicScore >= 220)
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
            if mId and entry then
                local pt = entry.finishPt or entry.startPt
                if pt and pt.x and pt.y then
                    local list = byMap[mId]
                    if not list then list = {}; byMap[mId] = list end
                    list[#list + 1] = pt
                end
            elseif mId and DB and DB.GetQuest then
                local q = DB.GetQuest(qId)
                local pt = q and q.finish and DB.ResolveEntityPoint and DB.ResolveEntityPoint(q.finish, mId)
                if pt and pt.x and pt.y then
                    local list = byMap[mId]
                    if not list then list = {}; byMap[mId] = list end
                    list[#list + 1] = pt
                end
            end
        end
    end
    return byMap
end

local function ClassifyVerdict(entry)
    local totalRem = entry.totalRem
    if entry.ready > 0 and (entry.ready >= 2 or totalRem <= 5) then
        return "ready", WF.L("Ready!", "Listas"), { 0.30, 0.94, 0.56 }
    end
    if entry.effective >= 10 and (entry.score >= 280 or (entry.travelTier == "here" and entry.score >= 220)) then
        return "prime", WF.L("Prime Zone", "Muy rentable"), { 0.96, 0.78, 0.30 }
    end
    if entry.score >= 170 and entry.effective >= 5.5 then
        return "good", WF.L("Good Pick", "Buena opción"), { 0.38, 0.88, 0.84 }
    end
    if entry.travelTier ~= "cross" and totalRem >= 1 and totalRem <= 6 and entry.score >= 70 then
        return "quick", WF.L("Quick Stop", "De paso"), { 0.68, 0.80, 0.96 }
    end
    if totalRem > 0 and (entry.travelTier == "cross" or entry.avgSpread >= 850 or entry.score < 70) then
        return "skip", WF.L("Skip / Low", "No compensa"), { 0.92, 0.44, 0.40 }
    end
    return "good", WF.L("Good Pick", "Buena opción"), { 0.38, 0.88, 0.84 }
end

local function EvaluateSingleZone(zone, ev, activePts, playerLvl, pMap, pCont, pInst, pwx, pwy)
    local active = ev.active or 0
    local ready  = ev.ready or 0
    local avail  = ev.avail or 0
    local orange = ev.orange or 0
    local yellow = ev.yellow or 0
    local green  = ev.green or 0
    local grey   = ev.grey or 0
    local chain  = ev.availChain or 0
    local totalRem = active + avail
    if totalRem <= 0 and zone.mapID ~= pMap then
        return nil
    end

    local density, avgSpread, cx, cy, hasChain, cInst, cwx, cwy = AnalyzeZoneGeometry(ev, activePts, zone.mapID)
    local travelCost, travelSec, travelTier, travelLabel = EstimateTravel(zone, cx, cy, pMap, pCont, pInst, pwx, pwy, cInst, cwx, cwy)

    local comfyAvail = ev.comfyAvail
    local toughAvail = ev.toughAvail
    local weightedAvail
    if comfyAvail ~= nil and toughAvail ~= nil then
        local comfyYellow = math.max(0, comfyAvail - green)
        weightedAvail = (comfyYellow * 1.15) + (green * 0.78) + (toughAvail * 0.35) + (grey * 0.15)
    else
        weightedAvail = (yellow * 1.15) + (orange * 1.05) + (green * 0.72) + (grey * 0.15)
    end
    -- Gently favor immediately open quests (availNow) over chained ones without crushing rich chain zones,
    -- and gently discount quests whose turn-in is on another map (extAvail).
    if avail > 0 then
        local openNow = ev.availNow or avail
        local openRatio = math.max(0, math.min(1, openNow / avail))
        local chainFactor = 0.78 + 0.22 * openRatio
        weightedAvail = weightedAvail * chainFactor
    end
    if ev.extAvail and ev.extAvail > 0 then
        weightedAvail = math.max(0, weightedAvail - ev.extAvail * 0.20)
    end
    local activeNotReady = math.max(0, active - ready)
    local effective = weightedAvail + (activeNotReady * 0.90) + (ready * 1.35)

    local minL = zone.minLevel or 1
    local maxL = zone.maxLevel or 60
    local levelFit = 0
    if ev.medianLevel and ev.medianLevel > 0 then
        -- Use real median level of available non-grey quests (immune to stray Lv 1 / Lv 60 zone outliers!)
        -- Comfortably accepts green quests down to -4 below player level before decaying.
        local delta = playerLvl - ev.medianLevel
        if delta >= -1 and delta <= 4 then
            levelFit = math.max(0, 42 - math.abs(delta - 1.0) * 7)
        elseif delta > 4 then
            levelFit = -math.min(90, (delta - 4) * 14)
        else
            levelFit = -math.min(140, (-delta - 1) * 26)
        end
    elseif playerLvl >= (minL - 1) and playerLvl <= (maxL + 1) then
        local mid = (minL + maxL) * 0.5
        levelFit = math.max(0, 40 - math.abs(playerLvl - mid) * 4)
    elseif playerLvl > (maxL + 1) then
        levelFit = -math.min(120, (playerLvl - maxL) * 16)
    else
        levelFit = -math.min(140, (minL - playerLvl) * 20)
    end
    -- If this zone only has tough (+2/+3) quests left right now, nudge Orchestrator toward a comfortable zone first
    if comfyAvail ~= nil and toughAvail ~= nil and comfyAvail == 0 and toughAvail > 0 then
        levelFit = levelFit - 95
    end

    -- Real XP weighting (defaults to 1.0 when DB XP is absent or in mocks)
    local xpRatio = (ev.xpRatio and ev.xpRatio > 0) and ev.xpRatio or 1.0
    local cappedAvail = math.min(weightedAvail * xpRatio, 26)
    -- Fresh-zone bonus: favor unstarted/open zones (e.g. 0/48, 4/46 with many quests open now)
    -- over half-cleared leftover zones (e.g. 43/89) so each move gives a long, satisfying stay!
    local totalQ = ev.total or 0
    local doneFrac = (totalQ > 0) and ((ev.done or 0) / totalQ) or 0
    local freshBonus = 0
    if (ev.availNow or 0) >= 6 and doneFrac < 0.35 then
        freshBonus = 45
    elseif (ev.availNow or 0) >= 4 and doneFrac < 0.50 then
        freshBonus = 20
    end
    -- Zone expiration / cadence tie-breaker: do lower-level comfortable zones BEFORE they turn grey,
    -- while slightly deferring higher-level zones that will still be yellow in a few levels.
    local expiryBonus = 0
    local expiringSoon = false
    if ev.medianLevel and ev.medianLevel > 0 then
        local delta = playerLvl - ev.medianLevel
        local comfyEnough = (comfyAvail == nil) or (comfyAvail >= 5)
        if comfyEnough and delta >= 2 and delta <= 4 then
            if delta == 2 then
                expiryBonus = 14
            elseif delta == 3 then
                expiryBonus = 28
                expiringSoon = true
            else
                expiryBonus = 34
                expiringSoon = true
            end
        elseif delta == -1 then
            expiryBonus = -12
        end
    end
    local rawValue = (cappedAvail * 34 * density)
        + (ready * 62)
        + (activeNotReady * 28)
        + (math.min(ev.availNow or 0, 8) * 6)
        + freshBonus
        + expiryBonus
    local score = math.max(0, math.floor((rawValue + levelFit - travelCost) + 0.5))

    local item = {
        mapID        = zone.mapID,
        name         = zone.name or (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(zone.mapID)) or ("Zone #" .. tostring(zone.mapID)),
        continent    = zone.continent,
        minLevel     = minL,
        maxLevel     = maxL,
        active       = active,
        activeLocal  = ev.activeLocal or math.max(0, active - ready),
        activeTough  = ev.activeTough or 0,
        ready        = ready,
        avail        = avail,
        availNow     = ev.availNow or avail,
        availChain   = chain,
        done         = ev.done or 0,
        total        = ev.total or 0,
        orange       = orange,
        yellow       = yellow,
        green        = green,
        grey         = grey,
        comfyAvail   = ev.comfyAvail,
        toughAvail   = ev.toughAvail,
        xpRatio      = math.floor(xpRatio * 100 + 0.5) / 100,
        estXpTotal   = ev.estXpTotal or 0,
        xpKnownCount = ev.xpKnownCount or 0,
        expiringSoon = expiringSoon,
        expiryBonus  = expiryBonus,
        totalRem    = totalRem,
        effective   = math.floor(effective * 10 + 0.5) / 10,
        density     = math.floor(density * 100 + 0.5) / 100,
        avgSpread   = avgSpread,
        hasChain    = hasChain or (chain >= 1),
        travelCost  = math.floor(travelCost + 0.5),
        travelSec   = travelSec,
        travelTier  = travelTier,
        travelLabel = travelLabel,
        score       = score,
        cx          = cx,
        cy          = cy,
        ev          = ev,
    }
    item.verdict, item.verdictLabel, item.verdictColor = ClassifyVerdict(item)
    return item
end

-- Build coherent 4-stop timeline: NOW -> NEXT -> LATER -> LATER
local function BuildTimeline(sorted, activeMapID, blocks, pCont, contFilter)
    local plan = {}
    local used = {}
    local curEntry = activeMapID and Orch.byMap[activeMapID] or nil

    -- Slot 1: always show current active zone when it still has work (gives clear context)
    if curEntry and curEntry.totalRem > 0 then
        plan[#plan + 1] = curEntry
        used[curEntry.mapID] = true
    end

    local homeCont = (curEntry and curEntry.continent) or pCont
    local homeBlock = (homeCont and blocks) and blocks[homeCont] or nil
    local homeHasWork = (homeBlock and (homeBlock.goodZones or 0) >= 1) or false

    -- Pass 1: fill remaining slots honoring continent filter & multi-zone stay-value gate
    for i = 1, #sorted do
        if #plan >= 4 then break end
        local e = sorted[i]
        if not used[e.mapID] and e.totalRem > 0 and e.verdict ~= "skip" and IsContinentAllowed(e.continent, contFilter) then
            local isCross = (e.travelTier == "cross")
            local otherBlock = (isCross and e.continent and blocks) and blocks[e.continent] or nil
            local crossAllowed = (not isCross) or (not homeHasWork) or (otherBlock and otherBlock.blockReady)
            if crossAllowed then
                plan[#plan + 1] = e
                used[e.mapID] = true
            end
        end
    end

    -- Pass 2 fallback: fill remaining slots with any allowed non-empty zone
    if #plan < 4 then
        for i = 1, #sorted do
            if #plan >= 4 then break end
            local e = sorted[i]
            if not used[e.mapID] and e.totalRem > 0 and IsContinentAllowed(e.continent, contFilter) then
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
            WF.L("No quests left here. Next stop: %s (%d total, %s).",
                 "No quedan misiones aquí. Siguiente parada: %s (%d total, %s)."),
            target.name, target.avail + target.active, target.travelLabel
        )
    end
    local rem = cur.totalRem or 0
    local isMostlyGrey = ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0 and (cur.grey or 0) > 0
    if isMostlyGrey then
        return string.format(
            WF.L("Only %d low-level grey quests left here. Moving to %s (%s).",
                 "Solo quedan %d grises aquí. Pasamos a %s (%s)."),
            rem, target.name, target.travelLabel
        )
    end
    if (cur.comfyAvail ~= nil) and cur.comfyAvail == 0 and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0) then
        return string.format(
            WF.L("Only +2/+3 tough quests left here. Moving to %s (%d comfortable, %s).",
                 "Solo quedan misiones +2/+3 aquí. Pasamos a %s (%d cómodas, %s)."),
            target.name, target.comfyAvail or target.avail or 0, target.travelLabel
        )
    end
    local spreadWord = (cur.avgSpread >= 750)
        and WF.L("scattered", "dispersas")
        or  WF.L("leftover", "sueltas")
    return string.format(
        WF.L("Only %d %s quests left here. Next stop: %s (%d total, %s).",
             "Solo quedan %d %s aquí. Siguiente: %s (%d total, %s)."),
        rem, spreadWord, target.name, target.avail + target.active, target.travelLabel
    )
end

local function EvaluateTransition(sorted, curMapID, blocks, pCont, contFilter)
    if not Orch.IsEnabled() then return nil end
    if WF.db and WF.db.routePaused then return nil end
    if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return nil
    end

    local activeZoneMap = (WF.Router and WF.Router.activeMapID) or curMapID
    if not activeZoneMap then return nil end

    -- Respect player's explicit "Stay here" pin until the zone is finished
    if WF.char and WF.char.orchPinnedMap == activeZoneMap then
        local pe = Orch.byMap[activeZoneMap]
        if pe and pe.totalRem > 0 then
            return nil
        else
            WF.char.orchPinnedMap = nil
        end
    end

    local cur = Orch.byMap[activeZoneMap]
    local homeCont = (cur and cur.continent) or pCont
    local homeBlock = (homeCont and blocks) and blocks[homeCont] or nil
    local homeHasWork = (homeBlock and (homeBlock.goodZones or 0) >= 1) or false

    local bestAlt = nil
    local crossBlockInfo = nil
    for i = 1, #sorted do
        local e = sorted[i]
        if e.mapID ~= activeZoneMap and e.totalRem > 0 and e.verdict ~= "skip" then
            if IsContinentAllowed(e.continent, contFilter) then
                local isCross = (e.travelTier == "cross")
                local otherBlock = (isCross and e.continent and blocks) and blocks[e.continent] or nil
                local crossAllowed = (not isCross) or (not homeHasWork) or (otherBlock and otherBlock.blockReady)
                if crossAllowed then
                    bestAlt = e
                    if isCross and otherBlock then crossBlockInfo = otherBlock end
                    break
                end
            end
        end
    end
    if not bestAlt then
        for i = 1, #sorted do
            local e = sorted[i]
            if e.mapID ~= activeZoneMap and e.totalRem > 0 and IsContinentAllowed(e.continent, contFilter) then
                bestAlt = e
                if e.travelTier == "cross" and e.continent and blocks then
                    crossBlockInfo = blocks[e.continent]
                end
                break
            end
        end
    end
    if not bestAlt then return nil end

    local shouldJump = false
    if (not cur) or cur.totalRem <= 0 then
        shouldJump = true
    elseif contFilter ~= "both" and cur.continent and not IsContinentAllowed(cur.continent, contFilter) then
        shouldJump = true
    elseif ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0
        and (cur.grey or 0) > 0
        and ((bestAlt.yellow or 0) + (bestAlt.orange or 0) + (bestAlt.ready or 0)) >= 5 then
        shouldJump = true
    elseif (cur.ready or 0) == 0
        and (cur.comfyAvail ~= nil) and cur.comfyAvail == 0
        and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0)
        and (bestAlt.comfyAvail or 0) >= 5 then
        shouldJump = true
    elseif (cur.ready or 0) == 0 and (cur.activeLocal or cur.active or 0) <= 2 then
        local rem = (cur.avail or 0) + (cur.activeLocal or cur.active or 0)
        local isDepleted = (rem <= PACE.hardLeftover)
            or (rem <= PACE.maxLeftover and cur.avgSpread >= PACE.spreadYd)
            or (rem <= PACE.maxLeftover and cur.score < 220)
            or ((cur.comfyAvail ~= nil) and cur.comfyAvail <= 2 and (bestAlt.comfyAvail or 0) >= 8 and (bestAlt.availNow or 0) >= 4)
        if isDepleted then
            local curScore = math.max(1, cur.score or 1)
            if bestAlt.score >= (curScore * PACE.ratio) and (bestAlt.score - curScore) >= PACE.minDiff then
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

-- Cross-continent advisor: ONLY when the player restricted Orchestrator to one continent,
-- their current zone is dry OR stuck on +2/+3 quests, the current continent has NO zone
-- with >= 5 comfortable quests, AND the other continent holds a real profitable block.
-- Clicking "No" persists { cont, level } in RunepathCharDB so it never nags until level-up!
local function EvaluateCrossContAdvice(sorted, curMapID, blocks, contFilter, playerLvl)
    if not Orch.IsEnabled() then return nil end
    if contFilter ~= "ek" and contFilter ~= "kal" then return nil end
    if WF.db and WF.db.routePaused then return nil end
    if WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive() then return nil end
    if (InCombatLockdown and InCombatLockdown()) then return nil end
    if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return nil
    end
    if IsInInstance and select(1, IsInInstance()) then return nil end
    if not curMapID then return nil end

    local cur = Orch.byMap[curMapID]
    local isDryOrTough = false
    if (not cur) or (cur.totalRem or 0) <= 0 then
        isDryOrTough = true
    elseif (cur.ready or 0) == 0 then
        local isMostlyGrey = ((cur.yellow or 0) + (cur.orange or 0) + (cur.active or 0)) == 0 and (cur.grey or 0) > 0
        local isStuckTough = (cur.comfyAvail ~= nil) and cur.comfyAvail == 0
            and ((cur.toughAvail or 0) > 0 or (cur.activeTough or 0) > 0)
        local locAct = cur.activeLocal or cur.active or 0
        local isDepleted = locAct <= 2 and ((cur.avail or 0) + locAct) <= PACE.maxLeftover
        if isMostlyGrey or isStuckTough or isDepleted then
            isDryOrTough = true
        end
    end
    if not isDryOrTough then return nil end

    -- If ANY other zone in the allowed continent still has >= 5 comfortable quests, stay silent!
    for i = 1, #sorted do
        local e = sorted[i]
        if e.mapID ~= curMapID and IsContinentAllowed(e.continent, contFilter)
            and e.verdict ~= "skip" and (e.comfyAvail or 0) >= 5 then
            return nil
        end
    end

    -- Find the best comfortable zone on the OTHER continent
    local target = nil
    for i = 1, #sorted do
        local e = sorted[i]
        if e.continent and not IsContinentAllowed(e.continent, contFilter)
            and e.totalRem > 0 and e.verdict ~= "skip" and (e.comfyAvail or 0) >= 5 then
            target = e
            break
        end
    end
    if not target then return nil end

    -- Respect persistent per-character decline for this continent + player level
    local declined = WF.char and WF.char.orchCrossContDeclined
    if declined and declined.cont == target.continent and declined.level == playerLvl then
        return nil
    end

    local block = blocks and blocks[target.continent]
    if not block or ((block.goodZones or 0) < 2 and (target.comfyAvail or 0) < 12) then
        return nil
    end
    local curScore = (cur and cur.score) or 0
    if (target.score or 0) <= (curScore + 60) then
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

function Orch.Recalculate(force)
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
    local scored = {}
    local byMap = {}

    for _, zone in ipairs(WF.ZoneIndex.zoneList) do
        local ev = WF.Engine.EvaluateZone(zone, playerLvl, mode, elites, escorts)
        if ev then
            local entry = EvaluateSingleZone(zone, ev, activePtsByMap[zone.mapID], playerLvl, pMap, pCont, pInst, pwx, pwy)
            if entry then
                scored[#scored + 1] = entry
                byMap[entry.mapID] = entry
            end
        end
    end

    table.sort(scored, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        if a.ready ~= b.ready then return a.ready > b.ready end
        if a.avail ~= b.avail then return a.avail > b.avail end
        return (a.name or "") < (b.name or "")
    end)

    Orch.byMap = byMap
    local activeMapID = (WF.Router and WF.Router.activeMapID) or pMap
    local contFilter = Orch.GetContinents()

    local blocks = ComputeContinentBlocks(scored, playerLvl)
    Orch.blocks = blocks

    local filtered = {}
    if contFilter == "both" then
        filtered = scored
    else
        for i = 1, #scored do
            local e = scored[i]
            if IsContinentAllowed(e.continent, contFilter) then
                filtered[#filtered + 1] = e
            end
        end
    end
    Orch.allScored = filtered

    Orch.roadmap = BuildTimeline(scored, activeMapID, blocks, pCont, contFilter)

    -- Turn-in grace period (2.8 s) so completing a hub quest never jumps zones before follow-up chains appear
    local inTurnInGrace = (lastTurnInAt > 0 and (now - lastTurnInAt) < 2.8)
    if inTurnInGrace then
        WF.Emit("ORCH_UPDATED", Orch.lastTransition)
        return Orch.roadmap
    end

    -- Check cross-continent advisor FIRST when player restricted Orchestrator to one continent
    local advice = EvaluateCrossContAdvice(scored, activeMapID, blocks, contFilter, playerLvl)
    if WF.Log then
        local cur = Orch.byMap[activeMapID]
        local bEK = blocks and blocks["EK"]
        local bKAL = blocks and blocks["KAL"]
        local topEK, topKAL = nil, nil
        for i = 1, #scored do
            local e = scored[i]
            if e.mapID ~= activeMapID then
                if not topEK and e.continent == "EK" then topEK = e end
                if not topKAL and e.continent == "KAL" then topKAL = e end
                if topEK and topKAL then break end
            end
        end
        local dec = WF.char and WF.char.orchCrossContDeclined
        Orch._lastDiag = string.format(
            "cont=%s map=%s(c=%s t=%s r=%s a=%s g=%s s=%s) topEK=%s(c=%s s=%s) topKAL=%s(c=%s s=%s gZ=%s) adv=%s dec=%s",
            tostring(contFilter), tostring(activeMapID),
            tostring(cur and cur.comfyAvail), tostring(cur and cur.toughAvail),
            tostring(cur and cur.ready), tostring(cur and cur.active),
            tostring(cur and cur.grey), tostring(cur and cur.score),
            tostring(topEK and topEK.name or "-"), tostring(topEK and topEK.comfyAvail), tostring(topEK and topEK.score),
            tostring(topKAL and topKAL.name or "-"), tostring(topKAL and topKAL.comfyAvail), tostring(topKAL and topKAL.score),
            tostring(bKAL and bKAL.goodZones or (bEK and bEK.goodZones)),
            tostring(advice and advice.target and advice.target.name or "nil"),
            dec and (tostring(dec.cont) .. "@" .. tostring(dec.level)) or "nil"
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

    -- Pure autopilot: transition immediately (never blocks with a modal popup!)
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
            WF.L("Orchestrator -> |cFFFFE04A%s|r (%s)", "Orchestrator -> |cFFFFE04A%s|r (%s)"),
            tr.target.name or "?", tr.target.travelLabel or ""
        ))
        -- Rebuild timeline so slot #1 immediately shows the new active stop
        Orch.roadmap = BuildTimeline(scored, tr.target.mapID, blocks, pCont, contFilter)
        Orch.suggestion = nil
        WF.Emit("ORCH_TRANSITION", Orch.lastTransition)
    end

    WF.Emit("ORCH_UPDATED", Orch.lastTransition)
    return Orch.roadmap
end

function Orch.GetRoadmap()
    return Orch.roadmap
end

function Orch.GetZoneEvalMap()
    return Orch.byMap
end

function Orch.GetContinentBlock(cKey)
    return (cKey and Orch.blocks and Orch.blocks[cKey]) or nil
end

function Orch.GetLastTransition()
    return Orch.lastTransition
end

function Orch.GetDiagString()
    Orch.Recalculate(true)
    return Orch._lastDiag or "no data"
end

-- 1-click Undo from the transition toast: go back to previous zone & pin it until finished
function Orch.UndoLastTransition()
    local tr = Orch.lastTransition
    local prevMap = tr and tr.fromMap
    if not prevMap then return false end
    if WF.char then
        WF.char.orchPinnedMap = prevMap
    end
    Orch.lastTransition = nil
    Orch.suggestion = nil
    ApplyZoneSwitch(prevMap, true)
    WF.Print(string.format(
        WF.L("Orchestrator pinned |cFFFFFFFF%s|r until you finish it.",
             "Orchestrator fijó |cFFFFFFFF%s|r hasta que la termines."),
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
    if WF.db then
        WF.db.orchestratorContinents = "both"
    end
    if WF.char then
        WF.char.orchCrossContDeclined = nil
    end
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
        WF.L("Orchestrator enabled both continents -> |cFFFFE04A%s|r (%s)",
             "Orchestrator activó ambos continentes -> |cFFFFE04A%s|r (%s)"),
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
    if WF.char then
        WF.char.orchPinnedMap = nil
    end
    Orch.Recalculate(true)
end

-- Enabling Orchestrator forces AUTO mode (never Manual!)
function Orch.SetEnabled(on)
    if not WF.db then return end
    local enable = on and true or false
    WF.db.orchestrator = enable
    if enable then
        WF.db.guideMode = "auto"
        if WF.char then
            WF.char.orchPinnedMap = nil
        end
        if WF.Router and WF.Router.ResetDecisionState then
            WF.Router.ResetDecisionState()
        end
        if WF.Router and WF.Router.Rebuild then
            WF.Router.Rebuild()
        end
        Orch.Recalculate(true)
    else
        Orch.suggestion = nil
        Orch.lastTransition = nil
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

-- Pure helpers exposed for automated LuaJIT verification
Orch._test = {
    AnalyzeZoneGeometry     = AnalyzeZoneGeometry,
    EvaluateSingleZone      = EvaluateSingleZone,
    ClassifyVerdict         = ClassifyVerdict,
    EvaluateTransition      = EvaluateTransition,
    EvaluateCrossContAdvice = EvaluateCrossContAdvice,
    BuildTimeline           = BuildTimeline,
    ComputeContinentBlocks  = ComputeContinentBlocks,
}

-- Macro-event listeners ONLY (zero per-frame overhead, zero movement recalculation!)
WF.On("INDEX_READY", function()
    if Orch.IsEnabled() then Orch.Recalculate(true) end
end)

WF.On("OPTIONS_CHANGED", function()
    if WF.ZoneIndex and WF.ZoneIndex.ready then
        Orch.Recalculate(true)
    end
end)

WF.On("ROUTE_UPDATED", function()
    if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then
        Orch.Recalculate(false)
    end
end)

WF.On("ZONE_CHANGED", function()
    if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then
        Orch.Recalculate(false)
    end
end)

local macroEv = CreateFrame and CreateFrame("Frame") or nil
if macroEv and macroEv.RegisterEvent then
    macroEv:RegisterEvent("PLAYER_LEVEL_UP")
    macroEv:RegisterEvent("QUEST_TURNED_IN")
    macroEv:SetScript("OnEvent", function(_, event)
        if WF.ZoneIndex and WF.ZoneIndex.ready and Orch.IsEnabled() then
            if event == "QUEST_TURNED_IN" then
                lastTurnInAt = (GetTime and GetTime()) or 0
                if C_Timer and C_Timer.After then
                    C_Timer.After(3.0, function() Orch.Recalculate(true) end)
                else
                    Orch.Recalculate(true)
                end
            elseif C_Timer and C_Timer.After then
                C_Timer.After(0.6, function() Orch.Recalculate(true) end)
            else
                Orch.Recalculate(true)
            end
        end
    end)
end
