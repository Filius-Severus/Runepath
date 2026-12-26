-- =============================================================================
-- Runepath // DataBridge
-- Decoupled data abstraction layer:
--   Layer 1: Pluggable Forever quest database (currently LibForeverData;
--            swappable later for a standalone commercial DB with zero engine changes)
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

function DB.IsAvailable()
    return type(_G.LibForeverData) == "table" and type(_G.LibForeverData.Ids) == "function"
end

local function ShouldUseDelta()
    local d = WF.ForeverDBDelta
    if type(d) ~= "table" then return false end
    if not DB.IsAvailable() then return true end
    local ver = tostring(_G.LibForeverData.version or "")
    return ver == "" or ver < (d.version or "2026.12.1")
end

-- Optional live ForeverDB bridge (LoadOnDemand companion DB; fills gaps ahead of QuestieDB
-- and provides Heights, FarSpawns and real drop chances without overwriting LibForeverData or RunepathFixes)
local fdbRef = nil
local fdbLoadTried = false
local function GetForeverDB()
    if WF.db and WF.db.useForeverDB == false then return nil end
    if fdbRef then return fdbRef end
    if type(_G.ForeverDBAPI) == "table" and type(_G.ForeverDBAPI.GetNPC) == "function" then
        fdbRef = _G.ForeverDBAPI
        return fdbRef
    end
    if not fdbLoadTried then
        local loadFn = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
        if loadFn then
            fdbLoadTried = true
            local ok = pcall(loadFn, "ForeverDB")
            if ok and type(_G.ForeverDBAPI) == "table" and type(_G.ForeverDBAPI.GetNPC) == "function" then
                fdbRef = _G.ForeverDBAPI
                if WF.Log then
                    WF.Log("DATA", "Loaded ForeverDB build=" .. tostring(fdbRef.Build and fdbRef.Build() or "?"))
                end
                return fdbRef
            end
        end
    end
    return nil
end

