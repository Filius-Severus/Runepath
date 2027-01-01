-- =============================================================================
-- Runepath // Engine
-- Live player state evaluation: quest status, difficulty colors, reachable
-- prereq chains, safe-level mob spawn filtering, and live unknown-quest scan.
-- =============================================================================

local _, WF = ...

local Engine = {}
WF.Engine = Engine

local eliteQuestCache = {}

local function IsAllEliteNpcs(npcList)
    if type(npcList) ~= "table" or #npcList == 0 then return false end
    for i = 1, #npcList do
        local npc = npcList[i]
        local r = npc and tonumber(npc.rank) or 0
        if r ~= 1 and r ~= 3 then return false end
    end
    return true
end

function Engine.IsEliteOrGroupQuest(q, mapID, skipFuzzyNpcScan)
    if not q then return false end
    local qt = tonumber(q.type) or 0
    if qt == 1 or qt == 62 or qt == 81 then return true end
    local qid = q.id
    if qid and eliteQuestCache[qid] ~= nil then
        return eliteQuestCache[qid]
    end
    local isEl = false
    local usedFuzzy = false
    local DB = WF.Data
    if DB and type(q.objectives) == "table" then
        for _, obj in ipairs(q.objectives) do
            if obj.kind == "kill" and obj.target then
                local npc = DB.GetNPC and DB.GetNPC(obj.target)
                local r = npc and tonumber(npc.rank) or 0
                if r == 1 or r == 3 then
                    isEl = true
                    break
                end
            elseif obj.kind == "item" and obj.target then
                local it = DB.GetItem and DB.GetItem(obj.target)
                if it then
                    local droppers = {}
                    if type(it.sources) == "table" and #it.sources > 0 then
                        for _, src in ipairs(it.sources) do
                            if src.kind == "npc" and src.id and DB.GetNPC then
                                local npc = DB.GetNPC(src.id)
                                if npc then droppers[#droppers + 1] = npc end
                            end
                        end
                    elseif (not skipFuzzyNpcScan) and mapID and it.name and DB.FindMatchingZoneMobs then
                        usedFuzzy = true
                        local matched = DB.FindMatchingZoneMobs(it.name, mapID)
                        if matched then
                            for _, npc in ipairs(matched) do
                                droppers[#droppers + 1] = npc
                            end
                        end
                    end
                    if #droppers > 0 and IsAllEliteNpcs(droppers) then
                        isEl = true
                        break
                    end
                end
            end
        end
    end
    if qid and (not skipFuzzyNpcScan or isEl or not usedFuzzy) then
        eliteQuestCache[qid] = isEl
    end
    return isEl
end

-- Curated Classic/Forever escort quests + event-objective escort heuristic
local ESCORT_QUEST_IDS = {
    [155]=1,[219]=1,[309]=1,[435]=1,[516]=1,[648]=1,[660]=1,[665]=1,[731]=1,[836]=1,
    [863]=1,[898]=1,[938]=1,[994]=1,[995]=1,[1222]=1,[1270]=1,[1324]=1,[1440]=1,[1560]=1,
    [1878]=1,[2742]=1,[2767]=1,[2845]=1,[3367]=1,[3382]=1,[3525]=1,[4245]=1,[4261]=1,[4322]=1,
    [4770]=1,[4901]=1,[4904]=1,[5203]=1,[5321]=1,[5821]=1,[5943]=1,[5944]=1,[6132]=1,[6403]=1,
    [6482]=1,[6523]=1,[6544]=1,[6641]=1,
    -- WoW Forever custom escort quests (Riverglades)
    [94861]=1,[94963]=1,
}

function Engine.IsEscortQuest(q)
    if not q then return false end
    if q.id and ESCORT_QUEST_IDS[q.id] then return true end
    local hasEvent = false
    if type(q.objectives) == "table" then
        for _, obj in ipairs(q.objectives) do
            if obj.kind == "event" and not obj.target then
                hasEvent = true
                local ot = type(obj.text) == "string" and obj.text:lower() or ""
                if ot:find("go with ", 1, true) or ot:find("escort ", 1, true)
                    or ot:find("escape", 1, true) or ot:find("rescue", 1, true)
                    or ot:find("follow ", 1, true) or ot:find("protect ", 1, true) then
                    return true
                end
            end
        end
    end
    if not hasEvent then return false end
    local nm = type(q.name) == "string" and q.name:lower() or ""
    if nm:find("escort", 1, true) or nm:find("rescue", 1, true) or nm:find("escape", 1, true)
        or nm:find("protect", 1, true) or nm:find("oox%-") or nm:find("free from", 1, true) then
        return true
    end
    return false
end

function Engine.IsQuestEscort(qId, entry)
    if entry and entry.isEscort then return true end
    if qId and ESCORT_QUEST_IDS[qId] then return true end
    if qId and WF.Data and WF.Data.GetQuest then
        local q = WF.Data.GetQuest(qId)
        if q and Engine.IsEscortQuest(q) then return true end
    end
    if qId and WF.Data and WF.Data.GetLiveObjectives then
        local live = WF.Data.GetLiveObjectives(qId)
        if type(live) == "table" then
            for _, ln in ipairs(live) do
                local t = type(ln) == "string" and ln:lower() or ""
                if (t:find("go with ", 1, true) and (t:find("save ", 1, true) or t:find("rescue ", 1, true) or t:find("escape", 1, true)))
                    or (t:find("help ", 1, true) and t:find("escape", 1, true))
                    or (t:find("escort ", 1, true)) then
                    return true
                end
            end
        end
    end
    return false
end

-- Classic / WoW Forever grey cutoff (matches Blizzard quest difficulty colors)
function Engine.GetGreyMaxLevel(playerLvl)
    playerLvl = tonumber(playerLvl) or 1
    if playerLvl <= 5 then return 0
    elseif playerLvl <= 39 then return playerLvl - math.floor(playerLvl / 10) - 5
    elseif playerLvl <= 59 then return playerLvl - math.floor(playerLvl / 5) - 1
    else return 51 end
end

-- Typical full-reward quest XP curve for Classic/Forever (used as baseline when DB xp is missing/0)
function Engine.ExpectedQuestXP(playerLvl)
    local lvl = tonumber(playerLvl) or 1
    return math.max(150, lvl * 95 - 200)
end

-- Classic/Forever quest XP scaling relative to player level
function Engine.ScaleQuestXP(baseXp, qlvl, playerLvl)
    local xp = tonumber(baseXp) or 0
    if xp <= 0 then return 0 end
    local diff = (tonumber(playerLvl) or 1) - (tonumber(qlvl) or tonumber(playerLvl) or 1)
    if diff <= 5 then return xp
    elseif diff == 6 then return xp * 0.80
    elseif diff == 7 then return xp * 0.60
    elseif diff == 8 then return xp * 0.40
    elseif diff == 9 then return xp * 0.20
    else return xp * 0.10 end
end

function Engine.GetDifficultyColor(qlvl, playerLvl)
    if not qlvl then return "yellow" end
    local greyMax = Engine.GetGreyMaxLevel(playerLvl)
    if qlvl > (playerLvl + 4) then
        return "red"
    elseif qlvl > (playerLvl + 2) then
        return "orange"
    elseif qlvl >= (playerLvl - 2) then
        return "yellow"
    elseif qlvl > greyMax then
        return "green"
    else
        return "grey"
    end
end

function Engine.IsQuestInMode(qlvl, playerLvl, mode)
    if not qlvl then return true end
    local greyMax = Engine.GetGreyMaxLevel(playerLvl)
    if mode == "all" then
        return qlvl <= (playerLvl + 4)
    elseif mode == "orange" then
        return (qlvl > greyMax) and (qlvl <= (playerLvl + 4))
    else
        -- "normal": strictly Green + Yellow
        return (qlvl > greyMax) and (qlvl <= (playerLvl + 2))
    end
end

function Engine.IsCompleted(questID)
    if not questID then return false end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, res = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        if ok then return res == true end
    end
    return false
end

function Engine.IsOnQuest(questID)
    if not questID then return false end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, res = pcall(C_QuestLog.IsOnQuest, questID)
        if ok then return res == true end
    end
    return false
end

function Engine.IsQuestReadyToTurnIn(questID)
    if not Engine.IsOnQuest(questID) then return false end

    local apiReady = false
    if C_QuestLog then
        if C_QuestLog.ReadyForTurnIn then
            local ok, r = pcall(C_QuestLog.ReadyForTurnIn, questID)
            if ok and r == true then apiReady = true end
        end
        if not apiReady and C_QuestLog.IsComplete then
            local ok, c = pcall(C_QuestLog.IsComplete, questID)
            if ok and c == true then apiReady = true end
        end
    end
    if not apiReady then return false end

    -- Classic/Forever quirk: material turn-in quests (e.g. "20x Mageweave Cloth") often report
    -- ReadyForTurnIn/IsComplete == true even when the player does not have the required items in bags!
    local q = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(questID)
    if q and type(q.objectives) == "table" then
        for _, obj in ipairs(q.objectives) do
            if obj.kind == "item" and obj.target and obj.target > 0 then
                local need = tonumber(obj.count) or 1
                -- Must be in bags (includeBank = false) to actually hand in to the NPC
                local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(obj.target, false))
                    or (GetItemCount and GetItemCount(obj.target, false)) or 0
                if have < need then
                    return false
                end
            end
        end
    end

    -- Also double-check live WoW objectives (if any objective is explicitly not finished, not ready!)
    local live = WF.Data and WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(questID)
    if type(live) == "table" and #live > 0 then
        for _, lo in ipairs(live) do
            if lo.finished == false then
                return false
            end
        end
    end

    return true
end

function Engine.GetPlayerPosition()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then
        return nil, nil, nil
    end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or WF.IsSecret(mapID) then return nil, nil, nil end
    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
    if not pos then return mapID, nil, nil end
    local x, y = pos:GetXY()
    if not x or not y or WF.IsSecret(x) or WF.IsSecret(y) then return mapID, nil, nil end
    return mapID, x * 100, y * 100
end

-- Check whether a quest's prerequisites are satisfied (supports "all" and "any" modes)
function Engine.ArePrereqsMet(prereqs, extraReachable)
    if type(prereqs) ~= "table" or #prereqs == 0 then return true end
    local hasAnyGroup = false
    local anySatisfied = false

    for _, p in ipairs(prereqs) do
        local pid = p.quest
        if pid then
            -- For immediate acceptance (extraReachable == nil), prerequisite MUST be COMPLETED, not merely active!
            local met = Engine.IsCompleted(pid) or (extraReachable and (Engine.IsOnQuest(pid) or extraReachable[pid]))
            if p.mode == "any" then
                hasAnyGroup = true
                if met then anySatisfied = true end
            else
                -- "all" mode (ignore optional breadcrumbs if another prereq isn't needed)
                if not met and not p.breadcrumb then
                    return false
                end
            end
        end
    end
    if hasAnyGroup and not anySatisfied then
        return false
    end
    return true
end

-- Check if a breadcrumb quest is permanently obsolete because its follow-up is already active or completed
function Engine.IsBreadcrumbObsolete(questID)
    local blockers = WF.ZoneIndex and WF.ZoneIndex.breadcrumbBlockedBy and WF.ZoneIndex.breadcrumbBlockedBy[questID]
    if not blockers then return false end
    for i = 1, #blockers do
        local fid = blockers[i]
        if Engine.IsOnQuest(fid) or Engine.IsCompleted(fid) then
            return true
        end
    end
    return false
end

-- True only when a border-rehomed point actually projects near targetMapID ([-15% .. 115%]),
-- rejecting distant false positives like STV Hemet Nesingwary tagged under Badlands (q78823).
function Engine.IsBorderReallyOnMap(pt, targetMapID, flag)
    if not flag then return false end
    if not (pt and pt.mapID and pt.mapID ~= targetMapID) then return false end
    if pt.x and pt.y and WF.Nav and WF.Nav.MapToWorld and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D then
        local fInst, fwx, fwy = WF.Nav.MapToWorld(pt.mapID, pt.x, pt.y)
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

-- Single source of truth for quest/mob danger threshold across Engine, AtlasLens, Router & live scanner.
function Engine.GetSafeMaxMobLevel(playerLvl, mode)
    local pLvl = tonumber(playerLvl) or (UnitLevel and UnitLevel("player")) or 1
    local m = mode or (WF.db and WF.db.mode) or "normal"
    return (m == "normal") and (pLvl + 2) or (pLvl + 4)
end

-- Locale-safe Classic/Forever + Retail profession check (keyed by canonical skillID -> base spellID).
local PROF_SPELLS = {
    [165] = 2108, -- Leatherworking
    [164] = 2018, -- Blacksmithing
    [171] = 2259, -- Alchemy
    [202] = 4036, -- Engineering
    [197] = 3908, -- Tailoring
    [333] = 7411, -- Enchanting
    [185] = 2550, -- Cooking
    [356] = 7620, -- Fishing
    [129] = 3273, -- First Aid
}
local profCache, profCacheValid = {}, false

function Engine.InvalidateProfessions()
    wipe(profCache)
    profCacheValid = false
end

local function RefreshProfessions()
    wipe(profCache)
    local foundAny = false
    if GetNumSkillLines and GetSkillLineInfo then
        local byName = {}
        for sid, spId in pairs(PROF_SPELLS) do
            local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spId))
                or (GetSpellInfo and GetSpellInfo(spId))
            if type(name) == "string" and name ~= "" and not (WF.IsSecret and WF.IsSecret(name)) then
                byName[name:lower()] = sid
            end
        end
        local n = GetNumSkillLines() or 0
        if n > 0 then
            foundAny = true
            for i = 1, n do
                local name, isHeader = GetSkillLineInfo(i)
                if (not isHeader) and type(name) == "string" and name ~= "" and not (WF.IsSecret and WF.IsSecret(name)) then
                    local clean = name:gsub("%s*%b()%s*$", ""):lower()
                    local sid = byName[clean]
                    if sid then profCache[sid] = true end
                end
            end
        end
        if foundAny then profCacheValid = true end
        return
    end
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, #list do
            local idx = list[i]
            if idx then
                foundAny = true
                local sid = select(7, GetProfessionInfo(idx))
                if sid then profCache[sid] = true end
            end
        end
        if foundAny then profCacheValid = true end
    end
