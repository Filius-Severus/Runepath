-- =============================================================================
-- Runepath // Places (WoW Forever POIs, Dungeons, Raids, Transit & Go to Ally)
--   * Verified WoW Forever 1.60.1 dungeon & raid entrances (includes all 9 new
--     Forever dungeons and Barrow Deeps / Hyjal Summit / Onyxia's Lair).
--   * Dynamic "Go to Ally" ("Seguir aliado") live party/raid tracking with
--     zero-lag >= 18 yd recompute hysteresis & instance/offline safety.
--   * Temporary Travel Mode: works cleanly even while the quest guide is paused
--     (shows arrow, 3D pin & trail ONLY for that destination; returns to paused).
-- =============================================================================

local _, WF = ...

local Places = {}
WF.Places = Places

Places.tempTravel = false
Places.autoPaused = false
Places.allyUnit = nil
Places.allyGUID = nil
Places.allyName = nil
Places.allyLastWX = nil
Places.allyLastWY = nil
Places.allyLastMap = nil
Places.allyStep = nil
Places.allyArrived = false

local MAX_RECENT = 3

-- Verified WoW Forever 1.60.1 dungeons (coordinates from ForeverDungeonJournal DungeonEntrances.lua)
Places.DUNGEONS = {
    { key = "rfc",   en = "Ragefire Chasm",              es = "Sima Ígnea",                          lvl = "13-18", minL = 13, mapID = 1454, x = 52.6, y = 49.0, cont = "KAL" },
    { key = "hot",   en = "Hall of Thanes",              es = "Salón de los Feudales",               lvl = "13-20", minL = 13, mapID = 1455, x = 32.2, y = 44.5, cont = "EK",  isNew = true },
    { key = "rol",   en = "Ruins of Lordaeron",          es = "Ruinas de Lordaeron",                 lvl = "15-22", minL = 15, mapID = 1420, x = 63.4, y = 67.4, cont = "EK",  isNew = true },
    { key = "wc",    en = "Wailing Caverns",             es = "Cuevas de los Lamentos",              lvl = "15-24", minL = 15, mapID = 1413, x = 46.0, y = 36.4, cont = "KAL" },
    { key = "dm",    en = "The Deadmines",               es = "Las Minas de la Muerte",              lvl = "17-26", minL = 17, mapID = 1436, x = 42.5, y = 71.7, cont = "EK" },
    { key = "sfk",   en = "Shadowfang Keep",             es = "Castillo de Colmillo Oscuro",         lvl = "20-30", minL = 20, mapID = 1421, x = 44.8, y = 67.8, cont = "EK" },
    { key = "bfd",   en = "Blackfathom Deeps",           es = "Cavernas de Brazanegra",              lvl = "24-32", minL = 24, mapID = 1440, x = 14.5, y = 14.2, cont = "KAL" },
    { key = "stk",   en = "The Stockade",                es = "Las Mazmorras",                       lvl = "24-32", minL = 24, mapID = 1453, x = 52.4, y = 70.0, cont = "EK" },
    { key = "esw",   en = "Excavation Site: Wetlands",   es = "Excavación: Los Humedales",           lvl = "26-33", minL = 26, mapID = 1437, x = 47.7, y = 56.2, cont = "EK",  isNew = true },
    { key = "dal",   en = "City of Dalaran",             es = "Ciudad de Dalaran",                   lvl = "28-35", minL = 28, mapID = 1416, x = 8.5,  y = 59.3, cont = "EK",  isNew = true },
    { key = "gnom",  en = "Gnomeregan",                  es = "Gnomeregan",                          lvl = "29-38", minL = 29, mapID = 1426, x = 24.3, y = 39.8, cont = "EK" },
    { key = "rfk",   en = "Razorfen Kraul",              es = "Horado Rajacieno",                    lvl = "29-38", minL = 29, mapID = 1413, x = 42.9, y = 90.2, cont = "KAL" },
    { key = "smgy",  en = "SM: Graveyard",               es = "ME: Cementerio",                      lvl = "30-38", minL = 30, mapID = 1420, x = 84.8, y = 30.4, cont = "EK" },
    { key = "smlib", en = "SM: Library",                 es = "ME: Biblioteca",                      lvl = "33-41", minL = 33, mapID = 1420, x = 85.4, y = 32.4, cont = "EK" },
    { key = "dc",    en = "The Drowned City",            es = "La Ciudad Sumergida",                 lvl = "35-42", minL = 35, mapID = 1434, x = 21.4, y = 27.9, cont = "EK",  isNew = true },
    { key = "smarm", en = "SM: Armory",                  es = "ME: Armería",                         lvl = "36-44", minL = 36, mapID = 1420, x = 82.6, y = 33.8, cont = "EK" },
    { key = "rfd",   en = "Razorfen Downs",              es = "Zahúrda Rajacieno",                   lvl = "37-46", minL = 37, mapID = 1413, x = 50.0, y = 92.0, cont = "KAL" },
    { key = "smcat", en = "SM: Cathedral",               es = "ME: Catedral",                        lvl = "38-46", minL = 38, mapID = 1420, x = 82.6, y = 33.8, cont = "EK" },
    { key = "kds",   en = "Krol'dok Stronghold",         es = "Bastión Krol'dok",                    lvl = "40-47", minL = 40, mapID = 2548, x = 37.5, y = 37.3, cont = "EK",  isNew = true },
    { key = "ulda",  en = "Uldaman",                     es = "Uldaman",                             lvl = "41-51", minL = 41, mapID = 1418, x = 44.3, y = 12.0, cont = "EK" },
    { key = "zf",    en = "Zul'Farrak",                  es = "Zul'Farrak",                          lvl = "44-54", minL = 44, mapID = 1446, x = 38.7, y = 20.0, cont = "KAL" },
    { key = "mara",  en = "Maraudon",                    es = "Maraudon",                            lvl = "46-55", minL = 46, mapID = 1443, x = 29.1, y = 62.5, cont = "KAL" },
    { key = "alcaz", en = "Alcaz Prison",                es = "Prisión de Alcaz",                    lvl = "48-55", minL = 48, mapID = 1445, x = 75.3, y = 14.1, cont = "KAL", isNew = true },
    { key = "st",    en = "Sunken Temple",               es = "Templo Sumergido",                    lvl = "50-60", minL = 50, mapID = 1435, x = 69.5, y = 53.5, cont = "EK" },
    { key = "brd",   en = "Blackrock Depths",            es = "Profundidades de Roca Negra",         lvl = "52-60", minL = 52, mapID = 1427, x = 34.8, y = 84.0, cont = "EK" },
    { key = "dme",   en = "Dire Maul: East",             es = "La Masacre: Este",                    lvl = "54-60", minL = 54, mapID = 1444, x = 59.0, y = 45.0, cont = "KAL" },
    { key = "bmh",   en = "Blackmaw Hold",               es = "Bastión Fauce Negra",                 lvl = "55-60", minL = 55, mapID = 1447, x = 38.6, y = 33.2, cont = "KAL", isNew = true },
    { key = "lbrs",  en = "Lower Blackrock Spire",       es = "Cumbre de Roca Negra (Inf.)",         lvl = "55-60", minL = 55, mapID = 1427, x = 34.8, y = 84.0, cont = "EK" },
    { key = "dmn",   en = "Dire Maul: North",            es = "La Masacre: Norte",                   lvl = "56-60", minL = 56, mapID = 1444, x = 59.0, y = 45.0, cont = "KAL" },
    { key = "dmw",   en = "Dire Maul: West",             es = "La Masacre: Oeste",                   lvl = "56-60", minL = 56, mapID = 1444, x = 59.0, y = 45.0, cont = "KAL" },
    { key = "shap",  en = "Shaper's Terrace",            es = "Bancal del Hacedor",                  lvl = "58-60", minL = 58, mapID = 1449, x = 48.1, y = 6.1,  cont = "KAL", isNew = true },
    { key = "schol", en = "Scholomance",                 es = "Scholomance",                         lvl = "58-60", minL = 58, mapID = 1422, x = 69.7, y = 73.2, cont = "EK" },
    { key = "strl",  en = "Stratholme: Living",          es = "Stratholme: Viva",                    lvl = "58-60", minL = 58, mapID = 1423, x = 27.7, y = 10.4, cont = "EK" },
    { key = "stru",  en = "Stratholme: Undead",          es = "Stratholme: No-muerta",               lvl = "58-60", minL = 58, mapID = 1423, x = 41.6, y = 17.1, cont = "EK" },
    { key = "ubrs",  en = "Upper Blackrock Spire",       es = "Cumbre de Roca Negra (Sup.)",         lvl = "59-60", minL = 59, mapID = 1427, x = 34.8, y = 84.0, cont = "EK" },
}

-- Verified WoW Forever 1.60.1 raids
Places.RAIDS = {
    { key = "barrow", en = "Barrow Deeps (10)",  es = "Profundidades del Túmulo (10)", lvl = "60", mapID = 1452, x = 49.8, y = 47.2, cont = "KAL", isNew = true },
    { key = "hyjal",  en = "Hyjal Summit (20)",  es = "Cima del Hyjal (20)",           lvl = "60", mapID = 2482, x = 85.0, y = 33.0, cont = "KAL", isNew = true },
    { key = "ony",    en = "Onyxia's Lair (40)", es = "Guarida de Onyxia (40)",        lvl = "60", mapID = 1445, x = 52.6, y = 76.8, cont = "KAL" },
}

Places.CAPITALS = {
    { key = "sw",   en = "Stormwind City", es = "Ventormenta",     faction = "A", mapID = 1453, x = 62.6, y = 72.1, cont = "EK" },
    { key = "if",   en = "Ironforge",      es = "Forjaz",          faction = "A", mapID = 1455, x = 25.8, y = 75.5, cont = "EK" },
    { key = "darn", en = "Darnassus",      es = "Darnassus",       faction = "A", mapID = 1457, x = 56.2, y = 52.0, cont = "KAL" },
    { key = "org",  en = "Orgrimmar",      es = "Orgrimmar",       faction = "H", mapID = 1454, x = 53.0, y = 65.0, cont = "KAL" },
    { key = "uc",   en = "Undercity",      es = "Entrañas",        faction = "H", mapID = 1458, x = 60.8, y = 44.5, cont = "EK" },
    { key = "tb",   en = "Thunder Bluff",  es = "Cima del Trueno", faction = "H", mapID = 1456, x = 40.4, y = 51.8, cont = "KAL" },
    { key = "bb",   en = "Booty Bay",      es = "Bahía del Botín", faction = "B", mapID = 1434, x = 27.0, y = 77.2, cont = "EK" },
    { key = "rat",  en = "Ratchet",        es = "Trinquete",       faction = "B", mapID = 1413, x = 62.6, y = 37.6, cont = "KAL" },
    { key = "gad",  en = "Gadgetzan",      es = "Gadgetzan",       faction = "B", mapID = 1446, x = 51.6, y = 26.8, cont = "KAL" },
    { key = "evl",  en = "Everlook",       es = "Vista Eterna",    faction = "B", mapID = 1452, x = 61.4, y = 38.6, cont = "KAL" },
}

Places.TRANSPORTS = {
    -- Deeprun Tram
    { key = "tram_sw", en = "Deeprun Tram (Stormwind)",    es = "Tranvía (Ventormenta)",       faction = "A", mapID = 1453, x = 69.0, y = 30.8, cont = "EK" },
    { key = "tram_if", en = "Deeprun Tram (Ironforge)",    es = "Tranvía (Forjaz)",            faction = "A", mapID = 1455, x = 76.8, y = 51.2, cont = "EK" },
    -- Boats (Alliance / Neutral)
    { key = "b_mt",    en = "Boat: Menethil -> Theramore", es = "Barco: Menethil -> Theramore",faction = "A", mapID = 1437, x = 5.0,  y = 63.5, cont = "EK" },
    { key = "b_ma",    en = "Boat: Menethil -> Auberdine", es = "Barco: Menethil -> Auberdine",faction = "A", mapID = 1437, x = 4.6,  y = 57.1, cont = "EK" },
    { key = "b_am",    en = "Boat: Auberdine -> Menethil", es = "Barco: Auberdine -> Menethil",faction = "A", mapID = 1439, x = 32.4, y = 43.8, cont = "KAL" },
    { key = "b_tm",    en = "Boat: Theramore -> Menethil", es = "Barco: Theramore -> Menethil",faction = "A", mapID = 1445, x = 71.6, y = 56.4, cont = "KAL" },
    { key = "b_br",    en = "Boat: Booty Bay -> Ratchet",  es = "Barco: Bahía Botín -> Trinquete", faction = "B", mapID = 1434, x = 25.8, y = 73.1, cont = "EK" },
    { key = "b_rb",    en = "Boat: Ratchet -> Booty Bay",  es = "Barco: Trinquete -> Bahía Botín", faction = "B", mapID = 1413, x = 63.7, y = 38.6, cont = "KAL" },
    -- Zeppelins (Horde)
    { key = "z_to",    en = "Zeppelin: Tirisfal -> Org",   es = "Zepelín: Tirisfal -> Org",    faction = "H", mapID = 1420, x = 60.7, y = 58.8, cont = "EK" },
    { key = "z_go",    en = "Zeppelin: Grom'gol -> Org",   es = "Zepelín: Grom'gol -> Org",    faction = "H", mapID = 1434, x = 31.6, y = 29.1, cont = "EK" },
    { key = "z_ou",    en = "Zeppelin: Orgrimmar -> UC/GG",es = "Zepelín: Orgrimmar -> UC/GG", faction = "H", mapID = 1411, x = 50.8, y = 13.8, cont = "KAL" },
}

local function GetFactionCode()
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    return (fac == "Horde") and "H" or "A"
end

function Places.GetFilteredList(source)
    local out = {}
    local fc = GetFactionCode()
    for i = 1, #source do
        local e = source[i]
        if not e.faction or e.faction == "B" or e.faction == fc then
            out[#out + 1] = e
        end
    end
    return out
end

function Places.IsTempTravelActive()
    return Places.tempTravel == true
end

function Places.GetTempDestination()
    local j = WF.Services and WF.Services.journey
    if j and j.finalStep and j.finalStep.title and j.finalStep.title ~= "" then
        return j.finalStep.title, j.finalStep.mapID
    end
    if Places.allyUnit and Places.allyName then
        return WF.L("Ally: ", "Aliado: ") .. Places.allyName, Places.allyLastMap
    end
    local mt = WF.Nav and WF.Nav.manualTarget
    if mt and mt.title and mt.title ~= "" then
        return mt.title, mt.mapID
    end
    local pend = Places._pendingSaved
    if pend and pend.title and pend.title ~= "" then
        return pend.title, pend.mapID
    end
    local t = WF.Nav and WF.Nav.target
    return (t and t.title) or WF.L("Destination", "Destino"), t and t.mapID
end

function Places.GetTempTitle()
    local dest = Places.GetTempDestination()
    if dest and dest ~= "" then return dest end
    local t = WF.Nav and WF.Nav.target
    return (t and t.title) or WF.L("Destination", "Destino")
end

local function SaveRecent(entry)
    if not (WF.db and entry and entry.mapID and entry.x and entry.y) then return end
    if entry.noRecent then return end
    WF.db.recentPlaces = WF.db.recentPlaces or {}
    local list = WF.db.recentPlaces
    local rec = {
        key   = entry.key,
        en    = entry.en or entry.title,
        es    = entry.es or entry.title,
        lvl   = entry.lvl,
        mapID = entry.mapID,
        x     = entry.x,
        y     = entry.y,
        cont  = entry.cont,
        isNew = entry.isNew,
    }
    for i = #list, 1, -1 do
        if list[i].mapID == rec.mapID and list[i].x == rec.x and list[i].y == rec.y then
            table.remove(list, i)
        end
    end
    table.insert(list, 1, rec)
    while #list > MAX_RECENT do
        table.remove(list)
    end
end

function Places.GetRecent()
    return (WF.db and WF.db.recentPlaces) or {}
end

local function RefreshNavVisuals()
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
    if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
    if WF.WorldMapTrail and WF.WorldMapTrail.Draw then WF.WorldMapTrail.Draw() end
    if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
    if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
end

function Places.ClearAlly()
    Places.allyUnit = nil
    Places.allyGUID = nil
    Places.allyName = nil
    Places.allyLastWX = nil
    Places.allyLastWY = nil
    Places.allyLastMap = nil
    Places.allyStep = nil
    Places.allyArrived = false
end

function Places.SaveTempTravel(step)
    local store = WF.charDb or WF.db
    if not (store and step and step.mapID and step.x and step.y) then return end
    store.activeTempTravel = {
        kind       = step.kind or "service",
        service    = step.service or "place",
        title      = step.title,
        npcName    = step.npcName,
        npcId      = step.npcId,
        mapID      = step.mapID,
        x          = step.x,
        y          = step.y,
        autoPaused = (Places.autoPaused == true),
        savedAt    = (time and time()) or 0,
    }
end

function Places.ClearState()
    Places.tempTravel = false
    Places.autoPaused = false
    Places._pendingSaved = nil
    if WF.charDb then WF.charDb.activeTempTravel = nil end
    if WF.db then WF.db.activeTempTravel = nil end
    Places.ClearAlly()
    if WF.DungeonPrep and WF.DungeonPrep.ClearQueue then
        if not (WF.DungeonPrep.IsRoutingPrep and WF.DungeonPrep.IsRoutingPrep()) then
            WF.DungeonPrep.ClearQueue()
        end
    end
end

function Places.BeginTempTravel()
    if Places.tempTravel then return end
    local wasPaused = (WF.db and WF.db.routePaused == true)
    if (not wasPaused) and WF.db then
        WF.db.routePaused = true
        Places.autoPaused = true
        if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then WF.OrchestratorPopup.Hide() end
    else
        Places.autoPaused = false
    end
    Places.tempTravel = true
end

function Places.CancelTempTravel(silent)
    local hadAny = Places.tempTravel or (Places.allyUnit ~= nil)
    local dpCfg = WF.DungeonPrep and WF.DungeonPrep.GetActivePrepConfig and WF.DungeonPrep.GetActivePrepConfig()
    local wasAutoPaused = (Places.autoPaused == true) or (dpCfg and dpCfg.autoPaused == true)
    if WF.DungeonPrep then
        if WF.DungeonPrep.ClearForNewPlace then
            WF.DungeonPrep.ClearForNewPlace(nil)
        elseif WF.DungeonPrep.ClearQueue then
            WF.DungeonPrep.ClearQueue()
        end
    end
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    Places.ClearState()
    if wasAutoPaused and WF.db then
        WF.db.routePaused = false
    end
    if WF.Services then
        WF.Services.journey = nil
        if WF.Services.ResetDismissed then
            WF.Services.ResetDismissed()
        end
    end
    if WF.Nav then
        if WF.Nav.ClearManualTarget then
            WF.Nav.ClearManualTarget(true)
        else
            WF.Nav.manualTarget = nil
            if WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
        end
    end
    if not (WF.db and WF.db.routePaused) and WF.Services and WF.Services.AutoRouteIfFar then
        local st = (WF.Services.GetRoutableTargetStep and WF.Services.GetRoutableTargetStep())
            or (WF.Router and WF.Router.steps and WF.Router.steps[1])
        if st then
            WF.Services.AutoRouteIfFar(st)
        end
    end
    RefreshNavVisuals()
    if wasAutoPaused and WF.OrchestratorPopup and WF.OrchestratorPopup.ShowIfPending then
        WF.OrchestratorPopup.ShowIfPending()
    end
    if hadAny and not silent then
        if WF.db and WF.db.routePaused then
            WF.Print(WF.L("Destination cancelled — guide remains paused.", "Destino cancelado — la guía sigue en pausa."))
        elseif wasAutoPaused then
            WF.Print(WF.L("Destination cancelled — guide resumed.", "Destino cancelado — guía reanudada."))
        else
            WF.Print(WF.L("Returned to guide route.", "De vuelta a tu ruta."))
        end
    end
end

function Places.GoToPlace(entry, skipPrep)
    if not (entry and entry.mapID and entry.x and entry.y) then return end
    if not skipPrep and entry.key and WF.DungeonPrep and WF.DungeonPrep.OpenOrRoute then
        local isDng = false
        for i = 1, #Places.DUNGEONS do
            if Places.DUNGEONS[i].key == entry.key then isDng = true; break end
        end
        if isDng then
            if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
                WF.CompanionPopup.HideIfSticky("ready:")
            end
            if WF.DungeonPrep.OpenOrRoute(entry) then
                return
            end
            if WF.CompanionPopup and WF.CompanionPopup.GetPriority and WF.CompanionPopup.GetPriority() >= 3 then
                return
            end
            local cfg = WF.DungeonPrep.GetActivePrepConfig and WF.DungeonPrep.GetActivePrepConfig()
            if cfg and cfg.key == entry.key and WF.DungeonPrep.BeginEntranceTravel then
                WF.DungeonPrep.BeginEntranceTravel(entry)
                return
            end
        end
    end
    if WF.DungeonPrep then
        if WF.DungeonPrep.ClearForNewPlace then
            WF.DungeonPrep.ClearForNewPlace(entry.key)
        elseif WF.DungeonPrep.ClearQueue then
            WF.DungeonPrep.ClearQueue()
        end
    end
    Places.ClearAlly()

    local title = WF.L(entry.en or entry.title or "Place", entry.es or entry.title or "Lugar")
    SaveRecent(entry)

    Places.BeginTempTravel()

    local step = {
        kind    = "service",
        service = "place",
        title   = title,
        npcName = title,
        mapID   = entry.mapID,
        x       = entry.x,
        y       = entry.y,
    }
    -- Activate tempTravel BEFORE GoToPoint so multi-stage Flight / Boat routing & Taxi beacon work while paused
    Places.SaveTempTravel(step)
    if WF.Services and WF.Services.GoToPoint then
        WF.Services.GoToPoint(step, false, false)
    elseif WF.Nav and WF.Nav.SetManualTarget then
        WF.Nav.SetManualTarget(step)
    end
    RefreshNavVisuals()
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then
        WF.ZoneDungeonPill.Refresh()
    end
    WF.Print(WF.L("Guiding to: |cFFFFFFFF", "Guiando a: |cFFFFFFFF") .. title .. "|r")
end

-- =============================================================================
-- Go to Ally / Seguir aliado (dynamic party & raid member tracker)
-- =============================================================================
local function ReadUnitPos(unit)
    if not (unit and UnitExists and UnitExists(unit)) then return nil, nil, nil, "gone" end
    if UnitIsConnected and not UnitIsConnected(unit) then return nil, nil, nil, "offline" end
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil, nil, nil, "nomap" end
    local mapID = C_Map.GetBestMapForUnit(unit)
    if not mapID or WF.IsSecret(mapID) then return nil, nil, nil, "instance" end
    local pos = C_Map.GetPlayerMapPosition(mapID, unit)
    if not pos then return mapID, nil, nil, "instance" end
    local x, y = pos:GetXY()
    if not x or not y or WF.IsSecret(x) or WF.IsSecret(y) then return mapID, nil, nil, "instance" end
    if x == 0 and y == 0 then return mapID, nil, nil, "instance" end
    return mapID, x * 100, y * 100, nil
end

function Places.GetGroupMembers()
    local out = {}
    local isRaid = (IsInRaid and IsInRaid()) and true or false
    local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    if count <= 0 then return out end

    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end

    local prefix = isRaid and "raid" or "party"
    local maxIdx = isRaid and count or math.min(count, 4)
    for i = 1, maxIdx do
        local unit = prefix .. i
        if UnitExists and UnitExists(unit) and not (UnitIsUnit and UnitIsUnit(unit, "player")) then
            local name = UnitName and UnitName(unit) or unit
            if WF.IsSecret(name) then name = unit end
            local _, classFile
            if UnitClass then _, classFile = UnitClass(unit) end
            local mapID, x, y, err = ReadUnitPos(unit)
            local zoneName = (mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(mapID)) or ""
            local distYd = nil
            if mapID and x and y and pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld then
                local uInst, uwx, uwy = WF.Nav.MapToWorld(mapID, x, y)
                if uInst == pInst and uwx and uwy then
                    distYd = math.floor(math.sqrt((uwx - pwx) ^ 2 + (uwy - pwy) ^ 2) + 0.5)
                end
            end
            out[#out + 1] = {
                unit      = unit,
                name      = name,
                classFile = classFile,
                mapID     = mapID,
                x         = x,
                y         = y,
                zoneName  = zoneName,
                distYd    = distYd,
                status    = err,
            }
        end
    end
    table.sort(out, function(a, b)
        local aOk = (a.status == nil) and 0 or 1
        local bOk = (b.status == nil) and 0 or 1
        if aOk ~= bOk then return aOk < bOk end
        return (a.distYd or 999999) < (b.distYd or 999999)
    end)
    return out
end

function Places.FollowAlly(unit, displayName)
    local mapID, x, y, err = ReadUnitPos(unit)
    if err or not (mapID and x and y) then
        local reason = (err == "offline") and WF.L("Player is offline.", "El jugador está desconectado.")
            or WF.L("Player is inside an instance or unavailable.", "El jugador está en una mazmorra o no disponible.")
        WF.Print(reason)
        return false
    end

    if WF.DungeonPrep then
        if WF.DungeonPrep.ClearForNewPlace then
            WF.DungeonPrep.ClearForNewPlace(nil)
        elseif WF.DungeonPrep.ClearQueue then
            WF.DungeonPrep.ClearQueue()
        end
    end
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    Places.allyUnit = unit
    local okG, guid = pcall(UnitGUID, unit)
    Places.allyGUID = (okG and guid and not WF.IsSecret(guid)) and guid or nil
    Places.allyName = displayName or (UnitName and UnitName(unit)) or unit
    Places.allyLastMap = mapID
    Places.allyArrived = false
    Places.BeginTempTravel()
    if WF.Log then
        WF.Log("PARTY", string.format("follow_ally unit=%s name=%s map=%s", tostring(unit), tostring(Places.allyName), tostring(mapID)))
    end

    local uwx, uwy = nil, nil
    if WF.Nav and WF.Nav.MapToWorld then
        _, uwx, uwy = WF.Nav.MapToWorld(mapID, x, y)
    end
    Places.allyLastWX, Places.allyLastWY = uwx, uwy

    local step = {
        kind    = "service",
        service = "ally",
        title   = WF.L("Ally: ", "Aliado: ") .. Places.allyName,
        npcName = Places.allyName,
        mapID   = mapID,
        x       = x,
        y       = y,
    }
    Places.allyStep = step
    if WF.Services and WF.Services.GoToPoint then
        WF.Services.GoToPoint(step, false, false)
    elseif WF.Nav and WF.Nav.SetManualTarget then
        WF.Nav.SetManualTarget(step)
    end
    RefreshNavVisuals()
    WF.Print(WF.L("Following ally: |cFFFFFFFF", "Siguiendo a aliado: |cFFFFFFFF") .. Places.allyName .. "|r")
    return true
end

local function ResolveAllyUnit()
    local u = Places.allyUnit
    if not u then return nil end
    local wantGuid = Places.allyGUID
    if not wantGuid or not UnitGUID then
        return (UnitExists and UnitExists(u)) and u or nil
    end
    if UnitExists and UnitExists(u) then
        local okG, g = pcall(UnitGUID, u)
        if okG and g and not WF.IsSecret(g) and g == wantGuid then
            return u
        end
    end
    local isRaid = (IsInRaid and IsInRaid()) and true or false
    local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    local prefix = isRaid and "raid" or "party"
    local maxIdx = isRaid and count or math.min(count, 4)
    for i = 1, maxIdx do
        local cand = prefix .. i
        if UnitExists and UnitExists(cand) and not (UnitIsUnit and UnitIsUnit(cand, "player")) then
            local okG, g = pcall(UnitGUID, cand)
            if okG and g and not WF.IsSecret(g) and g == wantGuid then
                Places.allyUnit = cand
                return cand
            end
        end
    end
    return nil
end

local function CheckAllyState()
    if not Places.allyUnit then return end
    local unit = ResolveAllyUnit()
    if not unit then
        if WF.Log then WF.Log("PARTY", "ally_gone name=" .. tostring(Places.allyName)) end
        WF.Print(WF.L("Stopped following ally (left group or offline).", "Dejaste de seguir al aliado (salió o desconectó)."))
        Places.CancelTempTravel(true)
        return
    end
    local mapID, x, y, err = ReadUnitPos(unit)
    if err or not (mapID and x and y) then
        if err == "gone" or err == "offline" then
            if WF.Log then WF.Log("PARTY", "ally_" .. tostring(err) .. " name=" .. tostring(Places.allyName)) end
            WF.Print(WF.L("Stopped following ally (left group or offline).", "Dejaste de seguir al aliado (salió o desconectó)."))
            Places.CancelTempTravel(true)
        end
        return
    end

    if not (WF.Nav and WF.Nav.MapToWorld) then return end
    local uInst, uwx, uwy = WF.Nav.MapToWorld(mapID, x, y)
    local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    if pInst and uInst == pInst and pwx and pwy and uwx and uwy then
        local dSq = (uwx - pwx) ^ 2 + (uwy - pwy) ^ 2
        if dSq <= (15 * 15) then
            if not Places.allyArrived then
                Places.allyArrived = true
                WF.Print(WF.L("Arrived next to ", "Llegaste junto a ") .. "|cFFFFFFFF" .. (Places.allyName or "") .. "|r — " .. WF.L("click X to cancel.", "pulsa X para cancelar."))
            end
            return
        else
            Places.allyArrived = false
        end
    end

    local moved = (mapID ~= Places.allyLastMap)
    if (not moved) and Places.allyLastWX and Places.allyLastWY and uwx and uwy then
        moved = ((uwx - Places.allyLastWX) ^ 2 + (uwy - Places.allyLastWY) ^ 2) >= (18 * 18)
    end
    if moved then
        Places.allyLastMap = mapID
        Places.allyLastWX = uwx
        Places.allyLastWY = uwy
        if Places.allyStep then
            Places.allyStep.mapID = mapID
            Places.allyStep.x = x
            Places.allyStep.y = y
            local j = WF.Services and WF.Services.journey
            if j and j.finalStep == Places.allyStep then
                if WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
            end
            if WF.Nav.manualTarget == Places.allyStep or WF.Nav.target == Places.allyStep then
                WF.Nav.ResolveTarget()
                if WF.Nav.RequestRecompute then WF.Nav.RequestRecompute() end
                if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
            end
        end
    end
end

local allyAcc = 0
local restoredTempOnce = false
local function RestoreSavedTempTravel()
    if restoredTempOnce then return end
    restoredTempOnce = true
    Places._pendingSaved = nil
    local store = WF.charDb or WF.db
    local saved = store and store.activeTempTravel
    if not (saved and saved.mapID and saved.x and saved.y) then
        Places.tempTravel = false
        return
    end
    -- Skip if DungeonPrep is already restoring its own session or player entered an instance
    if WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep() then
        Places.tempTravel = false
        store.activeTempTravel = nil
        return
    end
    if IsInInstance and select(1, IsInInstance()) then
        Places.tempTravel = false
        return
    end
    -- Expire stale saved travel older than 12 hours
    if saved.savedAt and saved.savedAt > 0 and time and (time() - saved.savedAt) > 43200 then
        Places.tempTravel = false
        store.activeTempTravel = nil
        if saved.autoPaused and WF.db then WF.db.routePaused = false end
        RefreshNavVisuals()
        return
    end
    -- If player already arrived near destination before relog, clear cleanly
    if WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld then
        local pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
        local tInst, twx, twy = WF.Nav.MapToWorld(saved.mapID, saved.x, saved.y)
        if pInst and tInst == pInst and pwx and pwy and twx and twy then
            local dSq = (twx - pwx) ^ 2 + (twy - pwy) ^ 2
            if dSq <= (35 * 35) then
                Places.tempTravel = false
                store.activeTempTravel = nil
                if saved.autoPaused and WF.db then WF.db.routePaused = false end
                RefreshNavVisuals()
                return
            end
        end
    end
    Places.tempTravel = true
    Places.autoPaused = (saved.autoPaused == true)
    if WF.db then WF.db.routePaused = true end
    local step = {
        kind    = saved.kind or "service",
        service = saved.service or "place",
        title   = saved.title,
        npcName = saved.npcName,
        npcId   = saved.npcId,
        mapID   = saved.mapID,
        x       = saved.x,
        y       = saved.y,
    }
    if WF.Services and WF.Services.GoToPoint then
        WF.Services.GoToPoint(step, false, false)
    elseif WF.Nav and WF.Nav.SetManualTarget then
        WF.Nav.SetManualTarget(step)
    end
    RefreshNavVisuals()
    if saved.title and saved.title ~= "" then
        WF.Print(WF.L("Resumed travel to: |cFFFFFFFF", "Viaje reanudado a: |cFFFFFFFF") .. saved.title .. "|r")
    end
end

local allyDriver = CreateFrame("Frame")
pcall(allyDriver.RegisterEvent, allyDriver, "GROUP_ROSTER_UPDATE")
pcall(allyDriver.RegisterEvent, allyDriver, "PLAYER_ENTERING_WORLD")
allyDriver:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        local store = WF.charDb or WF.db
        local saved = store and store.activeTempTravel
        if not restoredTempOnce and saved and saved.mapID and saved.x and saved.y then
            -- Prime Travel Card state on frame 0 so the 26px paused strip NEVER flashes!
            if not (IsInInstance and select(1, IsInInstance()))
                and not (WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep()) then
                Places.tempTravel = true
                Places.autoPaused = (saved.autoPaused == true)
                Places._pendingSaved = saved
                if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
            end
            if C_Timer and C_Timer.After then
                C_Timer.After(0.20, RestoreSavedTempTravel)
            else
                RestoreSavedTempTravel()
            end
        end
        return
    end
    if Places.allyUnit then
        CheckAllyState()
    end
end)
allyDriver:SetScript("OnUpdate", function(_, dt)
    if not Places.allyUnit then return end
    allyAcc = allyAcc + dt
    if allyAcc < 1.6 then return end
    allyAcc = 0
    CheckAllyState()
end)