local function ConvertForeverDBSpawns(spots)
    if type(spots) ~= "table" or type(spots.map) ~= "table" then return nil end
    local out = nil
    for mapID, flat1000 in pairs(spots.map) do
        if type(mapID) == "number" and type(flat1000) == "table" and #flat1000 >= 2 then
            local flat = {}
            for i = 1, #flat1000 - 1, 2 do
                local x, y = flat1000[i], flat1000[i + 1]
                if type(x) == "number" and type(y) == "number" then
                    flat[#flat + 1] = x / 10
                    flat[#flat + 1] = y / 10
                end
            end
            if #flat >= 2 then
                out = out or {}
                out[mapID] = flat
            end
        end
    end
    return out
end

local function ParseForeverDBEntities(list)
    if type(list) ~= "table" or #list == 0 then return {} end
    local out = {}
    for i = 1, #list do
        local key = list[i]
        if type(key) == "string" then
            local kindChar, idStr = key:match("^([co])(%d+)$")
            local id = idStr and tonumber(idStr)
            if id then
                out[#out + 1] = { kind = (kindChar == "c") and "npc" or "object", id = id }
            end
        end
    end
    return out
end

function DB.IsForeverDBLoaded()
    return GetForeverDB() ~= nil
end

function DB.GetForeverDBBuild()
    local fdb = GetForeverDB()
    if fdb and fdb.Build then return fdb.Build() end
    return nil
end

function DB.GetForeverDBHeights(kind, id)
    local fdb = GetForeverDB()
    if not (fdb and fdb.Heights and id) then return nil end
    local prefix = (kind == "object") and "o" or "c"
    local ok, res = pcall(fdb.Heights, prefix .. tostring(id))
    return (ok and type(res) == "table") and res or nil
end

function DB.IsForeverDBFarSpawn(kind, id, cont, wx, wy)
    local fdb = GetForeverDB()
    if not (fdb and fdb.IsFarSpawn and id and cont and wx and wy) then return false end
    local prefix = (kind == "object") and "o" or "c"
    local ok, res = pcall(fdb.IsFarSpawn, prefix .. tostring(id), cont, wx, wy)
    return ok and (res == true) or false
end

function DB.GetForeverDBDrops(itemID)
    local fdb = GetForeverDB()
    if not (fdb and fdb.GetDrops and itemID) then return nil end
    local ok, res = pcall(fdb.GetDrops, itemID)
    return (ok and type(res) == "table") and res or nil
end

-- Optional live QuestieDB bridge (strictly fill-gaps-only; NEVER overwrites LibForeverData/forever-db)
local qdbChecked = false
local qdbRef = nil
local function GetQuestieDB()
    if qdbChecked then return qdbRef end
    qdbChecked = true
    if type(_G.GetLibQuestieDB) == "function" then
        local ok, lib = pcall(_G.GetLibQuestieDB, 6, "Runepath")
        if ok and type(lib) == "table" and lib.Item and lib.Npc then
            qdbRef = lib
            return qdbRef
        end
    end
    if type(_G.ItemDB) == "table" and type(_G.ItemDB.Get) == "function" then
        qdbRef = { Item = _G.ItemDB, Npc = _G.NpcDB, Object = _G.ObjectDB, Quest = _G.QuestDB }
    end
    return qdbRef
end

-- Classic Azeroth AreaTable zoneID -> WoW uiMapID (used only to translate optional QuestieDB spawns)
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
    return AREA_TO_UIMAP[areaID]
end

local function ConvertQuestieSpawns(qSpawns)
    if type(qSpawns) ~= "table" then return nil end
    local out
    for areaID, pts in pairs(qSpawns) do
        local mapID = AREA_TO_UIMAP[areaID]
        if mapID and type(pts) == "table" and #pts > 0 then
            local flat = {}
            for i = 1, #pts do
                local p = pts[i]
                if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" then
                    flat[#flat + 1] = p[1]
                    flat[#flat + 1] = p[2]
                end
            end
            if #flat >= 2 then
                out = out or {}
                out[mapID] = flat
            end
        end
    end
    return out
end

function DB.GetProviderName()
    local fdb = GetForeverDB()
    local fSuffix = fdb and (" + FDB " .. tostring(fdb.Build and fdb.Build() or "")) or ""
    local qSuffix = GetQuestieDB() and " + QuestieDB" or ""
    if DB.IsAvailable() then
        if ShouldUseDelta() then
            return "ForeverDB " .. tostring(WF.ForeverDBDelta.version or "") .. fSuffix .. qSuffix
        end
        return "LibForeverData " .. tostring(_G.LibForeverData.version or "") .. fSuffix .. qSuffix
    end
    return "WoW Live API" .. fSuffix .. qSuffix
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

function DB.GetAllQuestIDs()
    if allQuestIDsCache then return allQuestIDsCache end
    local out = {}
    local seen = {}
    if DB.IsAvailable() then
        local base = _G.LibForeverData.Ids("quest") or {}
        for i = 1, #base do
            local id = base[i]
            out[#out + 1] = id
            seen[id] = true
        end
    end
    if ShouldUseDelta() and type(WF.ForeverDBDelta.quests) == "table" then
        for qid in pairs(WF.ForeverDBDelta.quests) do
            if not seen[qid] then
                out[#out + 1] = qid
                seen[qid] = true
            end
        end
    end
    allQuestIDsCache = out
    return out
end

function DB.GetQuest(questID)
    if not questID then return nil end
    local c = questCache[questID]
    if c ~= nil then return c or nil end
    if ShouldUseDelta() then
        local dq = WF.ForeverDBDelta.quests and WF.ForeverDBDelta.quests[questID]
        if dq then
            local q = BuildDeltaQuest(dq)
            questCache[questID] = q
            return q
        end
    end
    if DB.IsAvailable() then
        local q = _G.LibForeverData.Quest(questID)
        if q then
            questCache[questID] = q
            return q
        end
    end
    -- Priority 2: Optional ForeverDB companion bridge (fills gaps ahead of QuestieDB)
    local fdb = GetForeverDB()
    if fdb and fdb.GetQuest then
        local okF, fq = pcall(fdb.GetQuest, questID)
        if okF and type(fq) == "table" and type(fq.title) == "string" and fq.title ~= "" then
            local q = {
                id = questID, name = fq.title, title = fq.title,
                level = tonumber(fq.level) or 0, questLevel = tonumber(fq.level) or 0,
                minLevel = tonumber(fq.minLevel) or 0, requiredLevel = tonumber(fq.minLevel) or 0,
                start = ParseForeverDBEntities(fq.givers),
                finish = ParseForeverDBEntities(fq.enders),
                startedBy = ParseForeverDBEntities(fq.givers),
                finishedBy = ParseForeverDBEntities(fq.enders),
                objectives = {},
                preQuestGroup = fq.preQuestGroup,
                preQuestSingle = fq.preQuestSingle,
                exclusiveTo = fq.exclusiveTo,
            }
            questCache[questID] = q
            return q
        end
    end
    -- Priority 3: Optional fill-gaps-only fallback: QuestieDB (only when quest does not exist in LibForeverData/ForeverDB)
    local qdb = GetQuestieDB()
    if qdb and qdb.Quest and type(qdb.Quest.Exists) == "function" then
        local okEx, exists = pcall(qdb.Quest.Exists, questID)
        if okEx and exists then
            local okN, qName = pcall(qdb.Quest.Get, questID, "name")
            if okN and type(qName) == "string" and qName ~= "" then
                local _, qLvl = pcall(qdb.Quest.Get, questID, "questLevel")
                local _, rLvl = pcall(qdb.Quest.Get, questID, "requiredLevel")
                local _, rRace = pcall(qdb.Quest.Get, questID, "requiredRaces")
                local _, rCls = pcall(qdb.Quest.Get, questID, "requiredClasses")
                local _, stBy = pcall(qdb.Quest.Get, questID, "startedBy")
                local _, fnBy = pcall(qdb.Quest.Get, questID, "finishedBy")
                local _, objsRaw = pcall(qdb.Quest.Get, questID, "objectives")
                local _, preG = pcall(qdb.Quest.Get, questID, "preQuestGroup")
                local _, preS = pcall(qdb.Quest.Get, questID, "preQuestSingle")
                local objs = {}
                if type(objsRaw) == "table" then
                    if type(objsRaw[1]) == "table" then
                        for _, o in ipairs(objsRaw[1]) do if type(o) == "table" and o[1] then objs[#objs + 1] = { kind = "kill", target = o[1], count = 1 } end end
                    end
                    if type(objsRaw[2]) == "table" then
                        for _, o in ipairs(objsRaw[2]) do if type(o) == "table" and o[1] then objs[#objs + 1] = { kind = "object", target = o[1], count = 1 } end end
                    end
                    if type(objsRaw[3]) == "table" then
                        for _, o in ipairs(objsRaw[3]) do if type(o) == "table" and o[1] then objs[#objs + 1] = { kind = "item", target = o[1], count = 1 } end end
                    end
                end
                local q = {
                    id = questID, name = qName, title = qName,
                    level = tonumber(qLvl) or 0, questLevel = tonumber(qLvl) or 0,
                    minLevel = tonumber(rLvl) or 0, requiredLevel = tonumber(rLvl) or 0,
                    races = tonumber(rRace) or 0, requiredRaces = tonumber(rRace) or 0,
                    classes = tonumber(rCls) or 0, requiredClasses = tonumber(rCls) or 0,
                    startedBy = type(stBy) == "table" and stBy or {},
                    finishedBy = type(fnBy) == "table" and fnBy or {},
                    objectives = objs,
                    preQuestGroup = type(preG) == "table" and preG or nil,
                    preQuestSingle = type(preS) == "table" and preS or nil,
                }
                questCache[questID] = q
                return q
            end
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
    local r = nil
    if DB.IsAvailable() then
        r = _G.LibForeverData.Get("npc", npcID)
    end
    if ShouldUseDelta() then
        local d = WF.ForeverDBDelta
        if not r and d.npcs and d.npcs[npcID] then
            r = d.npcs[npcID]
        end
        if r then
            if d.npcRanks and d.npcRanks[npcID] ~= nil then
                r.rank = d.npcRanks[npcID]
            end
            if d.npcSpawns and d.npcSpawns[npcID] then
                r.spawns = d.npcSpawns[npcID]
            end
        end
    end
    if r then
        -- Priority 2: ForeverDB spawns when NPC has no spawns yet
        if not (type(r.spawns) == "table" and next(r.spawns) ~= nil) then
            local fdb = GetForeverDB()
            if fdb and fdb.Spots then
                local okSp, sp = pcall(fdb.Spots, "c" .. tostring(npcID))
                if okSp and type(sp) == "table" then
                    local conv = ConvertForeverDBSpawns(sp)
                    if conv then r.spawns = conv end
                end
            end
        end
        -- Priority 3: Optional fill-gaps-only fallback: QuestieDB spawns only when NPC still has no spawns
        if not (type(r.spawns) == "table" and next(r.spawns) ~= nil) then
            local qdb = GetQuestieDB()
            if qdb and qdb.Npc and type(qdb.Npc.Get) == "function" then
                local okSp, qSp = pcall(qdb.Npc.Get, npcID, "spawns")
                if okSp and type(qSp) == "table" then
                    local conv = ConvertQuestieSpawns(qSp)
                    if conv then r.spawns = conv end
                end
            end
        end
        npcCache[npcID] = r
        return r
    end
    -- Priority 2: NPC missing from LibForeverData/delta -> check ForeverDB before QuestieDB
    local fdb = GetForeverDB()
    if fdb and fdb.GetNPC then
        local okF, fn = pcall(fdb.GetNPC, npcID)
        if okF and type(fn) == "table" and type(fn.name) == "string" and fn.name ~= "" then
            local sp = nil
            if fdb.Spots then
                local okSp, rawSp = pcall(fdb.Spots, "c" .. tostring(npcID))
                if okSp and type(rawSp) == "table" then sp = ConvertForeverDBSpawns(rawSp) end
            end
            local fr = {
                id = npcID, name = fn.name, subName = type(fn.sub) == "string" and fn.sub or "",
                minLevel = tonumber(fn.minLevel) or 0, maxLevel = tonumber(fn.maxLevel) or 0,
                rank = tonumber(fn.rank) or 0, spawns = sp,
            }
            npcCache[npcID] = fr
            return fr
        end
    end
    -- Priority 3: Optional fill-gaps-only fallback: NPC missing completely from LibForeverData/ForeverDB
    local qdb = GetQuestieDB()
    if qdb and qdb.Npc and type(qdb.Npc.Exists) == "function" then
        local okEx, exists = pcall(qdb.Npc.Exists, npcID)
        if okEx and exists then
            local okN, nName = pcall(qdb.Npc.Get, npcID, "name")
            if okN and type(nName) == "string" and nName ~= "" then
                local _, subN = pcall(qdb.Npc.Get, npcID, "subName")
                local _, minL = pcall(qdb.Npc.Get, npcID, "minLevel")
                local _, maxL = pcall(qdb.Npc.Get, npcID, "maxLevel")
                local _, rk = pcall(qdb.Npc.Get, npcID, "rank")
                local _, qSp = pcall(qdb.Npc.Get, npcID, "spawns")
                local qr = {
                    id = npcID, name = nName, subName = type(subN) == "string" and subN or "",
                    minLevel = tonumber(minL) or 0, maxLevel = tonumber(maxL) or 0,
                    rank = tonumber(rk) or 0, spawns = ConvertQuestieSpawns(qSp),
                }
                npcCache[npcID] = qr
                return qr
            end
        end
    end
    npcCache[npcID] = false
    return nil
end

function DB.GetObject(objID)
    if not objID then return nil end
    local c = objectCache[objID]
    if c ~= nil then return c or nil end
    local r = nil
    if DB.IsAvailable() then
        r = _G.LibForeverData.Get("object", objID)
    end
    if ShouldUseDelta() then
        local d = WF.ForeverDBDelta
        if not r and d.objects and d.objects[objID] then
            r = d.objects[objID]
        end
        if r and d.objSpawns and d.objSpawns[objID] then
            r.spawns = d.objSpawns[objID]
        end
    end
    if r then
        if not (type(r.spawns) == "table" and next(r.spawns) ~= nil) then
            local fdb = GetForeverDB()
            if fdb and fdb.Spots then
                local okSp, sp = pcall(fdb.Spots, "o" .. tostring(objID))
                if okSp and type(sp) == "table" then
                    local conv = ConvertForeverDBSpawns(sp)
                    if conv then r.spawns = conv end
                end
            end
        end
        if not (type(r.spawns) == "table" and next(r.spawns) ~= nil) then
            local qdb = GetQuestieDB()
            if qdb and qdb.Object and type(qdb.Object.Get) == "function" then
                local okSp, qSp = pcall(qdb.Object.Get, objID, "spawns")
                if okSp and type(qSp) == "table" then
                    local conv = ConvertQuestieSpawns(qSp)
                    if conv then r.spawns = conv end
                end
            end
        end
        objectCache[objID] = r
        return r
    end
    local fdb = GetForeverDB()
    if fdb and fdb.GetObject then
        local okF, fo = pcall(fdb.GetObject, objID)
        if okF and type(fo) == "table" and type(fo.name) == "string" and fo.name ~= "" then
            local sp = nil
            if fdb.Spots then
                local okSp, rawSp = pcall(fdb.Spots, "o" .. tostring(objID))
                if okSp and type(rawSp) == "table" then sp = ConvertForeverDBSpawns(rawSp) end
            end
            local fr = { id = objID, name = fo.name, type = 0, spawns = sp }
            objectCache[objID] = fr
            return fr
        end
    end
    local qdb = GetQuestieDB()
    if qdb and qdb.Object and type(qdb.Object.Exists) == "function" then
        local okEx, exists = pcall(qdb.Object.Exists, objID)
        if okEx and exists then
            local okN, oName = pcall(qdb.Object.Get, objID, "name")
            if okN and type(oName) == "string" and oName ~= "" then
                local _, qSp = pcall(qdb.Object.Get, objID, "spawns")
                local qr = { id = objID, name = oName, type = 0, spawns = ConvertQuestieSpawns(qSp) }
                objectCache[objID] = qr
                return qr
            end
        end
    end
    objectCache[objID] = false
    return nil
end

local function AppendSourcesFromLists(r, npcDrops, objectDrops)
    if type(r.sources) ~= "table" then r.sources = {} end
    if type(npcDrops) == "table" and #npcDrops > 0 then
        r.npcDrops = r.npcDrops or npcDrops
        for i = 1, #npcDrops do
            r.sources[#r.sources + 1] = { kind = "npc", id = npcDrops[i] }
        end
    end
    if type(objectDrops) == "table" and #objectDrops > 0 then
        r.objectDrops = r.objectDrops or objectDrops
        for i = 1, #objectDrops do
            r.sources[#r.sources + 1] = { kind = "object", id = objectDrops[i] }
        end
    end
end

function DB.GetItem(itemID)
    if not itemID then return nil end
    local c = itemCache[itemID]
    if c ~= nil then return c or nil end
    local r = nil
    if DB.IsAvailable() then
        r = _G.LibForeverData.Get("item", itemID)
    end
    if not r and ShouldUseDelta() and WF.ForeverDBDelta.items and WF.ForeverDBDelta.items[itemID] then
        r = WF.ForeverDBDelta.items[itemID]
    end
    -- Priority 1.5: Curated WoW Forever gap-filler (strictly fill-gaps-only)
    local fix = WF.RunepathFixes and WF.RunepathFixes.itemSources and WF.RunepathFixes.itemSources[itemID]
    if r and fix then
        if (type(r.vendors) ~= "table" or #r.vendors == 0) and type(fix.vendors) == "table" and #fix.vendors > 0 then
            r.vendors = fix.vendors
        end
        if type(r.sources) ~= "table" or #r.sources == 0 then
            AppendSourcesFromLists(r, fix.npcDrops, fix.objectDrops)
            if type(fix.vendors) == "table" and #fix.vendors > 0 then
                AppendSourcesFromLists(r, fix.vendors, nil)
            end
        end
    end
    -- Priority 2: MIT-licensed Classic quest vendor & extra drop fallback (shagu/pfQuest)
    local mit = WF.QuestVendorsMIT and WF.QuestVendorsMIT[itemID]
    if r and mit then
        if (type(r.vendors) ~= "table" or #r.vendors == 0) and type(mit.vendors) == "table" then
            r.vendors = mit.vendors
        end
        if type(r.sources) ~= "table" or #r.sources == 0 then
            AppendSourcesFromLists(r, mit.npcDrops, mit.objectDrops)
        end
    end
    -- Priority 2.5: Optional ForeverDB companion bridge (fills missing item/vendors/drops ahead of QuestieDB)
    local fdb = GetForeverDB()
    if fdb and fdb.GetSources then
        local okS, fs = pcall(fdb.GetSources, itemID)
        if okS and type(fs) == "table" then
            if not r and fdb.GetItem then
                local okI, fi = pcall(fdb.GetItem, itemID)
                if okI and type(fi) == "table" and type(fi.name) == "string" and fi.name ~= "" then
                    r = { id = itemID, name = fi.name, sources = {} }
                end
            end
            if r then
                if (type(r.vendors) ~= "table" or #r.vendors == 0) and type(fs.vendors) == "table" and #fs.vendors > 0 then
                    r.vendors = fs.vendors
                end
                if (type(r.sources) ~= "table" or #r.sources == 0) and type(fs.drops) == "table" and #fs.drops > 0 then
                    local nd, od = {}, {}
                    for i = 1, #fs.drops do
                        local key = fs.drops[i] and fs.drops[i].source
                        if type(key) == "string" then
                            local kc, ids = key:match("^([co])(%d+)$")
                            local sid = ids and tonumber(ids)
                            if sid then
                                if kc == "c" then nd[#nd + 1] = sid else od[#od + 1] = sid end
                            end
                        end
                    end
                    AppendSourcesFromLists(r, nd[1] and nd or nil, od[1] and od or nil)
                end
            end
        end
    end
    -- Priority 3: Optional live QuestieDB bridge (strictly fill-gaps-only)
    local qdb = GetQuestieDB()
    if qdb and qdb.Item and type(qdb.Item.Get) == "function" then
        if not r and type(qdb.Item.Exists) == "function" then
            local okEx, exists = pcall(qdb.Item.Exists, itemID)
            if okEx and exists then
                local okN, iName = pcall(qdb.Item.Get, itemID, "name")
                if okN and type(iName) == "string" and iName ~= "" then
                    r = { id = itemID, name = iName, sources = {} }
                end
            end
        end
        if r then
            if type(r.vendors) ~= "table" or #r.vendors == 0 then
                local okV, qV = pcall(qdb.Item.Get, itemID, "vendors")
                if okV and type(qV) == "table" and #qV > 0 then
                    r.vendors = qV
                end
            end
            if type(r.sources) ~= "table" or #r.sources == 0 then
                local okND, qND = pcall(qdb.Item.Get, itemID, "npcDrops")
                local okOD, qOD = pcall(qdb.Item.Get, itemID, "objectDrops")
                AppendSourcesFromLists(r, okND and qND or nil, okOD and qOD or nil)
            end
        end
    end
    if r then
        itemCache[itemID] = r
        return r
    end
    itemCache[itemID] = false
    return nil
end

-- Smart fallback for brand-new custom Forever quest items whose `sources` table is still empty in LibForeverData:
-- Matches the item's English name (e.g. "Sand Crawler Meat" -> "Sand Crawler", "Saltwater Murloc Eye" -> "Saltwater Murloc*")
-- strictly against non-vendor NPCs that actually spawn on `mapID`. Cached per mapID for instant O(1) lookups!
local zoneMobNameIndex = {}
local function GetZoneMobNameIndex(mapID)
    if not (mapID and DB.IsAvailable()) then return nil end
    if zoneMobNameIndex[mapID] then return zoneMobNameIndex[mapID] end
    local list = {}
    local ids = _G.LibForeverData.Ids("npc") or {}
    for i = 1, #ids do
        local npc = DB.GetNPC(ids[i])
        if npc and type(npc.name) == "string" and #npc.name >= 5
            and type(npc.spawns) == "table" and npc.spawns[mapID] and #npc.spawns[mapID] >= 2 then
            local sub = (type(npc.subName) == "string") and npc.subName:lower() or ""
            local isService = sub:find("trainer", 1, true) or sub:find("vendor", 1, true)
                or sub:find("merchant", 1, true) or sub:find("innkeeper", 1, true)
                or sub:find("banker", 1, true) or sub:find("flight", 1, true)
                or sub:find("gryphon", 1, true) or sub:find("wind rider", 1, true)
                or sub:find("auctioneer", 1, true) or sub:find("goods", 1, true)
                or sub:find("supplies", 1, true) or sub:find("repair", 1, true)
            if not isService then
                list[#list + 1] = { rec = npc, low = npc.name:lower() }
            end
        end
    end
    zoneMobNameIndex[mapID] = list
    return list
end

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
    if not questID or not DB.IsAvailable() or not _G.LibForeverData.Notes then return nil end
    return _G.LibForeverData.Notes(questID)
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
function DB.GetQuestSummary(questID)
    if not questID then return nil end
    local cached = questSummaryCache[questID]
    if cached ~= nil then return cached or nil end
    if InCombatLockdown and InCombatLockdown() then return nil end
    if not (C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.SetSelectedQuest and GetQuestLogQuestText) then
        return nil
    end
    local idx = C_QuestLog.GetLogIndexForQuestID(questID)
    if not idx or idx <= 0 then return nil end
    local prevQ = C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest() or nil
    pcall(C_QuestLog.SetSelectedQuest, questID)
    local ok, _, objText = pcall(GetQuestLogQuestText)
    if prevQ and prevQ ~= questID then
        pcall(C_QuestLog.SetSelectedQuest, prevQ)
    end
    if ok and type(objText) == "string" and not WF.IsSecret(objText) then
        local clean = objText:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if clean ~= "" then
            questSummaryCache[questID] = clean
            return clean
        end
    end
    questSummaryCache[questID] = false
    return nil
end

-- Detects cave / underground / mine / basement / tower / underwater location hints
-- from LibForeverData.Notes(questID) + official Quest Log objective summary (cached).
local locHintCache = {}
local LOC_PATTERNS = {
    { keys = { "barrow den", "cavern", "grotto", "cave", "cueva", "caverna" }, en = "Location: Cave / Underground", es = "Ubicación: Cueva / Bajo tierra" },
    { keys = { "underground", "subterranean", "tunnel", "beneath", "bajo tierra", "túnel" }, en = "Location: Underground / Tunnel", es = "Ubicación: Bajo tierra / Túnel" },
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
