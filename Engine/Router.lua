-- =============================================================================
-- Runepath // Router (Dynamic In-Site Zone Planner)
-- Builds an optimal, zero-cross-zone route for the active map in real time:
--   1. Ready turn-ins & nearby "While you're here" opportunities
--   2. Hub quest pickups (grouped by nearest town/camp)
--   3. Field objectives ordered by nearest-neighbor proximity (safe-level mobs)
--   4. Live WoW API fallback for any brand-new quest not yet in DB
-- =============================================================================

local _, WF = ...

local Router = {}
WF.Router = Router

Router.activeMapID = nil
Router.steps       = {}  -- ordered list of live step objects
Router.nearby      = {}  -- "While you're here" steps within hereRadius
Router.coLocated   = {}  -- other active objective quests right here in player's current area
Router.zoneEval    = nil -- latest Engine.EvaluateZone result for activeMapID
Router.rankedZones = {}  -- cached ranked list for Map Radar

-- Track live quest objective progress so Runepath instantly follows what the player/party is doing right now
local prevObjProgress     = {} -- [questID] = "2/8|0/4"
local lastProgressQuestID = nil
local lastProgressAt      = 0

function Router.SetLiveFocusQuest(qId)
    if not qId then return end
    local now = GetTime and GetTime() or 0
    local changed = (lastProgressQuestID ~= qId)
    lastProgressQuestID = qId
    lastProgressAt = now
    local top = Router.steps and Router.steps[1]
    if changed or not (top and top.questID == qId and top.kind == "objective") then
        Router.Rebuild()
    end
end

local function RefreshLiveProgressTracker()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    local now = GetTime and GetTime() or 0
    local seen = {}
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
            local qId = info.questID
            seen[qId] = true
            local objs = WF.Data and WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(qId)
            if type(objs) == "table" and #objs > 0 then
                local parts = {}
                for j = 1, #objs do
                    parts[j] = tostring(objs[j].text or "") .. (objs[j].finished and ":1" or ":0")
                end
                local sig = table.concat(parts, "|")
                local prev = prevObjProgress[qId]
                if prev ~= nil and prev ~= sig then
                    lastProgressQuestID = qId
                    lastProgressAt = now
                end
                prevObjProgress[qId] = sig
            end
        end
    end
    for qId in pairs(prevObjProgress) do
        if not seen[qId] then
            prevObjProgress[qId] = nil
            if lastProgressQuestID == qId then lastProgressQuestID = nil end
        end
    end
end

-- Async 3D real walking-distance cache (powered by Runepath_Nav FindMany)
local walkCostKey = nil
local walkCostMap = {}
local walkCostInFlightKey = nil

function Router.InvalidateWalkCache()
    walkCostKey = nil
    walkCostInFlightKey = nil
    wipe(walkCostMap)
    if WF.PathEngine and WF.PathEngine.CancelBatch then
        WF.PathEngine.CancelBatch()
    end
end

-- Clear transient hysteresis/decision bias when the player explicitly switches mode (Auto <-> Manual)
-- so every mode toggle always produces the exact same deterministic route!
function Router.ResetDecisionState()
    Router.InvalidateWalkCache()
    wipe(Router.steps)
    wipe(Router.nearby)
    wipe(Router.coLocated)
    lastProgressQuestID = nil
    lastProgressAt = 0
end

