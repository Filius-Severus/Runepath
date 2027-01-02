-- =============================================================================
-- Runepath // Services, Corpse Run & Smart Alerts
--   1. Corpse Run: auto-detects death/ghost (even on login!) and guides straight
--      back to your corpse using Runepath Atlas curves.
--   2. Smart Alerts: low equipment durability (<=25%) & full bags (<=2 free slots)
--      with 1-click routing to the nearest friendly repair/vendor NPC.
--   3. Nearby Services Finder: Repair, Vendor, Inn, Bank, Auction, Flight Master,
--      Class Trainer, and all Profession Trainers (powered by Runepath_Data).
-- =============================================================================

local _, WF = ...

local Svc = {}
WF.Services = Svc

Svc.indexReady = false
local ApplyNextJourneyStage
Svc.byKind     = {} -- [kind] = { { id, name, mapID, x, y, instID, wx, wy }, ... }
Svc.trainReminderLevel = nil

-- Faction template classification (Classic / WoW Forever standard)
local ALLIANCE_FACTIONS = {
    [11]=true, [12]=true, [55]=true, [57]=true, [79]=true, [80]=true,
    [122]=true, [124]=true, [147]=true, [1575]=true, [1629]=true, [1715]=true,
}
local HORDE_FACTIONS = {
    [29]=true, [68]=true, [71]=true, [85]=true, [104]=true, [105]=true,
    [125]=true, [126]=true, [875]=true, [1576]=true, [1602]=true,
}

local function IsFriendlyNpc(npc, isHorde)
    if type(npc.friendTo) == "string" and npc.friendTo ~= "" then
        return npc.friendTo:find(isHorde and "H" or "A", 1, true) ~= nil
    end
    local ft = npc.factionTemplate
    if not ft then return true end
    if isHorde then
        if ALLIANCE_FACTIONS[ft] then return false end
    else
        if HORDE_FACTIONS[ft] then return false end
    end
    return true
end

local CLASS_TRAINER_SUB = {
    WARRIOR = "warrior trainer",
    PALADIN = "paladin trainer",
    HUNTER  = "hunter trainer",
    ROGUE   = "rogue trainer",
    PRIEST  = "priest trainer",
    SHAMAN  = "shaman trainer",
    MAGE    = "mage trainer",
    WARLOCK = "warlock trainer",
    DRUID   = "druid trainer",
}

-- Built-in Azeroth Auction Houses (guaranteed coverage even for non-quest Auctioneers)
local AUCTION_HOUSES = {
    -- Alliance
    { id = 8719,  name = "Auctioneer Jaxon",    faction = "A", mapID = 1453, x = 53.6, y = 59.8 }, -- Stormwind
    { id = 8670,  name = "Auctioneer Buckler",  faction = "A", mapID = 1455, x = 25.8, y = 75.5 }, -- Ironforge
    { id = 8722,  name = "Auctioneer Cazarez",  faction = "A", mapID = 1457, x = 56.2, y = 52.0 }, -- Darnassus
    -- Horde
    { id = 8724,  name = "Auctioneer Wabang",   faction = "H", mapID = 1454, x = 55.6, y = 63.8 }, -- Orgrimmar
    { id = 8721,  name = "Auctioneer Yarly",    faction = "H", mapID = 1458, x = 60.8, y = 44.5 }, -- Undercity
    { id = 8673,  name = "Auctioneer Stampi",   faction = "H", mapID = 1456, x = 40.4, y = 51.8 }, -- Thunder Bluff
    -- Neutral (Goblin)
    { id = 15659, name = "Auctioneer O'reely",  faction = "B", mapID = 1434, x = 27.0, y = 77.2 }, -- Booty Bay
    { id = 15678, name = "Auctioneer Beardo",   faction = "B", mapID = 1446, x = 51.6, y = 26.8 }, -- Gadgetzan
    { id = 15679, name = "Auctioneer Grizzlin", faction = "B", mapID = 1452, x = 61.4, y = 38.6 }, -- Everlook
}

-- Cross-continent Boat & Zeppelin hubs (source instID -> target instID, with paired arrival coords)
local TRANSIT_PORTS = {
    -- Eastern Kingdoms (0) -> Kalimdor (1)
    { fromInst = 0, toInst = 1, faction = "A", mapID = 1453, x = 23.0, y = 56.2, destMapID = 1439, destX = 30.5, destY = 40.9, kind = "boat",     waitRide = 200, name = "Stormwind Harbor -> Auberdine" },
    { fromInst = 0, toInst = 1, faction = "A", mapID = 1437, x = 5.0,  y = 63.5, destMapID = 1445, destX = 71.6, destY = 56.4, kind = "boat",     waitRide = 215, name = "Menethil Harbor -> Theramore" },
    { fromInst = 0, toInst = 1, faction = "A", mapID = 1437, x = 4.6,  y = 57.1, destMapID = 1439, destX = 32.4, destY = 43.8, kind = "boat",     waitRide = 200, name = "Menethil Harbor -> Auberdine" },
    { fromInst = 0, toInst = 1, faction = "B", mapID = 1434, x = 25.8, y = 73.1, destMapID = 1413, destX = 63.7, destY = 38.6, kind = "boat",     waitRide = 190, name = "Booty Bay -> Ratchet" },
    { fromInst = 0, toInst = 1, faction = "B", mapID = 2548, x = 80.6, y = 54.6, destMapID = 1446, destX = 68.6, destY = 23.0, kind = "boat",     waitRide = 190, name = "Powderfuse Port -> Steamwheedle Port" },
    { fromInst = 0, toInst = 1, faction = "H", mapID = 1420, x = 60.7, y = 58.8, destMapID = 1411, destX = 50.8, destY = 13.8, kind = "zeppelin", waitRide = 185, name = "Tirisfal Zeppelin -> Orgrimmar" },
    { fromInst = 0, toInst = 1, faction = "H", mapID = 1434, x = 31.6, y = 29.1, destMapID = 1411, destX = 50.8, destY = 13.8, kind = "zeppelin", waitRide = 180, name = "Grom'gol Zeppelin -> Orgrimmar" },
    -- Kalimdor (1) -> Eastern Kingdoms (0)
    { fromInst = 1, toInst = 0, faction = "A", mapID = 1439, x = 30.5, y = 40.9, destMapID = 1453, destX = 23.0, destY = 56.2, kind = "boat",     waitRide = 200, name = "Auberdine -> Stormwind Harbor" },
    { fromInst = 1, toInst = 0, faction = "A", mapID = 1439, x = 32.4, y = 43.8, destMapID = 1437, destX = 4.6,  destY = 57.1, kind = "boat",     waitRide = 200, name = "Auberdine -> Menethil Harbor" },
    { fromInst = 1, toInst = 0, faction = "A", mapID = 1445, x = 71.6, y = 56.4, destMapID = 1437, destX = 5.0,  destY = 63.5, kind = "boat",     waitRide = 215, name = "Theramore -> Menethil Harbor" },
    { fromInst = 1, toInst = 0, faction = "B", mapID = 1413, x = 63.7, y = 38.6, destMapID = 1434, destX = 25.8, destY = 73.1, kind = "boat",     waitRide = 190, name = "Ratchet -> Booty Bay" },
    { fromInst = 1, toInst = 0, faction = "B", mapID = 1446, x = 68.6, y = 23.0, destMapID = 2548, destX = 80.6, destY = 54.6, kind = "boat",     waitRide = 190, name = "Steamwheedle Port -> Powderfuse Port" },
    { fromInst = 1, toInst = 0, faction = "H", mapID = 1411, x = 50.8, y = 13.8, destMapID = 1420, destX = 60.7, destY = 58.8, kind = "zeppelin", waitRide = 185, name = "Orgrimmar Zeppelin -> Tirisfal / Undercity" },
    { fromInst = 1, toInst = 0, faction = "H", mapID = 1411, x = 50.8, y = 13.8, destMapID = 1434, destX = 31.6, destY = 29.1, kind = "zeppelin", waitRide = 180, name = "Orgrimmar Zeppelin -> Grom'gol (STV)" },
}

function Svc.GetTransitPorts()
    return TRANSIT_PORTS
end

-- Same-continent disconnected transitions: island ferries, elevators, and city portals.
-- Every pair is verified reachable on both sides in PolyNav (zero guesses).
local ISLAND_FERRIES = {
    {
        key = "feathermoon", kind = "boat", inst = 1, faction = "B",
        box = { -5075, -4150, 3050, 3750 },
        island   = { mapID = 1444, x = 31.0, y = 39.9, wx = -4213.9, wy = 3290.0,
                     en = "Feathermoon Stronghold", es = "Bastión Plumaluna" },
        mainland = { mapID = 1444, x = 43.3, y = 42.8, wx = -4349.7, wy = 2432.3,
                     en = "Forgotten Coast", es = "Costa Olvidada" },
        en = "Feathermoon Ferry", es = "Ferry de Plumaluna",
    },
    {
        key = "rut_darnassus", kind = "portal", inst = 1, faction = "B",
        box = { 8400, 9050, 450, 1450 },
        sideOf = function(inst, wx, wy, mapID)
            if inst ~= 1 then return nil end
            if wx and wy and wx >= 8400 and wx <= 9050 and wy >= 450 and wy <= 1450 then
                return true -- Rut'theran Village dock
            end
            if mapID == 1457 or mapID == 1438 then
                return false -- Darnassus / upper Teldrassil
            end
            return nil
        end,
        sideTrue  = { mapID = 1438, x = 56.0, y = 89.5, wx = 8794.9, wy = 969.3,
                      en = "Rut'theran Village", es = "Aldea Rut'theran" },
        sideFalse = { mapID = 1457, x = 30.7, y = 41.5, wx = 9946.0, wy = 2613.0,
                      en = "Darnassus", es = "Darnassus" },
        en = "Darnassus Portal", es = "Portal a Darnassus",
    },
    {
        key = "tb_lift", kind = "elevator", inst = 1, faction = "H",
        sideOf = function(inst, _, _, mapID)
            if inst ~= 1 then return nil end
            if mapID == 1456 then return true end  -- Thunder Bluff (upper bluff)
            if mapID == 1412 then return false end -- Mulgore (plains below)
            return nil
        end,
        sideTrue  = { mapID = 1456, x = 33.9, y = 66.3, wx = -1310.0, wy = 160.0,
                      en = "Thunder Bluff", es = "Cima del Trueno" },
        sideFalse = { mapID = 1412, x = 37.4, y = 39.0, wx = -1340.0, wy = 180.0,
                      en = "Mulgore", es = "Mulgore" },
        en = "Thunder Bluff Elevator", es = "Ascensor de Cima del Trueno",
    },
    {
        key = "great_lift", kind = "elevator", inst = 1, faction = "B",
        sideOf = function(inst, _, _, mapID)
            if inst ~= 1 then return nil end
            if mapID == 1413 or mapID == 1445 or mapID == 1411 or mapID == 1412
                or mapID == 1454 or mapID == 1456 or mapID == 1440 or mapID == 1442 or mapID == 1447
                or mapID == 1438 or mapID == 1439 or mapID == 1443 or mapID == 1444
                or mapID == 1448 or mapID == 1450 or mapID == 1452 or mapID == 1457 then
                return true -- Upper/northern Kalimdor plateau
            end
            if mapID == 1441 or mapID == 1446 or mapID == 1449 or mapID == 1451 then
                return false -- Thousand Needles / Tanaris / Un'Goro / Silithus (canyon floor below)
            end
            return nil
        end,
        sideTrue  = { mapID = 1413, x = 44.1, y = 92.3, wx = -4616.1, wy = -1853.0,
                      en = "The Barrens (Great Lift)", es = "Los Baldíos (Gran Elevador)" },
        sideFalse = { mapID = 1441, x = 33.2, y = 25.0, wx = -4700.0, wy = -1894.0,
                      en = "Thousand Needles (Great Lift)", es = "Las Mil Agujas (Gran Elevador)" },
        en = "The Great Lift", es = "El Gran Elevador",
    },
}

local function InFerryBox(f, inst, wx, wy, mapID)
    if f.sideOf then
        return f.sideOf(inst, wx, wy, mapID)
    end
    local b = f.box
    return (inst == f.inst and wx and wy and wx >= b[1] and wx <= b[2] and wy >= b[3] and wy <= b[4]) and true or false
end

-- Returns transition, departurePoint, arrivalPoint when the trip crosses a ferry, elevator, or portal.
function Svc.FindIslandFerry(pInst, pwx, pwy, tInst, twx, twy, pMap, tMap)
    if not (pInst and tInst and pInst == tInst and pwx and pwy and twx and twy) then return nil end
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local fc = (fac == "Horde") and "H" or "A"
    for i = 1, #ISLAND_FERRIES do
        local f = ISLAND_FERRIES[i]
        if f.faction == "B" or f.faction == fc then
            local pIn = InFerryBox(f, pInst, pwx, pwy, pMap)
            local tIn = InFerryBox(f, tInst, twx, twy, tMap)
            if pIn ~= nil and tIn ~= nil and pIn ~= tIn then
                local a = f.sideTrue or f.island
                local b = f.sideFalse or f.mainland
                if pIn then return f, a, b end
                return f, b, a
            end
        end
    end
    return nil
end

-- Classify an NPC's subName (or name for Auctioneers) into service categories
local function ClassifyNpc(npc, isHorde, playerClassSub)
    local nameLow = (type(npc.name) == "string") and npc.name:lower() or ""
    if nameLow:find("auctioneer", 1, true) then return "auction" end
    local sub = npc.subName
    if type(sub) ~= "string" or sub == "" then return nil end
    local s = sub:lower()

    if s:find("auctioneer", 1, true) then return "auction" end
    if s:find("banker", 1, true) then return "bank" end
    if s:find("innkeeper", 1, true) then return "inn" end

    if s:find("flight master", 1, true)
       or (not isHorde and (s:find("gryphon master", 1, true) or s:find("hippogryph master", 1, true)))
       or (isHorde and (s:find("wind rider master", 1, true) or s:find("bat handler", 1, true))) then
        if nameLow:find("debug", 1, true) or nameLow:find("nyi", 1, true) or nameLow:find("<ph>", 1, true) then
            return nil
        end
        return "flight"
    end

    if playerClassSub and s:find(playerClassSub, 1, true) then return "class" end

    if s:find("blacksmithing trainer", 1, true) or s:find("blacksmithing", 1, true) and s:find("trainer", 1, true) then return "blacksmithing" end
    if s:find("tailoring", 1, true) and s:find("trainer", 1, true) then return "tailoring" end
    if s:find("alchemy", 1, true) and s:find("trainer", 1, true) then return "alchemy" end
    if s:find("enchanting", 1, true) and s:find("trainer", 1, true) then return "enchanting" end
    if s:find("engineering", 1, true) and s:find("trainer", 1, true) then return "engineering" end
    if s:find("leatherworking", 1, true) and s:find("trainer", 1, true) then return "leatherworking" end
    if s:find("mining", 1, true) and s:find("trainer", 1, true) then return "mining" end
    if s:find("herbalism", 1, true) and s:find("trainer", 1, true) then return "herbalism" end
    if s:find("skinning", 1, true) and s:find("trainer", 1, true) then return "skinning" end
    if s:find("first aid", 1, true) and s:find("trainer", 1, true) then return "firstaid" end
    if s:find("cooking", 1, true) and s:find("trainer", 1, true) then return "cooking" end
    if s:find("fishing", 1, true) and s:find("trainer", 1, true) then return "fishing" end

    if s:find("armorer", 1, true) or s:find("weaponsmith", 1, true) or s:find("blacksmith", 1, true)
       or s:find("armor", 1, true) and s:find("merchant", 1, true) then
        return "repair"
    end
    if s:find("general goods", 1, true) or s:find("trade supplies", 1, true)
       or s:find("merchant", 1, true) or s:find("food & drink", 1, true) then
        return "vendor"
    end
    return nil
end

-- Compare real walking ETA vs taking the nearest Flight Master -> destination Flight Master.
-- Returns savedSeconds (integer > 0) when flying genuinely saves time, or nil otherwise.
-- =============================================================================
-- Observed Real Flight Times & Accurate Travel Estimator (SPF TaxiTimes-style)
-- Remembers the exact duration of every flight route you actually fly in
-- WF.db.flightTimes["fromID:toID"], and uses real ~30.5 yd/s gryphon speed +
-- curved-path factor for routes you haven't timed yet.
-- =============================================================================
local activeTaxiFlight = nil -- { fromId = number, startedAt = number }

