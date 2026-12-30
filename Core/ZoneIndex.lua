-- =============================================================================
-- Runepath // ZoneIndex
-- Asynchronous, zero-stutter background indexer that groups all eligible
-- WoW Forever quests by uiMapID for instant (<1ms) Map Radar & In-Site Routing.
-- =============================================================================

local _, WF = ...

local Index = {}
WF.ZoneIndex = Index

Index.zones     = {} -- [mapID] = { mapID, name, continent, minLevel, maxLevel, quests = { entry, ... } }
Index.zoneList  = {} -- array of zone tables
Index.questMap  = {} -- [questID] = homeMapID
Index.breadcrumbBlockedBy = {} -- [breadcrumbQuestID] = { followUpQuestID, ... }
Index.ready     = false
Index.building  = false
Index.progress  = 0

local function GetPlayerFilterInfo()
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local sideNum = (fac == "Horde") and 2 or 1
    local _, _, raceID  = UnitRace("player")
    local _, _, classID = UnitClass("player")
    return sideNum, raceID, classID
end

-- Start non-blocking chunked indexing (processes ~180 quests per frame, zero login hitch)
function Index.BuildAsync()
    if Index.building or Index.ready then return end
    if not WF.Data.IsAvailable() then
        Index.ready = true
        WF.Emit("INDEX_READY")
        return
    end

    local allIds = WF.Data.GetAllQuestIDs()
    local total = #allIds
    if total == 0 then
        Index.ready = true
        WF.Emit("INDEX_READY")
        return
    end

    Index.building = true
    Index.progress = 0
    wipe(Index.zones)
    wipe(Index.zoneList)
    wipe(Index.questMap)
    wipe(Index.breadcrumbBlockedBy)

    local sideNum, raceID, classID = GetPlayerFilterInfo()
    local DB = WF.Data

    local function GetOrCreateZone(mapID)
        local z = Index.zones[mapID]
        if not z then
            z = {
                mapID     = mapID,
                name      = DB.GetMapName(mapID),
                continent = DB.GetContinentKey(mapID),
                minLevel  = 99,
                maxLevel  = 0,
                quests    = {},
                questById = {},
            }
            Index.zones[mapID] = z
            Index.zoneList[#Index.zoneList + 1] = z
        end
        return z
    end

    local function AddBlocker(srcId, blockerId)
        if not (srcId and blockerId and srcId ~= blockerId) then return end
        local list = Index.breadcrumbBlockedBy[srcId]
        if not list then
            list = {}
            Index.breadcrumbBlockedBy[srcId] = list
        end
        for k = 1, #list do
            if list[k] == blockerId then return end
        end
        list[#list + 1] = blockerId
    end

    local function IsPureBreadcrumb(qRec)
        if not (qRec and not qRec.repeatable) then return false end
        if type(qRec.objectives) == "table" and #qRec.objectives > 0 then return false end
        if type(qRec.finish) ~= "table" or #qRec.finish == 0 then return false end
        for k = 1, #qRec.finish do
            if qRec.finish[k] and qRec.finish[k].kind == "npc" then
                return true
            end
        end
        return false
    end

    -- Apply curated exclusive quest links for known upstream DB gaps (e.g. Classic/Forever breadcrumbs)
    if WF.RunepathFixes and type(WF.RunepathFixes.exclusiveQuests) == "table" then
        for qA, others in pairs(WF.RunepathFixes.exclusiveQuests) do
            if type(others) == "table" then
                for k = 1, #others do
                    AddBlocker(qA, others[k])
                    AddBlocker(others[k], qA)
                end
            end
        end
    end

    local cursor = 1
    local SLICE_MS = 6.0
    local MAX_PER_FRAME = 1400

    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(self)
        local sliceT0 = (debugprofilestop and debugprofilestop()) or 0
        local maxStop = math.min(total, cursor + MAX_PER_FRAME - 1)
        local stopAt = cursor - 1
        for i = cursor, maxStop do
            stopAt = i
            local qId = allIds[i]
            local q = DB.GetQuest(qId)
            if q and not q.repeatable then
                -- Record explicit exclusiveTo links (symmetric) if provided by the database
                if type(q.exclusiveTo) == "table" then
                    for k = 1, #q.exclusiveTo do
                        local exId = q.exclusiveTo[k]
                        if exId then
                            AddBlocker(qId, exId)
                            AddBlocker(exId, qId)
                        end
                    end
                end
                -- Record breadcrumb -> follow-up links across ALL quests so obsolete breadcrumbs are never offered
                if type(q.prereqs) == "table" then
                    for _, pre in ipairs(q.prereqs) do
                        if pre and pre.quest then
                            if pre.breadcrumb then
                                AddBlocker(pre.quest, qId)
                            elseif pre.mode == "any" then
                                local preQ = DB.GetQuest(pre.quest)
                                if IsPureBreadcrumb(preQ) then
                                    AddBlocker(pre.quest, qId)
                                end
                            end
                        end
                    end
                end
                local qType = q.type or 0
                local sideOk  = (q.side == nil or q.side == 0 or q.side == sideNum)
                local raceOk  = WF.HasBit(q.races, raceID)
                local qClasses = (q.classes and q.classes ~= 0) and q.classes
                    or (WF.RunepathFixes and WF.RunepathFixes.questClasses and WF.RunepathFixes.questClasses[qId])
                    or 0
                local classOk = WF.HasBit(qClasses, classID)
                if sideOk and raceOk and classOk and not DB.EXCLUDED_QUEST_TYPES[qType] then
                    -- Detect item-only starter quests (e.g. Collector's Edition "Welcome!" or random bag drops):
                    -- they cannot be accepted by talking to an NPC!
                    local isItemOnlyStart = false
                    if type(q.start) == "table" and #q.start > 0 then
                        isItemOnlyStart = true
                        for _, ent in ipairs(q.start) do
                            if ent.kind ~= "item" then
                                isItemOnlyStart = false
                                break
                            end
                        end
                    end

                    local questZoneMap = (q.zone and q.zone > 0 and DB.GetZoneMapID) and DB.GetZoneMapID(q.zone) or nil
                    local startPt = (not isItemOnlyStart) and DB.ResolveEntityPoint(q.start, questZoneMap) or nil
                    local homeMap = startPt and startPt.mapID or nil
                    local borderRehomed = false
                    -- Global border-bleed correction: when an NPC spawn is tagged in an adjacent
                    -- overlapping zone edge (x/y <= 15 or >= 85) on the same continent, file the quest
                    -- under its real Blizzard q.zone (e.g. Nesingwary 87.7,95.5 -> STV 1434, NOT Westfall 1436!).
                    -- Keep the physical startPt intact so MapToWorld still guides to the exact world spot.
                    if startPt and startPt.x and startPt.y and questZoneMap
                        and homeMap and homeMap ~= questZoneMap
                        and (not DB.CITY_MAPS[questZoneMap]) and (not DB.EXCLUDED_MAPS[questZoneMap]) then
                        local isEdge = (startPt.x <= 15 or startPt.x >= 85 or startPt.y <= 15 or startPt.y >= 85)
                        if isEdge and DB.GetContinentKey(homeMap) == DB.GetContinentKey(questZoneMap) then
                            homeMap = questZoneMap
                            borderRehomed = true
                        end
                    end
                    -- If quest has no known giver (e.g. item-start or missing start), resolve homeMap from finish ONLY
                    -- for zone tracking — NEVER turn the turn-in NPC into a fake "Talk to NPC to accept" startPt!
                    if (not homeMap or DB.CITY_MAPS[homeMap]) and q.finish then
                        local finPt = DB.ResolveEntityPoint(q.finish, questZoneMap)
                        if finPt and finPt.mapID and not DB.CITY_MAPS[finPt.mapID] and not DB.EXCLUDED_MAPS[finPt.mapID] then
                            homeMap = finPt.mapID
                            if finPt.x and finPt.y and questZoneMap and homeMap ~= questZoneMap
                                and (not DB.CITY_MAPS[questZoneMap]) and (not DB.EXCLUDED_MAPS[questZoneMap]) then
                                local isEdge = (finPt.x <= 15 or finPt.x >= 85 or finPt.y <= 15 or finPt.y >= 85)
                                if isEdge and DB.GetContinentKey(homeMap) == DB.GetContinentKey(questZoneMap) then
                                    homeMap = questZoneMap
                                end
                            end
                        end
                    end

                    if homeMap and not DB.CITY_MAPS[homeMap] and not DB.EXCLUDED_MAPS[homeMap] then
                        local finPt = DB.ResolveEntityPoint(q.finish, homeMap)
                        local finishBorderRehomed = false
                        if finPt and finPt.mapID and finPt.mapID ~= homeMap and finPt.x and finPt.y then
                            local isEdge = (finPt.x <= 15 or finPt.x >= 85 or finPt.y <= 15 or finPt.y >= 85)
                            if isEdge and DB.GetContinentKey(finPt.mapID) == DB.GetContinentKey(homeMap) then
                                finishBorderRehomed = true
                            end
                        end
                        -- Keep In-Site cohesion: if quest turns in on another continent, still allow work here
                        local qlvl = tonumber(q.level) or tonumber(q.minLevel) or 1
                        local minReq = tonumber(q.minLevel) or math.max(1, qlvl - 5)
                        local isGroup  = (qType == 1)
                        local isEscort = WF.Engine and WF.Engine.IsEscortQuest and WF.Engine.IsEscortQuest(q) or false

                        local entry = {
                            id                  = qId,
                            level               = qlvl,
                            minLevel            = minReq,
                            xp                  = tonumber(q.xp) or 0,
                            isGroup             = isGroup,
                            isEscort            = isEscort,
                            prereqs             = q.prereqs,
                            startPt             = startPt,
                            finishPt            = finPt,
                            homeMap             = homeMap,
                            borderRehomed       = borderRehomed,
                            finishBorderRehomed = finishBorderRehomed,
                        }

                        local z = GetOrCreateZone(homeMap)
                        z.quests[#z.quests + 1] = entry
                        z.questById[qId] = entry
                        Index.questMap[qId] = homeMap

                        if qlvl > 0 and qlvl < z.minLevel then z.minLevel = qlvl end
                        if qlvl > z.maxLevel then z.maxLevel = qlvl end
                    end
                end
            end
            if debugprofilestop and (i % 80 == 0) and (debugprofilestop() - sliceT0) >= SLICE_MS then
                break
            end
        end

        cursor = stopAt + 1
        Index.progress = math.min(1, (cursor - 1) / total)

        if cursor > total then
            self:SetScript("OnUpdate", nil)
            -- Normalize min/max levels using gap-based outlier trimming (drops isolated stray Lv1/Lv62
            -- outliers >= 8 levels from neighbor without clipping legitimate zone brackets) and remove 1-quest buckets.
            local cleanList = {}
            for _, z in ipairs(Index.zoneList) do
                if #z.quests >= 2 then
                    if #z.quests >= 4 then
                        local lvls = {}
                        for _, qe in ipairs(z.quests) do
                            local lv = tonumber(qe.level) or 0
                            if lv > 0 then lvls[#lvls + 1] = lv end
                        end
                        if #lvls >= 4 then
                            table.sort(lvls)
                            local lo, hi = 1, #lvls
                            while (lo < hi - 1) and ((lvls[lo + 1] - lvls[lo]) >= 8) do lo = lo + 1 end
                            while (hi > lo + 1) and ((lvls[hi] - lvls[hi - 1]) >= 8) do hi = hi - 1 end
                            z.minLevel = lvls[lo]
                            z.maxLevel = lvls[hi]
                        end
                    end
                    if z.minLevel == 99 then z.minLevel = 1 end
                    if z.maxLevel == 0 then z.maxLevel = 60 end
                    cleanList[#cleanList + 1] = z
                else
                    Index.zones[z.mapID] = nil
                end
            end
            Index.zoneList = cleanList
            Index.building = false
            Index.ready    = true
            if WF.PerfMark then WF.PerfMark("INDEX_DONE", nil, #cleanList .. " zones") end
            WF.Emit("INDEX_READY")
        end
    end)
end

WF.On("PLAYER_READY", function()
    C_Timer.After(0.05, function()
        if WF.PerfMark then WF.PerfMark("INDEX_START") end
        Index.BuildAsync()
    end)
end)