end

function Engine.HasProfession(skillID)
    if not skillID then return true end
    if not profCacheValid then RefreshProfessions() end
    return profCache[skillID] == true
end

function Engine.IsQuestAllowedForProfessions(qId)
    local map = WF.RunepathFixes and WF.RunepathFixes.professionQuests
    local reqSkill = map and map[qId]
    if not reqSkill then return true end
    return Engine.HasProfession(reqSkill)
end

-- Build global set of ALL active quests ready to turn in (covers cross-zone breadcrumbs unlocking local chains!)
function Engine.BuildGlobalReadyActiveSet()
    local set = {}
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
        return set
    end
    local n = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, n do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not (WF.IsSecret and WF.IsSecret(info.questID)) then
            local qId = info.questID
            if Engine.IsQuestReadyToTurnIn(qId) then
                set[qId] = true
            end
        end
    end
    return set
end

-- Evaluate a zone's live quest counts (for Map Radar & Wayfinder)
function Engine.EvaluateZone(zone, playerLvl, mode, includeElites, includeEscorts, globalReadyIds)
    if includeEscorts == nil then
        includeEscorts = (not WF.db) or (WF.db.escorts ~= false)
    end
    local candidates = {}
    local activeCount = 0
    local activeLocal = 0
    local activeTough = 0
    local readyCount  = 0
    local doneCount   = 0
    local hiddenOpt, hiddenHigh, hiddenGrey, hiddenPre = 0, 0, 0, 0

    local greyMax = Engine.GetGreyMaxLevel(playerLvl)
    local readyActiveIds = globalReadyIds or Engine.BuildGlobalReadyActiveSet()

    for _, entry in ipairs(zone.quests) do
        local qId = entry.id
        if Engine.IsCompleted(qId) or Engine.IsBreadcrumbObsolete(qId) then
            doneCount = doneCount + 1
        elseif Engine.IsOnQuest(qId) then
            local skipped = WF.char and WF.char.skippedQuests and WF.char.skippedQuests[qId]
            if not skipped then
                if Engine.IsQuestReadyToTurnIn(qId) then
                    local fp = entry.finishPt
                    local finBorderOk = Engine.IsBorderReallyOnMap(fp, zone.mapID, entry.finishBorderRehomed)
                    if (not fp) or (not fp.mapID) or fp.mapID == zone.mapID or finBorderOk then
                        activeCount = activeCount + 1
                        readyCount = readyCount + 1
                    end
                else
                    local isDisabledEscort = (not includeEscorts) and Engine.IsQuestEscort(qId, entry)
                    if isDisabledEscort then
                        hiddenOpt = hiddenOpt + 1
                    else
                        activeCount = activeCount + 1
                        activeLocal = activeLocal + 1
                        local ql = tonumber(entry.level)
                        if ql and ql > (playerLvl + 2) then
                            activeTough = activeTough + 1
                        end
                    end
                end
            end
        else
            local skipped = WF.char and WF.char.skippedQuests and WF.char.skippedQuests[qId]
            local sp = entry.startPt
            local startOk = sp and (sp.mapID == zone.mapID or Engine.IsBorderReallyOnMap(sp, zone.mapID, entry.borderRehomed))
            if not skipped and startOk then
                local ql = entry.level
                local isHiddenElite = entry.isGroup
                if (not isHiddenElite) and (not includeElites) and WF.Data and WF.Data.GetQuest then
                    isHiddenElite = Engine.IsEliteOrGroupQuest(WF.Data.GetQuest(qId), zone.mapID, true)
                end
                if isHiddenElite and not includeElites then
                    hiddenOpt = hiddenOpt + 1
                elseif entry.isEscort and not includeEscorts then
                    hiddenOpt = hiddenOpt + 1
                elseif not Engine.IsQuestAllowedForProfessions(qId) then
                    hiddenOpt = hiddenOpt + 1
                elseif entry.minLevel and entry.minLevel > playerLvl then
                    hiddenHigh = hiddenHigh + 1
                elseif not Engine.IsQuestInMode(ql, playerLvl, mode) then
                    if ql <= greyMax then
                        hiddenGrey = hiddenGrey + 1
                    else
                        hiddenHigh = hiddenHigh + 1
                    end
                else
                    candidates[#candidates + 1] = entry
                end
            end
        end
    end

    local reachable = {}
    local changed = true
    while changed do
        changed = false
        for _, entry in ipairs(candidates) do
            if not reachable[entry.id] and Engine.ArePrereqsMet(entry.prereqs, reachable) then
                reachable[entry.id] = entry
                changed = true
            end
        end
    end

    local isExtMap, isToughMap, isGreyMap, qWeightMap = {}, {}, {}, {}
    local orange, yellow, green, grey = 0, 0, 0, 0
    local comfyAvail, toughAvail = 0, 0
    local localAvail, extAvail = 0, 0
    local availLevels = {}
    local expectedXp = Engine.ExpectedQuestXP(playerLvl)
    local xpKnownCount, estXpTotal, rawNonGreyW, xpNonGreyW = 0, 0, 0, 0

    for _, entry in ipairs(candidates) do
        if reachable[entry.id] then
            local qId = entry.id
            local fp = entry.finishPt
            local finBorderOk = Engine.IsBorderReallyOnMap(fp, zone.mapID, entry.finishBorderRehomed)
            local isExt = (fp and fp.mapID and fp.mapID ~= zone.mapID and (not finBorderOk)) and true or false
            local col = Engine.GetDifficultyColor(entry.level, playerLvl)
            local qlvl = tonumber(entry.level)
            local isTough = (qlvl and qlvl > (playerLvl + 2)) and true or false
            local isGrey = (col == "grey")

            isExtMap[qId]   = isExt
            isToughMap[qId] = isTough
            isGreyMap[qId]  = isGrey

            local w
            if isGrey then w = 0.15
            elseif isTough then w = 0.35
            elseif col == "green" then w = 0.82
            elseif col == "orange" then w = 1.00
            else w = 1.10 end
            qWeightMap[qId] = w

            if isExt then
                if not isGrey then extAvail = extAvail + 1 end
            else
                if col == "orange" then orange = orange + 1
                elseif col == "yellow" then yellow = yellow + 1
                elseif col == "green" then green = green + 1
                else grey = grey + 1 end
                if not isGrey then
                    localAvail = localAvail + 1
                    if isTough then toughAvail = toughAvail + 1 else comfyAvail = comfyAvail + 1 end
                    if qlvl and qlvl > 0 then availLevels[#availLevels + 1] = qlvl end
                    local rawXp = tonumber(entry.xp)
                    if rawXp == nil and WF.Data and WF.Data.GetQuest then
                        local qd = WF.Data.GetQuest(qId)
                        rawXp = qd and tonumber(qd.xp) or 0
                    end
                    local baseW = isTough and 0.35 or ((col == "green") and 0.78 or 1.15)
                    local mult = 1.0
                    if rawXp and rawXp > 0 then
                        xpKnownCount = xpKnownCount + 1
                        estXpTotal = estXpTotal + Engine.ScaleQuestXP(rawXp, qlvl, playerLvl)
                        mult = math.max(0.30, math.min(1.35, rawXp / expectedXp))
                    else
                        estXpTotal = estXpTotal + Engine.ScaleQuestXP(expectedXp, qlvl, playerLvl)
                    end
                    rawNonGreyW = rawNonGreyW + baseW
                    xpNonGreyW = xpNonGreyW + (baseW * mult)
                end
            end
        else
            hiddenPre = hiddenPre + 1
        end
    end

    -- BFS prerequisite depth & bottleneck propagation (unified units, zero double-count!)
    local qMeta = {}
    local function ComputeMetaFor(entry)
        local qId = entry.id
        local extSelf = isExtMap[qId] == true
        local toughSelf = isToughMap[qId] == true
        local pres = entry.prereqs
        if type(pres) ~= "table" or #pres == 0 then
            return { depth = 0, readyUnlock = false, toughGated = toughSelf, extGated = extSelf }
        end
        local maxDepth, hasAny, anyDone = 0, false, false
        local anyReadyUnlock, anyToughGate, anyExtGate = false, false, false
        local bestAnyDepth, bestAnyReady, bestAnyTough, bestAnyExt = 999, false, true, true
        local neededAll = false

        for _, p in ipairs(pres) do
            local pid = p and p.quest
            if pid and not p.breadcrumb then
                local pCompleted = Engine.IsCompleted(pid)
                local pReady = (not pCompleted) and (readyActiveIds[pid] == true)
                local pOnQuest = (not pCompleted) and (not pReady) and Engine.IsOnQuest(pid)
                local pReach = (not pCompleted) and (not pReady) and (not pOnQuest) and (qMeta[pid] ~= nil)
                local pDepth, pReadyUnl, pTough, pExt
                if pCompleted then
                    pDepth, pReadyUnl, pTough, pExt = -1, false, false, false
                elseif pReady then
                    pDepth, pReadyUnl, pTough, pExt = -1, true, false, false
                elseif pOnQuest then
                    local pqEntry = zone.questById and zone.questById[pid]
                    local pqLvl = pqEntry and tonumber(pqEntry.level) or nil
                    local pIsTough = (pqLvl and pqLvl > (playerLvl + 2)) and true or false
                    pDepth, pReadyUnl, pTough, pExt = 0, false, pIsTough, false
                elseif pReach then
                    local pm = qMeta[pid]
                    pDepth, pReadyUnl, pTough, pExt = pm.depth, pm.readyUnlock, pm.toughGated, pm.extGated
                end

                if p.mode == "any" then
                    hasAny = true
                    if pDepth ~= nil then
                        anyDone = true
                        local candD = pDepth + 1
                        local better = (not pExt and bestAnyExt)
                            or (pExt == bestAnyExt and not pTough and bestAnyTough)
                            or (pExt == bestAnyExt and pTough == bestAnyTough and candD < bestAnyDepth)
                        if better then
                            bestAnyDepth, bestAnyReady, bestAnyTough, bestAnyExt = candD, pReadyUnl, pTough, pExt
                        end
                    end
                else
                    if pDepth == nil then return nil end
                    neededAll = true
                    if pDepth + 1 > maxDepth then maxDepth = pDepth + 1 end
                    if pReadyUnl then anyReadyUnlock = true end
                    if pTough then anyToughGate = true end
                    if pExt then anyExtGate = true end
                end
            end
        end
        if hasAny then
            if not anyDone then return nil end
            if (not neededAll) or bestAnyDepth > maxDepth then maxDepth = bestAnyDepth end
            if bestAnyReady then anyReadyUnlock = true end
            if bestAnyTough then anyToughGate = true end
            if bestAnyExt then anyExtGate = true end
        end
        return {
            depth       = maxDepth,
            readyUnlock = (maxDepth == 0) and anyReadyUnlock or false,
            toughGated  = toughSelf or anyToughGate,
            extGated    = extSelf or anyExtGate,
        }
    end

    local metaChanged, metaPass = true, 0
    while metaChanged and metaPass < 16 do
        metaChanged = false
        metaPass = metaPass + 1
        for _, entry in ipairs(candidates) do
            if reachable[entry.id] and not qMeta[entry.id] then
                local m = ComputeMetaFor(entry)
                if m then
                    qMeta[entry.id] = m
                    metaChanged = true
                end
            end
        end
    end

    local availNow = 0
    local availUnlockedByActive = 0
    local comfyUnlockedByActive = 0
    local comfyOpenNow = 0
    local comfyChainUnblocked = 0
    local usableAvail = 0

    for _, entry in ipairs(candidates) do
        if reachable[entry.id] and not isExtMap[entry.id] then
            local qId = entry.id
            local m = qMeta[qId]
            local isTough = isToughMap[qId] == true
            local isGrey  = isGreyMap[qId] == true
            -- Unresolved cycles/deep chains (>16 hops) default to deep depth (NEVER 0 / availNow!)
            local depth = m and m.depth or 16
            local readyUnl = m and m.readyUnlock or false
            local toughGated = m and m.toughGated or isTough
            local extGated = m and m.extGated or false

            if depth == 0 and not readyUnl then
                availNow = availNow + 1
                if (not isTough) and (not isGrey) then
                    comfyOpenNow = comfyOpenNow + 1
                end
            elseif depth == 0 and readyUnl then
                availUnlockedByActive = availUnlockedByActive + 1
                if (not isTough) and (not isGrey) then
                    comfyUnlockedByActive = comfyUnlockedByActive + 1
                end
            elseif (not isTough) and (not isGrey) and (not toughGated) and (not extGated) then
                comfyChainUnblocked = comfyChainUnblocked + 1
            end

            local dM
            if extGated then
                dM = 0.00
            elseif depth == 0 then
                dM = readyUnl and 0.95 or 1.00
            elseif depth == 1 then
                dM = 0.80
            elseif depth == 2 then
                dM = 0.65
            elseif depth == 3 then
                dM = 0.50
            else
                dM = 0.35
            end
            if toughGated and (not isTough) then
                dM = dM * 0.40
            end
            usableAvail = usableAvail + ((qWeightMap[qId] or 0) * dM)
        end
    end

    local xpRatio = 1.0
    if xpKnownCount >= 2 and rawNonGreyW > 0 then
        xpRatio = math.max(0.45, math.min(1.25, xpNonGreyW / rawNonGreyW))
    end

    local medianLevel = nil
    if #availLevels > 0 then
        table.sort(availLevels)
        local mid = math.floor((#availLevels + 1) * 0.5)
        medianLevel = availLevels[mid]
    end

    local avail = orange + yellow + green + grey
    return {
        zone                  = zone,
        avail                 = avail,
        availNow              = availNow,
        availUnlockedByActive = availUnlockedByActive,
        comfyUnlockedByActive = comfyUnlockedByActive,
        availChain            = math.max(0, avail - availNow - availUnlockedByActive),
        comfyOpenNow          = comfyOpenNow,
        comfyChainUnblocked   = comfyChainUnblocked,
        usableAvail           = usableAvail,
        localAvail            = localAvail,
        extAvail              = extAvail,
        medianLevel           = medianLevel,
        xpKnownCount          = xpKnownCount,
        estXpTotal            = math.floor(estXpTotal + 0.5),
        xpRatio               = xpRatio,
        active                = activeCount,
        activeLocal           = activeLocal,
        activeTough           = activeTough,
        ready                 = readyCount,
        done                  = doneCount,
        total                 = #zone.quests,
        orange                = orange,
        yellow                = yellow,
        green                 = green,
        grey                  = grey,
        comfyAvail            = comfyAvail,
        toughAvail            = toughAvail,
        hiddenOpt             = hiddenOpt,
        hiddenHigh            = hiddenHigh,
        hiddenGrey            = hiddenGrey,
        hiddenPre             = hiddenPre,
        reachable             = reachable,
        qMeta                 = qMeta,
    }
end

-- Safe-mob hazard detection: checks elite rank, mob level, zone quest-NPC elites/high-levels,
-- and live-observed hostile elites/over-level mobs in the field.
local DANGER_RADIUS_SQ = 4.2 * 4.2
local liveDangerSpots = {}    -- [mapID] = { { x, y, reason }, ... }
local zoneDangerCache = {}    -- [mapID .. ":" .. maxLvl] = { { x, y, reason }, ... }

function Engine.IsMobUnsafe(rec, maxMobLvl, ignoreRare)
    if not rec then return false, nil end
    local r = tonumber(rec.rank) or 0
    if r == 1 or r == 2 or r == 3 then
        return true, "elite"
    end
    if r == 4 and ignoreRare then
        return false, nil
    end
    local mobMax = rec.maxLevel or rec.minLevel
    if mobMax and maxMobLvl and mobMax > maxMobLvl then
        return true, "level"
    end
    return false, nil
end

function Engine.MarkDangerSpot(mapID, x, y, reason)
    if not (mapID and x and y) then return false end
    local list = liveDangerSpots[mapID]
    if not list then
        list = {}
        liveDangerSpots[mapID] = list
    end
    for i = 1, #list do
        local dx, dy = list[i].x - x, list[i].y - y
        if (dx * dx + dy * dy) < (3.0 * 3.0) then
            return false
        end
    end
    list[#list + 1] = { x = x, y = y, reason = reason or "danger" }
    return true
end

local function GetZoneDangerSpots(mapID, maxMobLvl)
    if not (mapID and maxMobLvl) then return nil end
    local key = mapID .. ":" .. maxMobLvl
    if zoneDangerCache[key] then return zoneDangerCache[key] end

    local spots = {}
    local zone = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    local DB = WF.Data
    if zone and DB and type(zone.quests) == "table" then
        local seenNpc = {}
        for _, entry in ipairs(zone.quests) do
            local q = DB.GetQuest(entry.id)
            if q and type(q.objectives) == "table" then
                for _, obj in ipairs(q.objectives) do
                    local npcIds = nil
                    if obj.kind == "kill" and obj.target then
                        npcIds = { obj.target }
                    elseif obj.kind == "item" and obj.target then
                        local it = DB.GetItem(obj.target)
                        if it and type(it.sources) == "table" then
                            npcIds = {}
                            for _, src in ipairs(it.sources) do
                                if src.kind == "npc" and src.id then
                                    npcIds[#npcIds + 1] = src.id
                                end
                            end
                        end
                    end
                    if npcIds then
                        for _, nid in ipairs(npcIds) do
                            if not seenNpc[nid] then
                                seenNpc[nid] = true
                                local rec = DB.GetNPC(nid)
                                local unsafe, reason = Engine.IsMobUnsafe(rec, maxMobLvl)
                                if unsafe and rec.spawns and type(rec.spawns[mapID]) == "table" then
                                    local sp = rec.spawns[mapID]
                                    for k = 1, #sp - 1, 2 do
                                        local sx, sy = sp[k], sp[k + 1]
                                        if sx and sy then
                                            local merged = false
                                            for j = 1, #spots do
                                                local dx, dy = spots[j].x - sx, spots[j].y - sy
                                                if (dx * dx + dy * dy) < (3.0 * 3.0) then
                                                    merged = true
                                                    break
                                                end
                                            end
                                            if not merged then
                                                spots[#spots + 1] = { x = sx, y = sy, reason = reason }
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    zoneDangerCache[key] = spots
    return spots
end

function Engine.IsNearDangerSpot(mapID, x, y, maxMobLvl)
    if not (mapID and x and y) then return false, nil end
    local live = liveDangerSpots[mapID]
    if live then
        for i = 1, #live do
            local dx, dy = live[i].x - x, live[i].y - y
            if (dx * dx + dy * dy) <= DANGER_RADIUS_SQ then
                return true, live[i].reason
            end
        end
    end
    local zSpots = GetZoneDangerSpots(mapID, maxMobLvl)
    if zSpots then
        for i = 1, #zSpots do
            local dx, dy = zSpots[i].x - x, zSpots[i].y - y
            if (dx * dx + dy * dy) <= DANGER_RADIUS_SQ then
                return true, zSpots[i].reason
            end
        end
    end
    return false, nil
end

-- Pick the CLOSEST safe spawn point on `targetMapID` for a quest's incomplete objectives
-- Respects "Mobs de mi nivel" (`safeMobs`: checks level, elite rank & nearby danger camps)
-- and falls back to live WoW API (`GetNextWaypoint`)!
function Engine.ResolveObjectivePoint(questID, targetMapID, playerLvl, mode, safeMobs)
    local DB = WF.Data
    local q = DB.GetQuest(questID)
    local maxMobLvl = Engine.GetSafeMaxMobLevel(playerLvl, mode)
    local pMap, px, py = Engine.GetPlayerPosition()
    local refX = (pMap == targetMapID and px) or 50
    local refY = (pMap == targetMapID and py) or 50

    -- Layer 0a: Curated exact trigger/summon point (e.g. whistle hilltop)
    local qPt = WF.RunepathFixes and WF.RunepathFixes.questPoints and WF.RunepathFixes.questPoints[questID]
    if qPt and qPt.x and qPt.y and (not targetMapID or qPt.mapID == targetMapID) then
        return {
            mapID = qPt.mapID,
            x     = qPt.x,
            y     = qPt.y,
            name  = qPt.name,
            kind  = "npc",
        }
    end

    -- Layer 0 (Unified Brain): route directly to the best clustered camp (Combo Spot / Best Farm Spot)
    -- snapped onto a real spawn inside the camp so the route trail & World Map pin match Atlas Lens 1:1.
    if targetMapID and WF.AtlasLens and WF.AtlasLens.GetBestObjectiveCamp then
        local campPt = WF.AtlasLens.GetBestObjectiveCamp(questID, targetMapID, refX, refY, safeMobs)
        if campPt then
            return campPt
        end
    end

    if q and type(q.objectives) == "table" and #q.objectives > 0 then
        local liveObjs = DB.GetLiveObjectives(questID)
        local bestSafe, bestSafeDist = nil, 1e12
        local bestAny,  bestAnyDist  = nil, 1e12

        for idx, obj in ipairs(q.objectives) do
            local isFinished = liveObjs and liveObjs[idx] and liveObjs[idx].finished
            if not isFinished then
                local candidates = {}
                if obj.kind == "kill" or obj.kind == "talk" then
                    local npc = DB.GetNPC(obj.target)
                    if npc then candidates[#candidates + 1] = { rec = npc, kind = "npc" } end
                elseif obj.kind == "object" then
                    local o = DB.GetObject(obj.target)
                    if o then candidates[#candidates + 1] = { rec = o, kind = "object" } end
                elseif obj.kind == "item" then
                    local it = DB.GetItem(obj.target)
                    if it and type(it.sources) == "table" then
                        for _, src in ipairs(it.sources) do
                            if src.kind == "npc" then
                                local npc = DB.GetNPC(src.id)
                                if npc then candidates[#candidates + 1] = { rec = npc, kind = "npc", chance = src.chance } end
                            elseif src.kind == "object" then
                                local o = DB.GetObject(src.id)
                                if o then candidates[#candidates + 1] = { rec = o, kind = "object", chance = src.chance } end
                            end
                        end
                    end
                    if #candidates == 0 and it and it.name and targetMapID and DB.FindMatchingZoneMobs then
                        local matched = DB.FindMatchingZoneMobs(it.name, targetMapID)
                        if matched then
                            for _, npc in ipairs(matched) do
                                candidates[#candidates + 1] = { rec = npc, kind = "npc" }
                            end
                        end
                    end
                end

                for _, c in ipairs(candidates) do
                    local rec = c.rec
                    local sp = rec.spawns and rec.spawns[targetMapID]
                    if type(sp) == "table" and #sp >= 2 then
                        local mobUnsafe = safeMobs and Engine.IsMobUnsafe(rec, maxMobLvl, true)
                        -- Evaluate EVERY spawn pair on this map, weighting local camp density so we prefer
                        -- rich farming spots over lonely 1-mob outliers!
                        for k = 1, #sp - 1, 2 do
                            local sx, sy = sp[k], sp[k + 1]
                            if sx and sy then
                                local localDens = 0
                                for m = 1, #sp - 1, 2 do
                                    local mx, my = sp[m], sp[m + 1]
                                    if mx and my then
                                        local ddx, ddy = sx - mx, sy - my
                                        if (ddx * ddx + ddy * ddy) <= 20.25 then -- within 4.5 map units
                                            localDens = localDens + 1
                                        end
                                    end
                                end
                                local rawDist = math.sqrt((sx - refX) ^ 2 + (sy - refY) ^ 2)
                                local effScore = rawDist / (1 + math.min(localDens, 10) * 0.14)
                                local spotSafe = (not safeMobs) or ((not mobUnsafe) and not Engine.IsNearDangerSpot(targetMapID, sx, sy, maxMobLvl))
                                if effScore < bestAnyDist then
                                    bestAnyDist = effScore
                                    bestAny = {
                                        mapID  = targetMapID,
                                        x      = sx,
                                        y      = sy,
                                        name   = rec.name,
                                        kind   = c.kind,
                                        id     = rec.id,
                                        minLvl = rec.minLevel,
                                        maxLvl = rec.maxLevel,
                                    }
                                end
                                if spotSafe and effScore < bestSafeDist then
                                    bestSafeDist = effScore
                                    bestSafe = {
                                        mapID  = targetMapID,
                                        x      = sx,
                                        y      = sy,
                                        name   = rec.name,
                                        kind   = c.kind,
                                        id     = rec.id,
                                        minLvl = rec.minLevel,
                                        maxLvl = rec.maxLevel,
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end

        if bestSafe then return bestSafe end
        if bestAny then
            if safeMobs and Engine.IsMobUnsafe({ maxLevel = bestAny.maxLvl, minLevel = bestAny.minLvl }, maxMobLvl) then
                bestAny.isOverLevel = true
            end
            return bestAny
        end
    end

    -- Layer 2 fallback: ask WoW Forever directly! (Works for newly patched quests!)
    local live = DB.GetLiveWaypoint(questID)
    if live then
        return live
    end
    return nil
end

-- Returns another mapID if a quest has objective spawns ONLY outside localMapID (e.g. Screecher Spirits -> Feralas)
function Engine.GetObjectiveOtherMap(questID, localMapID)
    if not (questID and localMapID and WF.Data and WF.Data.GetQuest) then return nil end
    local q = WF.Data.GetQuest(questID)
    if not (q and type(q.objectives) == "table") then return nil end
    local foundLocal = false
    local otherCounts = {}
    local function CheckEntity(ent)
        if not (ent and type(ent.spawns) == "table") then return end
        for mId, coords in pairs(ent.spawns) do
            if type(coords) == "table" and #coords >= 2 and not (WF.Data.EXCLUDED_MAPS and WF.Data.EXCLUDED_MAPS[mId]) then
                if mId == localMapID then
                    foundLocal = true
                    return
                end
                otherCounts[mId] = (otherCounts[mId] or 0) + 1
            end
        end
    end
    for _, obj in ipairs(q.objectives) do
        if obj.target then
            if obj.kind == "npc" and WF.Data.GetNPC then
                CheckEntity(WF.Data.GetNPC(obj.target))
            elseif obj.kind == "object" and WF.Data.GetObject then
                CheckEntity(WF.Data.GetObject(obj.target))
            elseif obj.kind == "item" and WF.Data.GetItem then
                local it = WF.Data.GetItem(obj.target)
                if it and type(it.sources) == "table" then
                    local checked = 0
                    for i = 1, #it.sources do
                        local src = it.sources[i]
                        if src and src.id and (src.kind == "npc" or src.kind == "object") then
                            if src.kind == "npc" and WF.Data.GetNPC then
                                CheckEntity(WF.Data.GetNPC(src.id))
                            elseif src.kind == "object" and WF.Data.GetObject then
                                CheckEntity(WF.Data.GetObject(src.id))
                            end
                            checked = checked + 1
                            if foundLocal or checked >= 8 then break end
                        end
                    end
                end
            end
            if foundLocal then return nil end
        end
    end
    local bestMap, bestN = nil, 0
    for mId, n in pairs(otherCounts) do
        if n > bestN then bestMap, bestN = mId, n end
    end
    return bestMap
end

-- Scan player's Quest Log for ANY active quests on `mapID` (including newly patched quests not in DB!)
function Engine.GetActiveQuestsForMap(mapID)
    local result = {}
    local seen = {}
    local zone = WF.ZoneIndex.zones[mapID]

    -- 1. Active quests known to belong to this zone from ZoneIndex
    if zone then
        for _, entry in ipairs(zone.quests) do
            if Engine.IsOnQuest(entry.id) then
                seen[entry.id] = true
                result[#result + 1] = {
                    id      = entry.id,
                    level   = entry.level,
                    entry   = entry,
                    ready   = Engine.IsQuestReadyToTurnIn(entry.id),
                    inDB    = true,
                }
            end
        end
    end

    -- 2. Live Quest Log scan (catches brand-new Blizzard quests not yet in DB!)
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local num = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, num do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and not info.isHidden and info.questID and not seen[info.questID] then
                local qId = info.questID
                local liveWp = WF.Data.GetLiveWaypoint(qId)
                if liveWp and liveWp.mapID == mapID then
                    seen[qId] = true
                    result[#result + 1] = {
                        id      = qId,
                        level   = info.level or UnitLevel("player") or 1,
                        entry   = nil,
                        ready   = Engine.IsQuestReadyToTurnIn(qId),
                        inDB    = false,
                        liveWp  = liveWp,
                    }
                end
            end
        end
    end

    return result
end

-- Check whether the player's Quest Log is currently full (no room to accept new quests)
function Engine.IsQuestLogFull()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries) then
        return false, 0, 20
    end
    local _, numQuests = C_QuestLog.GetNumQuestLogEntries()
    numQuests = tonumber(numQuests) or 0
    local maxQuests = (C_QuestLog.GetMaxNumQuestsCanAccept and tonumber(C_QuestLog.GetMaxNumQuestsCanAccept()))
        or (C_QuestLog.GetMaxNumQuests and tonumber(C_QuestLog.GetMaxNumQuests()))
        or 20
    if maxQuests <= 0 then maxQuests = 20 end
    return (numQuests >= maxQuests), numQuests, maxQuests
end

-- Count total non-hidden quests currently in the player's Quest Log
function Engine.CountTotalActiveQuests()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries) then return 0 end
    local _, numQuests = C_QuestLog.GetNumQuestLogEntries()
    return tonumber(numQuests) or 0
end

-- Rank the best leveling zones for the player's level (prioritizing zones with active quests!)
-- Returns (topList, totalActiveInZones)
function Engine.GetRecommendedZones(limit)
    limit = limit or 3
    if not (WF.ZoneIndex and WF.ZoneIndex.ready and WF.ZoneIndex.zones) then
        return {}, 0
    end
    local cfg = WF.db or {}
    local playerLvl = UnitLevel("player") or 1
    local mode = cfg.mode or "normal"
    local elites = cfg.elites == true
    local pMap = Engine.GetPlayerPosition()
    local pCont = (pMap and WF.Data and WF.Data.GetContinent) and WF.Data.GetContinent(pMap) or nil

    local scored = {}
    local totalActive = 0
    for mapID, zone in pairs(WF.ZoneIndex.zones) do
        local ev = Engine.EvaluateZone(zone, playerLvl, mode, elites)
        if ev then
            local act = ev.active or 0
            local avail = ev.avail or 0
            totalActive = totalActive + act
            if act > 0 or avail > 0 then
                local cont = (WF.Data and WF.Data.GetContinent) and WF.Data.GetContinent(mapID) or nil
                local sameCont = (pCont and cont and pCont == cont) and 1 or 0
                -- Score strongly favors zones where player ALREADY has active quests, then rich same-continent zones
                local score = (act * 45) + math.min(avail, 25) * 3 + (sameCont * 35)
                if zone.minLvl and zone.maxLvl then
                    local mid = (zone.minLvl + zone.maxLvl) * 0.5
                    score = score - math.abs(playerLvl - mid) * 2.5
                end
                scored[#scored + 1] = {
                    mapID  = mapID,
                    name   = WF.Data.GetMapName(mapID),
                    active = act,
                    avail  = avail,
                    done   = ev.done or 0,
                    total  = ev.total or 0,
                    minLvl = zone.minLvl,
                    maxLvl = zone.maxLvl,
                    score  = score,
                }
            end
        end
    end

    table.sort(scored, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return (a.name or "") < (b.name or "")
    end)

    local out = {}
    for i = 1, math.min(limit, #scored) do
        out[i] = scored[i]
    end
    return out, totalActive
end

-- Event watcher that notifies UI/Router whenever player state changes
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("QUEST_LOG_UPDATE")
pcall(watcher.RegisterEvent, watcher, "QUEST_POI_UPDATE")
watcher:RegisterEvent("QUEST_ACCEPTED")
watcher:RegisterEvent("QUEST_TURNED_IN")
watcher:RegisterEvent("PLAYER_LEVEL_UP")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:RegisterEvent("BAG_UPDATE_DELAYED")
pcall(watcher.RegisterEvent, watcher, "GROUP_ROSTER_UPDATE")
watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
watcher:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
pcall(watcher.RegisterEvent, watcher, "SKILL_LINES_CHANGED")
pcall(watcher.RegisterEvent, watcher, "TRADE_SKILL_LIST_UPDATE")
pcall(watcher.RegisterEvent, watcher, "PLAYER_ENTERING_WORLD")

local function InspectUnitForDanger(unit)
    if IsInInstance and select(1, IsInInstance()) then return end
    local okE, exists = pcall(UnitExists, unit)
    if not okE or not exists then return end
    local okP, isPl = pcall(UnitIsPlayer, unit)
    if not okP or isPl then return end
    local okD, isDead = pcall(UnitIsDeadOrGhost, unit)
    if not okD or isDead then return end
    local okA, canAtk = pcall(UnitCanAttack, "player", unit)
    if not okA or not canAtk then return end

    local okC, cls = pcall(UnitClassification, unit)
    local okL, lvl = pcall(UnitLevel, unit)
    if (not okC) or (not okL) or WF.IsSecret(cls) or WF.IsSecret(lvl) then return end

    local pLvl = UnitLevel("player") or 1
    local mode = (WF.db and WF.db.mode) or "normal"
    local maxMobLvl = Engine.GetSafeMaxMobLevel(pLvl, mode)

    local isElite = (cls == "elite" or cls == "rareelite" or cls == "worldboss")
    local isOver = (type(lvl) == "number") and (lvl < 0 or lvl > maxMobLvl)
    if not isElite and not isOver then return end

    local pMap, px, py = Engine.GetPlayerPosition()
    if pMap and px and py then
        if Engine.MarkDangerSpot(pMap, px, py, isElite and "elite" or "level") then
            local okN, uName = pcall(UnitName, unit)
            WF.Log("DANGER", string.format("map=%d (%.1f,%.1f) reason=%s unit=%s Lv%s",
                pMap, px, py, isElite and "elite" or "level",
                (okN and not WF.IsSecret(uName) and tostring(uName)) or "?", tostring(lvl)))
            WF.Emit("STATE_CHANGED")
        end
    end
end

local lastStructSig = nil
local lastCountSig  = nil

local function GetQuestLogSignatures()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
        return nil, nil
    end
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    local sParts, cParts = {}, {}
    local getObj = C_QuestLog.GetQuestObjectives
    local isCompFn = C_QuestLog.IsComplete
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
            local qId = info.questID
            local comp = (isCompFn and isCompFn(qId)) and "1" or "0"
            local oFin, oTxt = "", ""
            if getObj then
                local objs = getObj(qId)
                if type(objs) == "table" then
                    for j = 1, #objs do
                        local o = objs[j]
                        if o then
                            oFin = oFin .. (o.finished and "1" or "0")
                            oTxt = oTxt .. "|" .. tostring(o.numFulfilled or o.text or "")
                        end
                    end
                end
            end
            sParts[#sParts + 1] = qId .. ":" .. comp .. ":" .. oFin
            cParts[#cParts + 1] = qId .. ":" .. comp .. oTxt
        end
    end
    return table.concat(sParts, ";"), table.concat(cParts, ";")
end

local pendingRefresh   = false
local pendingFullState = false
watcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_TARGET_CHANGED" then
        InspectUnitForDanger("target")
        return
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        InspectUnitForDanger("mouseover")
        return
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        pendingFullState = true
        WF.Emit("ZONE_CHANGED")
    elseif event == "SKILL_LINES_CHANGED" or event == "TRADE_SKILL_LIST_UPDATE" or event == "PLAYER_ENTERING_WORLD" then
        Engine.InvalidateProfessions()
        pendingFullState = true
        if event == "PLAYER_ENTERING_WORLD" then
            lastStructSig, lastCountSig = GetQuestLogSignatures()
            WF.Emit("STATE_CHANGED")
        end
    elseif event ~= "QUEST_LOG_UPDATE" and event ~= "QUEST_POI_UPDATE" and event ~= "BAG_UPDATE_DELAYED" then
        pendingFullState = true
    end
    if not pendingRefresh then
        pendingRefresh = true
        C_Timer.After(0.35, function()
            pendingRefresh = false
            local forceFull = pendingFullState
            pendingFullState = false
            local sSig, cSig = GetQuestLogSignatures()
            if forceFull or sSig == nil or sSig ~= lastStructSig then
                lastStructSig = sSig
                lastCountSig  = cSig
                WF.Emit("STATE_CHANGED")
            elseif cSig ~= lastCountSig then
                -- Mid-quest progress (e.g. 3/8 -> 4/8 mob kill): refresh UI counters in <0.5 ms
                -- without triggering a 95 ms Router.Rebuild() + 43-zone Orchestrator cascade!
                lastCountSig = cSig
                WF.Emit("QUEST_PROGRESS_TICK")
            end
        end)
    end
end)