local DISCOVERED_TAXI_TYPE = {
    CURRENT     = true,
    REACHABLE   = true,
    UNREACHABLE = true,
}

-- Per-character flight path memory keyed by UnitGUID("player") (never mixes alts or factions).
-- Learned automatically on TAXIMAP_OPENED, ERR_NEWTAXIPATH, and taxi landings.
local function GetCharFlightStore()
    if not WF.db then return nil end
    local guid = (UnitGUID and UnitGUID("player")) or nil
    if not guid or guid == "" then return nil end
    WF.db.knownFlights = WF.db.knownFlights or {}
    local store = WF.db.knownFlights[guid]
    if type(store) ~= "table" then
        store = { ids = {}, seenCont = {} }
        WF.db.knownFlights[guid] = store
    end
    if type(store.ids) ~= "table" then store.ids = {} end
    if type(store.seenCont) ~= "table" then store.seenCont = {} end
    return store
end

function Svc.HasSeenContinentFlights(instID)
    if instID == nil then return false end
    local store = GetCharFlightStore()
    return (store and store.seenCont[instID] == true) or false
end

function Svc.IsFlightKnown(npcId, instID)
    if not npcId then return false end
    local store = GetCharFlightStore()
    if not store or (instID ~= nil and not store.seenCont[instID]) then
        return true
    end
    return store.ids[npcId] == true
end

local function ProjectWorldToContinent(instID, wx, wy, contMapID)
    if not (contMapID and instID and wx and wy and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D) then
        return nil, nil
    end
    local ok, _, mPos = pcall(C_Map.GetMapPosFromWorldPos, instID, CreateVector2D(wx, wy), contMapID)
    if ok and mPos and mPos.GetXY then
        return mPos:GetXY()
    end
    return nil, nil
end

-- Convert WoW Forever TaxiFrame coords (nx, ty) to exact continent uiMap coords (cx, cy).
-- Fitted from live WoW Forever TaxiFrame nodes:
--   EK  (1415): 14 nodes, max error 0.20% X, 0.08% Y
--   KAL (1414):  6 nodes, max error 0.04% X, 0.03% Y
local function TaxiPosToContinent(nx, ty, contMapID)
    if not (nx and ty) then return nx, ty end
    if contMapID == 1415 then
        return (nx + 0.2780) / 1.6134, (ty + 0.0764) / 1.0777
    elseif contMapID == 1414 then
        return (nx + 0.2490) / 1.5092, (ty + 0.0136) / 1.0077
    end
    return nx, ty
end

-- Auto-detect live TaxiNodePosition Y polarity using the CURRENT flight node vs real continent Y.
-- (Works cleanly across ANY WoW client version or map polarity.)
local function DetectTaxiYFlip(num, playerCY)
    if not (playerCY and TaxiNodePosition and TaxiNodeGetType) then
        return true
    end
    for i = 1, num do
        if TaxiNodeGetType(i) == "CURRENT" then
            local _, curNY = TaxiNodePosition(i)
            if curNY then
                local errDirect = math.abs(curNY - playerCY)
                local errFlip = math.abs((1 - curNY) - playerCY)
                return (errFlip < errDirect)
            end
            break
        end
    end
    return true
end

local function FindFlightMasterNear(pInst, pwx, pwy, maxYd)
    Svc.EnsureIndex()
    local flights = Svc.byKind["flight"]
    if not (flights and pInst and pwx and pwy) then return nil, math.huge end
    local best, bestD = nil, maxYd or 220
    for i = 1, #flights do
        local f = flights[i]
        if not f.instID then
            f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
        end
        if f.instID == pInst and f.wx and f.wy then
            local d = math.sqrt((f.wx - pwx) ^ 2 + (f.wy - pwy) ^ 2)
            if d < bestD then bestD, best = d, f end
        end
    end
    return best, bestD
end

local function FindFlightByTaxiName(rawName, instID)
    if type(rawName) ~= "string" or rawName == "" then return nil end
    local low = rawName:lower()
    local rpd = _G.RunepathData
    if rpd and type(rpd.taxi) == "table" then
        local bestTaxi, bestDist = nil, 450
        for _, t in pairs(rpd.taxi) do
            if type(t) == "table" and t[2] == instID and type(t[1]) == "string" then
                local tl = t[1]:lower()
                if tl == low or tl:find(low, 1, true) or low:find(tl, 1, true) then
                    local fm, d = FindFlightMasterNear(instID, t[3], t[4], 450)
                    if fm and d < bestDist then
                        bestDist = d
                        bestTaxi = fm
                    end
                end
            end
        end
        if bestTaxi then return bestTaxi end
    end
    return nil
end

local function RecordFlightMasterHere(pInst, pwx, pwy)
    local store = GetCharFlightStore()
    if not (store and pInst and pwx and pwy) then return false end
    local fm = FindFlightMasterNear(pInst, pwx, pwy, 220)
    if fm and fm.id and not store.ids[fm.id] then
        store.ids[fm.id] = true
        return true
    end
    return false
end

