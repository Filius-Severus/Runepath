-- =============================================================================
-- Runepath // DataBridge
-- Decoupled standalone data abstraction layer:
--   Layer 1: Runepath_Data (built-in LoadOnDemand unified WoW Forever database)
--   Layer 2: Live WoW Forever 16001 client API fallback (auto-discovers newly
--            patched Blizzard quests in the player's log even if absent from DB)
-- =============================================================================

local _, WF = ...

local DB = {}
WF.Data = DB

-- Static continent mapping + dynamic C_Map parent chain (supports custom Forever zones!)
local STATIC_CONTINENT = {
    -- Eastern Kingdoms (1415)
    [1415] = "EK",
    [1416] = "EK", [1417] = "EK", [1418] = "EK", [1419] = "EK", [1420] = "EK",
    [1421] = "EK", [1422] = "EK", [1423] = "EK", [1424] = "EK", [1425] = "EK",
    [1426] = "EK", [1427] = "EK", [1428] = "EK", [1429] = "EK", [1430] = "EK",
    [1431] = "EK", [1432] = "EK", [1433] = "EK", [1434] = "EK", [1435] = "EK",
    [1436] = "EK", [1437] = "EK", [1453] = "EK", [1455] = "EK", [1458] = "EK",
    [2548] = "EK",
    -- Kalimdor (1414)
    [1414] = "KAL",
    [1411] = "KAL", [1412] = "KAL", [1413] = "KAL", [1438] = "KAL", [1439] = "KAL",
    [1440] = "KAL", [1441] = "KAL", [1442] = "KAL", [1443] = "KAL", [1444] = "KAL",
    [1445] = "KAL", [1446] = "KAL", [1447] = "KAL", [1448] = "KAL", [1449] = "KAL",
    [1450] = "KAL", [1451] = "KAL", [1452] = "KAL", [1454] = "KAL", [1456] = "KAL",
    [1457] = "KAL", [2482] = "KAL", [2652] = "KAL",
}

-- Capital cities excluded as standalone leveling zones (breadcrumbs)
DB.CITY_MAPS = {
    [1453] = true, -- Stormwind City
    [1454] = true, -- Orgrimmar
    [1455] = true, -- Ironforge
    [1456] = true, -- Thunder Bluff
    [1457] = true, -- Darnassus
    [1458] = true, -- Undercity
}

-- Continent-level or battleground maps excluded from leveling zones
DB.EXCLUDED_MAPS = {
    [1414] = true, [1415] = true, [1463] = true, [1464] = true,
    [1459] = true, [1460] = true, [1461] = true,
}

-- Quest types to exclude from solo open-world leveling by default
-- 0=Normal, 1=Group, 21=Life, 41=PvP, 62=Raid, 81=Dungeon, 82=WorldEvent, 83=Legendary
DB.EXCLUDED_QUEST_TYPES = {
    [41] = true, -- PvP
    [62] = true, -- Raid
    [81] = true, -- Dungeon
    [82] = true, -- World Event
}

local continentCache = {}
local mapNameCache = {}

local rpdRef = nil
local rpdLoadTried = false
local rpStats = {
    loaded = false,
    build = nil,
    hits = { quest = 0, npc = 0, object = 0, item = 0 },
    misses = { quest = 0, npc = 0, object = 0, item = 0 },
}

local function GetRunepathData()
    if rpdRef then return rpdRef end
    if type(_G.RunepathData) == "table" and type(_G.RunepathData.GetQuest) == "function" then
        rpdRef = _G.RunepathData
        rpStats.loaded = true
        rpStats.build = rpdRef.Build and rpdRef.Build() or rpdRef.VERSION
        return rpdRef
    end
    if not rpdLoadTried then
        local loadFn = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
        if loadFn then
            rpdLoadTried = true
            local ok = pcall(loadFn, "Runepath_Data")
            if ok and type(_G.RunepathData) == "table" and type(_G.RunepathData.GetQuest) == "function" then
                rpdRef = _G.RunepathData
                rpStats.loaded = true
                rpStats.build = rpdRef.Build and rpdRef.Build() or rpdRef.VERSION
                if WF.Log then
                    WF.Log("RPD", "Loaded Runepath_Data build=" .. tostring(rpStats.build or "?"))
                end
                return rpdRef
            elseif WF.Log then
                WF.Log("RPD", "Runepath_Data unavailable")
            end
        end
    end
    return nil
end

function DB.IsAvailable()
    return GetRunepathData() ~= nil
end

function DB.IsRunepathDataLoaded()
    return GetRunepathData() ~= nil
end

function DB.GetRunepathDataBuild()
    local rpd = GetRunepathData()
    if rpd and rpd.Build then return rpd.Build() end
    return rpd and rpd.VERSION or nil
end

function DB.GetRunepathDataStats()
    GetRunepathData()
    return {
        loaded = rpStats.loaded,
        build = rpStats.build,
        hits = {
            quest = rpStats.hits.quest, npc = rpStats.hits.npc,
            object = rpStats.hits.object, item = rpStats.hits.item,
        },
        misses = {
            quest = rpStats.misses.quest, npc = rpStats.misses.npc,
            object = rpStats.misses.object, item = rpStats.misses.item,
        },
    }
end

function DB.GetHeights(kind, id)
    local rpd = GetRunepathData()
    if rpd and rpd.GetHeights and id then
        local okR, resR = pcall(rpd.GetHeights, kind, id)
        if okR and type(resR) == "table" and #resR > 0 then return resR end
    end
    return nil
end

function DB.IsFarSpawn(kind, id, cont, wx, wy)
    local rpd = GetRunepathData()
    if rpd and rpd.IsFarSpawn and id and cont and wx and wy then
        local okR, resR = pcall(rpd.IsFarSpawn, kind, id, cont, wx, wy)
        if okR and resR == true then return true end
    end
    return false
end

function DB.GetDrops(itemID)
    local rpd = GetRunepathData()
    if rpd and rpd.GetItem and itemID then
        local okR, it = pcall(rpd.GetItem, itemID)
        if okR and type(it) == "table" and type(it.drops) == "table" and #it.drops > 0 then
            return it.drops
        end
    end
    return nil
end

-- Classic Azeroth AreaTable zoneID -> WoW uiMapID fallback table
local AREA_TO_UIMAP = {
    [1] = 1426, [3] = 1418, [4] = 1419, [8] = 1435, [10] = 1431, [11] = 1437,
    [12] = 1429, [14] = 1411, [15] = 1445, [16] = 1447, [17] = 1413, [28] = 1422,
    [33] = 1434, [36] = 1416, [38] = 1432, [40] = 1436, [41] = 1430, [44] = 1433,
    [45] = 1417, [46] = 1428, [47] = 1425, [51] = 1427, [85] = 1420, [130] = 1421,
    [139] = 1423, [141] = 1438, [148] = 1439, [215] = 1412, [267] = 1424, [331] = 1440,
    [357] = 1444, [361] = 1448, [400] = 1441, [405] = 1443, [406] = 1442, [440] = 1446,
    [490] = 1449, [493] = 1450, [618] = 1452, [1377] = 1451, [1497] = 1458,
    [1519] = 1453, [1537] = 1455, [1637] = 1454, [1638] = 1456, [1657] = 1457,
}

-- Translate Classic/Forever AreaTable ID (q.zone) to WoW uiMapID (returns nil if unknown)
function DB.GetZoneMapID(areaID)
    if not areaID or areaID <= 0 then return nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetZoneMapID then
        local m = rpd.GetZoneMapID(areaID)
        if m and m > 0 then return m end
    end
    return AREA_TO_UIMAP[areaID]
end

function DB.GetProviderName()
    local rpd = GetRunepathData()
    if rpd then
        local build = tostring(rpd.Build and rpd.Build() or rpd.VERSION or "")
        return build ~= "" and ("RPData " .. build) or "RPData"
    end
    return "WoW Live API"
end

function DB.GetMapName(mapID)
    if not mapID then return WF.L("Unknown Zone", "Zona desconocida") end
    if mapNameCache[mapID] then return mapNameCache[mapID] end
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if ok and info and type(info.name) == "string" and info.name ~= "" then
            mapNameCache[mapID] = info.name
            return info.name
        end
    end
    return "Zone #" .. tostring(mapID)
end

function DB.GetContinentKey(mapID)
    if not mapID then return nil end
    local cached = continentCache[mapID]
    if cached ~= nil then return cached or nil end
    if STATIC_CONTINENT[mapID] then
        continentCache[mapID] = STATIC_CONTINENT[mapID]
        return STATIC_CONTINENT[mapID]
    end
    if C_Map and C_Map.GetMapInfo then
        local cur = mapID
        for _ = 1, 6 do
            local ok, info = pcall(C_Map.GetMapInfo, cur)
            if not ok or not info then break end
            if STATIC_CONTINENT[cur] then
                continentCache[mapID] = STATIC_CONTINENT[cur]
                return STATIC_CONTINENT[cur]
            end
            if info.mapType == 2 then
                local tag = (cur == 1415 and "EK") or (cur == 1414 and "KAL") or ("C" .. tostring(cur))
                continentCache[mapID] = tag
                return tag
            end
            if not info.parentMapID or info.parentMapID == cur or info.parentMapID == 0 then break end
            cur = info.parentMapID
        end
    end
    continentCache[mapID] = false
    return nil
end

function DB.FormatContinentTag(cKey)
    if cKey == "EK" then
        return WF.IsSpanish and "RE" or "EK"
    elseif cKey == "KAL" then
        return "KAL"
    elseif cKey then
        return cKey
    end
    return "--"
end

-- =============================================================================
-- Layer 1: Database Accessors (with lightweight memoization)
-- =============================================================================
local questCache  = {}
local npcCache    = {}
local objectCache = {}
local itemCache   = {}
local allQuestIDsCache = nil

local function GroupEntities(list)
    local g = {}
    if type(list) == "table" then
        for i = 1, #list do
            local e = list[i]
            if e and e.kind and e.id then
                local k = e.kind .. "s"
                g[k] = g[k] or {}
                g[k][#g[k] + 1] = e.id
            end
        end
    end
    return { g.npcs, g.objects, g.items }
end

local function BuildDeltaQuest(dq)
    local allPre, anyPre = {}, {}
    if type(dq.prereqs) == "table" then
        for i = 1, #dq.prereqs do
            local p = dq.prereqs[i]
            if p and p.quest then
                if p.mode == "any" then
                    anyPre[#anyPre + 1] = p.quest
                else
                    allPre[#allPre + 1] = p.quest
                end
            end
        end
    end
    dq.questLevel = dq.level
    dq.requiredLevel = dq.minLevel
    dq.requiredRaces = dq.races
    dq.requiredClasses = dq.classes
    dq.startedBy = GroupEntities(dq.start)
    dq.finishedBy = GroupEntities(dq.finish)
    dq.preQuestGroup = allPre[1] and allPre or nil
    dq.preQuestSingle = anyPre[1] and anyPre or nil
    return dq
end

function DB.GetAllNpcIDs()
    local rpd = GetRunepathData()
    if rpd and rpd.Ids then
        local ids = rpd.Ids("npc")
        if type(ids) == "table" and #ids > 0 then return ids end
    end
    return {}
end

local allObjectIDsCache = nil
function DB.GetAllObjectIDs()
    if allObjectIDsCache then return allObjectIDsCache end
    local rpd = GetRunepathData()
    if rpd and rpd.Ids then
        local ids = rpd.Ids("object")
        if type(ids) == "table" and #ids > 0 then
            allObjectIDsCache = ids
            return ids
        end
    end
    return {}
end

function DB.GetAllQuestIDs()
    if allQuestIDsCache then return allQuestIDsCache end
    local out = {}
    local rpd = GetRunepathData()
    if rpd and rpd.Ids then
        local rpIds = rpd.Ids("quest") or {}
        for i = 1, #rpIds do
            out[#out + 1] = rpIds[i]
        end
    end
    allQuestIDsCache = out
    return out
end

function DB.GetQuest(questID)
    if not questID then return nil end
    local c = questCache[questID]
    if c ~= nil then return c or nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetQuest then
        local okR, rq = pcall(rpd.GetQuest, questID)
        if okR and type(rq) == "table" and type(rq.title) == "string" and rq.title ~= "" then
            BuildDeltaQuest(rq)
            rpStats.hits.quest = rpStats.hits.quest + 1
            questCache[questID] = rq
            return rq
        else
            rpStats.misses.quest = rpStats.misses.quest + 1
        end
    end
    questCache[questID] = false
    return nil
end

local requestedQuestTitles = {}
function DB.GetQuestTitle(questID)
    if not questID then return "" end
    -- Prefer localized title directly from the WoW client!
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local ok, title = pcall(C_QuestLog.GetTitleForQuestID, questID)
        if ok and type(title) == "string" and title ~= "" and not WF.IsSecret(title) then
            return title
        end
        if C_QuestLog.RequestLoadQuestByID and not requestedQuestTitles[questID] then
            requestedQuestTitles[questID] = true
            pcall(C_QuestLog.RequestLoadQuestByID, questID)
        end
    end
    local q = DB.GetQuest(questID)
    if q and q.name and q.name ~= "" then
        return q.name
    end
    return "Quest #" .. tostring(questID)
end

local localizedNpcCache = {}
local pendingLocaleRefresh = false

local function ScheduleLocaleUiRefresh()
    if pendingLocaleRefresh then return end
    pendingLocaleRefresh = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.25, function()
            pendingLocaleRefresh = false
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
            if WF.RadarFrame and _G.RunepathRadarFrame and _G.RunepathRadarFrame:IsShown() then
                WF.RadarFrame.Refresh()
            end
        end)
    else
        pendingLocaleRefresh = false
    end
end

-- On non-English clients, WoW loads localized quest titles & NPC hyperlink names asynchronously (~0.2s).
-- Refresh the HUD smoothly once those arrive from the server so names switch to the client's language right away.
if WF.Locale ~= "enUS" and WF.Locale ~= "enGB" then
    local locEv = CreateFrame("Frame")
    locEv:RegisterEvent("QUEST_DATA_LOAD_RESULT")
    if C_TooltipInfo then
        pcall(locEv.RegisterEvent, locEv, "TOOLTIP_DATA_UPDATE")
    end
    locEv:SetScript("OnEvent", function(_, event, arg1, arg2)
        if event == "QUEST_DATA_LOAD_RESULT" then
            if arg2 == true and requestedQuestTitles[arg1] then
                ScheduleLocaleUiRefresh()
            end
        elseif event == "TOOLTIP_DATA_UPDATE" then
            local hadPending = false
            for k, v in pairs(localizedNpcCache) do
                if v == false then
                    localizedNpcCache[k] = nil
                    hadPending = true
                end
            end
            if hadPending then
                ScheduleLocaleUiRefresh()
            end
        end
    end)
end

function DB.GetLocalizedNPCName(npcID, fallbackName)
    if not npcID or npcID <= 0 then return fallbackName end
    if WF.Locale == "enUS" or WF.Locale == "enGB" then return fallbackName end
    local cached = localizedNpcCache[npcID]
    if cached ~= nil then
        return (cached ~= false) and cached or fallbackName
    end
    if (InCombatLockdown and InCombatLockdown()) or not (C_TooltipInfo and C_TooltipInfo.GetHyperlink) then
        return fallbackName
    end
    local ok, data = pcall(C_TooltipInfo.GetHyperlink, "unit:Creature-0-0-0-0-" .. tostring(npcID) .. "-0")
    if ok and type(data) == "table" and type(data.lines) == "table" and data.lines[1] then
        local txt = data.lines[1].leftText
        if type(txt) == "string" and txt ~= "" and not WF.IsSecret(txt) and txt ~= UNKNOWN and txt ~= "Unknown" then
            localizedNpcCache[npcID] = txt
            return txt
        end
    end
    -- Mark requested so TOOLTIP_DATA_UPDATE refreshes once server responds
    localizedNpcCache[npcID] = false
    return fallbackName
end

function DB.GetNPC(npcID)
    if not npcID then return nil end
    local c = npcCache[npcID]
    if c ~= nil then return c or nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetNPC then
        local okR, rn = pcall(rpd.GetNPC, npcID)
        if okR and type(rn) == "table" and type(rn.name) == "string" and rn.name ~= "" then
            rpStats.hits.npc = rpStats.hits.npc + 1
            npcCache[npcID] = rn
            return rn
        else
            rpStats.misses.npc = rpStats.misses.npc + 1
        end
    end
    npcCache[npcID] = false
    return nil
end

function DB.GetObject(objID)
    if not objID then return nil end
    local c = objectCache[objID]
    if c ~= nil then return c or nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetObject then
        local okR, ro = pcall(rpd.GetObject, objID)
        if okR and type(ro) == "table" and type(ro.name) == "string" and ro.name ~= "" then
            rpStats.hits.object = rpStats.hits.object + 1
            objectCache[objID] = ro
            return ro
        else
            rpStats.misses.object = rpStats.misses.object + 1
        end
    end
    objectCache[objID] = false
    return nil
end

function DB.GetItem(itemID)
    if not itemID then return nil end
    local c = itemCache[itemID]
    if c ~= nil then return c or nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetItem then
        local okR, ri = pcall(rpd.GetItem, itemID)
        if okR and type(ri) == "table" and type(ri.name) == "string" and ri.name ~= "" then
            rpStats.hits.item = rpStats.hits.item + 1
            itemCache[itemID] = ri
            return ri
        else
            rpStats.misses.item = rpStats.misses.item + 1
        end
    end
    itemCache[itemID] = false
    return nil
end

-- Smart unified map-bucketed NPC index (built ONCE asynchronously at 5ms/frame — NEVER blocks login/reload!):
-- Powers DB.FindMatchingZoneMobs() AND DB.GetMapNpcs(mapID) (used by NavHazards) in O(1) without ever
-- scanning all 15,369 NPCs synchronously on the main thread.
local zoneMobNameIndex = nil
local npcsByMapIndex   = nil
local npcIdxBuilding   = false
local npcIdxReady      = false

function DB.IsNpcMapIndexReady()
    return npcIdxReady
end

function DB.GetMapNpcs(mapID)
    if not (npcIdxReady and npcsByMapIndex and mapID) then return nil end
    return npcsByMapIndex[mapID]
end

function DB.BuildNpcMapIndexAsync()
    if npcIdxReady or npcIdxBuilding then return end
    if not DB.IsAvailable() then return end
    local ids = DB.GetAllNpcIDs()
    if not ids or #ids == 0 then
        npcIdxReady = true
        return
    end
    npcIdxBuilding = true
    local buckets = {}
    local mobBuckets = {}
    local cursor = 1
    local total = #ids
    local SLICE_MS = 4.5
    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(self)
        local t0 = (debugprofilestop and debugprofilestop()) or 0
        while cursor <= total do
            local npc = DB.GetNPC(ids[cursor])
            cursor = cursor + 1
            if npc and type(npc.spawns) == "table" then
                local mobEntry = nil
                local checkedService = false
                local isService = false
                for mId, sp in pairs(npc.spawns) do
                    if type(sp) == "table" and #sp >= 2 then
                        local allList = buckets[mId]
                        if not allList then allList = {}; buckets[mId] = allList end
                        allList[#allList + 1] = npc
                        if type(npc.name) == "string" and #npc.name >= 5 then
                            if not checkedService then
                                checkedService = true
                                local sub = (type(npc.subName) == "string") and npc.subName:lower() or ""
                                isService = (sub:find("trainer", 1, true) or sub:find("vendor", 1, true)
                                    or sub:find("merchant", 1, true) or sub:find("innkeeper", 1, true)
                                    or sub:find("banker", 1, true) or sub:find("flight", 1, true)
                                    or sub:find("gryphon", 1, true) or sub:find("wind rider", 1, true)
                                    or sub:find("auctioneer", 1, true) or sub:find("goods", 1, true)
                                    or sub:find("supplies", 1, true) or sub:find("repair", 1, true)) and true or false
                            end
                            if not isService then
                                if not mobEntry then
                                    mobEntry = { rec = npc, low = npc.name:lower() }
                                end
                                local mList = mobBuckets[mId]
                                if not mList then mList = {}; mobBuckets[mId] = mList end
                                mList[#mList + 1] = mobEntry
                            end
                        end
                    end
                end
            end
            if debugprofilestop and (cursor % 60 == 0) and (debugprofilestop() - t0) >= SLICE_MS then
                break
            end
        end
        if cursor > total then
            self:SetScript("OnUpdate", nil)
            npcsByMapIndex = buckets
            zoneMobNameIndex = mobBuckets
            npcIdxBuilding = false
            npcIdxReady = true
            if WF.PerfMark then WF.PerfMark("NPC_INDEX_DONE", nil, total .. " npcs") end
            WF.Emit("NPC_INDEX_READY")
        end
    end)
end

local function GetZoneMobNameIndex(mapID)
    if not mapID then return nil end
    if not npcIdxReady then
        DB.BuildNpcMapIndexAsync()
        return nil
    end
    return zoneMobNameIndex and zoneMobNameIndex[mapID] or nil
end

WF.On("INDEX_READY", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(1.5, function() DB.BuildNpcMapIndexAsync() end)
    end
end)

function DB.FindMatchingZoneMobs(itemName, mapID)
    if type(itemName) ~= "string" or #itemName < 5 or not mapID then return nil end
    local idx = GetZoneMobNameIndex(mapID)
    if not idx or #idx == 0 then return nil end
    local low = itemName:lower()
    -- Extract leading 2-word creature prefix if present (e.g. "saltwater murloc" from "saltwater murloc eye")
    local w1, w2 = low:match("^([a-z'%-%s]-)%s+([a-z'%-]+)")
    local prefix2 = (w1 and w2 and #w1 >= 3 and #w2 >= 4) and (w1 .. " " .. w2) or nil
    if prefix2 and #prefix2 < 8 then prefix2 = nil end

    local out = nil
    for i = 1, #idx do
        local e = idx[i]
        local n = e.low
        local matched = false
        if #n >= 5 and low:find(n, 1, true) then
            matched = true
        elseif prefix2 and n:find(prefix2, 1, true) then
            matched = true
        end
        if matched then
            out = out or {}
            out[#out + 1] = e.rec
            if #out >= 8 then break end
        end
    end
    return out
end

function DB.GetNotes(questID)
    if not questID then return nil end
    local rpd = GetRunepathData()
    if rpd and rpd.GetNotes then
        local n = rpd.GetNotes(questID)
        if type(n) == "table" and #n > 0 then return n end
    end
    return nil
end

-- Extract the first valid { mapID, x, y } (x,y in 0..100) for a list of quest entities ({ kind, id })
-- If preferredMapID is passed, prioritizes a spawn on that map!
function DB.ResolveEntityPoint(entities, preferredMapID)
    if type(entities) ~= "table" or #entities == 0 then return nil end
    local fallback = nil
    local fallbackScore = math.huge
    for _, ent in ipairs(entities) do
        local rec = nil
        if ent.kind == "npc" then
            rec = DB.GetNPC(ent.id)
        elseif ent.kind == "object" then
            rec = DB.GetObject(ent.id)
        end
        if rec and type(rec.spawns) == "table" then
            if preferredMapID and rec.spawns[preferredMapID] and #rec.spawns[preferredMapID] >= 2 then
                local coords = rec.spawns[preferredMapID]
                return {
                    mapID  = preferredMapID,
                    x      = coords[1],
                    y      = coords[2],
                    name   = rec.name,
                    kind   = ent.kind,
                    id     = ent.id,
                    minLvl = rec.minLevel,
                    maxLvl = rec.maxLevel,
                    rank   = rec.rank,
                }
            end
            -- Deterministic selection when preferredMapID is missing/absent:
            -- prefer non-city maps whose coordinates sit deeper inside the zone (smaller Chebyshev
            -- distance from center 50,50) rather than arbitrary border-overlap coordinates (e.g. 87.7, 95.5)!
            for mapID, coords in pairs(rec.spawns) do
                if not DB.EXCLUDED_MAPS[mapID] and type(coords) == "table" and #coords >= 2 then
                    local x, y = coords[1], coords[2]
                    local edgeDist = math.max(math.abs((x or 50) - 50), math.abs((y or 50) - 50))
                    local score = edgeDist + (DB.CITY_MAPS[mapID] and 200 or 0)
                    if (score < fallbackScore - 0.01) or (math.abs(score - fallbackScore) <= 0.01 and (not fallback or mapID < fallback.mapID)) then
                        fallbackScore = score
                        fallback = {
                            mapID  = mapID,
                            x      = x,
                            y      = y,
                            name   = rec.name,
                            kind   = ent.kind,
                            id     = ent.id,
                            minLvl = rec.minLevel,
                            maxLvl = rec.maxLevel,
                            rank   = rec.rank,
                        }
                    end
                end
            end
        end
    end
    return fallback
end

-- =============================================================================
-- Layer 2: Live WoW Client API (Auto-discovers newly patched / unknown quests!)
-- =============================================================================
-- Exact live map pin coordinates from Blizzard's World Map POI API (matches Blizzard's own '?' pins pixel-for-pixel)
function DB.GetLiveQuestMapPoint(questID, mapID)
    if not (questID and mapID and C_QuestLog and C_QuestLog.GetQuestsOnMap) then return nil end
    local ok, list = pcall(C_QuestLog.GetQuestsOnMap, mapID)
    if not ok or type(list) ~= "table" then return nil end
    for i = 1, #list do
        local q = list[i]
        if q and q.questID == questID and type(q.x) == "number" and type(q.y) == "number"
            and not WF.IsSecret(q.x) and not WF.IsSecret(q.y) then
            return {
                mapID = mapID,
                x     = q.x * 100,
                y     = q.y * 100,
                live  = true,
            }
        end
    end
    return nil
end

function DB.GetLiveWaypoint(questID)
    if not (questID and C_QuestLog and C_QuestLog.GetNextWaypoint) then return nil end
    local ok, mapID, x, y = pcall(C_QuestLog.GetNextWaypoint, questID)
    if not ok or WF.IsSecret(mapID) or WF.IsSecret(x) or WF.IsSecret(y) then return nil end
    if type(mapID) == "number" and mapID > 0 and type(x) == "number" and type(y) == "number" then
        return {
            mapID = mapID,
            x     = x * 100,
            y     = y * 100,
            live  = true,
        }
    end
    return nil
end

function DB.GetLiveObjectives(questID)
    if not (questID and C_QuestLog and C_QuestLog.GetQuestObjectives) then return nil end
    local ok, objs = pcall(C_QuestLog.GetQuestObjectives, questID)
    if not ok or type(objs) ~= "table" then return nil end
    return objs
end

-- Short 1-2 line official objective summary from the player's Quest Log (e.g. "Collect 5 Farmers' Mementos from Twilight Raiders...")
local questSummaryCache = {}
local questFullTextCache = {}
function DB.GetQuestSummary(questID)
    if not questID then return nil end
    local cached = questSummaryCache[questID]
    if cached ~= nil then return cached or nil end
    if InCombatLockdown and InCombatLockdown() then return nil end
    if not GetQuestLogQuestText then return nil end
    local idx = (GetQuestLogIndexByID and GetQuestLogIndexByID(questID))
        or (C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID))
    if not idx or idx <= 0 then return nil end
    local ok, descText, objText
    if SelectQuestLogEntry then
        local prevIdx = GetQuestLogSelection and GetQuestLogSelection() or nil
        pcall(SelectQuestLogEntry, idx)
        ok, descText, objText = pcall(GetQuestLogQuestText)
        if prevIdx and prevIdx > 0 and prevIdx ~= idx then
            pcall(SelectQuestLogEntry, prevIdx)
        end
    elseif C_QuestLog and C_QuestLog.SetSelectedQuest then
        local prevQ = C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest() or nil
        pcall(C_QuestLog.SetSelectedQuest, questID)
        ok, descText, objText = pcall(GetQuestLogQuestText)
        if prevQ and prevQ ~= questID then
            pcall(C_QuestLog.SetSelectedQuest, prevQ)
        end
    end
    if ok then
        local dStr = (type(descText) == "string" and not WF.IsSecret(descText)) and descText or ""
        local oStr = (type(objText) == "string" and not WF.IsSecret(objText)) and objText or ""
        local full = (dStr .. " " .. oStr):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        questFullTextCache[questID] = (full ~= "") and full:lower() or false
        local clean = oStr:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if clean ~= "" then
            questSummaryCache[questID] = clean
            return clean
        end
    end
    questSummaryCache[questID] = false
    if questFullTextCache[questID] == nil then questFullTextCache[questID] = false end
    return nil
end

function DB.GetQuestFullText(questID)
    if not questID then return nil end
    local cached = questFullTextCache[questID]
    if cached ~= nil then return cached or nil end
    DB.GetQuestSummary(questID)
    local c = questFullTextCache[questID]
    return (type(c) == "string" and c ~= "") and c or nil
end

-- Detects cave / underground / mine / basement / tower / underwater location hints
-- from Runepath_Data notes + official Quest Log objective summary (cached).
local locHintCache = {}
local LOC_PATTERNS = {
    { keys = { "barrow den", "cavern", "grotto", "cave", "cueva", "caverna" }, en = "Location: Cave / Underground", es = "Ubicación: Cueva / Bajo tierra" },
    { keys = { "underground", "subterranean", "tunnel", "beneath", "bajo tierra", "túnel", "hive", "colmena", "writhing deep" }, en = "Location: Underground / Tunnel", es = "Ubicación: Bajo tierra / Túnel" },
    { keys = { "basement", "cellar", "crypt", "catacomb", "tomb", "sótano", "cripta", "tumba" }, en = "Location: Basement / Crypt", es = "Ubicación: Sótano / Cripta" },
    { keys = { "mine shaft", "inside the mine", "in the mine", "excavation", "mina" }, en = "Location: Inside Mine", es = "Ubicación: Dentro de la mina" },
    { keys = { "underwater", "sunken", "shipwreck", "lakebed", "bajo el agua", "sumergido" }, en = "Location: Underwater", es = "Ubicación: Bajo el agua" },
    { keys = { "top of the tower", "inside the tower", "in the tower", "upstairs", "second floor", "top floor", "torre", "piso superior" }, en = "Location: Tower / Upper Floor", es = "Ubicación: Torre / Piso superior" },
}

local function DetectLocTag(text)
    if type(text) ~= "string" or text == "" then return nil end
    local low = text:lower()
    for i = 1, #LOC_PATTERNS do
        local p = LOC_PATTERNS[i]
        for j = 1, #p.keys do
            if low:find(p.keys[j], 1, true) then
                return WF.L(p.en, p.es)
            end
        end
    end
    return nil
end

local undergroundQuestCache = {}
function DB.IsUndergroundQuest(questID)
    if not questID then return false end
    local cached = undergroundQuestCache[questID]
    if cached ~= nil then return cached end
    local parts = {}
    local title = DB.GetQuestTitle and DB.GetQuestTitle(questID)
    if type(title) == "string" and title ~= "" then parts[#parts + 1] = title end
    local q = DB.GetQuest and DB.GetQuest(questID)
    if q and type(q.notes) == "string" and q.notes ~= "" then parts[#parts + 1] = q.notes end
    local full = DB.GetQuestFullText and DB.GetQuestFullText(questID)
    if type(full) == "string" and full ~= "" then parts[#parts + 1] = full end
    local blob = table.concat(parts, " "):lower()
    local hit = false
    if blob ~= "" then
        for i = 1, 4 do -- Cave, Underground/Tunnel/Hive, Basement/Crypt, Mine
            local p = LOC_PATTERNS[i]
            if p then
                for j = 1, #p.keys do
                    if blob:find(p.keys[j], 1, true) then
                        hit = true
                        break
                    end
                end
            end
            if hit then break end
        end
    end
    if full ~= nil or not (InCombatLockdown and InCombatLockdown()) then
        undergroundQuestCache[questID] = hit
    end
    return hit
end

function DB.GetQuestLocationHint(questID)
    if not questID then return nil end
    local cached = locHintCache[questID]
    if cached ~= nil then return cached or nil end

    local fullNote = nil
    local notes = DB.GetNotes(questID)
    if type(notes) == "table" and #notes > 0 then
        for i = 1, #notes do
            local n = notes[i]
            if type(n) == "table" and type(n.text) == "string" and n.text ~= "" then
                fullNote = n.text:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
                break
            elseif type(n) == "string" and n ~= "" then
                fullNote = n:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
                break
            end
        end
    end

    local summary = DB.GetQuestSummary(questID)
    local tag = DetectLocTag(fullNote) or DetectLocTag(summary)

    if tag or fullNote then
        local short = tag
        if not short and fullNote then
            short = (#fullNote > 44) and (fullNote:sub(1, 41) .. "...") or fullNote
        end
        local res = { short = short, full = fullNote or tag }
        locHintCache[questID] = res
        return res
    end

    -- Only cache negative result once summary was actually readable (not during combat)
    if summary ~= nil or not (InCombatLockdown and InCombatLockdown()) then
        locHintCache[questID] = false
    end
    return nil
end

-- Returns true, itemRecord if itemID is safe to pre-farm before accepting a quest
-- (excludes Blizzard Quest items classID=12, Bind on Pickup bindType=1, and Bind to Quest bindType=4).
function DB.IsTradeablePreFarmItem(itemID)
    if not itemID or itemID <= 0 then return false end
    local classID = (C_Item and C_Item.GetItemInfoInstant and select(6, C_Item.GetItemInfoInstant(itemID)))
        or (GetItemInfoInstant and select(6, GetItemInfoInstant(itemID)))
    local bindType = (C_Item and C_Item.GetItemInfo and select(14, C_Item.GetItemInfo(itemID)))
        or (GetItemInfo and select(14, GetItemInfo(itemID)))
    if not classID or classID == 12 or bindType == 1 or bindType == 4 then return false end
    local itRec = DB.GetItem(itemID)
    if itRec and itRec.questItem then return false end
    return true, itRec
end