-- Build a live Shopping List for active AND upcoming zone passive-gather quests (AH / Craft / Vendor items)
function Router.GetShoppingList()
    local out = {}
    local DB = WF.Data
    if not DB then return out end

    local activeMap = Router.activeMapID
    local pMap = WF.Engine and WF.Engine.GetPlayerPosition and WF.Engine.GetPlayerPosition() or activeMap
    local pCont = (pMap and DB.GetContinentKey) and DB.GetContinentKey(pMap) or nil
    local pFac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local pFacCode = (pFac == "Horde") and "H" or "A"
    local GetItemCountFn = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    local GetItemNameFn = (C_Item and C_Item.GetItemNameByID) or _G.GetItemInfo
    local GetInfoInstantFn = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    local GetItemInfoFn = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
    local isSelfFound = (C_GameRules and C_GameRules.IsSelfFound and C_GameRules.IsSelfFound()) and true or false
    local seenItem = {}
    local seenQuest = {}

    -- Skip event-only / seasonal vendors (Darkmoon Faire, holiday merchants) that aren't spawned most days!
    local EVENT_ONLY_VENDORS = {
        [14844] = true, -- Sylannia (Darkmoon Faire)
        [14845] = true, -- Stamp Thunderhorn (Darkmoon Faire)
        [14846] = true, -- Lhara (Darkmoon Faire - Thick Leather!)
        [14847] = true, -- Professor Thaddeus Paleo (Darkmoon Faire)
        [14828] = true, -- Gelvas Grimegate (Darkmoon Faire)
        [14829] = true, -- Yebb Neblegear (Darkmoon Faire)
        [14833] = true, -- Chronos (Darkmoon Faire)
        [14841] = true, -- Rinling (Darkmoon Faire)
        [14842] = true, -- Sayge (Darkmoon Faire)
        [14860] = true, -- Flik (Darkmoon Faire)
        [14864] = true, -- Kerri Hicks (Darkmoon Faire)
        [14868] = true, -- Kruban Darkblade (Darkmoon Faire)
    }
    local function IsEventOnlyVendor(vId, npc)
        if EVENT_ONLY_VENDORS[vId] then return true end
        local nLow = type(npc.name) == "string" and npc.name:lower() or ""
        local sLow = type(npc.subName) == "string" and npc.subName:lower() or ""
        if nLow == "lhara" or sLow:find("darkmoon", 1, true) or nLow:find("darkmoon", 1, true)
            or sLow:find("luna negra", 1, true) or sLow:find("midsummer", 1, true)
            or sLow:find("brewfest", 1, true) or sLow:find("winter veil", 1, true)
            or sLow:find("hallow's end", 1, true) or sLow:find("lunar festival", 1, true)
            or sLow:find("noblegarden", 1, true) or sLow:find("love is in the air", 1, true) then
            return true
        end
        return false
    end

    local function FindBestVendor(itRec)
        local bestVendor = nil
        local bestScore = -1
        if itRec and type(itRec.vendors) == "table" and DB.GetNPC then
            for _, vId in ipairs(itRec.vendors) do
                local npc = DB.GetNPC(vId)
                if npc and type(npc.spawns) == "table" and not IsEventOnlyVendor(vId, npc) then
                    local facOk = (not npc.faction) or npc.faction == "B" or npc.faction == pFacCode
                    if facOk then
                        for mId, coords in pairs(npc.spawns) do
                            if type(coords) == "table" and #coords >= 2 then
                                local cont = DB.GetContinentKey and DB.GetContinentKey(mId) or nil
                                local sc = (mId == pMap and 300) or (pCont and cont == pCont and 150) or 50
                                if sc > bestScore then
                                    bestScore = sc
                                    bestVendor = {
                                        npcId   = vId,
                                        npcName = (DB.GetLocalizedNPCName and DB.GetLocalizedNPCName(vId, npc.name)) or npc.name or "Vendor",
                                        mapID   = mId,
                                        mapName = DB.GetMapName and DB.GetMapName(mId) or "",
                                        x       = coords[1],
                                        y       = coords[2],
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestVendor
    end

    local function HasZoneFieldDrop(itRec, mapID)
        if not (itRec and mapID and type(itRec.sources) == "table") then return false end
        -- Ignore huge world-drop tables (e.g. Healing Potion 929 dropped at ~1% by 200+ mobs):
        -- those are AH/craft items, not targeted field farm objectives!
        if (not itRec.questItem) and #itRec.sources > 20 then return false end
        local vendorSet = nil
        if type(itRec.vendors) == "table" and #itRec.vendors > 0 then
            vendorSet = {}
            for i = 1, #itRec.vendors do vendorSet[itRec.vendors[i]] = true end
        end
        for i = 1, #itRec.sources do
            local src = itRec.sources[i]
            if src and src.id and (src.kind == "npc" or src.kind == "object") then
                if not (src.kind == "npc" and vendorSet and vendorSet[src.id]) then
                    local ch = src.chance and tonumber(src.chance) or nil
                    local realisticDrop = itRec.questItem or (ch == nil) or (ch >= 10)
                    if realisticDrop then
                        local ent = (src.kind == "npc") and (DB.GetNPC and DB.GetNPC(src.id))
                            or (DB.GetObject and DB.GetObject(src.id))
                        if ent and type(ent.spawns) == "table" and ent.spawns[mapID] and #ent.spawns[mapID] >= 2 then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function ProcessQuestItems(qId, qTitle, liveObjs, isUpcoming, checkFieldDrop)
        local q = DB.GetQuest and DB.GetQuest(qId)
        if not (q and type(q.objectives) == "table") then return end
        for idx, obj in ipairs(q.objectives) do
            if obj.kind == "item" and obj.target then
                local live = liveObjs and liveObjs[idx]
                local finished = live and live.finished
                if not finished then
                    local itemID = obj.target
                    local have = (live and tonumber(live.numFulfilled))
                        or (GetItemCountFn and tonumber(GetItemCountFn(itemID))) or 0
                    local need = (live and tonumber(live.numRequired))
                        or tonumber(obj.count) or 1
                    if need <= 0 then need = 1 end
                    if have < need and not seenItem[itemID] then
                        local itRec = DB.GetItem and DB.GetItem(itemID)
                        local skipDrop = checkFieldDrop and HasZoneFieldDrop(itRec, activeMap)
                        if not skipDrop then
                            local bestVendor = FindBestVendor(itRec)
                            -- Never suggest the Auction House for Quest items (classID 12), BoP (1), Quest-bound (4),
                            -- or database-flagged quest/dungeon drops — only true vendors or tradeable items!
                            local allowAuction = false
                            if not bestVendor then
                                local classID = GetInfoInstantFn and select(6, GetInfoInstantFn(itemID)) or nil
                                local bindType = GetItemInfoFn and select(14, GetItemInfoFn(itemID)) or nil
                                local isDbQuestItem = (itRec and (itRec.questItem == true or itRec.bop == true or itRec.bind == 1 or itRec.bind == 4))
                                if (not isSelfFound) and (not isDbQuestItem) and classID ~= 12 and bindType ~= 1 and bindType ~= 4
                                    and ((not checkFieldDrop) or (classID ~= nil)) then
                                    allowAuction = true
                                end
                            end

                            if bestVendor or allowAuction then
                                seenItem[itemID] = true
                                local itemName = (GetItemNameFn and GetItemNameFn(itemID))
                                    or (itRec and itRec.name)
                                    or (live and live.text and live.text:match("^(.-):"))
                                    or ("Item #" .. tostring(itemID))
                                out[#out + 1] = {
                                    questID    = qId,
                                    questTitle = qTitle or (DB.GetQuestTitle and DB.GetQuestTitle(qId)) or "",
                                    itemID     = itemID,
                                    itemName   = itemName,
                                    have       = have,
                                    need       = need,
                                    sourceKind = bestVendor and "vendor" or "auction",
                                    vendor     = bestVendor,
                                    upcoming   = isUpcoming and true or false,
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    -- 1. Active incomplete quests in the current route (always listed first).
    --    Includes non-passive steps (e.g. 715 Liquid Stone) when a random ~1% world drop fooled objective resolution!
    if Router.steps and #Router.steps > 0 then
        for _, st in ipairs(Router.steps) do
            if st and st.kind == "objective" and st.questID then
                seenQuest[st.questID] = true
                local liveObjs = st.objs or (DB.GetLiveObjectives and DB.GetLiveObjectives(st.questID))
                ProcessQuestItems(st.questID, st.title, liveObjs, false, not st.isPassiveGather)
            end
        end
    end

    -- 2. Zone-wide look-ahead for upcoming/chained quests in activeMapID (so one AH trip covers the whole map!)
    local isManual = (WF.db and WF.db.guideMode == "manual")
    local eval = Router.zoneEval
    if (not isManual) and activeMap and eval and type(eval.reachable) == "table" then
        local skipped = WF.char and WF.char.skippedQuests
        local upcomingIds = {}
        for qId, entry in pairs(eval.reachable) do
            if not seenQuest[qId]
                and not (skipped and skipped[qId])
                and not (WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(qId))
                and not (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(qId)) then
                local fp = entry and entry.finishPt
                if (not fp) or (not fp.mapID) or fp.mapID == activeMap or (entry and entry.finishBorderRehomed) then
                    upcomingIds[#upcomingIds + 1] = qId
                end
            end
        end
        table.sort(upcomingIds)
        for i = 1, #upcomingIds do
            ProcessQuestItems(upcomingIds[i], nil, nil, true, true)
        end
    end

    return out
end

local function StepCostKey(s)
    if not s then return nil end
    return tostring(s.questID or 0) .. ":" .. tostring(s.kind or "") .. ":" .. string.format("%.0f,%.0f", s.x or 0, s.y or 0)
end

-- Project the player's position onto `targetMapID` when standing just across a border on the same continent
-- (e.g. Barrens 1413 <-> Dustwallow 1445), preventing border flip-flops back to (50, 50) and disappearing `nearby`.
local function ProjectPlayerOntoMap(pMap, px, py, targetMapID)
    if not (pMap and px and py and targetMapID) then return nil, nil, false end
    if pMap == targetMapID then return px, py, true end
    if not (WF.Nav and WF.Nav.MapToWorld and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D) then
        return nil, nil, false
    end
    local pInst, pwx, pwy = WF.Nav.MapToWorld(pMap, px, py)
    local tInst = WF.Nav.MapToWorld(targetMapID, 50, 50)
    if not (pInst and tInst and pInst == tInst and pwx and pwy) then
        return nil, nil, false
    end
    local ok, _, pos = pcall(C_Map.GetMapPosFromWorldPos, pInst, CreateVector2D(pwx, pwy), targetMapID)
    if not (ok and pos and pos.GetXY) then
        return nil, nil, false
    end
    local mx, my = pos:GetXY()
    if type(mx) ~= "number" or type(my) ~= "number" or WF.IsSecret(mx) or WF.IsSecret(my) then
        return nil, nil, false
    end
    local rx, ry = mx * 100, my * 100
    -- Only treat as local border position when close to the target zone frame (within ~25% margin)
    if rx < -25 or rx > 125 or ry < -25 or ry > 125 then
        return nil, nil, false
    end
    return rx, ry, true
end

-- Approximate yards per 1% map coordinate (Classic zones average ~35-45 yd per 1%)
local YARDS_PER_PCT = 40
local activeScaleX  = YARDS_PER_PCT
local activeScaleY  = YARDS_PER_PCT
local mapScaleCache = {}

local function UpdateActiveMapScale(mapID)
    if not mapID then
        activeScaleX, activeScaleY = YARDS_PER_PCT, YARDS_PER_PCT
        return
    end
    local cached = mapScaleCache[mapID]
    if cached then
        activeScaleX, activeScaleY = cached[1], cached[2]
        return
    end
    if WF.Nav and WF.Nav.MapToWorld then
        local i0, wx0, wy0 = WF.Nav.MapToWorld(mapID, 0, 0)
        local ix, wxx, wyx = WF.Nav.MapToWorld(mapID, 100, 0)
        local iy, wxy, wyy = WF.Nav.MapToWorld(mapID, 0, 100)
        if i0 and wx0 and wy0 and ix == i0 and wxx and wyx and iy == i0 and wxy and wyy then
            local sx = math.sqrt((wxx - wx0) ^ 2 + (wyx - wy0) ^ 2) / 100
            local sy = math.sqrt((wxy - wx0) ^ 2 + (wyy - wy0) ^ 2) / 100
            if sx >= 5 and sx <= 200 and sy >= 5 and sy <= 200 then
                mapScaleCache[mapID] = { sx, sy }
                activeScaleX, activeScaleY = sx, sy
                return
            end
        end
    end
    activeScaleX, activeScaleY = YARDS_PER_PCT, YARDS_PER_PCT
end

local function DistYards(x1, y1, x2, y2)
    if not (x1 and y1 and x2 and y2) then return 99999 end
    local dx, dy = (x1 - x2) * activeScaleX, (y1 - y2) * activeScaleY
    return math.sqrt(dx * dx + dy * dy)
end

-- Nearest-neighbor ordering of steps starting from (startX, startY) using true world yards
local function OrderNearest(list, startX, startY)
    if #list <= 1 then return list end
    local ordered = {}
    local used = {}
    local cx, cy = startX or 50, startY or 50

    for _ = 1, #list do
        local bestIdx, bestD = nil, 1e12
        for i = 1, #list do
            if not used[i] then
                local s = list[i]
                local d = DistYards(cx, cy, s.x, s.y)
                if d < bestD then
                    bestD = d
                    bestIdx = i
                end
            end
        end
        if not bestIdx then break end
        used[bestIdx] = true
        local chosen = list[bestIdx]
        ordered[#ordered + 1] = chosen
        if chosen.x and chosen.y then
            cx, cy = chosen.x, chosen.y
        end
    end
    return ordered
end

-- Exact open-loop TSP optimizer (Held-Karp up to 8 stops + multi-seed 2-opt up to 32 stops).
-- Minimizes: dist(start -> s1) + sum(dist(sk -> sk+1)) + returnWeight * dist(sn -> returnHub) + soft delay
-- so you sweep a clean loop and finish right next to the town where you turn everything in!
local TSP_MAX = 8
local TSP_2OPT_MAX = 32
local TSP_EPS = 0.01
local tspD, tspFrom, tspTo, tspDelay = {}, {}, {}, {}
local tspCost, tspPrev, tspFirst = {}, {}, {}
local tspSum, tspWsum, tspSeen = {}, {}, {}
local tspBits = {}
for i = 1, TSP_MAX do tspBits[i] = 2 ^ (i - 1) end

local function LoopTourScore(order, n)
    local total = tspFrom[order[1]] + tspTo[order[n]]
    local delayPen = 0
    for i = 1, n do
        if i >= 2 then
            total = total + tspD[(order[i - 1] - 1) * n + order[i]]
        end
        delayPen = delayPen + tspDelay[order[i]] * (n - i)
    end
    return total + delayPen
end

local function LoopGreedy(n, firstIdx)
    local order = {}
    for i = 1, n do tspSeen[i] = false end
    for pos = 1, n do
        local row = (pos > 1) and ((order[pos - 1] - 1) * n) or nil
        local bestIdx, bestC = nil, math.huge
        for i = 1, n do
            if not tspSeen[i] and (pos ~= 1 or not firstIdx or i == firstIdx) then
                local c = row and tspD[row + i] or tspFrom[i]
                if c < bestC - TSP_EPS then
                    bestC, bestIdx = c, i
                end
            end
        end
        order[pos] = bestIdx
        tspSeen[bestIdx] = true
    end
    return order
end

local function LoopSums(order, n, fromIdx)
    for k = fromIdx, n do
        local d = tspDelay[order[k]]
        tspSum[k] = tspSum[k - 1] + d
        tspWsum[k] = tspWsum[k - 1] + d * k
    end
end

local function LoopImprove2Opt(order, n)
    tspSum[0], tspWsum[0] = 0, 0
    LoopSums(order, n, 1)
    for _ = 1, 6 do
        local changed = false
        for i = 1, n - 1 do
            for j = i + 1, n do
                local a, b = order[i], order[j]
                local into = (i > 1) and ((order[i - 1] - 1) * n) or nil
                local before = (into and tspD[into + a] or tspFrom[a])
                    + ((j < n) and tspD[(b - 1) * n + order[j + 1]] or tspTo[b])
                local after = (into and tspD[into + b] or tspFrom[b])
                    + ((j < n) and tspD[(a - 1) * n + order[j + 1]] or tspTo[a])
                after = after + 2 * (tspWsum[j] - tspWsum[i - 1]) - (i + j) * (tspSum[j] - tspSum[i - 1])
                if after < before - TSP_EPS then
                    local l, r = i, j
                    while l < r do
                        order[l], order[r] = order[r], order[l]
                        l, r = l + 1, r - 1
                    end
                    LoopSums(order, n, i)
                    changed = true
                end
            end
        end
        if not changed then break end
    end
    return order, LoopTourScore(order, n)
end

local function OptimizeFieldLoop(list, startX, startY, retX, retY)
    local n = #list
    if n <= 1 then return list end
    if n > TSP_2OPT_MAX then
        return OrderNearest(list, startX, startY)
    end

    local hasRet = (retX ~= nil and retY ~= nil)
    for i = 1, n do
        local a = list[i]
        tspFrom[i]  = DistYards(startX, startY, a.x, a.y)
        tspTo[i]    = hasRet and (DistYards(a.x, a.y, retX, retY) * 0.85) or 0
        tspDelay[i] = (type(a.delay) == "number" and a.delay >= 0) and a.delay or 0
        local row   = (i - 1) * n
        for j = 1, n do
            local b = list[j]
            tspD[row + j] = (i == j) and 0 or DistYards(a.x, a.y, b.x, b.y)
        end
    end

    if n > TSP_MAX then
        local bestOrder, bestScore = LoopImprove2Opt(LoopGreedy(n, nil), n)
        -- Try 4 evenly spaced starting seeds (keeps greedy baseline so score never worsens)
        for seed = 1, 4 do
            local firstIdx = 1 + math.floor((seed - 1) * (n - 1) / 3)
            local cand, sc = LoopImprove2Opt(LoopGreedy(n, firstIdx), n)
            if sc < bestScore - TSP_EPS then
                bestOrder, bestScore = cand, sc
            end
        end
        local out = {}
        for pos = 1, n do out[pos] = list[bestOrder[pos]] end
        return out
    end

    local huge = 1e12
    local allMask = (2 ^ n) - 1
    local members = {}

    for mask = 1, allMask do
        local k, rest = 0, mask
        for i = 1, n do
            local bit = rest % 2
            if bit == 1 then
                k = k + 1
                members[k] = i
            end
            rest = (rest - bit) * 0.5
        end
        local base = (mask - 1) * n
        if k == 1 then
            local i = members[1]
            tspCost[base + i] = tspFrom[i] + tspDelay[i] * (n - 1)
            tspPrev[base + i] = 0
            tspFirst[base + i] = i
        else
            local later = n - k
            for a = 1, k do
                local j = members[a]
                local prevBase = (mask - tspBits[j] - 1) * n
                local wait = tspDelay[j] * later
                local best, from, first = huge, 0, 0
                for b = 1, k do
                    local i = members[b]
                    if i ~= j then
                        local c = tspCost[prevBase + i]
                        if c and c < huge then
                            local cand = c + tspD[(i - 1) * n + j] + wait
                            local fIdx = tspFirst[prevBase + i]
                            if from == 0 or cand < best - TSP_EPS
                                or (math.abs(cand - best) <= TSP_EPS and tspFrom[fIdx] < tspFrom[first] - TSP_EPS) then
                                best, from, first = cand, i, fIdx
                            end
                        end
                    end
                end
                tspCost[base + j] = best
                tspPrev[base + j] = from
                tspFirst[base + j] = first
            end
        end
    end

    local finalBase = (allMask - 1) * n
    local bestTotal, last = huge, 1
    for i = 1, n do
        local c = (tspCost[finalBase + i] or huge) + tspTo[i]
        if c < bestTotal - TSP_EPS
            or (math.abs(c - bestTotal) <= TSP_EPS and tspFrom[tspFirst[finalBase + i]] < tspFrom[tspFirst[finalBase + last]] - TSP_EPS) then
            bestTotal = c
            last = i
        end
    end

    local order = {}
    local mask = allMask
    for pos = n, 1, -1 do
        order[pos] = list[last]
        local prev = tspPrev[(mask - 1) * n + last]
        mask = mask - tspBits[last]
        last = prev
    end
    return order
end

-- Build a clean step object
local function MakeStep(kind, questID, level, mapID, pt, extra)
    local title = WF.Data.GetQuestTitle(questID)
    local s = {
        kind             = kind, -- "turnin" | "accept" | "objective" | "done"
        questID          = questID,
        title            = title,
        level            = level,
        mapID            = (pt and pt.mapID) or mapID,
        x                = pt and pt.x or nil,
        y                = pt and pt.y or nil,
        npcName          = pt and pt.name or nil,
        npcId            = pt and pt.id or nil,
        mobMax           = (kind == "objective" and pt and pt.maxLvl) or nil,
        targetMobMax     = extra and extra.targetMobMax or nil,
        farmTier         = pt and pt.farmTier or nil,
        isComboSpot      = pt and pt.isComboSpot or false,
        spawnCount       = pt and pt.spawnCount or nil,
        isLive           = pt and pt.live or false,
        isGroup          = extra and extra.isGroup or false,
        objs             = extra and extra.objs or nil,
        inCurrentSubZone = extra and extra.inCurrentSubZone or false,
        isBreadcrumb     = extra and extra.isBreadcrumb or false,
        crossMapTurnIn   = extra and extra.crossMapTurnIn or false,
        turnInMapID      = extra and extra.turnInMapID or nil,
        objOtherMapID    = extra and extra.objOtherMapID or nil,
        unlocksLocal     = extra and extra.unlocksLocal or false,
        isLowXpTurnIn    = extra and extra.isLowXpTurnIn or false,
        overlapsField    = extra and extra.overlapsField or false,
        overlapObjIDs    = extra and extra.overlapObjIDs or nil,
        finishPt         = extra and extra.finishPt or nil,
        isPassiveGather  = extra and extra.isPassiveGather or false,
        isOverLevel      = extra and extra.isOverLevel or false,
        inZone           = (extra and extra.forceInZone) or (not pt or not pt.mapID or pt.mapID == mapID),
    }
    return s
end

-- Select active zone
function Router.SetActiveMap(mapID, silent)
    if not mapID then return end
    Router.activeMapID = mapID
    if WF.char then
        WF.char.activeMapID = mapID
    end
    -- Clear any previous manual target so navigation immediately locks onto the new zone's 1st step
    if WF.Nav then
        WF.Nav.manualTarget = nil
    end
    Router.Rebuild()
    if WF.Nav then
        WF.Nav.ResolveTarget()
    end
    if WF.Waypoint3D then
        WF.Waypoint3D.Sync(true)
    end
    if WF.Arrow then
        WF.Arrow.RefreshVisibility()
    end
    if not silent then
        WF.Print(string.format(
            WF.L("Active In-Site guide: |cFFFFFFFF%s|r", "Guía In-Site activa: |cFFFFFFFF%s|r"),
            WF.Data.GetMapName(mapID)
        ))
    end
end

function Router.SkipQuest(questID)
    if not questID or not WF.char then return end
    WF.char.skippedQuests[questID] = true
    Router.Rebuild()
end

function Router.CountAllSkipped()
    if not (WF.char and WF.char.skippedQuests) then return 0 end
    local n = 0
    for _ in pairs(WF.char.skippedQuests) do
        n = n + 1
    end
    return n
end

function Router.ClearSkipped()
    local restored = 0
    if WF.char and WF.char.skippedQuests then
        for _ in pairs(WF.char.skippedQuests) do
            restored = restored + 1
        end
        wipe(WF.char.skippedQuests)
    end
    Router.Rebuild(false, true)
    if WF.Nav then WF.Nav.ResolveTarget() end
    if WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled() then
        WF.Orchestrator.Recalculate(true)
    end
    return restored
end

function Router.CountSkippedInMap(mapID)
    if not (mapID and WF.char and WF.char.skippedQuests) then return 0 end
    local z = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    if not (z and z.questById) then return 0 end
    local n = 0
    for qId in pairs(WF.char.skippedQuests) do
        if z.questById[qId] then n = n + 1 end
    end
    return n
end

function Router.ClearSkippedInMap(mapID)
    local restored = 0
    if not (mapID and WF.char and WF.char.skippedQuests) then return 0 end
    local z = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    if z and z.questById then
        for qId in pairs(z.questById) do
            if WF.char.skippedQuests[qId] then
                WF.char.skippedQuests[qId] = nil
                restored = restored + 1
            end
        end
    end
    Router.Rebuild(false, true)
    if WF.Nav then WF.Nav.ResolveTarget() end
    if WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled() then
        WF.Orchestrator.Recalculate(true)
    end
    return restored
end

-- Recompute dynamic In-Site route for Router.activeMapID
function Router.Rebuild(fromWalkCost, resetHysteresis, isProximity)
    -- Remember current #1 step for anti-jitter hysteresis (prevents flipping targets every 2 steps!)
    local prevTop = (not resetHysteresis) and Router.steps and Router.steps[1] or nil
    local prevTopKey = (prevTop and prevTop.kind ~= "done") and StepCostKey(prevTop) or nil

    wipe(Router.steps)
    wipe(Router.nearby)
    wipe(Router.coLocated)
    if (not isProximity) and WF.AtlasLens and WF.AtlasLens.Invalidate then
        WF.AtlasLens.Invalidate()
    end
    RefreshLiveProgressTracker()

    local pMap, px, py = WF.Engine.GetPlayerPosition()
    local mapID = Router.activeMapID or (WF.char and WF.char.activeMapID) or pMap

    -- Resolve starter/sub-zone micro-maps (e.g. Northshire, Shadowglen, Coldridge, Valley of Trials)
    -- up to their parent leveling zone automatically so new characters immediately open their zone guide!
    if mapID and WF.ZoneIndex.ready and not WF.ZoneIndex.zones[mapID] then
        local probe = mapID
        for _ = 1, 3 do
            local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(probe)
            local parent = info and info.parentMapID
            if not parent or parent == 0 or parent == probe then break end
            if WF.ZoneIndex.zones[parent] then
                mapID = parent
                if WF.char and not WF.char.activeMapID then
                    WF.char.activeMapID = parent
                end
                break
            end
            probe = parent
        end
    end

    -- If current map still isn't a leveling zone (e.g. inside a capital city), keep any saved leveling zone
    if mapID and not WF.ZoneIndex.zones[mapID] and WF.ZoneIndex.ready then
        if WF.char and WF.char.activeMapID and WF.ZoneIndex.zones[WF.char.activeMapID] then
            mapID = WF.char.activeMapID
        end
    end

    -- Auto-save detected leveling zone on first login in Auto mode so it sticks cleanly
    if mapID and WF.ZoneIndex.ready and WF.ZoneIndex.zones[mapID] and WF.char and not WF.char.activeMapID then
        WF.char.activeMapID = mapID
    end

    Router.activeMapID = mapID
    if not mapID then
        WF.Emit("ROUTE_UPDATED", isProximity and { proximity = true } or nil)
        return
    end
    UpdateActiveMapScale(mapID)

    local cfg       = WF.db or {}
    local playerLvl = UnitLevel("player") or 1
    local mode      = cfg.mode or "normal"
    local elites    = cfg.elites == true
    local safeMobs  = true

    local zone = WF.ZoneIndex.zones[mapID]
    local eval = zone and WF.Engine.EvaluateZone(zone, playerLvl, mode, elites) or nil
    Router.zoneEval = eval

    local effPx, effPy, hasPlayerPos = ProjectPlayerOntoMap(pMap, px, py, mapID)
    local startX = hasPlayerPos and effPx or 50
    local startY = hasPlayerPos and effPy or 50

    local turnIns      = {}
    local accepts      = {}
    local fieldWork    = {}
    local highField    = {} -- Active quests above player's chosen filter: kept after normal steps

    -- Detect player's current subzone (e.g. "Northshire Valley", "Coldridge Valley", "Goldshire")
    -- and map active Quest Log quests to their Quest Log header so we finish the current mini-zone first!
    local curSubZone = (GetSubZoneText and GetSubZoneText()) or ""
    if WF.IsSecret(curSubZone) then curSubZone = "" end
    local questHeader = {}
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local numEntries = C_QuestLog.GetNumQuestLogEntries() or 0
        local lastHdr = ""
        for i = 1, numEntries do
            local info = C_QuestLog.GetInfo(i)
            if info then
                if info.isHeader then
                    lastHdr = (not WF.IsSecret(info.title) and info.title) or ""
                elseif not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
                    questHeader[info.questID] = lastHdr
                end
            end
        end
    end

    local function IsBreadcrumbQuest(entry)
        if not (entry and entry.startPt and entry.finishPt) then return false end
        local q = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(entry.id)
        if q and type(q.objectives) == "table" and #q.objectives > 0 then
            return false
        end
        if entry.finishPt.mapID ~= entry.startPt.mapID then
            return true
        end
        local span = DistYards(entry.startPt.x, entry.startPt.y, entry.finishPt.x, entry.finishPt.y)
        return span >= 340
    end

    -- Pillar 2 helper: map which ready quests unlock a follow-up quest in this same zone/hub
    local unlocksLocalMap = {}
    if zone and type(zone.quests) == "table" then
        for _, nextEntry in ipairs(zone.quests) do
            if nextEntry and type(nextEntry.prereqs) == "table" and #nextEntry.prereqs > 0
                and not WF.Engine.IsCompleted(nextEntry.id) and not WF.Engine.IsOnQuest(nextEntry.id)
                and WF.Engine.IsQuestInMode(nextEntry.level, playerLvl, mode) then
                for _, preId in ipairs(nextEntry.prereqs) do
                    unlocksLocalMap[preId] = (unlocksLocalMap[preId] or 0) + 1
                end
            end
        end
    end

    local function IsReallyOnBorder(finPt, targetMapID, flag)
        if not flag then return false end
        if not (finPt and finPt.mapID and finPt.mapID ~= targetMapID) then return false end
        if WF.Nav and WF.Nav.MapToWorld and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D then
            local fInst, fwx, fwy = WF.Nav.MapToWorld(finPt.mapID, finPt.x, finPt.y)
            if fInst and fwx and fwy then
                local okP, _, mPos = pcall(C_Map.GetMapPosFromWorldPos, fInst, CreateVector2D(fwx, fwy), targetMapID)
                if okP and mPos and mPos.GetXY then
                    local rx, ry = mPos:GetXY()
                    if rx and ry and (rx < -0.15 or rx > 1.15 or ry < -0.15 or ry > 1.15) then
                        return false
                    end
                end
            end
        end
        return true
    end

    -- 1. Active quests on this map (DB + Live WoW API fallback)
    local activeList = WF.Engine.GetActiveQuestsForMap(mapID)
    local skippedMap = WF.char and WF.char.skippedQuests
    for _, aq in ipairs(activeList) do
        local qId = aq.id
        local isSkippedActive = skippedMap and skippedMap[qId]
        if not isSkippedActive then
            local hdr = questHeader[qId]
            local sameSub = (curSubZone ~= "" and hdr ~= nil and hdr == curSubZone)
            if aq.ready then
            local finPt = aq.entry and aq.entry.finishPt or nil
            -- Prefer Blizzard's exact map POI coordinates (GetQuestsOnMap -> GetNextWaypoint) so '?' matches Blizzard pixel-for-pixel
            local live = WF.Data.GetLiveQuestMapPoint(qId, mapID) or WF.Data.GetLiveWaypoint(qId)
            if live and live.mapID == mapID and live.x and live.y then
                finPt = {
                    mapID = mapID,
                    x     = live.x,
                    y     = live.y,
                    name  = (finPt and finPt.name) or nil,
                    id    = (finPt and finPt.id) or nil,
                    kind  = (finPt and finPt.kind) or "npc",
                    live  = true,
                }
            end
            -- Only include turn-in if it is on this map (or genuinely on the border of this map, NOT across the continent!)
            local finBorderOk = IsReallyOnBorder(finPt, mapID, aq.entry and aq.entry.finishBorderRehomed)
            if finPt and (finPt.mapID == mapID or finBorderOk) then
                local qData = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(qId)
                local qXp = qData and tonumber(qData.xp) or nil
                turnIns[#turnIns + 1] = MakeStep("turnin", qId, aq.level, mapID, finPt, {
                    isGroup          = aq.entry and aq.entry.isGroup,
                    inCurrentSubZone = sameSub,
                    unlocksLocal     = (unlocksLocalMap[qId] or 0) > 0,
                    isLowXpTurnIn    = (qXp ~= nil and qXp > 0 and qXp <= 600),
                    crossMapTurnIn   = (finPt.mapID ~= mapID and not finBorderOk) and true or false,
                    turnInMapID      = (finPt.mapID ~= mapID) and finPt.mapID or nil,
                    forceInZone      = finBorderOk and true or false,
                })
            end
        else
            local isDisabledEscort = (WF.db and WF.db.escorts == false)
                and WF.Engine and WF.Engine.IsQuestEscort
                and WF.Engine.IsQuestEscort(qId, aq.entry)
            if not isDisabledEscort then
            local objPt = WF.Engine.ResolveObjectivePoint(qId, mapID, playerLvl, mode, safeMobs)
            if not (objPt and objPt.x and objPt.y) and aq.liveWp and aq.liveWp.mapID == mapID and aq.liveWp.x and aq.liveWp.y then
                objPt = aq.liveWp
            end
            if not (objPt and objPt.x and objPt.y) then
                local livePt = (WF.Data.GetLiveQuestMapPoint and WF.Data.GetLiveQuestMapPoint(qId, mapID))
                    or (WF.Data.GetLiveWaypoint and WF.Data.GetLiveWaypoint(qId))
                if livePt and livePt.mapID == mapID and livePt.x and livePt.y then
                    -- Ignore Blizzard's grey '?' turn-in NPC coordinate on incomplete craft/buy quests!
                    local fp = aq.entry and aq.entry.finishPt
                    local isGreyTurnIn = fp and fp.mapID == mapID and fp.x and fp.y
                        and DistYards(livePt.x, livePt.y, fp.x, fp.y) <= 18
                    if not isGreyTurnIn then
                        objPt = livePt
                    end
                end
            end
            -- If an incomplete quest has NO field spawns and NO live objective waypoint on this map
            -- (e.g. craft/AH/vendor material turn-in quests like "8 Solid Grinding Stone" or "20 Mageweave Cloth"),
            -- NEVER send the player to the grey '?' turn-in NPC prematurely! Defer it until items are obtained.
            local isPassiveGather = not (objPt and objPt.x and objPt.y)
            local liveObjs = WF.Data.GetLiveObjectives(qId)
            local qlvl = tonumber(aq.level)
            local mobMax = objPt and tonumber(objPt.maxLvl) or nil
            local objDist = (not isPassiveGather and hasPlayerPos and objPt and objPt.x and objPt.y)
                and DistYards(startX, startY, objPt.x, objPt.y) or 9999
            local recentlyActive = (not isPassiveGather) and (qId == lastProgressQuestID)
                and ((GetTime and GetTime() or 0) - lastProgressAt <= 60)
            local isHereNow = (not isPassiveGather) and ((objDist <= 115) or recentlyActive)
            local qData = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(qId)
            local isTalkOnly = false
            if qData and type(qData.objectives) == "table" and #qData.objectives > 0 then
                isTalkOnly = true
                for oi = 1, #qData.objectives do
                    if qData.objectives[oi].kind ~= "talk" then
                        isTalkOnly = false
                        break
                    end
                end
            end
            local overByQuest = (not isTalkOnly) and qlvl and (qlvl > (playerLvl + 2))
            local overByMob = mobMax and (mobMax > (playerLvl + 2))
            local isOverSafe = (mode == "normal") and (overByQuest or overByMob or (objPt and objPt.isOverLevel == true))
            local fp = aq.entry and aq.entry.finishPt or nil
            local finBorderOk = aq.entry and aq.entry.finishBorderRehomed
            local isCrossTurnIn = (fp and fp.mapID and fp.mapID ~= mapID and not finBorderOk) and true or false
            -- Never let a 60s kill/loot timer temporarily pull an over-level (+2/+3) quest into fieldWork
            -- (caused flip-flopping between #1 and highField every 60 seconds and on /reload!).
            local isHigh = isOverSafe or ((not isTalkOnly) and (not isHereNow) and qlvl and (qlvl > (playerLvl + 2)) and not WF.Engine.IsQuestInMode(qlvl, playerLvl, mode))
            local bucket = (isHigh or isPassiveGather) and highField or fieldWork
            local otherObjMap = (isPassiveGather and WF.Engine and WF.Engine.GetObjectiveOtherMap)
                and WF.Engine.GetObjectiveOtherMap(qId, mapID) or nil
            bucket[#bucket + 1] = MakeStep("objective", qId, aq.level, mapID, objPt, {
                isGroup          = aq.entry and aq.entry.isGroup,
                objs             = liveObjs,
                inCurrentSubZone = (not isPassiveGather) and (not isHigh) and (not isCrossTurnIn) and (sameSub or isHereNow),
                finishPt         = fp,
                isPassiveGather  = isPassiveGather,
                isOverLevel      = isOverSafe and true or false,
                crossMapTurnIn   = isCrossTurnIn,
                turnInMapID      = isCrossTurnIn and fp.mapID or nil,
                objOtherMapID    = otherObjMap,
            })
            end
        end
        end
    end

    -- 2. Immediately acceptable quests in this zone (prereqs already met right now)
    --    Skipped in Manual mode OR when the Quest Log is full (so we turn in / complete first to free slots!).
    local isManualMode = (WF.db and WF.db.guideMode == "manual")
    local isLogFull = (WF.Engine.IsQuestLogFull and WF.Engine.IsQuestLogFull()) or false
    if (not isManualMode) and (not isLogFull) and eval and eval.reachable then
        for _, entry in pairs(eval.reachable) do
            if WF.Engine.ArePrereqsMet(entry.prereqs, nil) then
                local pt = entry.startPt
                if pt and (pt.mapID == mapID or entry.borderRehomed) then
                    local isBC = IsBreadcrumbQuest(entry)
                    local fp = entry.finishPt
                    local finBorderOk = IsReallyOnBorder(fp, mapID, entry.finishBorderRehomed)
                    local extTurnInMap = (fp and fp.mapID and fp.mapID ~= mapID and not finBorderOk) and fp.mapID or nil
                    -- Strictly In-Site: never ask the player to accept quests whose turn-in lives on another zone!
                    -- Keeps quest log clean, avoids stray cross-zone flights, and matches Orchestrator's availNow.
                    if not extTurnInMap then
                        local dFromPlayer = DistYards(startX, startY, pt.x, pt.y)
                        if pt.mapID ~= mapID and WF.Nav and WF.Nav.MapToWorld then
                            local pI, pxw, pyw = WF.Nav.MapToWorld(mapID, startX, startY)
                            local sI, sxw, syw = WF.Nav.MapToWorld(pt.mapID, pt.x, pt.y)
                            if pI and sI and pI == sI and pxw and pyw and sxw and syw then
                                dFromPlayer = math.sqrt((sxw - pxw) ^ 2 + (syw - pyw) ^ 2)
                            end
                        end
                        local qlvl = tonumber(entry.level)
                        local isHighAccept = qlvl and (qlvl >= (playerLvl + 3))
                        local profOk = (not (WF.Engine and WF.Engine.IsQuestAllowedForProfessions))
                            or WF.Engine.IsQuestAllowedForProfessions(entry.id)
                        local candObj = profOk and WF.Engine.ResolveObjectivePoint(entry.id, mapID, playerLvl, mode, safeMobs) or nil
                        local candMobMax = candObj and tonumber(candObj.maxLvl) or nil
                        -- Don't ask the player to pick up quests whose real target mobs are +4 or higher
                        -- in normal mode (prevents accepting e.g. Noxious Lair Lv50 mobs at Lv45 and deferring it!).
                        local skipTooDangerous = (mode == "normal") and candMobMax and (candMobMax >= (playerLvl + 4))
                        if profOk and not skipTooDangerous then
                            local overlaps = false
                            local overlapObjIDs = nil
                            if not isBC and not isHighAccept and #fieldWork > 0 then
                                if candObj and candObj.mapID == mapID and candObj.x and candObj.y then
                                    for _, fw in ipairs(fieldWork) do
                                        if (candObj.id and fw.npcId and candObj.id == fw.npcId)
                                            or (fw.x and fw.y and DistYards(candObj.x, candObj.y, fw.x, fw.y) <= 140) then
                                            if dFromPlayer <= 160 then
                                                overlaps = true
                                            end
                                            if fw.questID then
                                                overlapObjIDs = overlapObjIDs or {}
                                                overlapObjIDs[fw.questID] = true
                                            end
                                        end
                                    end
                                end
                            end
                            local otherObjMap = (not candObj and WF.Engine and WF.Engine.GetObjectiveOtherMap)
                                and WF.Engine.GetObjectiveOtherMap(entry.id, mapID) or nil
                            -- Tightened trade-good check: require item exists in DB, is NOT a quest item,
                            -- and carries a positive trade-good/consumable/vendor/recipe/worldDrop signal
                            -- so missing-DB Forever custom drop quests are never buried!
                            local isTradeGoodAccept = false
                            if (not candObj) and (not otherObjMap) and WF.Data and WF.Data.GetQuest and WF.Data.GetItem then
                                local aqData = WF.Data.GetQuest(entry.id)
                                if aqData and type(aqData.objectives) == "table" and #aqData.objectives > 0 then
                                    local allTrade = true
                                    for oi = 1, #aqData.objectives do
                                        local obj = aqData.objectives[oi]
                                        if not (obj and obj.kind == "item" and obj.target) then
                                            allTrade = false
                                            break
                                        end
                                        local itRec = WF.Data.GetItem(obj.target)
                                        if not itRec or itRec.questItem == true or itRec.class == 12 then
                                            allTrade = false
                                            break
                                        end
                                        local hasSignal = (itRec.class == 7) or (itRec.class == 0)
                                            or (itRec.worldDrop == true)
                                            or (type(itRec.vendors) == "table" and #itRec.vendors > 0)
                                            or (type(itRec.recipes) == "table" and #itRec.recipes > 0)
                                        if not hasSignal then
                                            allTrade = false
                                            break
                                        end
                                    end
                                    isTradeGoodAccept = allTrade
                                end
                            end
                            accepts[#accepts + 1] = MakeStep("accept", entry.id, entry.level, mapID, pt, {
                                isGroup          = entry.isGroup,
                                isBreadcrumb     = isBC,
                                crossMapTurnIn   = false,
                                turnInMapID      = nil,
                                objOtherMapID    = otherObjMap,
                                targetMobMax     = candMobMax,
                                isPassiveGather  = isTradeGoodAccept,
                                overlapsField    = overlaps,
                                overlapObjIDs    = overlapObjIDs,
                                unlocksLocal     = (unlocksLocalMap[entry.id] or 0) > 0,
                                inCurrentSubZone = (not isBC) and (not isTradeGoodAccept) and (dFromPlayer <= 360),
                                forceInZone      = entry.borderRehomed and true or false,
                            })
                        end
                    end
                end
            end
        end
    end

    -- Pillar 3: Compute return-hub centroid from active objectives' finish points (or local turn-ins)
    -- and optimize fieldWork as a clean round-trip loop (Held-Karp TSP) that finishes near the turn-in town!
    local retSumX, retSumY, retCount = 0, 0, 0
    for _, s in ipairs(turnIns) do
        if s.x and s.y then
            retSumX, retSumY, retCount = retSumX + s.x, retSumY + s.y, retCount + 1
        end
    end
    for _, s in ipairs(fieldWork) do
        local fp = s.finishPt
        if fp and fp.mapID == mapID and fp.x and fp.y then
            retSumX, retSumY, retCount = retSumX + fp.x, retSumY + fp.y, retCount + 1
        end
    end
    local retX = (retCount > 0) and (retSumX / retCount) or nil
    local retY = (retCount > 0) and (retSumY / retCount) or nil

    turnIns   = OrderNearest(turnIns, startX, startY)
    accepts   = OrderNearest(accepts, startX, startY)
    fieldWork = OptimizeFieldLoop(fieldWork, startX, startY, retX, retY)
    for idx, s in ipairs(fieldWork) do
        s.loopRank = idx
    end

    -- Determine whether the player still has local mini-zone / hub work to finish
    -- (strictly bounded within 550 yd so a zone-wide Quest Log header never pulls 1500 yd away!)
    local localHubRadius = 460
    local localHardCap   = 550
    local minLocalLvl = 999
    local localWorkCount = 0
    for _, s in ipairs(fieldWork) do
        local d = DistYards(startX, startY, s.x, s.y)
        if (s.inCurrentSubZone and d <= localHardCap) or d <= localHubRadius then
            s.isLocalHub = true
            localWorkCount = localWorkCount + 1
            local lv = tonumber(s.level) or playerLvl
            if lv < minLocalLvl then minLocalLvl = lv end
        end
    end
    for _, s in ipairs(turnIns) do
        local d = DistYards(startX, startY, s.x, s.y)
        if (s.inCurrentSubZone and d <= localHardCap) or d <= localHubRadius then
            s.isLocalHub = true
            localWorkCount = localWorkCount + 1
        end
    end
    for _, s in ipairs(accepts) do
        local d = DistYards(startX, startY, s.x, s.y)
        if not s.isBreadcrumb and ((s.inCurrentSubZone and d <= localHardCap) or d <= localHubRadius) then
            s.isLocalHub = true
        end
    end

    -- 3. Assemble final In-Site route with Subzone/Hub Cohesion + Level Tier + Breadcrumb Deferral:
    --    * Finish your current mini-zone / hub (e.g. Northshire Valley) cleanly before leaving for the next hub
    --    * Defer hub-exit breadcrumb quests (e.g. "Rest and Relaxation" to Goldshire) until local hub work is done
    --    * Prefer lower-level active objectives over accepting higher-level (+2) quests when distances are comparable
    local function AppendList(src)
        for _, s in ipairs(src) do
            Router.steps[#Router.steps + 1] = s
        end
    end

    local pool = {}
    for _, s in ipairs(turnIns)   do pool[#pool + 1] = s end
    for _, s in ipairs(accepts)   do pool[#pool + 1] = s end
    for _, s in ipairs(fieldWork) do pool[#pool + 1] = s end

    local modeKey = isManualMode and "M" or "A"
    local curWalkKey = hasPlayerPos
        and (tostring(mapID) .. ":" .. modeKey .. ":" .. tostring(math.floor(effPx / 3.0)) .. ":" .. tostring(math.floor(effPy / 3.0)))
        or nil
    local hasLiveWalkCosts = (curWalkKey ~= nil and walkCostKey == curWalkKey)

    local cx, cy = startX, startY
    local prevNpcId, prevKind = nil, nil
    local isFirstPick = true
    while #pool > 0 do
        -- Check if any non-breadcrumb local hub steps remain, and find closest remaining field stop
        local localRemaining = false
        local closestFieldD = math.huge
        local closestAnyD = math.huge
        local minLoopRank = 999
        for i = 1, #pool do
            local ps = pool[i]
            if ps.isLocalHub and not ps.isBreadcrumb then
                localRemaining = true
            end
            if ps.x and ps.y and not ps.crossMapTurnIn and not (ps.isBreadcrumb and localRemaining) then
                local ad = DistYards(cx, cy, ps.x, ps.y)
                if isFirstPick and hasLiveWalkCosts then
                    local wc = walkCostMap[StepCostKey(ps)]
                    if type(wc) == "number" and wc > 0 then ad = wc end
                end
                if ad < closestAnyD then closestAnyD = ad end
            end
            if ps.kind == "objective" then
                local fd = DistYards(cx, cy, ps.x, ps.y)
                if isFirstPick and hasLiveWalkCosts then
                    local wc = walkCostMap[StepCostKey(ps)]
                    if type(wc) == "number" and wc > 0 then fd = wc end
                end
                if fd < closestFieldD then closestFieldD = fd end
                if ps.loopRank and ps.loopRank < minLoopRank then minLoopRank = ps.loopRank end
            end
        end

        local bestIdx, bestScore = 1, math.huge
        for i, s in ipairs(pool) do
            local d = DistYards(cx, cy, s.x, s.y)
            -- Use true 3D walking-yard distance for the immediate next step (avoids mountains & rivers!)
            if isFirstPick and hasLiveWalkCosts then
                local wc = walkCostMap[StepCostKey(s)]
                if type(wc) == "number" and wc > 0 then
                    d = wc
                end
            end
            local mult = 1.0
            local bias = 0

            if s.kind == "turnin" then
                -- Never let a cross-zone turn-in hijack #1 ahead of real in-zone work (fixes q78823 Badlands->STV hijack)
                if s.crossMapTurnIn or (s.mapID and s.mapID ~= mapID and not s.forceInZone) then
                    bias = bias + 5000
                -- Never send the player trekking >450 yd across the map for a tiny-XP breadcrumb turn-in
                -- (e.g. 360 XP) that unlocks no active local follow-up!
                elseif s.isLowXpTurnIn and (not s.unlocksLocal) and d > 450 then
                    bias = bias + 1200
                -- Pillar 2: prioritize turn-ins that unlock a local follow-up chain
                elseif s.unlocksLocal then
                    mult = 0.62
                    bias = bias - 110
                else
                    mult = 0.76
                    -- Pillar 4: Batch Turn-Ins! Don't trek >220yd back to town for 1 isolated turn-in
                    -- when you have unfinished field objectives right beside you (<190yd) turning in at the same hub!
                    if d > 220 and closestFieldD <= 190 then
                        local sharesHub = false
                        for j = 1, #pool do
                            local other = pool[j]
                            if other.kind == "objective" and other.finishPt and other.finishPt.mapID == mapID
                                and DistYards(s.x, s.y, other.finishPt.x, other.finishPt.y) <= 180 then
                                sharesHub = true
                                break
                            end
                        end
                        if sharesHub then
                            bias = bias + 300
                        end
                    end
                end
            elseif s.kind == "accept" then
                if s.isBreadcrumb then
                    -- Pass-by pickup for in-zone breadcrumbs right beside you (<= 110 yd): free XP, zero detour!
                    if (not s.turnInMapID) and d <= 110 then
                        mult = 0.72
                        bias = bias - 120
                    elseif localRemaining then
                        bias = bias + 1200
                    else
                        mult = 0.80
                    end
                elseif s.crossMapTurnIn then
                    -- Always defer quests whose turn-in is on another map behind ALL local quests in this zone
                    -- so the quest log stays clean In-Site (they still appear at the end, clearly labeled).
                    bias = bias + 2000
                else
                    if s.overlapsField then
                        -- Pillar 1: Overlap Synergy! Pick up nearby hub quests going to the SAME camp before heading out!
                        mult = 0.58
                        bias = bias - 100
                    else
                        mult = (d <= 120) and 0.78 or 0.90
                    end
                    -- Hub / Building Accept Sweep: finish ALL '!' on the same NPC/object or building
                    -- before moving to another building, with a smooth ramp instead of a flat 65 yd cliff.
                    local sameGiver = (not isFirstPick) and prevNpcId ~= nil and s.npcId ~= nil
                        and s.npcId == prevNpcId and (prevKind == "accept" or prevKind == "turnin")
                    local sameSpot = (d <= 22)
                    local nearHub  = (d <= 185)
                    if sameGiver then
                        bias = bias - 260
                    elseif sameSpot then
                        bias = bias - 220
                    elseif d <= 65 then
                        bias = bias - math.floor(140 + (65 - d) * 1.2)
                    elseif d <= 120 then
                        bias = bias - math.floor((120 - d) * 0.8)
                    end
                    -- Don't trek across the zone for high-level pickups, but DO grab +2/+3 quests
                    -- cleanly while already standing at the same NPC, building, or town hub (<= 185 yd,
                    -- smoothly ramped out to 260 yd so wide plazas like Gadgetzan never hit a cliff).
                    local qlvl = tonumber(s.level)
                    local isSlightlyHigh = qlvl and qlvl == (playerLvl + 3)
                    local isTooHigh      = qlvl and qlvl >= (playerLvl + 4)
                    if s.isPassiveGather and not (sameGiver or sameSpot) then
                        bias = bias + (s.unlocksLocal and 400 or 1200)
                    end
                    if isSlightlyHigh and (sameGiver or sameSpot or nearHub) then
                        bias = bias + 25
                    elseif isSlightlyHigh and d < 260 and mode == "normal" then
                        local t = (d - 185) / 75
                        bias = bias + math.floor(25 + t * 875)
                    elseif mode == "normal" and qlvl and qlvl >= (playerLvl + 3) then
                        bias = bias + 900
                    elseif qlvl and (isSlightlyHigh or isTooHigh) and minLocalLvl <= playerLvl and localRemaining then
                        bias = bias + 280
                    end
                end
            else -- objective
                local recentlyProgressed = isFirstPick and (s.questID == lastProgressQuestID)
                    and ((GetTime and GetTime() or 0) - lastProgressAt <= 75) and (d <= 450)
                if recentlyProgressed then
                    -- Player/party literally just killed or looted for this quest right here!
                    mult = 0.20
                    bias = bias - 320
                elseif isFirstPick and d <= 135 then
                    -- Standing right inside this quest's camp: show it immediately on top!
                    mult = 0.40
                    bias = bias - 180
                else
                    -- Pillar 3: Respect the Held-Karp round-trip loop order among field camps
                    if s.loopRank and s.loopRank > minLoopRank then
                        bias = bias + (s.loopRank - minLoopRank) * 65
                    end
                    if d <= 120 then
                        bias = bias - 80
                    end
                end
                local qlvl = tonumber(s.level)
                local mobMax = tonumber(s.mobMax)
                local effLvl = math.max(qlvl or 0, mobMax or 0)
                if effLvl > 0 then
                    if effLvl <= playerLvl then
                        bias = bias - math.min(160, (playerLvl - effLvl + 1) * 40)
                    elseif effLvl > playerLvl then
                        -- Monotonic level bias: +1 => +110, +2 => +220 (never lets +2 beat +1!)
                        bias = bias + (effLvl - playerLvl) * 110
                    end
                end
                if s.crossMapTurnIn then
                    bias = bias + 1500
                end
            end

            -- Smooth mini-zone / hub cohesion: keep current cluster sticky without a harsh +650 cliff at 551 yd!
            if localRemaining then
                if s.isLocalHub and not s.isBreadcrumb then
                    mult = mult * 0.58
                elseif not s.isBreadcrumb then
                    local ramp = math.max(0, math.min(650, math.floor((d - localHubRadius) * 1.10)))
                    bias = bias + ramp
                end
            end

            if not (s.x and s.y) then
                bias = bias + 5000
            end

            -- Anti-jitter hysteresis: once Runepath commits to guiding you toward a turn-in or camp,
            -- keep it locked so walking along a road never makes it change its mind halfway there!
            -- Safety guard: NEVER let lockBonus drag the player back >380 yd when another real step
            -- is more than 2x closer (e.g. walking from Steamwheedle Port into Gadgetzan!).
            if isFirstPick and prevTopKey and StepCostKey(s) == prevTopKey then
                local overriddenByCloser = (d > 380 and closestAnyD < d * 0.55)
                if not overriddenByCloser then
                    local lockBonus = (s.kind == "turnin") and 480 or (fromWalkCost and 380 or 320)
                    bias = bias - lockBonus
                end
            end

            local score = d * mult + bias
            if score < bestScore then
                bestScore = score
                bestIdx = i
            end
        end

        local pick = table.remove(pool, bestIdx)
        Router.steps[#Router.steps + 1] = pick
        isFirstPick = false
        if pick.x and pick.y then
            cx, cy = pick.x, pick.y
        end
        if (pick.kind == "accept" or pick.kind == "turnin") and not pick.crossMapTurnIn then
            prevNpcId = pick.npcId
            prevKind  = pick.kind
        else
            prevNpcId = nil
            prevKind  = nil
        end
    end
    -- Chain highField by nearest-neighbor from the LAST actual step (cx, cy) instead of startX/startY
    -- while keeping passive-gather / AH quests last, eliminating massive backtracks across the map.
    if #highField > 0 then
        local activeHigh, passiveHigh = {}, {}
        for hi = 1, #highField do
            local hs = highField[hi]
            if hs.isPassiveGather then
                passiveHigh[#passiveHigh + 1] = hs
            else
                activeHigh[#activeHigh + 1] = hs
            end
        end
        if #activeHigh > 0 then
            -- Danger-aware nearest-neighbor chain from (cx, cy): prevents skull/red quests from
            -- jumping ahead of a nearby +3 quest while eliminating West->East backtracks!
            local rem = {}
            for ai = 1, #activeHigh do rem[ai] = activeHigh[ai] end
            while #rem > 0 do
                local bestI, bestCost = 1, math.huge
                for ri = 1, #rem do
                    local s = rem[ri]
                    local d = (s.x and s.y) and DistYards(cx, cy, s.x, s.y) or 9999
                    local effLvl = math.max(tonumber(s.mobMax) or 0, tonumber(s.level) or 0)
                    local cost = d + math.max(0, effLvl - (playerLvl + 2)) * 450
                    if cost < bestCost then bestCost, bestI = cost, ri end
                end
                local pickH = table.remove(rem, bestI)
                Router.steps[#Router.steps + 1] = pickH
                if pickH.x and pickH.y then cx, cy = pickH.x, pickH.y end
            end
        end
        if #passiveHigh > 0 then
            passiveHigh = OrderNearest(passiveHigh, cx, cy)
            AppendList(passiveHigh)
        end
    end

    -- Innovation 4C: Lightweight 2-opt TSP refinement over consecutive active field objectives
    -- (leaves step #1 untouched so hysteresis lock stays rock-solid; reduces cross-zone zig-zag!).
    if #Router.steps >= 4 then
        local function StepDist(a, b)
            if not (a and b and a.x and a.y and b.x and b.y) then return 9999 end
            return DistYards(a.x, a.y, b.x, b.y)
        end
        local runStart = nil
        local function OptimizeRun(i0, i1)
            if i1 - i0 < 1 then return end -- need >= 2 steps to swap or reverse
            local improved = true
            local passes = 0
            while improved and passes < 6 do
                improved = false
                passes = passes + 1
                for i = i0, i1 - 1 do
                    for j = i + 1, i1 do
                        local before = Router.steps[i - 1]
                        local a, b = Router.steps[i], Router.steps[j]
                        local after = Router.steps[j + 1]
                        local curLen = StepDist(before, a) + (after and StepDist(b, after) or 0)
                        local newLen = StepDist(before, b) + (after and StepDist(a, after) or 0)
                        if newLen + 15 < curLen then
                            -- Invariant guard: never push an overlapping accept AFTER its objective,
                            -- and never split an adjacent sameGiver NPC cluster!
                            local okSwap = true
                            local l, r = i, j
                            local prevStep = (i > 1) and Router.steps[i - 1] or nil
                            local nextStep = (j < #Router.steps) and Router.steps[j + 1] or nil
                            local prevGiver = prevStep and prevStep.npcId
                            local curIGiver = a and a.npcId
                            local nextGiver = nextStep and nextStep.npcId
                            local curJGiver = b and b.npcId
                            local prevIsNpc = prevStep and (prevStep.kind == "accept" or prevStep.kind == "turnin")
                            local nextIsNpc = nextStep and (nextStep.kind == "accept" or nextStep.kind == "turnin")
                            if (prevIsNpc and prevGiver and prevGiver == curIGiver and a.kind == "accept")
                                or (nextIsNpc and nextGiver and nextGiver == curJGiver and b.kind == "accept") then
                                okSwap = false
                            end
                            if okSwap then
                                local posOf = {}
                                for k = i0, i1 do
                                    local mapped = (k >= i and k <= j) and (i + j - k) or k
                                    local stK = Router.steps[k]
                                    if stK and stK.kind == "objective" and stK.questID then
                                        posOf[stK.questID] = mapped
                                    end
                                end
                                for k = i, j do
                                    local stK = Router.steps[k]
                                    if stK and stK.kind == "accept" and stK.overlapObjIDs then
                                        local newPos = i + j - k
                                        for objQid in pairs(stK.overlapObjIDs) do
                                            if posOf[objQid] and newPos > posOf[objQid] then
                                                okSwap = false
                                                break
                                            end
                                        end
                                        if not okSwap then break end
                                    end
                                end
                            end
                            if okSwap then
                                while l < r do
                                    Router.steps[l], Router.steps[r] = Router.steps[r], Router.steps[l]
                                    l = l + 1
                                    r = r - 1
                                end
                                improved = true
                            end
                        end
                    end
                end
            end
        end
        local runKey = nil
        for idx = 2, #Router.steps do
            local st = Router.steps[idx]
            local eligible = st and (st.kind == "objective" or st.kind == "accept")
                and not st.isPassiveGather and not st.isLocalHub
                and not st.crossMapTurnIn and not st.isBreadcrumb
                and st.x and st.y
            local curKey = eligible and (st.isOverLevel and "H" or "N") or nil
            if curKey then
                if not runStart then
                    runStart, runKey = idx, curKey
                elseif curKey ~= runKey then
                    OptimizeRun(runStart, idx - 1)
                    runStart, runKey = idx, curKey
                end
            else
                if runStart then
                    OptimizeRun(runStart, idx - 1)
                    runStart, runKey = nil, nil
                end
            end
        end
        if runStart then
            OptimizeRun(runStart, #Router.steps)
        end
    end

    -- Populate Router.nearby with immediate ! / ? NPCs within 85 yd (informational / zero mid-walk hijack)
    if hasPlayerPos then
        local nearRadius = math.min(tonumber(cfg.hereRadius) or 220, 85)
        for i = 1, #Router.steps do
            local st = Router.steps[i]
            if st and (st.kind == "accept" or st.kind == "turnin") and (not st.crossMapTurnIn) and (not st.turnInMapID) and st.x and st.y then
                local dPlayer = DistYards(effPx, effPy, st.x, st.y)
                if dPlayer <= nearRadius then
                    st.distYards = math.floor(dPlayer + 0.5)
                    Router.nearby[#Router.nearby + 1] = st
                end
            end
        end
        table.sort(Router.nearby, function(a, b)
            return (a.distYards or 9999) < (b.distYards or 9999)
        end)
    end

    -- Detect co-located active objective quests right here in the player's current area (multi-quest overlap!)
    if hasPlayerPos and #Router.steps >= 2 then
        local primary = Router.steps[1]
        for i = 2, #Router.steps do
            local st = Router.steps[i]
            if st.kind == "objective" and not st.isPassiveGather and st.questID and st.questID ~= (primary and primary.questID)
                and st.x and st.y then
                local dPlayer = DistYards(effPx, effPy, st.x, st.y)
                if dPlayer <= 135 then
                    st.distYards = math.floor(dPlayer + 0.5)
                    Router.coLocated[#Router.coLocated + 1] = st
                end
            end
        end
        table.sort(Router.coLocated, function(a, b)
            return (a.distYards or 9999) < (b.distYards or 9999)
        end)
    end

    -- Pillar 5: Async 3D real walking-distance measurement via Runepath_Nav FindMany (0 frame lag!)
    if not fromWalkCost and curWalkKey and curWalkKey ~= walkCostKey and curWalkKey ~= walkCostInFlightKey
        and #Router.steps >= 2 and WF.PathEngine and WF.PathEngine.FindManyAsync
        and WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld then
        local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
        if pInst and pwx and pwy and WF.PathEngine.Is3DReady and WF.PathEngine.Is3DReady(pInst) then
            local targets, keys = {}, {}
            local maxProbe = math.min(#Router.steps, 14)
            for i = 1, maxProbe do
                local st = Router.steps[i]
                if st and st.kind ~= "done" and st.mapID == mapID and st.x and st.y then
                    local tInst, twx, twy = WF.Nav.MapToWorld(st.mapID, st.x, st.y)
                    if tInst == pInst and twx and twy then
                        targets[#targets + 1] = { x = twx, y = twy }
                        keys[#keys + 1] = StepCostKey(st)
                    end
                end
            end
            if #targets >= 2 then
                walkCostInFlightKey = curWalkKey
                local startModeKey = modeKey
                local fromZ = WF.Nav.GetTrackedZ and WF.Nav.GetTrackedZ() or nil
                WF.PathEngine.FindManyAsync(pInst, pwx, pwy, targets, function(costs)
                    if walkCostInFlightKey ~= curWalkKey then return end
                    local curManual = (WF.db and WF.db.guideMode == "manual") and "M" or "A"
                    if curManual ~= startModeKey or Router.activeMapID ~= mapID then
                        walkCostInFlightKey = nil
                        return
                    end
                    walkCostInFlightKey = nil
                    if type(costs) ~= "table" then return end
                    wipe(walkCostMap)
                    walkCostKey = curWalkKey
                    local anyMeasured = false
                    for i = 1, #keys do
                        local c = costs[i]
                        if type(c) == "number" and c > 0 then
                            walkCostMap[keys[i]] = c
                            anyMeasured = true
                        end
                    end
                    if anyMeasured then
                        -- Keep hysteresis lock intact once a #1 step is chosen so FindManyAsync never
                        -- flip-flops opinions while standing still or right after /reload!
                        Router.Rebuild(true, false)
                    end
                end, fromZ)
            end
        end
    end

    -- 5. Clean end-of-zone summary step if nothing left
    if #Router.steps == 0 then
        local skippedHere = Router.CountSkippedInMap(mapID)
        if isManualMode then
            Router.steps[1] = {
                kind  = "done",
                title = WF.L("Manual Mode", "Modo Manual"),
                note  = WF.L("Accept any quest in this zone and Runepath will optimize your route.",
                             "Acepta cualquier misión en esta zona y Runepath optimizará tu ruta."),
                mapID = mapID,
            }
        elseif (not zone) and WF.ZoneIndex.ready then
            local totalLog = (WF.Engine.CountTotalActiveQuests and WF.Engine.CountTotalActiveQuests()) or 0
            if totalLog > 0 then
                Router.steps[1] = {
                    kind           = "done",
                    isCapitalEmpty = true,
                    otherActive    = totalLog,
                    title          = WF.L("In Capital City", "En capital"),
                    note           = string.format(
                        WF.L("You have %d active quests in other zones — open /rp.",
                             "Tienes %d misiones activas en otras zonas — abre /rp."),
                        totalLog
                    ),
                    mapID          = mapID,
                }
            else
                Router.steps[1] = {
                    kind           = "done",
                    isCapitalEmpty = true,
                    otherActive    = 0,
                    title          = WF.L("No Quests Here", "Sin misiones aquí"),
                    note           = WF.L("Open /rp to pick a leveling zone for your level.",
                                          "Abre /rp para elegir una zona para tu nivel."),
                    mapID          = mapID,
                }
            end
        elseif isLogFull then
            Router.steps[1] = {
                kind  = "done",
                title = WF.L("Quest Log Full", "Registro lleno"),
                note  = WF.L("Turn in or free a quest slot to accept new quests here.",
                             "Entrega o libera un hueco para aceptar nuevas misiones aquí."),
                mapID = mapID,
            }
        else
            Router.steps[1] = {
                kind  = "done",
                title = (skippedHere > 0)
                    and WF.L("All Steps Skipped", "Pasos omitidos")
                    or  WF.L("Zone Completed", "Mapa completado"),
                note  = (skippedHere > 0)
                    and WF.L("Click below to restore skipped quests.", "Haz clic abajo para restaurar las omitidas.")
                    or  WF.L("Open Radar (/rp) to pick your next zone.", "Abre el Radar (/rp) para elegir otra zona."),
                mapID = mapID,
            }
        end
    end

    local s1 = Router.steps[1]
    if s1 then
        WF.Log("ROUTE", string.format("map=%d steps=%d nearby=%d #1=%s q=%s '%s' (%.1f,%.1f)",
            mapID, #Router.steps, #Router.nearby, tostring(s1.kind), tostring(s1.questID or "-"),
            tostring(s1.title or ""), tonumber(s1.x) or 0, tonumber(s1.y) or 0))
    end

    if not Router._preEmitMarked and WF.PerfMark then
        Router._preEmitMarked = true
        WF.PerfMark("ROUTER_PRE_EMIT", nil, "steps=" .. tostring(#Router.steps))
    end
    WF.Emit("ROUTE_UPDATED", isProximity and { proximity = true } or nil)
end

-- Build ranked list of all zones for Map Radar
function Router.BuildRankedZones()
    local list = {}
    if not WF.ZoneIndex.ready then return list end

    local cfg       = WF.db or {}
    local playerLvl = UnitLevel("player") or 1
    local mode      = cfg.mode or "normal"
    local elites    = cfg.elites == true
    local escorts   = (cfg.escorts ~= false)
    local sameCont  = cfg.sameContFirst ~= false

    local curMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local curCont = WF.Data.GetContinentKey(curMap)

    for _, z in ipairs(WF.ZoneIndex.zoneList) do
        local ev = WF.Engine.EvaluateZone(z, playerLvl, mode, elites, escorts)
        if ev.avail > 0 or ev.active > 0 or z.mapID == curMap or z.mapID == Router.activeMapID then
            ev.isCurrentMap  = (z.mapID == curMap)
            ev.isSelected    = (z.mapID == Router.activeMapID)
            ev.sameContinent = (curCont ~= nil and z.continent == curCont)
            list[#list + 1] = ev
        end
    end

    table.sort(list, function(a, b)
        if sameCont and (a.sameContinent ~= b.sameContinent) then return a.sameContinent end
        if a.avail ~= b.avail then return a.avail > b.avail end
        if a.active ~= b.active then return a.active > b.active end
        return a.zone.name < b.zone.name
    end)

    Router.rankedZones = list
    return list
end

function Router.GetCurrentStep()
    return Router.steps[1]
end

-- Auto-update hooks
local firstRouterDone = false
WF.On("INDEX_READY", function()
    local t0 = debugprofilestop and debugprofilestop() or 0
    Router.Rebuild()
    if not firstRouterDone then
        firstRouterDone = true
        if WF.PerfMark then
            WF.PerfMark("FIRST_ROUTER_DONE", (debugprofilestop and debugprofilestop() - t0) or 0,
                "steps=" .. tostring(#(Router.steps or {})))
        end
    end
end)

WF.On("STATE_CHANGED", function()
    if WF.ZoneIndex.ready then
        Router.Rebuild()
    end
end)

WF.On("ZONE_CHANGED", function()
    if not WF.ZoneIndex.ready then return end
    Router.Rebuild()
end)