local function RecordDiscoveredTaxiNodes()
    local store = GetCharFlightStore()
    if not (store and NumTaxiNodes and TaxiNodeGetType and TaxiNodePosition) then return false end
    local num = NumTaxiNodes() or 0
    if num <= 0 then return false end
    if not (WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then return false end

    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    if not (pInst and pwx and pwy) then return false end
    local contMapID = (pInst == 0 and 1415) or (pInst == 1 and 1414) or nil
    if not contMapID then return false end

    Svc.EnsureIndex()
    local flights = Svc.byKind["flight"]
    if not flights or #flights == 0 then return false end

    -- Project all friendly Flight Masters on this continent once and cache (cx, cy)
    for i = 1, #flights do
        local f = flights[i]
        if not f.instID then
            f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
        end
        if f.instID == pInst and f.wx and f.wy and not (f.cx and f.cy) then
            f.cx, f.cy = ProjectWorldToContinent(pInst, f.wx, f.wy, contMapID)
        end
    end

    local _, playerCY = ProjectWorldToContinent(pInst, pwx, pwy, contMapID)
    local invertTaxiY = DetectTaxiYFlip(num, playerCY)
    local added = false
    local matchedAny = false
    local matchedIDs = {}
    local missedAny = false
    local scanLog = {}
    for i = 1, num do
        local nType = TaxiNodeGetType(i)
        local nName = (TaxiNodeName and TaxiNodeName(i)) or ""
        local nx, ny = TaxiNodePosition(i)
        local ty = (ny and (invertTaxiY and (1 - ny) or ny)) or nil
        if DISCOVERED_TAXI_TYPE[nType] then
            local matched = nil
            local matchHow = "none"
            local cx, cy = TaxiPosToContinent(nx, ty, contMapID)
            local bestD = (contMapID == 1415 or contMapID == 1414) and 0.025 or 0.055
            if nType == "CURRENT" then
                matched = FindFlightMasterNear(pInst, pwx, pwy, 220)
                if matched then matchHow = "cur" end
            end
            if not matched and nName ~= "" then
                matched = FindFlightByTaxiName(nName, pInst)
                if matched then matchHow = "name" end
            end
            if not matched and cx and cy then
                for j = 1, #flights do
                    local f = flights[j]
                    if f.instID == pInst and f.cx and f.cy then
                        local d = math.sqrt((f.cx - cx) ^ 2 + (f.cy - cy) ^ 2)
                        if d < bestD then
                            bestD = d
                            matched = f
                            matchHow = string.format("pos(%.3f)", d)
                        end
                    end
                end
            end
            if WF.Log then
                WF.Log("TAXI", string.format("#%d %s '%s' (%.3f,%.3f)->(%.3f,%.3f) -> %s [%s]",
                    i, tostring(nType), tostring(nName), nx or -1, ty or -1, cx or -1, cy or -1,
                    matched and (tostring(matched.id) .. ":" .. tostring(matched.name)) or "MISS",
                    matchHow))
            end
            scanLog[#scanLog + 1] = {
                i   = i,
                t   = nType,
                n   = nName,
                nx  = nx and math.floor(nx * 1000 + 0.5) / 1000 or nil,
                ny  = ty and math.floor(ty * 1000 + 0.5) / 1000 or nil,
                cx  = cx and math.floor(cx * 1000 + 0.5) / 1000 or nil,
                cy  = cy and math.floor(cy * 1000 + 0.5) / 1000 or nil,
                id  = matched and matched.id or nil,
                how = matchHow,
            }
            if matched and matched.id then
                matchedAny = true
                matchedIDs[matched.id] = true
            else
                missedAny = true
            end
        else
            scanLog[#scanLog + 1] = {
                i  = i,
                t  = tostring(nType),
                n  = nName,
                nx = nx and math.floor(nx * 1000 + 0.5) / 1000 or nil,
                ny = ty and math.floor(ty * 1000 + 0.5) / 1000 or nil,
            }
        end
    end

    if WF.db then
        WF.db._taxiScan = {
            at     = (date and date("%Y-%m-%d %H:%M:%S")) or "",
            cont   = contMapID,
            missed = missedAny,
            nodes  = scanLog,
        }
    end

    -- Replace stale wrong-matched IDs on calibrated continents only when every live node matched cleanly
    if matchedAny then
        local allowPrune = (contMapID == 1415 or contMapID == 1414) and (not missedAny)
        for j = 1, #flights do
            local f = flights[j]
            if f.instID == pInst and f.id then
                local want = matchedIDs[f.id] == true
                local had = store.ids[f.id] == true
                if want and not had then
                    store.ids[f.id] = true
                    added = true
                elseif allowPrune and had and not want then
                    store.ids[f.id] = nil
                    added = true
                end
            end
        end
    end

    -- Reset stale miss cache when new nodes were learned from the live client
    if added and WF.Log then
        WF.Log("TAXI", "Updated knownFlights from live TAXIMAP_OPENED")
    end

    if matchedAny and not store.seenCont[pInst] then
        store.seenCont[pInst] = true
        added = true
    end
    return added
end

local function EstimateHopSeconds(fromFM, toFM, straightDist)
    local ft = WF.db and WF.db.flightTimes
    if ft and fromFM and toFM and fromFM.id and toFM.id then
        local exact = ft[tostring(fromFM.id) .. ":" .. tostring(toFM.id)]
        if type(exact) == "number" and exact >= 5 and exact <= 3600 then
            return exact, true
        end
    end
    -- Smooth curved-spline detour ramp (1.14x <= 1200 yd -> ~1.21x at 2500 yd -> 1.24x cap).
    -- No extra +5s here because EstimateSameContSeconds already adds boarding overhead.
    local detour = 1.14 + math.min(0.10, math.max(0, ((straightDist or 0) - 1200) / 18000))
    return ((straightDist or 0) * detour) / 30.5, false
end

local MIN_FLIGHT_EVAL_YD = 1000

local taxiTimer = CreateFrame("Frame")
taxiTimer:RegisterEvent("PLAYER_CONTROL_LOST")
taxiTimer:RegisterEvent("PLAYER_CONTROL_GAINED")
taxiTimer:RegisterEvent("UI_INFO_MESSAGE")
taxiTimer:SetScript("OnEvent", function(_, event, _, message)
    if not (WF.Nav and WF.Nav.GetPlayerWorldPos) then return end
    if event == "UI_INFO_MESSAGE" then
        if message ~= nil and _G.ERR_NEWTAXIPATH and message == _G.ERR_NEWTAXIPATH then
            local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
            RecordFlightMasterHere(pInst, pwx, pwy)
        end
        return
    end
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
    local now = GetTime and GetTime() or 0
    if event == "PLAYER_CONTROL_LOST" then
        if C_Timer and C_Timer.After then
            C_Timer.After(0.2, function()
                if UnitOnTaxi and UnitOnTaxi("player") and not activeTaxiFlight then
                    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
                    local fm = FindFlightMasterNear(pInst, pwx, pwy, 220)
                    if fm and fm.id then
                        activeTaxiFlight = { fromId = fm.id, startedAt = GetTime and GetTime() or now }
                        RecordFlightMasterHere(pInst, pwx, pwy)
                    end
                end
            end)
        end
    elseif event == "PLAYER_CONTROL_GAINED" and not onTaxi and activeTaxiFlight then
        local elapsed = now - activeTaxiFlight.startedAt
        local fromId = activeTaxiFlight.fromId
        activeTaxiFlight = nil
        local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
        local fm = FindFlightMasterNear(pInst, pwx, pwy, 220)
        if fm and fm.id then
            local store = GetCharFlightStore()
            if store then store.ids[fm.id] = true end
        end
        if elapsed >= 5 and elapsed <= 3600 then
            if fm and fm.id and fm.id ~= fromId and WF.db then
                WF.db.flightTimes = WF.db.flightTimes or {}
                local key = tostring(fromId) .. ":" .. tostring(fm.id)
                local prev = WF.db.flightTimes[key]
                -- Smooth with prior observation if already recorded
                WF.db.flightTimes[key] = (type(prev) == "number")
                    and math.floor((prev * 0.4 + elapsed * 0.6) + 0.5)
                    or  math.floor(elapsed + 0.5)
            end
        end
    end
end)

-- Returns true if Hearthstone (itemID 6948) is ready in bags and bound to a known location
function Svc.GetHearthstoneInfo()
    local getCount = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    if not getCount or (getCount(6948) or 0) <= 0 then return false, nil end
    local getCD = (C_Container and C_Container.GetItemCooldown) or _G.GetItemCooldown
    if getCD then
        local start, dur = getCD(6948)
        if start and start > 0 and dur and dur > 1.5 then
            return false, nil
        end
    end
    local bind = GetBindLocation and GetBindLocation()
    if type(bind) ~= "string" or bind == "" then return false, nil end
    return true, bind
end

-- Known Classic/Forever bind hubs (fallback when player hasn't stood in the inn yet with Runepath)
local KNOWN_BIND_HUBS = {
    ["stormwind"]      = { mapID = 1453, x = 60.5, y = 75.4 },
    ["ventormenta"]    = { mapID = 1453, x = 60.5, y = 75.4 },
    ["ironforge"]      = { mapID = 1455, x = 18.4, y = 51.4 },
    ["forjaz"]         = { mapID = 1455, x = 18.4, y = 51.4 },
    ["darnassus"]      = { mapID = 1457, x = 67.4, y = 15.6 },
    ["orgrimmar"]      = { mapID = 1454, x = 54.0, y = 68.4 },
    ["thunder bluff"]  = { mapID = 1456, x = 45.8, y = 64.4 },
    ["cima del trueno"]= { mapID = 1456, x = 45.8, y = 64.4 },
    ["undercity"]      = { mapID = 1458, x = 67.6, y = 37.8 },
    ["entrañas"]       = { mapID = 1458, x = 67.6, y = 37.8 },
    ["goldshire"]      = { mapID = 1429, x = 43.8, y = 65.8 },
    ["villadorada"]    = { mapID = 1429, x = 43.8, y = 65.8 },
    ["sentinel hill"]  = { mapID = 1436, x = 52.9, y = 53.6 },
    ["lakeshire"]      = { mapID = 1433, x = 26.5, y = 46.8 },
    ["darkshire"]      = { mapID = 1431, x = 73.8, y = 44.4 },
    ["menethil"]       = { mapID = 1437, x = 10.7, y = 60.9 },
    ["southshore"]     = { mapID = 1424, x = 51.2, y = 58.9 },
    ["refuge pointe"]  = { mapID = 1417, x = 45.6, y = 47.6 },
    ["aerie peak"]     = { mapID = 1425, x = 14.1, y = 41.6 },
    ["nethergarde"]    = { mapID = 1419, x = 65.8, y = 24.4 },
    ["booty bay"]      = { mapID = 1434, x = 27.0, y = 77.3 },
    ["bahía del botín"]= { mapID = 1434, x = 27.0, y = 77.3 },
    ["theramore"]      = { mapID = 1445, x = 66.6, y = 45.2 },
    ["gadgetzan"]      = { mapID = 1446, x = 52.5, y = 27.9 },
    ["ratchet"]        = { mapID = 1413, x = 62.0, y = 39.4 },
    ["trinquete"]      = { mapID = 1413, x = 62.0, y = 39.4 },
    ["feathermoon"]    = { mapID = 1444, x = 31.0, y = 43.5 },
    ["nijel's point"]  = { mapID = 1443, x = 66.3, y = 6.6  },
    ["astranaar"]      = { mapID = 1440, x = 37.0, y = 49.2 },
    ["auberdine"]      = { mapID = 1439, x = 37.0, y = 44.1 },
    ["everlook"]       = { mapID = 1452, x = 61.3, y = 38.9 },
    ["vista eterna"]   = { mapID = 1452, x = 61.3, y = 38.9 },
    ["light's hope"]   = { mapID = 1423, x = 75.6, y = 52.4 },
    ["chillwind"]      = { mapID = 1422, x = 42.9, y = 84.4 },
    ["kargath"]        = { mapID = 1418, x = 2.8,  y = 45.8 },
    ["grom'gol"]       = { mapID = 1434, x = 31.5, y = 29.7 },
    ["crossroads"]     = { mapID = 1413, x = 52.0, y = 29.9 },
    ["el cruce"]       = { mapID = 1413, x = 52.0, y = 29.9 },
    ["freewind"]       = { mapID = 1441, x = 46.1, y = 51.5 },
    ["sun rock"]       = { mapID = 1442, x = 47.4, y = 62.1 },
    ["tarren mill"]    = { mapID = 1424, x = 62.7, y = 19.1 },
    ["splintertree"]   = { mapID = 1440, x = 73.9, y = 60.6 },
    ["camp mojache"]   = { mapID = 1444, x = 74.8, y = 45.2 },
    ["shadowprey"]     = { mapID = 1443, x = 24.1, y = 68.2 },
    ["trade district"] = { mapID = 1453, x = 60.5, y = 75.4 },
    ["distrito de mercaderes"] = { mapID = 1453, x = 60.5, y = 75.4 },
    ["the commons"]    = { mapID = 1455, x = 18.4, y = 51.4 },
    ["valley of strength"] = { mapID = 1454, x = 54.0, y = 68.4 },
    ["craftsmen's terrace"] = { mapID = 1457, x = 67.4, y = 15.6 },
    ["farholde"]       = { mapID = 2548, x = 67.5, y = 80.5 },
    ["sunnyglade"]     = { mapID = 2548, x = 48.0, y = 74.5 },
}

local function IsValidZoneMapID(mapID, expectedZoneName)
    if type(mapID) ~= "number" or (WF.IsSecret and WF.IsSecret(mapID)) then return false end
    if WF.Data and WF.Data.EXCLUDED_MAPS and WF.Data.EXCLUDED_MAPS[mapID] then return false end
    local isKnownCity = WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[mapID]
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if not (ok and type(info) == "table" and info.mapType ~= nil) then
            return isKnownCity and true or false -- fail-closed on nil API response
        end
        -- Allow Zone (3) and Micro (4, covers starter/custom Forever sub-zone inns), reject World/Continent/Dungeon
        if info.mapType ~= 3 and info.mapType ~= 4 and not isKnownCity then
            return false
        end
        if type(expectedZoneName) == "string" and expectedZoneName ~= "" and type(info.name) == "string" and info.name ~= "" then
            local zLow = expectedZoneName:lower()
            local mLow = info.name:lower()
            local nameMatches = (mLow == zLow)
            if (not nameMatches) and info.parentMapID then
                local okP, pInfo = pcall(C_Map.GetMapInfo, info.parentMapID)
                if okP and type(pInfo) == "table" and pInfo.mapType == 3 and type(pInfo.name) == "string" and pInfo.name:lower() == zLow then
                    nameMatches = true
                end
            end
            if not nameMatches then
                for key, pt in pairs(KNOWN_BIND_HUBS) do
                    if pt.mapID == mapID and zLow:find(key, 1, true) then
                        nameMatches = true
                        break
                    end
                end
            end
            if not nameMatches then return false end
        end
        return true
    end
    return isKnownCity and true or false
end

-- Stable baseline speed for macro Orchestrator scoring (NEVER polluted by Ghost Wolf / Cheetah / Sprint!).
local function GetBaselineGroundSpeed()
    local pLvl = (UnitLevel and UnitLevel("player")) or 1
    return (pLvl >= 40) and 11.2 or 7.0
end

-- Live ground speed for local Hearthstone / Flight savings right this instant.
local function GetLiveGroundSpeed()
    local speed = (GetUnitSpeed and GetUnitSpeed("player")) or 0
    if WF.IsSecret and WF.IsSecret(speed) then speed = 0 end
    if type(speed) == "number" and speed >= 9.0 then
        return speed
    end
    if IsMounted and IsMounted() then
        return 11.2
    end
    return GetBaselineGroundSpeed()
end

local function SaveCurrentHearthBindPos()
    local bind = GetBindLocation and GetBindLocation()
    if type(bind) ~= "string" or bind == "" or (WF.IsSecret and WF.IsSecret(bind)) then return end
    local sub = (GetSubZoneText and GetSubZoneText()) or ""
    local zone = (GetZoneText and GetZoneText()) or ""
    if WF.IsSecret and WF.IsSecret(sub) then sub = "" end
    if WF.IsSecret and WF.IsSecret(zone) then zone = "" end
    local bLow = bind:lower()
    local matchesNow = (sub ~= "" and sub:lower() == bLow) or (zone ~= "" and zone:lower() == bLow)
    if not matchesNow then return end
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not IsValidZoneMapID(mapID, zone) then return end
    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
    if not pos then return end
    local px, py = pos:GetXY()
    if (WF.IsSecret and (WF.IsSecret(px) or WF.IsSecret(py))) then return end
    if px and py and px > 0 and px < 1 and py > 0 and py < 1 and WF.char then
        WF.char.hearthBind = {
            name  = bind,
            mapID = mapID,
            x     = math.floor(px * 1000 + 0.5) / 10,
            y     = math.floor(py * 1000 + 0.5) / 10,
        }
    end
end

local hsBindEv = CreateFrame("Frame")
hsBindEv:RegisterEvent("HEARTHSTONE_BOUND")
hsBindEv:RegisterEvent("ZONE_CHANGED")
hsBindEv:RegisterEvent("PLAYER_ENTERING_WORLD")
hsBindEv:SetScript("OnEvent", function(_, event)
    local delay = (event == "HEARTHSTONE_BOUND") and 0.4 or 0.5
    if C_Timer and C_Timer.After then
        C_Timer.After(delay, SaveCurrentHearthBindPos)
    else
        SaveCurrentHearthBindPos()
    end
end)

local function ResolveBindCoords(bind)
    if type(bind) ~= "string" or bind == "" then return nil end
    local bLow = bind:lower()

    -- 1. Exact saved location on this character (covers every WoW Forever custom inn!)
    --    Auto-heal any corrupted continent/non-zone mapID (e.g. Kalimdor 1414 saved as Stormwind).
    local saved = WF.char and WF.char.hearthBind
    if saved then
        local badHub = false
        for key, pt in pairs(KNOWN_BIND_HUBS) do
            if bLow:find(key, 1, true) and pt.mapID ~= saved.mapID then
                badHub = true
                break
            end
        end
        if badHub or not IsValidZoneMapID(saved.mapID) then
            WF.char.hearthBind = nil
        elseif saved.name and saved.name:lower() == bLow and saved.mapID and saved.x and saved.y then
            return saved.mapID, saved.x, saved.y
        end
    end

    -- 2. Built-in Classic/Forever hubs
    for key, pt in pairs(KNOWN_BIND_HUBS) do
        if bLow:find(key, 1, true) then
            return pt.mapID, pt.x, pt.y
        end
    end

    -- 3. Fallback: match bind string against zone map names of indexed innkeepers
    if Svc.indexReady and Svc.byKind and Svc.byKind["inn"] and WF.Data and WF.Data.GetMapName then
        local inns = Svc.byKind["inn"]
        for i = 1, #inns do
            local inn = inns[i]
            local mName = WF.Data.GetMapName(inn.mapID)
            if type(mName) == "string" and mName ~= "" and bLow:find(mName:lower(), 1, true) then
                return inn.mapID, inn.x, inn.y
            end
        end
    end
    return nil
end

-- Returns { bind, savedSec, savedYd, crossCont, mapID } when Hearthstone genuinely beats walking AND flying
function Svc.EvaluateHearthstoneSavings(targetMapID, targetX, targetY, walkDistYd, flightSavedSec)
    if not (targetMapID and targetX and targetY) then return nil end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return nil end
    if UnitOnTaxi and UnitOnTaxi("player") then return nil end
    local ready, bind = Svc.GetHearthstoneInfo()
    if not ready or not bind then return nil end

    -- Never suggest Hearthstone if already inside the bound subzone/zone/city
    local sub = (GetSubZoneText and GetSubZoneText()) or ""
    local zone = (GetZoneText and GetZoneText()) or ""
    if WF.IsSecret and WF.IsSecret(sub) then sub = "" end
    if WF.IsSecret and WF.IsSecret(zone) then zone = "" end
    local bLow = bind:lower()
    if (sub ~= "" and sub:lower() == bLow) or (zone ~= "" and zone:lower() == bLow) then
        return nil
    end

    if not (WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then return nil end
    local bMap, bx, by = ResolveBindCoords(bind)
    if not (bMap and bx and by) then return nil end

    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    local tInst, twx, twy = WF.Nav.MapToWorld(targetMapID, targetX, targetY)
    local bInst, bwx, bwy = WF.Nav.MapToWorld(bMap, bx, by)
    if not (pInst and pwx and pwy and tInst and twx and twy and bInst and bwx and bwy) then return nil end

    -- Cross-continent win: Hearthstone lands on the target's continent and skips the boat/zeppelin!
    if pInst ~= tInst and bInst == tInst then
        local bToT = math.sqrt((twx - bwx) ^ 2 + (twy - bwy) ^ 2)
        if bToT <= 2500 then
            return {
                bind      = bind,
                savedSec  = 240,
                savedYd   = math.floor(bToT + 0.5),
                crossCont = true,
                mapID     = bMap,
            }
        end
        return nil
    end

    if pInst ~= tInst or bInst ~= tInst then return nil end

    local playerToBind = math.sqrt((bwx - pwx) ^ 2 + (bwy - pwy) ^ 2)
    if playerToBind < 450 then return nil end -- already right next to home inn

    local straightDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
    local effWalkDist = math.max(walkDistYd or 0, straightDist * 1.18)
    local bindToTarget = math.sqrt((twx - bwx) ^ 2 + (twy - bwy) ^ 2) * 1.12

    if (effWalkDist - bindToTarget) < 550 then return nil end

    local groundSpeed = GetLiveGroundSpeed()

    local walkSec = effWalkDist / groundSpeed
    local bestAltSec = walkSec
    if flightSavedSec and flightSavedSec > 0 then
        bestAltSec = math.min(bestAltSec, math.max(15, walkSec - flightSavedSec))
    end
    local hsSec = 10 + (bindToTarget / groundSpeed)
    local savedSec = math.floor(bestAltSec - hsSec + 0.5)
    if savedSec < 45 then return nil end

    return {
        bind      = bind,
        savedSec  = savedSec,
        savedYd   = math.floor((effWalkDist - bindToTarget) + 0.5),
        crossCont = false,
        mapID     = bMap,
    }
end

local function EnsureFlightCoords(flights)
    if not (flights and WF.Nav and WF.Nav.MapToWorld) then return end
    for i = 1, #flights do
        local f = flights[i]
        if not f.instID then
            f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
        end
    end
end

-- Single-source Flight Master pair selector shared by EvaluateFlightSavings, EstimateSameContSeconds,
-- ApplyNextJourneyStage, and ShouldRepickFlightMaster (zero split-brain!).
-- Minimizes TOTAL travel time (walk to startFM + flight hop + walk from endFM) rather than greedily
-- picking the closest startFM (which could sit backwards across a ferry, e.g. Feathermoon!).
local function FindBestFlightPair(inst, x1, y1, x2, y2, flights, store, groundSpeed, pMap, _)
    if not (flights and #flights >= 2) then return nil, math.huge, nil, math.huge, true end
    local gs = (groundSpeed and groundSpeed > 1) and groundSpeed or GetBaselineGroundSpeed()
    local filterKnown = (store and store.seenCont and store.seenCont[inst] == true) or false
    local starts, ends = {}, {}
    local bestAnyStart, bestAnyStartD = nil, math.huge
    local bestEndD = math.huge

    -- Check if a departure FM sits across a ferry, elevator, or portal from the player (even when
    -- origin and destination share the same side, e.g. Feralas mainland -> Tanaris via Feathermoon FM!).
    -- Compute the REAL dock-to-dock walk distance + crossing wait (never double-count ocean distance + 200s!).
    local function StartLegCost(fm, directDist)
        if Svc.FindIslandFerry then
            local cross, dep, arr = Svc.FindIslandFerry(inst, x1, y1, fm.instID or inst, fm.wx, fm.wy, pMap, fm.mapID)
            if cross and dep and arr and dep.wx and dep.wy and arr.wx and arr.wy then
                local dDep = math.sqrt((dep.wx - x1) ^ 2 + (dep.wy - y1) ^ 2)
                local dArr = math.sqrt((fm.wx - arr.wx) ^ 2 + (fm.wy - arr.wy) ^ 2)
                local wait = (cross.kind == "portal") and 10
                    or ((cross.kind == "elevator") and 25 or 95)
                return dDep + dArr, wait
            elseif cross then
                if cross.kind == "portal" then return directDist, 20 end
                if cross.kind == "elevator" then return directDist, 60 end
                return directDist, 200
            end
        end
        return directDist, 0
    end

    for i = 1, #flights do
        local f = flights[i]
        if f.instID == inst and f.wx and f.wy then
            local known = (not filterKnown) or (f.id and store.ids[f.id])
            local ds = math.sqrt((f.wx - x1) ^ 2 + (f.wy - y1) ^ 2)
            if ds < bestAnyStartD then bestAnyStartD, bestAnyStart = ds, f end
            if known then
                local de = math.sqrt((f.wx - x2) ^ 2 + (f.wy - y2) ^ 2)
                if de < bestEndD then bestEndD = de end
                local effD, pen = StartLegCost(f, ds)
                starts[#starts + 1] = { f = f, d = effD, pen = pen }
                ends[#ends + 1] = { f = f, d = de }
            end
        end
    end
    -- Allow an undiscovered departure FM when standing within <= 300 yd of it (beats trekking back!)
    if bestAnyStart and bestAnyStartD <= 300 then
        local dup = false
        for i = 1, #starts do if starts[i].f == bestAnyStart then dup = true; break end end
        if not dup then
            local effD, pen = StartLegCost(bestAnyStart, bestAnyStartD)
            starts[#starts + 1] = { f = bestAnyStart, d = effD, pen = pen }
        end
    end

    -- Keep top 6 closest starts and top 6 closest ends for O(1) exact total-time comparison
    table.sort(starts, function(a, b) return (a.d + a.pen * gs) < (b.d + b.pen * gs) end)
    table.sort(ends, function(a, b) return a.d < b.d end)
    local nS = math.min(6, #starts)
    local nE = math.min(6, #ends)
    local bestStart, bestStartD, bestEnd, bestEndD2, bestTotal, bestPen = nil, math.huge, nil, math.huge, math.huge, 0
    for i = 1, nS do
        local s = starts[i]
        for j = 1, nE do
            local e = ends[j]
            if s.f ~= e.f then
                local fDist = math.sqrt((e.f.wx - s.f.wx) ^ 2 + (e.f.wy - s.f.wy) ^ 2)
                local hop = EstimateHopSeconds(s.f, e.f, fDist)
                local tot = (s.d / gs) + s.pen + 6 + hop + (e.d / gs)
                if tot < bestTotal then
                    bestTotal = tot
                    bestStart, bestStartD, bestPen = s.f, s.d, s.pen
                    bestEnd, bestEndD2 = e.f, e.d
                end
            end
        end
    end
    local hasNearFP = (not filterKnown) or (bestEndD <= 1400)
    return bestStart, bestStartD, bestEnd, bestEndD2, hasNearFP, bestPen
end

local function EstimateMacroWalkDist(inst, x1, y1, x2, y2, straightDist)
    local fallback = straightDist * 1.18
    if straightDist < 1200 or not (WF.MacroGraph and WF.MacroGraph.FindMacroRoute) then
        return fallback
    end
    local TILE, ORIG = 533.3333333333334, 32.0 * 533.3333333333334
    local ax1, ay1 = math.floor((ORIG - y1) / TILE), math.floor((ORIG - x1) / TILE)
    local ax2, ay2 = math.floor((ORIG - y2) / TILE), math.floor((ORIG - x2) / TILE)
    if ax1 < 0 or ax1 > 63 or ay1 < 0 or ay1 > 63 or ax2 < 0 or ax2 > 63 or ay2 < 0 or ay2 > 63 then
        return fallback
    end
    local _, mDist = WF.MacroGraph.FindMacroRoute(inst, ay1 * 64 + ax1, x1, y1, nil, ay2 * 64 + ax2, x2, y2, nil)
    if mDist and mDist > straightDist then
        return mDist
    end
    return fallback
end

function Svc.EvaluateFlightSavings(walkDistYd, targetMapID, targetX, targetY, allowSync)
    if not (walkDistYd and walkDistYd >= MIN_FLIGHT_EVAL_YD and targetMapID and targetX and targetY) then return nil end
    if not (WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then return nil end
    Svc.EnsureIndex(allowSync == true)
    local flights = Svc.byKind["flight"]
    if not flights or #flights < 2 then return nil end
    EnsureFlightCoords(flights)

    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    local tInst, twx, twy = WF.Nav.MapToWorld(targetMapID, targetX, targetY)
    if not (pInst and pwx and pwy and tInst and twx and twy and pInst == tInst) then return nil end

    local groundSpeed = GetLiveGroundSpeed()
    local store = GetCharFlightStore()
    local pMapNow = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
    local bestStart, bestStartD, bestEnd, bestEndD, _, bestPen = FindBestFlightPair(pInst, pwx, pwy, twx, twy, flights, store, groundSpeed, pMapNow, targetMapID)
    if not (bestStart and bestEnd and bestStart ~= bestEnd) then return nil end

    local straightDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
    -- Only apply the 65% walk-ratio guard on short/medium trips; on long trips (>= 2200 yd) rely on real time savings!
    if straightDist > 0 and straightDist < 2200 and (bestStartD + bestEndD) >= (straightDist * 0.65) then
        return nil
    end

    local flightDist = math.sqrt((bestEnd.wx - bestStart.wx) ^ 2 + (bestEnd.wy - bestStart.wy) ^ 2)
    local hopSec = EstimateHopSeconds(bestStart, bestEnd, flightDist)

    local effWalkDist = math.max(walkDistYd, EstimateMacroWalkDist(pInst, pwx, pwy, twx, twy, straightDist))
    local walkSec = effWalkDist / groundSpeed
    local flySec  = (bestStartD / groundSpeed) + (bestPen or 0) + 6 + hopSec + (bestEndD / groundSpeed)
    local saved   = math.floor(walkSec - flySec + 0.5)
    local minSaved = (straightDist >= 2200) and 15 or 30
    if saved >= minSaved then
        return saved, bestEnd, bestStart
    end
    return nil
end

local function EstimateSameContSeconds(inst, x1, y1, x2, y2, groundSpeed, flights, store)
    local straightDist = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
    local walkSec = EstimateMacroWalkDist(inst, x1, y1, x2, y2, straightDist) / groundSpeed
    if not flights or #flights < 2 then
        return walkSec, false, true
    end

    local bestStart, bestStartD, bestEnd, bestEndD, hasNearFP, bestPen = FindBestFlightPair(inst, x1, y1, x2, y2, flights, store, groundSpeed)
    if straightDist < MIN_FLIGHT_EVAL_YD then
        return walkSec, false, hasNearFP
    end
    if straightDist > 0 and straightDist < 2200 and (bestStartD + bestEndD) >= (straightDist * 0.65) then
        return walkSec, false, hasNearFP
    end
    if bestStart and bestEnd and bestStart ~= bestEnd then
        local flightDist = math.sqrt((bestEnd.wx - bestStart.wx) ^ 2 + (bestEnd.wy - bestStart.wy) ^ 2)
        local hopSec = EstimateHopSeconds(bestStart, bestEnd, flightDist)
        local flySec = (bestStartD / groundSpeed) + (bestPen or 0) + 6 + hopSec + (bestEndD / groundSpeed)
        if flySec < walkSec then
            return flySec, true, hasNearFP
        end
    end
    return walkSec, false, hasNearFP
end

-- Real network-aware travel time estimator (walk vs known Flight Masters + optimal Boat/Zeppelin leg).
-- Returns: totalSeconds, mode ("same"|"cross"), info { usedFlight, hasNearFP, portKind, portName }
function Svc.EstimateTravelSeconds(fromInst, fromWX, fromWY, toInst, toWX, toWY)
    if not (fromInst and fromWX and fromWY and toInst and toWX and toWY) then
        return nil, nil, nil
    end
    if not (WF.Nav and WF.Nav.MapToWorld) then
        return nil, nil, nil
    end
    Svc.EnsureIndex()
    local flights = Svc.byKind["flight"]
    if flights then EnsureFlightCoords(flights) end
    local store = GetCharFlightStore()
    local groundSpeed = GetBaselineGroundSpeed()

    if fromInst == toInst then
        local sec, usedFlight, hasNearFP = EstimateSameContSeconds(fromInst, fromWX, fromWY, toWX, toWY, groundSpeed, flights, store)
        return sec, "same", { usedFlight = usedFlight, hasNearFP = hasNearFP }
    end

    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local pFacCode = (fac == "Horde") and "H" or "A"
    local bestSec, bestInfo = nil, nil

    for i = 1, #TRANSIT_PORTS do
        local port = TRANSIT_PORTS[i]
        if port.fromInst == fromInst and port.toInst == toInst and (port.faction == "B" or port.faction == pFacCode) then
            local sInst, swx, swy = WF.Nav.MapToWorld(port.mapID, port.x, port.y)
            if sInst == fromInst and swx and swy then
                local leg1Sec, leg1Fly = EstimateSameContSeconds(fromInst, fromWX, fromWY, swx, swy, groundSpeed, flights, store)
                local waitRide = port.waitRide or ((port.kind == "zeppelin") and 195 or 220)

                local function CheckDest(dm, dx, dy)
                    local dInst, dwx, dwy = WF.Nav.MapToWorld(dm, dx, dy)
                    if dInst == toInst and dwx and dwy then
                        local leg2Sec, leg2Fly, destHasFP = EstimateSameContSeconds(toInst, dwx, dwy, toWX, toWY, groundSpeed, flights, store)
                        local total = leg1Sec + waitRide + leg2Sec
                        if (not bestSec) or total < bestSec then
                            bestSec = total
                            bestInfo = {
                                usedFlight = (leg1Fly or leg2Fly),
                                hasNearFP  = destHasFP,
                                portKind   = port.kind,
                                portName   = port.name,
                            }
                        end
                    end
                end

                if port.destMapID and port.destX and port.destY then
                    CheckDest(port.destMapID, port.destX, port.destY)
                end
                if port.altDests then
                    for j = 1, #port.altDests do
                        local ad = port.altDests[j]
                        CheckDest(ad.mapID, ad.x, ad.y)
                    end
                end
            end
        end
    end

    if bestSec then
        return bestSec, "cross", bestInfo
    end
    return nil, nil, nil
end

local svcIdxBuilding = false

local function FinalizeServiceIndex(isHorde)
    if Svc.indexReady then
        svcIdxBuilding = false
        return
    end
    local pFacCode = isHorde and "H" or "A"
    local ahList = Svc.byKind["auction"]
    if not ahList then ahList = {}; Svc.byKind["auction"] = ahList end
    local seenAh = {}
    for _, e in ipairs(ahList) do seenAh[e.id] = true end
    for _, ah in ipairs(AUCTION_HOUSES) do
        if (ah.faction == "B" or ah.faction == pFacCode) and not seenAh[ah.id] then
            local locName = (WF.Data.GetLocalizedNPCName and WF.Data.GetLocalizedNPCName(ah.id, ah.name)) or ah.name
            ahList[#ahList + 1] = {
                id      = ah.id,
                name    = locName,
                subName = "Auctioneer",
                mapID   = ah.mapID,
                x       = ah.x,
                y       = ah.y,
            }
        end
    end
    svcIdxBuilding = false
    Svc.indexReady = true
    if WF.PerfMark then WF.PerfMark("SVC_INDEX_DONE") end
    if Svc.journey and Svc.journey.stage == "pending" and C_Timer and C_Timer.After then
        C_Timer.After(0.05, function()
            if Svc.journey and Svc.journey.stage == "pending" then
                ApplyNextJourneyStage()
                if WF.GuideFrame then WF.GuideFrame.Refresh() end
            end
        end)
    end
end

-- Known town flight masters whose true zone boundary sits closer to a map edge
-- than a neighboring zone's overlapping projection in npc.spawns.
local SERVICE_HOME_MAP = {
    [2389]  = 1424, -- Zarise (Tarren Mill, Hillsbrad Foothills)
    [2861]  = 1418, -- Gorrik (Kargath, Badlands)
    [12596] = 1422, -- Bibilfaz Featherwhistle (Chillwind Camp, Western Plaguelands)
}

local function PickCanonicalServiceSpawn(npc)
    local spawns = npc.spawns
    local ov = SERVICE_HOME_MAP[npc.id]
    if ov and not WF.Data.EXCLUDED_MAPS[ov] then
        local c = spawns[ov]
        if type(c) == "table" and #c >= 2 then
            return ov, c
        end
    end
    local bestMap, bestCoords, bestEdge
    for mapID, coords in pairs(spawns) do
        if not WF.Data.EXCLUDED_MAPS[mapID] and type(coords) == "table" and #coords >= 2 then
            local x, y = coords[1], coords[2]
            local edge = math.min(x, 100 - x, y, 100 - y)
            if not bestEdge or edge > bestEdge or (edge == bestEdge and mapID < bestMap) then
                bestEdge, bestMap, bestCoords = edge, mapID, coords
            end
        end
    end
    return bestMap, bestCoords
end

local function ClassifyAndAddServiceNpc(npc, isHorde, classSub)
    if npc and IsFriendlyNpc(npc, isHorde) and type(npc.spawns) == "table" then
        local kind = ClassifyNpc(npc, isHorde, classSub)
        if kind then
            local mapID, coords = PickCanonicalServiceSpawn(npc)
            if mapID and coords then
                local list = Svc.byKind[kind]
                if not list then list = {}; Svc.byKind[kind] = list end
                list[#list + 1] = {
                    id      = npc.id,
                    name    = npc.name,
                    subName = npc.subName,
                    mapID   = mapID,
                    x       = coords[1],
                    y       = coords[2],
                }
            end
        end
    end
end

function Svc.EnsureIndexAsync()
    if Svc.indexReady or svcIdxBuilding then return end
    if not WF.Data.IsAvailable() then return end
    local ids = (WF.Data.GetAllNpcIDs and WF.Data.GetAllNpcIDs()) or {}
    if #ids == 0 then return end
    svcIdxBuilding = true
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local isHorde = (fac == "Horde")
    local _, pClass = UnitClass("player")
    local classSub = pClass and CLASS_TRAINER_SUB[pClass] or nil
    local cursor = 1
    local total = #ids
    local SLICE_MS = 4.5
    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(self)
        if Svc.indexReady then
            self:SetScript("OnUpdate", nil)
            svcIdxBuilding = false
            return
        end
        local t0 = (debugprofilestop and debugprofilestop()) or 0
        while cursor <= total do
            ClassifyAndAddServiceNpc(WF.Data.GetNPC(ids[cursor]), isHorde, classSub)
            cursor = cursor + 1
            if debugprofilestop and (cursor % 60 == 0) and (debugprofilestop() - t0) >= SLICE_MS then
                break
            end
        end
        if cursor > total then
            self:SetScript("OnUpdate", nil)
            FinalizeServiceIndex(isHorde)
        end
    end)
end

function Svc.EnsureIndex(allowSync)
    if Svc.indexReady then return end
    if not WF.Data.IsAvailable() then return end
    -- Background callers (ROUTE_UPDATED / login) must NEVER block the main thread scanning 15,369 NPCs!
    if allowSync ~= true then
        Svc.EnsureIndexAsync()
        return
    end
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local isHorde = (fac == "Horde")
    local _, pClass = UnitClass("player")
    local classSub = pClass and CLASS_TRAINER_SUB[pClass] or nil
    local ids = (WF.Data.GetAllNpcIDs and WF.Data.GetAllNpcIDs()) or {}
    for i = 1, #ids do
        ClassifyAndAddServiceNpc(WF.Data.GetNPC(ids[i]), isHorde, classSub)
    end
    FinalizeServiceIndex(isHorde)
end

-- Find nearest service NPC of `kind` (prefers current continent, falls back to any continent!)
function Svc.FindNearest(kind)
    Svc.EnsureIndex(true)
    local list = Svc.byKind[kind]
    if not list or #list == 0 then return nil end

    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    local bestSame, bestSameDist = nil, 1e12
    local bestAny, bestAnyDist   = nil, 1e12

    for _, entry in ipairs(list) do
        local inst, wx, wy = WF.Nav.MapToWorld(entry.mapID, entry.x, entry.y)
        if inst and wx and wy then
            if not pInst or inst == pInst then
                local d = pwx and math.sqrt((wx - pwx) ^ 2 + (wy - pwy) ^ 2) or 99999
                if d < bestSameDist then
                    bestSameDist = d
                    bestSame = entry
                end
            else
                -- Cross-continent fallback (prefer capital cities over remote neutral hubs)
                local d = 50000
                if d < bestAnyDist then
                    bestAnyDist = d
                    bestAny = entry
                end
            end
        end
    end
    if bestSame then
        return bestSame, bestSameDist, false
    end
    if bestAny then
        return bestAny, bestAnyDist, true
    end
    return nil
end

-- Active multi-stage travel journey (Flight Master -> Boat/Zeppelin -> Final Destination)
Svc.journey = nil

local function FindNearestTransitPort(fromInst, toInst, destWX, destWY)
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local pFacCode = (fac == "Horde") and "H" or "A"
    local _, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    Svc.EnsureIndex()
    local flights = Svc.byKind["flight"]
    if flights then EnsureFlightCoords(flights) end
    local store = GetCharFlightStore()
    local groundSpeed = GetBaselineGroundSpeed()

    local best, bestScore, bestStartDist = nil, 1e12, 99999
    for _, port in ipairs(TRANSIT_PORTS) do
        if port.fromInst == fromInst and port.toInst == toInst and (port.faction == "B" or port.faction == pFacCode) then
            local inst, wx, wy = WF.Nav.MapToWorld(port.mapID, port.x, port.y)
            if inst == fromInst and wx and wy then
                local dStart = (pwx and pwy) and math.sqrt((wx - pwx) ^ 2 + (wy - pwy) ^ 2) or 99999
                local leg1Sec = (pwx and pwy) and EstimateSameContSeconds(fromInst, pwx, pwy, wx, wy, groundSpeed, flights, store) or (dStart / groundSpeed)
                local waitRide = port.waitRide or ((port.kind == "zeppelin") and 195 or 220)

                local function CheckArrival(dm, dx, dy)
                    local total = leg1Sec + waitRide
                    if destWX and destWY and dm and dx and dy then
                        local dInst, dwx, dwy = WF.Nav.MapToWorld(dm, dx, dy)
                        if dInst == toInst and dwx and dwy then
                            local leg2Sec = EstimateSameContSeconds(toInst, dwx, dwy, destWX, destWY, groundSpeed, flights, store)
                            total = total + leg2Sec
                        end
                    end
                    if total < bestScore then
                        bestScore = total
                        bestStartDist = dStart
                        best = port
                    end
                end

                if port.destMapID and port.destX and port.destY then
                    CheckArrival(port.destMapID, port.destX, port.destY)
                end
                if port.altDests then
                    for j = 1, #port.altDests do
                        local ad = port.altDests[j]
                        CheckArrival(ad.mapID, ad.x, ad.y)
                    end
                end
            end
        end
    end
    return best, bestStartDist
end

ApplyNextJourneyStage = function()
    local j = Svc.journey
    if not (j and j.finalStep) then return end
    local fin = j.finalStep
    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    local tInst, twx, twy = WF.Nav.MapToWorld(fin.mapID, fin.x, fin.y)
    local curMapNow = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil

    -- Cold-start guard: on fresh game login / reload, player world pos OR async flight-master index
    -- may still be warming up for ~0.5-1.5s. Defer stage selection instead of routing on foot with
    -- zero flight masters (which bypassed Stormwind Harbor/Menethil flights and walked 6,400 yd!).
    Svc.EnsureIndex()
    local needFlights = (pInst and tInst and pInst ~= tInst)
        or (pInst and tInst and pInst == tInst and pwx and pwy and twx and twy
            and ((twx - pwx) ^ 2 + (twy - pwy) ^ 2) >= (MIN_FLIGHT_EVAL_YD * MIN_FLIGHT_EVAL_YD))
    if not (pInst and pwx and pwy and tInst and twx and twy and curMapNow) or (needFlights and not Svc.indexReady) then
        local tries = (j.pendingTries or 0) + 1
        j.pendingTries = tries
        if tries <= 20 then
            j.stage = "pending"
            if C_Timer and C_Timer.After then
                local refJ = j
                C_Timer.After(0.45, function()
                    if Svc.journey == refJ and refJ.stage == "pending" then
                        ApplyNextJourneyStage()
                        if WF.GuideFrame then WF.GuideFrame.Refresh() end
                    end
                end)
            end
            return
        end
    end
    j.pendingTries = nil

    local function RouteViaFerry(ferry, dep, arr, destLabel)
        local fKind = ferry.kind or "boat"
        local arrName = WF.L(arr.en, arr.es)
        local shortLbl = (fKind == "elevator") and WF.L("Elevator", "Ascensor")
            or (fKind == "portal") and WF.L("Portal", "Portal")
            or WF.L("Ferry", "Ferry")
        local noteFmt = (fKind == "elevator")
            and WF.L("Take the elevator to %s, then continue to %s", "Toma el ascensor a %s y luego sigue hacia %s")
            or (fKind == "portal")
            and WF.L("Enter the portal to %s, then continue to %s", "Entra al portal hacia %s y luego sigue hacia %s")
            or WF.L("Take the ferry to %s, then continue to %s", "Toma el ferry a %s y luego sigue hacia %s")
        WF.Nav.SetManualTarget({
            kind    = "service",
            service = fKind,
            title   = shortLbl .. " -> " .. arrName,
            npcName = WF.L(ferry.en, ferry.es) .. " (" .. WF.L(dep.en, dep.es) .. ")",
            mapID   = dep.mapID,
            x       = dep.x,
            y       = dep.y,
            note    = string.format(noteFmt, arrName, destLabel),
        })
        j.stage = "ferry"
        j.ferry = { f = ferry, dep = dep, arr = arr, startIn = InFerryBox(ferry, pInst, pwx, pwy, curMapNow) }
        if WF.Log then WF.Log("TRAVEL", "stage:" .. fKind .. " " .. ferry.key .. " -> " .. tostring(arr.en)) end
    end

    -- 1. Cross-continent: route to nearest Boat / Zeppelin (via Flight Master first if far!)
    if pInst and tInst and pInst ~= tInst then
        local port, portDist = FindNearestTransitPort(pInst, tInst, twx, twy)
        if port then
            local saved, fmStart = nil, nil
            if portDist and portDist >= MIN_FLIGHT_EVAL_YD then
                local _
                saved, _, fmStart = Svc.EvaluateFlightSavings(portDist, port.mapID, port.x, port.y)
            end
            if saved and not j.usedFlightToPort then
                local fm = fmStart or Svc.FindNearest("flight")
                if fm then
                    if (not fm.wx or not fm.wy) and WF.Nav.MapToWorld then
                        local fi, fx, fy = WF.Nav.MapToWorld(fm.mapID, fm.x, fm.y)
                        if fi == pInst then fm.wx, fm.wy = fx, fy end
                    end
                    if Svc.FindIslandFerry and fm.wx and fm.wy then
                        local f2, d2, a2 = Svc.FindIslandFerry(pInst, pwx, pwy, fm.instID or pInst, fm.wx, fm.wy, curMapNow, fm.mapID)
                        if f2 then
                            RouteViaFerry(f2, d2, a2, fm.name or WF.Data.GetMapName(fm.mapID))
                            return
                        end
                    end
                    local portZone = WF.Data.GetMapName(port.mapID)
                    WF.Nav.SetManualTarget({
                        kind    = "service",
                        service = "flight",
                        title   = WF.L("Flight", "Vuelo") .. " -> " .. portZone,
                        npcName = fm.name,
                        npcId   = fm.id,
                        mapID   = fm.mapID,
                        x       = fm.x,
                        y       = fm.y,
                        note    = string.format(WF.L("Fly to %s, then take %s", "Vuela a %s y toma %s"), portZone, port.name),
                    })
                    j.stage = "flight_to_port"
                    j.port = port
                    return
                end
            end
            if Svc.FindIslandFerry and WF.Nav.MapToWorld then
                local ptInst, ptwx, ptwy = WF.Nav.MapToWorld(port.mapID, port.x, port.y)
                if ptInst == pInst and ptwx and ptwy then
                    local f2, d2, a2 = Svc.FindIslandFerry(pInst, pwx, pwy, ptInst, ptwx, ptwy, curMapNow, port.mapID)
                    if f2 then
                        RouteViaFerry(f2, d2, a2, port.name or WF.Data.GetMapName(port.mapID))
                        return
                    end
                end
            end
            WF.Nav.SetManualTarget({
                kind    = "service",
                service = port.kind,
                title   = (port.kind == "zeppelin" and WF.L("Zeppelin", "Zepelín") or WF.L("Boat", "Barco")) .. " -> " .. WF.Data.GetMapName(fin.mapID),
                npcName = port.name,
                mapID   = port.mapID,
                x       = port.x,
                y       = port.y,
                note    = port.name,
            })
            j.stage = "port"
            j.port = port
            return
        end
    end

    -- 2. Same continent but far away (and NOT already inside the destination zone!):
    --    route to nearest Flight Master first if flying saves time!
    local sameZoneAlready = (curMapNow and fin.mapID and curMapNow == fin.mapID) and true or false
    if not sameZoneAlready and pInst and tInst and pInst == tInst and pwx and pwy and twx and twy and not j.usedFlightSameCont and fin.service ~= "flight" then
        local dist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        local saved, fmDest, fmStart = Svc.EvaluateFlightSavings(dist, fin.mapID, fin.x, fin.y, true)
        if saved then
            local fm = fmStart or Svc.FindNearest("flight")
            if fm and (not fm.wx or not fm.wy) and WF.Nav.MapToWorld then
                local fi, fx, fy = WF.Nav.MapToWorld(fm.mapID, fm.x, fm.y)
                if fi == pInst then fm.wx, fm.wy = fx, fy end
            end
            local fmDist = (fm and fm.wx and fm.wy) and math.sqrt((fm.wx - pwx) ^ 2 + (fm.wy - pwy) ^ 2) or 9999
            if WF.Log then WF.Log("TRAVEL", string.format("stage:flight fm=%s fmDist=%s destFM=%s dist=%.0f saved=%s", tostring(fm and fm.name), tostring(fmDist and math.floor(fmDist)), tostring(fmDest and fmDest.name), dist, tostring(saved))) end
            if fm and (fmDist or 9999) < dist * 0.72 then
                -- If the chosen departure FM sits across a ferry/elevator/portal (e.g. Feathermoon island FM
                -- while standing on the Feralas mainland), ALWAYS route via the boarding point FIRST!
                if Svc.FindIslandFerry and fm.wx and fm.wy then
                    local f2, d2, a2 = Svc.FindIslandFerry(pInst, pwx, pwy, fm.instID or pInst, fm.wx, fm.wy, curMapNow, fm.mapID)
                    if f2 then
                        RouteViaFerry(f2, d2, a2, fm.name or WF.Data.GetMapName(fm.mapID))
                        return
                    end
                end
                local fmZone = (fmDest and fmDest.mapID and WF.Data.GetMapName(fmDest.mapID)) or WF.Data.GetMapName(fin.mapID)
                local targetZone = (fin.mapID and WF.Data.GetMapName(fin.mapID)) or nil
                local viaDifferentZone = (targetZone and targetZone ~= "" and fmZone and fmZone ~= targetZone)
                local titleZone = viaDifferentZone and (fmZone .. " (" .. targetZone .. ")") or fmZone
                local destLabel = (fin.npcName and fin.npcName ~= "") and fin.npcName or (fin.title or targetZone or "")
                WF.Nav.SetManualTarget({
                    kind    = "service",
                    service = "flight",
                    title   = WF.L("Flight", "Vuelo") .. " -> " .. titleZone,
                    npcName = fm.name,
                    npcId   = fm.id,
                    mapID   = fm.mapID,
                    x       = fm.x,
                    y       = fm.y,
                    note    = viaDifferentZone
                        and string.format(WF.L("Fly to %s (fastest route to %s, saves ~%dm %ds), then %s", "Vuela a %s (ruta más rápida a %s, ahorra ~%dm %ds), luego %s"),
                            fmZone, targetZone, math.floor(saved / 60), saved % 60, destLabel)
                        or  string.format(WF.L("Fly to %s (saves ~%dm %ds), then %s", "Vuela a %s (ahorra ~%dm %ds), luego %s"),
                            fmZone, math.floor(saved / 60), saved % 60, destLabel),
                })
                j.stage = "flight_to_dest"
                j.destFM = fmDest
                return
            end
        end
    end

    -- 2b. Same-continent transitions (island ferry, elevator, city portal): route to the boarding
    --     point instead of swimming or walking into a cliff wall. FerryTick advances on arrival.
    if pInst and tInst and pInst == tInst and Svc.FindIslandFerry then
        local ferry, dep, arr = Svc.FindIslandFerry(pInst, pwx, pwy, tInst, twx, twy, curMapNow, fin.mapID)
        if ferry then
            local arrName = WF.L(arr.en, arr.es)
            local destLabel = (fin.npcName and fin.npcName ~= "") and fin.npcName or (fin.title or arrName)
            RouteViaFerry(ferry, dep, arr, destLabel)
            return
        end
    end

    -- 3. Final leg: direct 3D path to the service NPC (or seamlessly resume live guide if auto-routed or user clicked Flight pill)!
    j.stage = "final"
    j.ferry = nil
    if j.isAuto or j.resumeGuide then
        Svc.journey = nil
        if WF.Nav and WF.Nav.ClearManualTarget then WF.Nav.ClearManualTarget(true) end
        if WF.Router and WF.Router.Rebuild then WF.Router.Rebuild(false, true) end
        return
    end
    WF.Nav.SetManualTarget(fin)
end

-- =============================================================================
-- Auto-Travel: Automatically route to Flight Master / Boat / Zeppelin when
-- the active quest target is far away or on another continent (Polestar-style!)
-- =============================================================================
local dismissedAutoZoneKey = nil
local dismissedFromMapID   = nil
local lastAutoJourneyKey   = nil

function Svc.DismissAutoTravel()
    if lastAutoJourneyKey then
        dismissedAutoZoneKey = lastAutoJourneyKey
        dismissedFromMapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
    end
end

function Svc.ResetDismissed()
    dismissedAutoZoneKey = nil
    dismissedFromMapID   = nil
end

function Svc.AutoRouteIfFar(step)
    if WF.db and WF.db.routePaused then return false end
    if WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep() then return false end
    local isOrch = WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled()
    local isManualMode = (not isOrch) and WF.db and WF.db.guideMode == "manual"
    if not (step and step.mapID and step.x and step.y) then return false end
    -- Shortest Path Forever already plans flights, boats and portals when it is actively guiding
    if WF.SPFBridge and WF.SPFBridge.IsGuiding and WF.SPFBridge.IsGuiding() then return false end
    if step.kind == "service" then return false end
    if not (WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then return false end
    if WF.Nav.manualTarget then return false end
    if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return false
    end

    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    local tInst, twx, twy = WF.Nav.MapToWorld(step.mapID, step.x, step.y)
    if not (pInst and tInst) then
        if WF.Log then WF.Log("TRAVEL", "skip:noWorldPos stepMap=" .. tostring(step.mapID)) end
        return false
    end
    -- In Manual mode, skip same-continent auto-flight hijacking, but ALWAYS route cross-continent
    -- (pInst ~= tInst) via boat/zeppelin/portal so chevrons never go blank across the ocean!
    if isManualMode and pInst == tInst then return false end

    -- If player hearthed, portaled, or moved to a different map, clear any old dismiss so we immediately route to flight!
    local curPlayerMap = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
    if dismissedAutoZoneKey and dismissedFromMapID and curPlayerMap and curPlayerMap ~= dismissedFromMapID then
        dismissedAutoZoneKey = nil
        dismissedFromMapID   = nil
    end

    -- Never hijack the player out of a capital city if they have a ready turn-in right here!
    if curPlayerMap and step.mapID and curPlayerMap ~= step.mapID
        and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[curPlayerMap]
        and Svc.GetCityTurnIn and Svc.GetCityTurnIn(curPlayerMap) then
        if WF.Log then WF.Log("TRAVEL", "skip:cityReadyTurnIn map=" .. tostring(curPlayerMap)) end
        return false
    end

    -- Explicit city turn-in target never triggers cross-zone auto-flight or auto-elevator!
    if step.isLocalCityTurnIn then
        return false
    end

    -- Same-continent ferry, elevator, or portal needed (including same-zone ferries like Feathermoon/Rut'theran):
    -- route to boarding point instead of swimming/cliffs.
    if Svc.FindIslandFerry and Svc.FindIslandFerry(pInst, pwx, pwy, tInst, twx, twy, curPlayerMap, step.mapID) then
        local ferryKey = "ferry:" .. tostring(pInst) .. ">" .. tostring(step.mapID)
        if dismissedAutoZoneKey == ferryKey then
            if WF.Log then WF.Log("TRAVEL", "skip:dismissed key=" .. ferryKey) end
            return false
        end
        if WF.Log then WF.Log("TRAVEL", "GO ferry map=" .. tostring(curPlayerMap) .. "->" .. tostring(step.mapID)) end
        lastAutoJourneyKey = ferryKey
        return Svc.GoToPoint(step, true)
    end

    -- Already inside the destination zone: do the quests here instead of sending player back to the local Flight Master!
    if curPlayerMap and step.mapID and curPlayerMap == step.mapID then
        if dismissedAutoZoneKey and dismissedAutoZoneKey:find(">" .. tostring(step.mapID), 1, true) then
            dismissedAutoZoneKey = nil
            dismissedFromMapID   = nil
        end
        if WF.Log then WF.Log("TRAVEL", "skip:sameZone map=" .. tostring(curPlayerMap)) end
        return false
    end

    local zoneKey = tostring(pInst) .. ">" .. tostring(step.mapID)
    if dismissedAutoZoneKey == zoneKey then
        if WF.Log then WF.Log("TRAVEL", "skip:dismissed key=" .. zoneKey) end
        return false
    end

    local needAuto = false
    local dbgDist, dbgSaved = -1, nil
    if pInst ~= tInst then
        needAuto = true
    elseif pwx and pwy and twx and twy then
        local dist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        dbgDist = math.floor(dist + 0.5)
        if dist >= MIN_FLIGHT_EVAL_YD then
            local routeDist = (WF.Nav and WF.Nav.target and WF.Nav.target.questID == step.questID
                and WF.Nav.target.mapID == step.mapID and WF.Nav.distance) or 0
            local effDist = math.max(dist * 1.18, routeDist)
            local saved = Svc.EvaluateFlightSavings(effDist, step.mapID, step.x, step.y)
            dbgSaved = saved
            if saved then needAuto = true end
        end
    end

    if not needAuto then
        if WF.Log then WF.Log("TRAVEL", string.format("skip:noNeed map=%s->%s dist=%d saved=%s", tostring(curPlayerMap), tostring(step.mapID), dbgDist, tostring(dbgSaved))) end
        -- Player arrived in/near the destination zone: reset any old dismiss key
        if dismissedAutoZoneKey and dismissedAutoZoneKey:find(">" .. tostring(step.mapID), 1, true) then
            dismissedAutoZoneKey = nil
        end
        return false
    end

    if WF.Log then WF.Log("TRAVEL", string.format("GO map=%s->%s dist=%d saved=%s", tostring(curPlayerMap), tostring(step.mapID), dbgDist, tostring(dbgSaved))) end
    lastAutoJourneyKey = zoneKey
    return Svc.GoToPoint(step, true)
end

-- Track whether the player was actually riding a gryphon/wyvern so landing ALWAYS re-evaluates
-- the route (catches wrong-destination flights like landing in Redridge instead of STV!)
-- without ever firing after combat stuns/fears.
local playerWasFlying = false

-- Auto-advance multi-stage travel when player takes off on taxi, lands, crosses continents, or reaches the port
local function AdvanceOnTaxiTakeoff()
    local j = Svc.journey
    if not (UnitOnTaxi and UnitOnTaxi("player")) then return end
    playerWasFlying = true
    if not j then return end
    j.wasOnTaxi = true
    if not (WF.Nav and WF.Nav.manualTarget) then return end
    if j.stage == "final" and j.finalStep and j.finalStep.service == "flight" then
        Svc.journey = nil
        if WF.Nav and WF.Nav.ClearManualTarget then WF.Nav.ClearManualTarget(true) end
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
    end
end

local function IsNearFlightMaster(fm, pInst, pwx, pwy, maxYd)
    if not (fm and pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld) then return false end
    if not fm.instID then
        fm.instID, fm.wx, fm.wy = WF.Nav.MapToWorld(fm.mapID, fm.x, fm.y)
    end
    if fm.instID ~= pInst or not (fm.wx and fm.wy) then return false end
    local d = math.sqrt((fm.wx - pwx) ^ 2 + (fm.wy - pwy) ^ 2)
    return d <= (maxYd or 380)
end

local journeyWatcher = CreateFrame("Frame")
journeyWatcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
journeyWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
journeyWatcher:RegisterEvent("PLAYER_CONTROL_LOST")
journeyWatcher:RegisterEvent("PLAYER_CONTROL_GAINED")
journeyWatcher:RegisterEvent("TAXIMAP_CLOSED")
journeyWatcher:SetScript("OnEvent", function(_, event)
    local j = Svc.journey
    if not j then
        if (event == "PLAYER_CONTROL_GAINED" or event == "ZONE_CHANGED_NEW_AREA")
            and not (UnitOnTaxi and UnitOnTaxi("player"))
            and not (WF.Nav and WF.Nav.manualTarget) then
            local function TryReAutoRoute()
                if Svc.journey or (WF.Nav and WF.Nav.manualTarget) then return end
                if UnitOnTaxi and UnitOnTaxi("player") then return end
                -- Refresh Router from the player's exact landing position FIRST so nearby dock
                -- pickups (e.g. Steamwheedle Port) beat flying straight past them!
                if WF.Router and WF.Router.Rebuild then
                    WF.Router.Rebuild(false, true)
                end
                local st = Svc.GetRoutableTargetStep and Svc.GetRoutableTargetStep()
                if st and Svc.AutoRouteIfFar and Svc.AutoRouteIfFar(st) then
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            end
            TryReAutoRoute()
            if C_Timer and C_Timer.After then
                C_Timer.After(0.5, TryReAutoRoute)
            end
        end
        return
    end
    -- If user manually cancelled the destination, remember dismiss for this zone pair so we don't fight them
    if not (WF.Nav and WF.Nav.manualTarget) then
        if j.isAuto and lastAutoJourneyKey then
            dismissedAutoZoneKey = lastAutoJourneyKey
            dismissedFromMapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
        end
        Svc.journey = nil
        return
    end
    if event == "PLAYER_CONTROL_LOST" then
        -- Mark wasOnTaxi; wait for landing to verify whether player actually reached the target hub!
        AdvanceOnTaxiTakeoff()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.25, AdvanceOnTaxiTakeoff)
            C_Timer.After(0.80, AdvanceOnTaxiTakeoff)
        end
        return
    elseif event == "TAXIMAP_CLOSED" then
        if C_Timer and C_Timer.After then
            C_Timer.After(0.25, AdvanceOnTaxiTakeoff)
            C_Timer.After(0.80, AdvanceOnTaxiTakeoff)
        end
        return
    end
    if event == "PLAYER_CONTROL_GAINED" or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD" then
        local function ReevaluateJourneyHere()
            local jNow = Svc.journey
            if not (jNow and WF.Nav and WF.Nav.manualTarget) then return end
            if UnitOnTaxi and UnitOnTaxi("player") then return end
            local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
            if not (pInst and pwx and pwy) then return end
            local mt = WF.Nav.manualTarget

            local function ShouldRepickFlightMaster()
                if not (mt and mt.service == "flight" and mt.mapID and mt.x and mt.y) then return false end
                local curFmInst, curFmWX, curFmWY = WF.Nav.MapToWorld(mt.mapID, mt.x, mt.y)
                if curFmInst ~= pInst then return true end
                local curFmDist = (curFmWX and curFmWY) and math.sqrt((curFmWX - pwx) ^ 2 + (curFmWY - pwy) ^ 2) or math.huge
                local bestFM, bestFMDist = nil, math.huge
                local flights = Svc.byKind and Svc.byKind["flight"]
                local repickTgt = (jNow.stage == "flight_to_port" and jNow.port) or jNow.finalStep
                if flights and #flights >= 2 and repickTgt and repickTgt.mapID and repickTgt.x and repickTgt.y then
                    EnsureFlightCoords(flights)
                    local ftInst, ftwx, ftwy = WF.Nav.MapToWorld(repickTgt.mapID, repickTgt.x, repickTgt.y)
                    if ftInst == pInst and ftwx and ftwy then
                        local curMapRep = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
                        bestFM, bestFMDist = FindBestFlightPair(pInst, pwx, pwy, ftwx, ftwy, flights, GetCharFlightStore(), nil, curMapRep, repickTgt.mapID)
                    end
                end
                if not bestFM then
                    bestFM, bestFMDist = Svc.FindNearest("flight")
                end
                if bestFM and bestFM.id ~= mt.npcId and bestFMDist < curFmDist * 0.65 and (curFmDist - bestFMDist) >= 250 then
                    return true
                end
                return false
            end

            if jNow.stage == "flight_to_dest" then
                local tInst, twx, twy = WF.Nav.MapToWorld(jNow.finalStep.mapID, jNow.finalStep.x, jNow.finalStep.y)
                local curMapNow = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
                local inDestZone = (curMapNow and jNow.finalStep.mapID and curMapNow == jNow.finalStep.mapID)
                local nearDest = (pInst == tInst and twx and math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2) < 950)
                local nearIntendedFM = IsNearFlightMaster(jNow.destFM, pInst, pwx, pwy, 380)
                if nearDest or inDestZone or nearIntendedFM then
                    jNow.wasOnTaxi = false
                    jNow.usedFlightSameCont = true
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                elseif jNow.wasOnTaxi or ShouldRepickFlightMaster() then
                    -- Player landed at a DIFFERENT flight master (e.g. Stormwind instead of Westfall),
                    -- hearthed, or portaled: re-evaluate flying from the new location!
                    jNow.wasOnTaxi = false
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            elseif jNow.stage == "flight_to_port" and jNow.port then
                local ptInst, ptwx, ptwy = WF.Nav.MapToWorld(jNow.port.mapID, jNow.port.x, jNow.port.y)
                local nearPort = (pInst == ptInst and ptwx and math.sqrt((ptwx - pwx) ^ 2 + (ptwy - pwy) ^ 2) < 600)
                if nearPort then
                    jNow.wasOnTaxi = false
                    jNow.usedFlightToPort = true
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                elseif jNow.wasOnTaxi or ShouldRepickFlightMaster() then
                    jNow.wasOnTaxi = false
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            elseif jNow.stage == "port" then
                local tInst = WF.Nav.MapToWorld(jNow.finalStep.mapID, jNow.finalStep.x, jNow.finalStep.y)
                if pInst and tInst and pInst == tInst then
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            elseif jNow.stage == "ferry" and jNow.ferry then
                local curMapNow = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
                local fr = jNow.ferry
                if (pInst and fr.f.inst and pInst ~= fr.f.inst)
                    or (fr.f.sideOf and InFerryBox(fr.f, pInst, pwx, pwy, curMapNow) == nil) then
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            elseif jNow.stage == "pending" then
                ApplyNextJourneyStage()
                if WF.GuideFrame then WF.GuideFrame.Refresh() end
            elseif jNow.stage == "final" and not jNow.isAuto and not jNow.resumeGuide and jNow.finalStep then
                local fin = jNow.finalStep
                local tInst, twx, twy = WF.Nav.MapToWorld(fin.mapID, fin.x, fin.y)
                local curMapNow = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
                if pInst and tInst and ((pInst ~= tInst)
                    or (Svc.FindIslandFerry and Svc.FindIslandFerry(pInst, pwx, pwy, tInst, twx, twy, curMapNow, fin.mapID))) then
                    ApplyNextJourneyStage()
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            end
        end

        local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
        if onTaxi then
            AdvanceOnTaxiTakeoff()
        else
            ReevaluateJourneyHere()
        end
        -- Always schedule short post-landing retries: WoW can still report UnitOnTaxi() == true
        -- for ~0.1-0.4s right as PLAYER_CONTROL_GAINED fires on dismount!
        if C_Timer and C_Timer.After then
            C_Timer.After(0.35, ReevaluateJourneyHere)
            C_Timer.After(1.00, ReevaluateJourneyHere)
        end
    end
end)

-- Ferry/elevator/portal transitions fire reliably on polling once per second.
local function FerryTick()
    local j = Svc.journey
    if not j then return end
    if UnitOnTaxi and UnitOnTaxi("player") then return end
    if j.stage == "pending" then
        ApplyNextJourneyStage()
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
        return
    end
    if j.stage == "final" and not j.isAuto and not j.resumeGuide and j.finalStep and WF.Nav and WF.Nav.manualTarget then
        local fin = j.finalStep
        local pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
        local tInst, twx, twy = WF.Nav.MapToWorld(fin.mapID, fin.x, fin.y)
        if pInst and pwx and pwy and tInst and twx and twy then
            if (pInst ~= tInst)
                or (Svc.FindIslandFerry and Svc.FindIslandFerry(pInst, pwx, pwy, tInst, twx, twy, pMap, fin.mapID)) then
                ApplyNextJourneyStage()
                if WF.Nav.RequestRecompute then WF.Nav.RequestRecompute() end
                if WF.GuideFrame then WF.GuideFrame.Refresh() end
            end
        end
        return
    end
    if not (j.stage == "ferry" and j.ferry and WF.Nav and WF.Nav.manualTarget) then return end
    local pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
    if not (pInst and pwx and pwy) then return end
    local fr = j.ferry
    local dArr = math.sqrt((fr.arr.wx - pwx) ^ 2 + (fr.arr.wy - pwy) ^ 2)
    local dDep = math.sqrt((fr.dep.wx - pwx) ^ 2 + (fr.dep.wy - pwy) ^ 2)
    local sideNow = InFerryBox(fr.f, pInst, pwx, pwy, pMap)
    local swimming = (IsSwimming and IsSwimming()) and true or false
    local arrived
    if pInst ~= fr.f.inst then
        arrived = false
    elseif fr.f.sideOf then
        arrived = (sideNow ~= nil and sideNow ~= fr.startIn)
    else
        arrived = (dArr <= 120 or (sideNow ~= fr.startIn and not swimming and dDep > 250))
    end
    if arrived then
        if WF.Log then WF.Log("TRAVEL", string.format("ferry:arrived %s dArr=%.0f dDep=%.0f", fr.f.key, dArr, dDep)) end
        ApplyNextJourneyStage()
        if WF.Nav.RequestRecompute then WF.Nav.RequestRecompute() end
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
    end
end
if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(1.0, FerryTick)
end

function Svc.GoToPoint(step, isAuto, resumeGuideOnFinish)
    if not (step and step.mapID and step.x and step.y) then return false end
    if WF.SPFBridge and WF.SPFBridge.IsGuiding and WF.SPFBridge.IsGuiding() then
        if isAuto then return false end
        Svc.journey = nil
        WF.Nav.SetManualTarget(step)
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
        return true
    end
    if not isAuto then dismissedAutoZoneKey = nil end
    Svc.journey = {
        finalStep          = step,
        stage              = "init",
        isAuto             = isAuto and true or false,
        resumeGuide        = resumeGuideOnFinish and true or false,
        wasOnTaxi          = false,
        usedFlightSameCont = false,
        usedFlightToPort   = false,
    }
    ApplyNextJourneyStage()
    if WF.GuideFrame then WF.GuideFrame.Refresh() end
    return true
end

-- Session-scoped dismissed city turn-ins so players can click Skip and immediately fly out!
local dismissedCityTurnIns = {} -- [mapID] = { [questID] = true }
local lastCityMapSeen = nil

function Svc.DismissCityTurnIn(mapID, questID)
    if not (mapID and questID) then return end
    local bucket = dismissedCityTurnIns[mapID]
    if not bucket then bucket = {}; dismissedCityTurnIns[mapID] = bucket end
    bucket[questID] = true
    if WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[mapID] then
        lastCityMapSeen = mapID
    end
end

function Svc.DismissAllCityTurnIns(mapID)
    if not (mapID and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[mapID]) then return end
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    local bucket = dismissedCityTurnIns[mapID]
    if not bucket then bucket = {}; dismissedCityTurnIns[mapID] = bucket end
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not (WF.IsSecret and WF.IsSecret(info.questID)) then
            -- Only dismiss quests that are ACTUALLY ready right now so incomplete city turn-ins still surface later!
            if WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(info.questID) then
                bucket[info.questID] = true
            end
        end
    end
    lastCityMapSeen = mapID
end

-- Clear dismissed city turn-ins when leaving that city so returning later surfaces them cleanly again
local cityClearEv = CreateFrame("Frame")
cityClearEv:RegisterEvent("ZONE_CHANGED_NEW_AREA")
cityClearEv:RegisterEvent("PLAYER_ENTERING_WORLD")
cityClearEv:SetScript("OnEvent", function()
    local cur = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
    if lastCityMapSeen and cur and cur ~= lastCityMapSeen then
        dismissedCityTurnIns[lastCityMapSeen] = nil
    end
    if cur and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[cur] then
        lastCityMapSeen = cur
    elseif cur then
        lastCityMapSeen = nil
    end
end)

-- Opportunistic ready turn-in detector for capital cities (single source of truth for NavCore,
-- GuideFrame, JumpToZone & AutoRouteIfFar). Skips skippedQuests & dismissedCityTurnIns,
-- uses GetLiveQuestMapPoint fallback, and returns the NEAREST ready turn-in (tie-break: highest XP).
function Svc.GetCityTurnIn(targetMapID)
    local curMap = targetMapID or (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))
    if not (curMap and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[curMap]) then
        return nil
    end
    if not (WF.Data.GetQuest and WF.Data.ResolveEntityPoint and WF.Engine and WF.Engine.IsQuestReadyToTurnIn) then
        return nil
    end
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then
        return nil
    end
    local dismissed = dismissedCityTurnIns[curMap]
    local skipped = WF.char and WF.char.skippedQuests
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end

    local best, bestDist, bestXP = nil, math.huge, -1
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not (WF.IsSecret and WF.IsSecret(info.questID)) then
            local qId = info.questID
            if (not (skipped and skipped[qId])) and (not (dismissed and dismissed[qId])) and WF.Engine.IsQuestReadyToTurnIn(qId) then
                local fp = (WF.Data.GetLiveQuestMapPoint and WF.Data.GetLiveQuestMapPoint(qId, curMap)) or nil
                local q = WF.Data.GetQuest(qId)
                if (not fp) and q and q.finish then
                    fp = WF.Data.ResolveEntityPoint(q.finish, curMap)
                elseif fp and (not fp.name) and q and q.finish then
                    local ep = WF.Data.ResolveEntityPoint(q.finish, curMap)
                    if ep and ep.name then
                        fp.name = ep.name
                    end
                end
                if fp and fp.mapID == curMap and fp.x and fp.y then
                    local dist = 99999
                    if pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld then
                        local fInst, fwx, fwy = WF.Nav.MapToWorld(curMap, fp.x, fp.y)
                        if fInst == pInst and fwx and fwy then
                            dist = math.sqrt((fwx - pwx) ^ 2 + (fwy - pwy) ^ 2)
                        end
                    end
                    local xp = (q and tonumber(q.xp)) or 0
                    if dist < bestDist - 1 or (math.abs(dist - bestDist) <= 1 and xp > bestXP) then
                        bestDist, bestXP = dist, xp
                        best = {
                            kind              = "turnin",
                            questID           = qId,
                            title             = (WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(qId)) or info.title or ("Quest #" .. tostring(qId)),
                            level             = tonumber(info.level) or (q and tonumber(q.level)) or nil,
                            mapID             = curMap,
                            x                 = fp.x,
                            y                 = fp.y,
                            npcName           = fp.name,
                            npcId             = fp.id,
                            inZone            = true,
                            isLocalCityTurnIn = true,
                        }
                    end
                end
            end
        end
    end
    return best
end
Svc.FindLocalReadyTurnIn = Svc.GetCityTurnIn

local function GetRoutableTargetStep()
    local curMap = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil
    if curMap and WF.Data and WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[curMap] then
        local cityTurnIn = Svc.GetCityTurnIn(curMap)
        if cityTurnIn then return cityTurnIn end
    end
    local nt = WF.Nav and WF.Nav.target
    if nt and (not nt.isLocalCityTurnIn) and nt.kind ~= "service" and nt.kind ~= "corpse" and nt.mapID and nt.x and nt.y then
        return nt
    end
    local steps = WF.Router and WF.Router.steps
    if steps then
        for i = 1, #steps do
            local s = steps[i]
            if s and s.kind ~= "done" and s.kind ~= "service" and s.mapID and s.x and s.y then
                return s
            end
        end
    end
    return nil
end
Svc.GetRoutableTargetStep = GetRoutableTargetStep

-- Trigger auto-flight routing seamlessly whenever the quest route updates
WF.On("NPC_INDEX_READY", function()
    if not Svc.indexReady and not svcIdxBuilding then
        Svc.EnsureIndexAsync()
    end
end)

WF.On("ROUTE_UPDATED", function()
    if not Svc.indexReady then
        Svc.EnsureIndexAsync()
        return
    end
    if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
    local st = GetRoutableTargetStep()
    if st then Svc.AutoRouteIfFar(st) end
end)

WF.On("INDEX_READY", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, function()
            if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
            local st = GetRoutableTargetStep()
            if st then Svc.AutoRouteIfFar(st) end
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        end)
    end
end)

-- =============================================================================
-- Flight Map Visual Destination Highlighter (TaxiFrame)
-- Highlights the exact REACHABLE flight node to click with a pulsing golden
-- beacon + "FLY HERE" / "VOLAR AQUÍ" badge whenever you talk to a Flight Master!
-- =============================================================================
local taxiBeacon = nil

local function HideTaxiBeacon()
    if taxiBeacon then
        taxiBeacon:Hide()
        taxiBeacon:SetScript("OnUpdate", nil)
    end
end

local function GetDesiredFlightDestination()
    local j = Svc.journey
    if j then
        if j.stage == "flight_to_port" and j.port then
            return j.port.mapID, j.port.x, j.port.y, nil
        elseif j.finalStep and j.finalStep.mapID then
            return j.finalStep.mapID, j.finalStep.x, j.finalStep.y, j.destFM
        end
    end
    local step = (WF.Router and WF.Router.steps and WF.Router.steps[1]) or (WF.Nav and WF.Nav.target)
    if step and step.mapID and step.x and step.y then
        return step.mapID, step.x, step.y, nil
    end
    return nil
end

local function IsPausedBlockingTravel()
    if not (WF.db and WF.db.routePaused) then return false end
    if WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive() then
        return false
    end
    return true
end

local function HighlightTaxiDestination()
    HideTaxiBeacon()
    if IsPausedBlockingTravel() then return end
    if not (NumTaxiNodes and TaxiNodeGetType and TaxiNodeName) then return end
    local num = NumTaxiNodes() or 0
    if num <= 0 then return end

    local destMapID, destX, destY, destFM = GetDesiredFlightDestination()
    if not (destMapID and destX and destY) then return end

    -- Only highlight if destination is on the same continent as player (or via port on same continent)
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end
    local tInst, twx, twy = nil, nil, nil
    if WF.Nav and WF.Nav.MapToWorld then
        tInst, twx, twy = WF.Nav.MapToWorld(destMapID, destX, destY)
    end
    if pInst and tInst and pInst ~= tInst then
        local port = FindNearestTransitPort(pInst, tInst, twx, twy)
        if port then
            destMapID, destX, destY, destFM = port.mapID, port.x, port.y, nil
            tInst, twx, twy = WF.Nav.MapToWorld(destMapID, destX, destY)
        else
            return
        end
    end

    -- Ignore stale destFM if this character's flight scan proved it isn't discovered yet
    if destFM and tInst and not Svc.IsFlightKnown(destFM.id, tInst) then
        destFM = nil
    end

    -- Also resolve the nearest friendly (and discovered, once scanned) Flight Master to the destination
    if (not destFM) and tInst and twx and twy then
        Svc.EnsureIndex()
        local flights = Svc.byKind["flight"]
        if flights then
            local store = GetCharFlightStore()
            local filterKnown = (store and store.seenCont[tInst] == true) or false
            local bestD = math.huge
            for i = 1, #flights do
                local f = flights[i]
                if not f.instID then
                    f.instID, f.wx, f.wy = WF.Nav.MapToWorld(f.mapID, f.x, f.y)
                end
                if f.instID == tInst and f.wx and f.wy and ((not filterKnown) or (f.id and store.ids[f.id])) then
                    local de = math.sqrt((f.wx - twx) ^ 2 + (f.wy - twy) ^ 2)
                    if de < bestD then bestD, destFM = de, f end
                end
            end
        end
    end

    -- Already standing at the best Flight Master for this destination (or closer than the chosen FM):
    -- never highlight an unnecessary hop to a neighboring town (e.g. Darkshire while already in Westfall)!
    if pInst and tInst and pInst == tInst and pwx and pwy and twx and twy then
        local curDist = math.sqrt((twx - pwx) ^ 2 + (twy - pwy) ^ 2)
        if destFM and destFM.wx and destFM.wy then
            local playerToFM = math.sqrt((destFM.wx - pwx) ^ 2 + (destFM.wy - pwy) ^ 2)
            local fmToDest   = math.sqrt((destFM.wx - twx) ^ 2 + (destFM.wy - twy) ^ 2)
            if playerToFM <= 280 or fmToDest >= (curDist - 150) then
                return
            end
        end
    end

    local function NormalizeText(s)
        if not s or s == "" then return "" end
        s = s:lower()
        local map = {
            ["á"] = "a", ["à"] = "a", ["ä"] = "a", ["â"] = "a", ["Á"] = "a", ["À"] = "a", ["Ä"] = "a", ["Â"] = "a",
            ["é"] = "e", ["è"] = "e", ["ë"] = "e", ["ê"] = "e", ["É"] = "e", ["È"] = "e", ["Ë"] = "e", ["Ê"] = "e",
            ["í"] = "i", ["ì"] = "i", ["ï"] = "i", ["î"] = "i", ["Í"] = "i", ["Ì"] = "i", ["Ï"] = "i", ["Î"] = "i",
            ["ó"] = "o", ["ò"] = "o", ["ö"] = "o", ["ô"] = "o", ["Ó"] = "o", ["Ò"] = "o", ["Ö"] = "o", ["Ô"] = "o",
            ["ú"] = "u", ["ù"] = "u", ["ü"] = "u", ["û"] = "u", ["Ú"] = "u", ["Ù"] = "u", ["Ü"] = "u", ["Û"] = "u",
            ["ñ"] = "n", ["Ñ"] = "n", ["ç"] = "c", ["Ç"] = "c",
        }
        for k, v in pairs(map) do
            s = s:gsub(k, v)
        end
        return s
    end

    local GENERIC_ZONE_WORDS = {
        ["tierras"] = true, ["bosque"] = true, ["paramos"] = true, ["costa"] = true,
        ["montanas"] = true, ["cumbres"] = true, ["laderas"] = true, ["valle"] = true,
        ["vega"] = true, ["islas"] = true, ["bahia"] = true, ["puerto"] = true,
        ["altas"] = true, ["bajas"] = true, ["interior"] = true, ["norte"] = true,
        ["sur"] = true, ["este"] = true, ["oeste"] = true, ["pantano"] = true,
        ["forest"] = true, ["woods"] = true, ["valley"] = true, ["hills"] = true,
        ["mountains"] = true, ["coast"] = true, ["shore"] = true, ["plains"] = true,
        ["highlands"] = true, ["lowlands"] = true, ["island"] = true, ["lands"] = true,
        ["eastern"] = true, ["western"] = true, ["northern"] = true, ["southern"] = true,
        ["vale"] = true, ["marsh"] = true, ["swamp"] = true, ["bay"] = true,
    }

    local function TokenizeZone(mapID)
        local low = NormalizeText((mapID and WF.Data.GetMapName(mapID)) or "")
        local toks = {}
        for w in low:gmatch("[a-z]+") do
            if #w >= 5 and not GENERIC_ZONE_WORDS[w] then
                toks[#toks + 1] = w
            end
        end
        return low, toks
    end

    local destZoneLow, destTokens = TokenizeZone(destMapID)
    local fmZoneLow, fmTokens = "", {}
    if destFM and destFM.mapID and destFM.mapID ~= destMapID then
        fmZoneLow, fmTokens = TokenizeZone(destFM.mapID)
    end

    -- Project target & player world positions to continent map [0..1]
    local contMapID = (tInst == 0 and 1415) or (tInst == 1 and 1414) or nil
    local targetCX, targetCY = ProjectWorldToContinent(tInst, twx, twy, contMapID)
    local _, playerCY = nil, nil
    if pInst == tInst then
        _, playerCY = ProjectWorldToContinent(pInst, pwx, pwy, contMapID)
    end
    local invertTaxiY = DetectTaxiYFlip(num, playerCY)

    local function ScoreZoneMatch(low, zLow, toks, fullBonus, baseBonus, perTok)
        if zLow ~= "" and low:find(zLow, 1, true) then
            return fullBonus
        end
        if #toks > 0 then
            local matched = 0
            for ti = 1, #toks do
                if low:find(toks[ti], 1, true) then
                    matched = matched + 1
                end
            end
            if matched > 0 then
                return math.min(fullBonus - 15, baseBonus + matched * perTok)
            end
        end
        return 0
    end

    local bestIdx, bestScore, bestName, bestHow = nil, -1e9, nil, "none"
    local hasSignal = (targetCX ~= nil and targetCY ~= nil) or (destZoneLow ~= "") or (fmZoneLow ~= "") or (destFM and destFM.id ~= nil)
    if not hasSignal then return end

    local wantedFmID = destFM and destFM.id or nil
    for i = 1, num do
        if TaxiNodeGetType(i) == "REACHABLE" then
            local rawName = TaxiNodeName(i) or ""
            local low = NormalizeText(rawName)
            local matchedFm = (rawName ~= "" and tInst) and FindFlightByTaxiName(rawName, tInst) or nil
            local exactIdMatch = (wantedFmID and matchedFm and matchedFm.id == wantedFmID) and true or false
            local score = ScoreZoneMatch(low, destZoneLow, destTokens, 140, 55, 35)
            local how = (score > 0) and "zone" or "pos"
            if fmZoneLow ~= "" then
                local fmScore = ScoreZoneMatch(low, fmZoneLow, fmTokens, 125, 50, 30)
                if fmScore > score then score = fmScore; how = "fmZone" end
            end
            if exactIdMatch then
                score = score + 1000
                how = "id"
            end

            if targetCX and targetCY and TaxiNodePosition then
                local nx, ny = TaxiNodePosition(i)
                if nx and ny then
                    local ty = invertTaxiY and (1 - ny) or ny
                    local cx, cy = TaxiPosToContinent(nx, ty, contMapID)
                    local d1 = math.sqrt((cx - targetCX) ^ 2 + (cy - targetCY) ^ 2)
                    score = score - d1 * 480
                end
            end

            if score > bestScore then
                bestScore = score
                bestIdx = i
                bestName = rawName
                bestHow = how
            end
        end
    end

    -- Never blindly mark node #1 (e.g. Stormwind) when neither ID, name, nor continent coords matched!
    if bestIdx and bestScore == 0 and bestHow == "pos" then
        return
    end

    if WF.db and bestIdx then
        if type(WF.db._taxiBeaconLog) ~= "table" then WF.db._taxiBeaconLog = {} end
        local bl = WF.db._taxiBeaconLog
        bl[#bl + 1] = {
            at          = (date and date("%H:%M:%S")) or "",
            fromMap     = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or nil,
            stage       = Svc.journey and Svc.journey.stage or nil,
            destMapID   = destMapID,
            destFmId    = wantedFmID,
            destFmName  = destFM and destFM.name or nil,
            invertTaxiY = invertTaxiY,
            tCX         = targetCX and (math.floor(targetCX * 1000 + 0.5) / 1000) or nil,
            tCY         = targetCY and (math.floor(targetCY * 1000 + 0.5) / 1000) or nil,
            bestIdx     = bestIdx,
            bestName    = bestName,
            bestScore   = math.floor(bestScore * 10 + 0.5) / 10,
            how         = bestHow,
        }
        while #bl > 15 do table.remove(bl, 1) end
    end

    if not bestIdx then return end
    local btn = _G["TaxiButton" .. bestIdx]
    if not (btn and btn:IsShown()) then return end

    if not taxiBeacon then
        local parent = _G.TaxiFrame or btn:GetParent()
        taxiBeacon = CreateFrame("Frame", "RunepathTaxiBeacon", parent)
        taxiBeacon:SetSize(46, 46)
        taxiBeacon:EnableMouse(false)

        local glow = taxiBeacon:CreateTexture(nil, "BACKGROUND")
        glow:SetSize(46, 46)
        glow:SetPoint("CENTER")
        glow:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        glow:SetVertexColor(1.0, 0.82, 0.15, 0.45)
        taxiBeacon.glow = glow

        local ring = taxiBeacon:CreateTexture(nil, "OVERLAY")
        ring:SetSize(34, 34)
        ring:SetPoint("CENTER", 0, 0)
        ring:SetTexture("Interface\\Minimap\\Ping\\ping2")
        ring:SetBlendMode("ADD")
        ring:SetVertexColor(1.0, 0.85, 0.22, 0.95)
        taxiBeacon.ring = ring

        local pill = CreateFrame("Frame", nil, taxiBeacon, "BackdropTemplate")
        pill:SetHeight(20)
        pill:SetPoint("BOTTOM", taxiBeacon, "TOP", 0, 2)
        pill:EnableMouse(false)
        local lbl = pill:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetPoint("CENTER", 0, 0)
        taxiBeacon.pill = pill
        taxiBeacon.lbl = lbl
    end

    local p = WF.Theme and WF.Theme.Get and WF.Theme.Get()
    local acc = (p and p.accent) or { 1.0, 0.82, 0.18 }
    taxiBeacon:SetParent(btn:GetParent())
    taxiBeacon:SetFrameStrata(btn:GetFrameStrata() or "HIGH")
    taxiBeacon:SetFrameLevel((btn:GetFrameLevel() or 10) + 8)
    taxiBeacon:ClearAllPoints()
    taxiBeacon:SetPoint("CENTER", btn, "CENTER", 0, 0)

    local tag = WF.L("FLY HERE", "VOLAR AQUÍ")
    taxiBeacon.lbl:SetText("|cFFFFE04A" .. tag .. "|r")
    taxiBeacon.pill:SetWidth(math.max(76, (taxiBeacon.lbl:GetStringWidth() or 60) + 16))
    if WF.Theme and WF.Theme.StyleBox and p then
        WF.Theme.StyleBox(taxiBeacon.pill, p.header, acc, 0.96)
    end

    local tAcc = 0
    taxiBeacon:SetScript("OnUpdate", function(self, elapsed)
        tAcc = tAcc + (elapsed or 0)
        local pulse = 0.5 + 0.5 * math.sin(tAcc * 5.2)
        local sz = 38 + 14 * pulse
        self.glow:SetSize(sz, sz)
        self.glow:SetVertexColor(acc[1], acc[2], acc[3], 0.28 + 0.36 * pulse)
    end)
    taxiBeacon:Show()

    WF.Print(string.format(
        WF.L("Flight destination marked on map: |cFFFFE04A%s|r",
             "Destino de vuelo marcado en el mapa: |cFFFFE04A%s|r"),
        tostring(bestName or destZoneLow)
    ))
end

Svc.HideTaxiBeacon = HideTaxiBeacon
function Svc.RefreshTaxiBeacon()
    if IsPausedBlockingTravel() then
        HideTaxiBeacon()
        return
    end
    if _G.TaxiFrame and _G.TaxiFrame:IsShown() then
        HighlightTaxiDestination()
    else
        HideTaxiBeacon()
    end
end

local taxiMapWatcher = CreateFrame("Frame")
taxiMapWatcher:RegisterEvent("TAXIMAP_OPENED")
taxiMapWatcher:RegisterEvent("TAXIMAP_CLOSED")
taxiMapWatcher:SetScript("OnEvent", function(_, event)
    if event == "TAXIMAP_OPENED" then
        local function onOpen()
            local changed = RecordDiscoveredTaxiNodes()
            HighlightTaxiDestination()
            if changed and Svc.journey and Svc.journey.stage == "flight_to_dest" and WF.GuideFrame and WF.GuideFrame.Refresh then
                ApplyNextJourneyStage()
                WF.GuideFrame.Refresh()
            end
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(0.05, onOpen)
        else
            onOpen()
        end
    else
        HideTaxiBeacon()
    end
end)

function Svc.Go(kind, label)
    local npc, dist, crossCont = Svc.FindNearest(kind)
    if not npc then
        WF.Print(WF.L("No matching service NPC found in Azeroth.", "No se encontró ningún NPC de ese servicio en Azeroth."))
        return false
    end

    local title = (label or kind) .. " — " .. (npc.name or "")
    if WF.Places and WF.Places.BeginTempTravel then
        WF.Places.BeginTempTravel()
    end
    local step = {
        kind      = "service",
        service   = kind,
        title     = title,
        npcName   = npc.name,
        npcId     = npc.id,
        mapID     = npc.mapID,
        x         = npc.x,
        y         = npc.y,
    }
    if WF.Places and WF.Places.SaveTempTravel then
        WF.Places.SaveTempTravel(step)
    end
    Svc.journey = {
        finalStep          = step,
        stage              = "init",
        usedFlightSameCont = false,
        usedFlightToPort   = false,
    }
    ApplyNextJourneyStage()
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
    if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
    if WF.WorldMapTrail and WF.WorldMapTrail.Draw then WF.WorldMapTrail.Draw() end
    if WF.GuideFrame then WF.GuideFrame.Refresh() end
    if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
    if crossCont then
        WF.Print(string.format(
            WF.L("Multi-stage route to |cFFFFFFFF%s|r (%s) — follow the boat/zeppelin steps!",
                 "Ruta multi-etapa hacia |cFFFFFFFF%s|r (%s) — ¡sigue los pasos de barco/zepelín!"),
            npc.name or "", WF.Data.GetMapName(npc.mapID)
        ))
    elseif Svc.journey and Svc.journey.stage == "flight_to_dest" then
        WF.Print(string.format(
            WF.L("Route to |cFFFFFFFF%s|r (%s): head to the nearest Flight Master first!",
                 "Ruta hacia |cFFFFFFFF%s|r (%s): ¡ve primero al Maestro de Vuelo más cercano!"),
            npc.name or "", WF.Data.GetMapName(npc.mapID)
        ))
    else
        WF.Print(string.format(
            WF.L("Guiding to |cFFFFFFFF%s|r (%s, %d yd)", "Llevándote a |cFFFFFFFF%s|r (%s, %d yd)"),
            npc.name or "", WF.Data.GetMapName(npc.mapID), math.floor((dist or 0) + 0.5)
        ))
    end
    return true
end

-- =============================================================================
-- 1. Corpse Run Detection (works even if you log in already dead/ghost!)
-- =============================================================================
function Svc.GetCorpseTarget()
    if not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
        return nil
    end
    if not (C_DeathInfo and C_DeathInfo.GetCorpseMapPosition) then
        return nil
    end

    -- Check player's current map first, then active guide map, then parent continent
    local pMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local tryMaps = {}
    if pMap then tryMaps[#tryMaps + 1] = pMap end
    if WF.Router and WF.Router.activeMapID and WF.Router.activeMapID ~= pMap then
        tryMaps[#tryMaps + 1] = WF.Router.activeMapID
    end

    for _, mId in ipairs(tryMaps) do
        local ok, pos = pcall(C_DeathInfo.GetCorpseMapPosition, mId)
        if ok and pos then
            local x, y = pos:GetXY()
            if x and y and not WF.IsSecret(x) and not WF.IsSecret(y) and (x > 0 or y > 0) then
                return {
                    kind    = "corpse",
                    title   = WF.L("Recover Your Corpse", "Recupera tu Cadáver"),
                    npcName = WF.Data.GetMapName(mId),
                    mapID   = mId,
                    x       = x * 100,
                    y       = y * 100,
                }
            end
        end
    end
    return nil
end

-- =============================================================================
-- 2. Smart Alerts: Equipment Durability (<=25%) & Full Bags (<=2 free slots)
-- =============================================================================
function Svc.GetLowestDurability()
    if not GetInventoryItemDurability then return 100 end
    local lowest = 100
    for slot = 1, 18 do
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and max > 0 then
            local pct = math.floor((cur / max) * 100 + 0.5)
            if pct < lowest then lowest = pct end
        end
    end
    return lowest
end

function Svc.GetFreeBagSlots()
    local free = 0
    for bag = 0, 4 do
        local n = nil
        if C_Container and C_Container.GetContainerNumFreeSlots then
            n = C_Container.GetContainerNumFreeSlots(bag)
        elseif GetContainerNumFreeSlots then
            n = GetContainerNumFreeSlots(bag)
        end
        if type(n) == "number" then free = free + n end
    end
    return free
end

-- Find the closest undiscovered friendly Flight Master on the current continent within maxYd.
-- Only returns a result once the character's flight map for this continent has been scanned.
function Svc.FindNearestUnknownFlight(maxYd)
    local store = GetCharFlightStore()
    if not (store and WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then
        return nil, nil
    end
    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    if not (pInst and pwx and pwy and store.seenCont and store.seenCont[pInst]) then
        return nil, nil
    end
    Svc.EnsureIndex()
    local flights = Svc.byKind["flight"]
    if not flights or #flights == 0 then return nil, nil end
    EnsureFlightCoords(flights)

    local best, bestD = nil, (maxYd or 700)
    for i = 1, #flights do
        local f = flights[i]
        if f.id and f.instID == pInst and f.wx and f.wy and not store.ids[f.id] then
            local d = math.sqrt((f.wx - pwx) ^ 2 + (f.wy - pwy) ^ 2)
            if d <= bestD then
                bestD = d
                best = f
            end
        end
    end
    return best, bestD
end

function Svc.GetAlert()
    local dur = Svc.GetLowestDurability()
    if dur <= 25 then
        return {
            kind    = "repair",
            text    = string.format(WF.L("REPAIR NEEDED (%d%%) • Click to go", "REPARAR EQUIPO (%d%%) • Clic para ir"), dur),
            service = "repair",
            label   = WF.L("Repair", "Reparar"),
        }
    end
    local unkFM, unkDist = Svc.FindNearestUnknownFlight(700)
    if unkFM and unkDist then
        local zName = (unkFM.mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(unkFM.mapID)) or ""
        return {
            kind    = "flight_discover",
            text    = string.format(WF.L("NEW FLIGHT MASTER (%dy)!", "¡NUEVO VUELO CERCA (%dy)!"), math.floor(unkDist + 0.5)),
            sub     = (unkFM.name or "Flight Master") .. (zName ~= "" and (" · " .. zName) or ""),
            btnLbl  = WF.L("Get FP", "Pillar"),
            service = "flight",
            label   = WF.L("New Flight Master", "Nuevo Maestro Vuelo"),
            target  = {
                kind    = "service",
                service = "flight",
                title   = WF.L("New Flight Master", "Nuevo vuelo") .. (zName ~= "" and (" · " .. zName) or ""),
                npcName = unkFM.name,
                npcId   = unkFM.id,
                mapID   = unkFM.mapID,
                x       = unkFM.x,
                y       = unkFM.y,
                note    = unkFM.name,
            },
        }
    end
    local free = Svc.GetFreeBagSlots()
    if free <= 2 then
        return {
            kind    = "bags",
            text    = string.format(WF.L("BAGS FULL (%d free) • Click to sell", "BOLSAS LLENAS (%d libres) • Clic vender"), free),
            service = "vendor",
            label   = WF.L("Vendor", "Vendedor"),
        }
    end
    if Svc.trainReminderLevel then
        return {
            kind    = "train",
            text    = string.format(WF.L("NEW SPELLS (Lv %d) • Click for Trainer", "NUEVAS HABILIDADES (Nv %d) • Maestro"), Svc.trainReminderLevel),
            service = "class",
            label   = WF.L("Class Trainer", "Maestro Clase"),
        }
    end
    return nil
end

-- =============================================================================
-- 3. Auto-Repair, Auto-Sell Grey Junk & Auto-Return to Guide on Service Done
-- =============================================================================
local function FormatCopper(copper)
    copper = tonumber(copper) or 0
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    if g > 0 then
        return string.format("|cFFFFD700%dg|r |cFFC7C7CF%ds|r |cFFEDA55F%dc|r", g, s, c)
    elseif s > 0 then
        return string.format("|cFFC7C7CF%ds|r |cFFEDA55F%dc|r", s, c)
    else
        return string.format("|cFFEDA55F%dc|r", c)
    end
end

local function AutoRepairAndSell()
    if IsShiftKeyDown and IsShiftKeyDown() then return end

    -- 1. Auto-repair if merchant can repair and we have enough money
    if CanMerchantRepair and CanMerchantRepair() and GetRepairAllCost then
        local cost, canRepair = GetRepairAllCost()
        if canRepair and cost and cost > 0 then
            local money = GetMoney and GetMoney() or 0
            if money >= cost and RepairAllItems then
                RepairAllItems()
                WF.Print(WF.L("Gear repaired for ", "Equipo reparado por ") .. FormatCopper(cost))
            end
        end
    end

    -- 2. Auto-sell grey junk items (quality == 0), NEVER touching quest items or active objective items
    local activeQuestItems = {}
    if WF.Data and WF.Data.GetQuest and C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local nQ = C_QuestLog.GetNumQuestLogEntries() or 0
        for qi = 1, nQ do
            local qInfo = C_QuestLog.GetInfo(qi)
            if qInfo and not qInfo.isHeader and qInfo.questID and not WF.IsSecret(qInfo.questID) then
                local q = WF.Data.GetQuest(qInfo.questID)
                if q and type(q.objectives) == "table" then
                    for _, obj in ipairs(q.objectives) do
                        if obj.kind == "item" and obj.target then
                            activeQuestItems[obj.target] = true
                        end
                    end
                end
            end
        end
    end

    local soldCopper = 0
    local soldCount = 0
    for bag = 0, 4 do
        local numSlots = (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag))
            or (GetContainerNumSlots and GetContainerNumSlots(bag)) or 0
        for slot = 1, numSlots do
            local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and info.quality == 0 and not info.isLocked and not info.hasNoValue then
                local qBag = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
                local isQuestBag = qBag and (qBag.isQuestItem or (qBag.questID ~= nil and qBag.questID > 0))
                local itemClassID = (C_Item and C_Item.GetItemInfo and select(12, C_Item.GetItemInfo(info.itemID)))
                    or (GetItemInfo and select(12, GetItemInfo(info.itemID))) or nil
                local protected = isQuestBag or (itemClassID == 12) or activeQuestItems[info.itemID]
                if not protected then
                    local sellPrice = (C_Item and C_Item.GetItemInfo and select(11, C_Item.GetItemInfo(info.itemID)))
                        or (GetItemInfo and select(11, GetItemInfo(info.itemID))) or 0
                    if sellPrice and sellPrice > 0 then
                        if C_Container.UseContainerItem then
                            pcall(C_Container.UseContainerItem, bag, slot)
                        elseif UseContainerItem then
                            pcall(UseContainerItem, bag, slot)
                        end
                        soldCopper = soldCopper + sellPrice * (info.stackCount or 1)
                        soldCount = soldCount + 1
                    end
                end
            end
        end
    end
    if soldCount > 0 then
        WF.Print(string.format(
            WF.L("Sold %d grey items for %s", "Vendidos %d objetos grises por %s"),
            soldCount, FormatCopper(soldCopper)
        ))
    end
end

-- React to death, resurrection, durability, bags & service auto-repair/sell.
-- Services & Places are NEVER auto-cancelled on closing vendor/bank/AH/trainer/flight/gossip frames;
-- the user cancels explicitly with the X button.
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_DEAD")
ev:RegisterEvent("PLAYER_ALIVE")
ev:RegisterEvent("PLAYER_UNGHOST")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("PLAYER_CONTROL_LOST")
ev:RegisterEvent("PLAYER_CONTROL_GAINED")
ev:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("MERCHANT_SHOW")
ev:RegisterEvent("MERCHANT_CLOSED")
ev:RegisterEvent("BANKFRAME_CLOSED")
ev:RegisterEvent("AUCTION_HOUSE_CLOSED")
ev:RegisterEvent("TRAINER_CLOSED")
ev:RegisterEvent("TAXIMAP_CLOSED")
ev:RegisterEvent("GOSSIP_CLOSED")
ev:RegisterEvent("PLAYER_LEVEL_UP")

ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LEVEL_UP" then
        local newLvl = tonumber(arg1) or UnitLevel("player") or 0
        if newLvl > 0 and (newLvl % 2 == 0) then
            Svc.trainReminderLevel = newLvl
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
        end
    elseif event == "MERCHANT_SHOW" then
        AutoRepairAndSell()
    elseif event == "TRAINER_CLOSED" then
        Svc.trainReminderLevel = nil
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
    elseif event == "MERCHANT_CLOSED" or event == "BANKFRAME_CLOSED" or event == "AUCTION_HOUSE_CLOSED" or event == "TAXIMAP_CLOSED" or event == "GOSSIP_CLOSED" then
        -- Intentionally keep the active service/place route alive until the user cancels with the X button.
        return
    elseif event == "PLAYER_CONTROL_LOST" then
        if C_Timer and C_Timer.After then
            C_Timer.After(0.25, function()
                if UnitOnTaxi and UnitOnTaxi("player") then playerWasFlying = true end
            end)
        end
    elseif event == "PLAYER_CONTROL_GAINED" then
        if (UnitOnTaxi and UnitOnTaxi("player")) then
            playerWasFlying = true
            return
        end
        if not playerWasFlying then return end
        playerWasFlying = false
        -- Player just landed from a real flight! Re-evaluate fresh from the actual landing zone:
        -- * Landed in destination zone -> straight to quests
        -- * Landed in the wrong zone (e.g. Redridge instead of STV) -> route straight to local Flight Master!
        local function VerifyAfterLanding()
            if (UnitOnTaxi and UnitOnTaxi("player")) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then return end
            if WF.Services and WF.Services.ResetDismissed then WF.Services.ResetDismissed() end
            if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
            local st = GetRoutableTargetStep()
            if st then Svc.AutoRouteIfFar(st) end
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        end
        C_Timer.After(0.35, VerifyAfterLanding)
        C_Timer.After(1.20, VerifyAfterLanding)
    elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" or event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        local function TrySyncTravel()
            if WF.Nav then WF.Nav.ResolveTarget() end
            if event ~= "PLAYER_DEAD" then
                local st = GetRoutableTargetStep()
                if st then Svc.AutoRouteIfFar(st) end
            end
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
        end
        C_Timer.After(0.4, TrySyncTravel)
        if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
            -- Retry after login/hearth loading screen settles so C_Map world coords are guaranteed ready
            C_Timer.After(1.6, TrySyncTravel)
            if event == "PLAYER_ENTERING_WORLD" then
                C_Timer.After(3.2, TrySyncTravel)
            end
        end
    else
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
    end
end)
