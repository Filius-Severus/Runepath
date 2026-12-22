-- =============================================================================
-- Runepath // Core Init, Defaults, Locale & Slash Commands
-- 100% Standalone In-Site Leveling Guide for World of Warcraft: Forever
-- =============================================================================

local ADDON_NAME, WF = ...
_G.Runepath = WF

WF.Name    = ADDON_NAME
WF.Version = "1.5.1-beta"

local locale = (GetLocale and GetLocale()) or "enUS"
WF.IsSpanish = (locale == "esES" or locale == "esMX")

function WF.L(en, es)
    if WF.IsSpanish and es then return es end
    return en
end

function WF.IsSecret(v)
    if _G.issecretvalue and _G.issecretvalue(v) then return true end
    if _G.canaccessvalue and not _G.canaccessvalue(v) then return true end
    return false
end

-- 53-bit safe bitmask check (handles Forever race masks > 2^32 cleanly in Lua 5.1)
function WF.HasBit(mask, bitIndex1Based)
    if not mask or mask == 0 then return true end
    if not bitIndex1Based or bitIndex1Based < 1 then return true end
    local pow = 2 ^ (bitIndex1Based - 1)
    return (math.floor(mask / pow) % 2) == 1
end

local DEFAULTS = {
    -- Quest Filters
    guideMode        = "auto",     -- "auto" (full guide) | "manual" (route only your accepted quests)
    mode             = "normal",   -- "normal" | "orange" | "all"
    orchestrator           = true,       -- Runepath Orchestrator autopilot (always AUTO, balanced pace)
    orchestratorContinents = "both",     -- "both" | "ek" | "kal"
    elites           = false,
    escorts          = true,       -- Include escort quests (toggle off to hide them)
    safeMobs         = true,
    sameContFirst    = true,
    autoOpenZone     = false,
    showXpRate       = true,       -- Discreet XP/h & time-to-level micro-strip under HUD
    partySync        = true,       -- Auto-share quests & announce progress in party chat
    -- Navigation & HUD
    nav3D            = true,       -- Blizzard native 3D UserWaypoint
    customArrow      = true,       -- Runepath tactical arrow
    routePaused      = false,      -- Pause mode: hides custom arrow & marks HUD as paused
    minimapDots      = true,       -- Animated minimap route trail
    atlasLens        = true,       -- Full World Map clustered objective & spawn pins
    armoryLens       = true,       -- Smart class/spec gear upgrade advisor & quest reward scorer
    trailStyle       = "chevron",  -- "chevron" | "ribbon" | "diamond" | "dash"
    autoAimHere      = true,       -- Silent automatic nearby turn-in/accept prioritization (220 yd)
    hideBlizzTracker = false,      -- Hide Blizzard Objective Tracker cleanly
    tooltipCursor    = false,      -- Anchor default GameTooltip to mouse cursor
    useSPF           = false,      -- Optional: opt-in via /rp spf to delegate routing to Shortest Path Forever
    animations       = true,       -- Smooth modern UI transitions & quest-complete shimmer
    autoQuest        = true,       -- Auto-accept / auto-turn-in (hold Shift to pause)
    hereRadius       = 220,        -- Fixed optimal nearby detection radius (220 yd)
    -- Appearance
    theme            = "nebula",
    bgOpacity        = 0.94,
    guideLocked      = false,
    guideShown       = true,
    guideExpanded    = false,      -- Tactical HUD drawer collapsed by default
    arrowLocked      = false,
    arrowScale       = 1.25,       -- Custom Arrow scale (0.60 .. 2.00)
    minimapAngle           = 215,
    hideMinimap            = false,
    welcomeShown           = false, -- First-run welcome & quick-setup screen
    ignoreConflictWarnings = false, -- Silence addon overlap notices forever
}

local CHAR_DEFAULTS = {
    activeMapID      = nil,
    skippedQuests    = {},
    orchPinnedMap    = nil,
    orchDismissedKey = nil,
    orchCommittedMap = nil,
}

function WF.InitDB()
    if type(RunepathDB) ~= "table" then RunepathDB = {} end
    for k, v in pairs(DEFAULTS) do
        if RunepathDB[k] == nil then RunepathDB[k] = v end
    end
    if type(RunepathCharDB) ~= "table" then RunepathCharDB = {} end
    for k, v in pairs(CHAR_DEFAULTS) do
        if RunepathCharDB[k] == nil then
            RunepathCharDB[k] = (type(v) == "table") and {} or v
        end
    end
    WF.db   = RunepathDB
    WF.char = RunepathCharDB
end

local listeners = {}
function WF.On(event, fn)
    if not listeners[event] then listeners[event] = {} end
    listeners[event][#listeners[event] + 1] = fn
end

function WF.Emit(event, ...)
    local list = listeners[event]
    if not list then return end
    for i = 1, #list do
        local ok, err = pcall(list[i], ...)
        if not ok and WF.db and WF.db.debug then
            print("|cFFFF5555[Runepath Error]|r " .. tostring(event) .. ": " .. tostring(err))
        end
    end
end

function WF.Print(msg)
    print("|cFFE0B450[Runepath]|r " .. tostring(msg))
end

-- Live diagnostic ring-buffer persisted to SavedVariables (Runepath.lua)
-- Zero overhead when WF.db.debug is false (off by default for normal players).
function WF.Log(tag, msg)
    if not (WF.db and WF.db.debug) then return end
    if type(WF.db._log) ~= "table" then WF.db._log = {} end
    local log = WF.db._log
    local stamp = date and date("%H:%M:%S") or "00:00:00"
    log[#log + 1] = string.format("[%s] [%s] %s", stamp, tostring(tag), tostring(msg))
    while #log > 250 do
        table.remove(log, 1)
    end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:RegisterEvent("PLAYER_ENTERING_WORLD")
boot:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        WF.InitDB()
        WF.Emit("DB_READY")
    elseif event == "PLAYER_LOGIN" then
        WF.InitDB()
        WF.Emit("PLAYER_READY")
    elseif event == "PLAYER_ENTERING_WORLD" then
        WF.Emit("WORLD_ENTER")
    end
end)

SLASH_RUNEPATH1 = "/rp"
SLASH_RUNEPATH2 = "/runepath"
SlashCmdList["RUNEPATH"] = function(msg)
    local cmd = strtrim((msg or ""):lower())
    if cmd == "guide" or cmd == "g" then
        if WF.GuideFrame then WF.GuideFrame.Toggle() end
    elseif cmd == "welcome" then
        if WF.WelcomeFrame then WF.WelcomeFrame.Show() end
    elseif cmd == "pincheck" then
        if WF.WorldMapTrail and WF.WorldMapTrail.DebugPinCheck then WF.WorldMapTrail.DebugPinCheck() end
    elseif cmd == "npc" or cmd == "giver" then
        if WF.Auto and WF.Auto.GuideToQuestGiver then WF.Auto.GuideToQuestGiver() end
    elseif cmd == "minimap" or cmd == "mm" then
        if WF.db then
            WF.db.hideMinimap = not WF.db.hideMinimap
            if _G.RunepathMinimapButton then
                _G.RunepathMinimapButton:SetShown(not WF.db.hideMinimap)
            end
            WF.Print(WF.db.hideMinimap
                and WF.L("Minimap button hidden (/rp minimap to show).", "Botón de minimapa oculto (/rp minimap para mostrar).")
                or  WF.L("Minimap button shown.", "Botón de minimapa visible."))
        end
    elseif cmd == "spf" then
        if WF.db then
            WF.db.useSPF = (WF.db.useSPF ~= true)
            local B = WF.SPFBridge
            if not WF.db.useSPF and B then B.Cancel() end
            if WF.Nav then WF.Nav.polyline = nil; WF.Nav.ResolveTarget() end
            if B and not B.Installed() then
                WF.Print(WF.L("Shortest Path Forever is not installed; using Runepath's own routing.",
                              "Shortest Path Forever no está instalado; se usa la ruta propia de Runepath."))
            else
                WF.Print(WF.db.useSPF
                    and WF.L("Routing: Shortest Path Forever (on).", "Rutas: Shortest Path Forever (activado).")
                    or  WF.L("Routing: Runepath built-in engine.", "Rutas: motor propio de Runepath."))
            end
        end
    elseif cmd == "reset" then
        if WF.GuideFrame then WF.GuideFrame.ResetPosition() end
        if WF.RadarFrame then WF.RadarFrame.ResetPosition() end
        if WF.Arrow then WF.Arrow.ResetPosition() end
        WF.Print(WF.L("Window positions reset.", "Posiciones de ventanas restablecidas."))
    elseif cmd == "navstats" then
        if WF.NavTelemetry and WF.NavTelemetry.PrintStats then
            WF.NavTelemetry.PrintStats()
        end
        if WF.NavHazards and WF.NavHazards.GetCount then
            WF.Print(string.format(
                WF.L("Combat avoidance zones indexed: %d", "Zonas de peligro hostil indexadas: %d"),
                WF.NavHazards.GetCount()
            ))
        end
    elseif cmd == "navclear" then
        if WF.NavTelemetry and WF.NavTelemetry.Clear then
            WF.NavTelemetry.Clear()
            if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
                _G.RunepathNav3D.BumpHazardVersion()
            end
            WF.Print(WF.L("Nav telemetry cleared.", "Telemetría de navegación borrada."))
        end
    elseif cmd == "pause" or cmd == "play" or cmd == "resume" then
        if WF.db then
            if cmd == "pause" then
                WF.db.routePaused = true
            elseif cmd == "play" or cmd == "resume" then
                WF.db.routePaused = false
            else
                WF.db.routePaused = not WF.db.routePaused
            end
            if WF.db.routePaused then
                if WF.Services and WF.Services.HideTaxiBeacon then WF.Services.HideTaxiBeacon() end
                if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then WF.OrchestratorPopup.Hide() end
            else
                if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
                if WF.Services and WF.Services.AutoRouteIfFar and WF.Router and WF.Router.steps and WF.Router.steps[1] then
                    WF.Services.AutoRouteIfFar(WF.Router.steps[1])
                end
                if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
                if WF.OrchestratorPopup and WF.OrchestratorPopup.ShowIfPending then WF.OrchestratorPopup.ShowIfPending() end
            end
            if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
            if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
            if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
            if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
            WF.Print(WF.db.routePaused
                and WF.L("Route paused (arrows, minimap trail & flight marker hidden).", "Ruta pausada (flechas, rastro, marca 3D y aviso de vuelo ocultos).")
                or  WF.L("Route resumed.", "Ruta reanudada."))
        end
    elseif cmd:sub(1, 4) == "orch" then
        local O = WF.Orchestrator
        if not O then
            WF.Print("Orchestrator module not loaded.")
            return
        end
        local sub = (cmd:match("^orch%s+(.+)$") or ""):lower()
        if sub == "on" then
            O.SetEnabled(true)
            WF.Print(WF.L("Orchestrator ON (autopilot).", "Orchestrator ACTIVADO (autopiloto)."))
        elseif sub == "off" then
            O.SetEnabled(false)
            WF.Print(WF.L("Orchestrator OFF.", "Orchestrator DESACTIVADO."))
        elseif sub == "cont both" or sub == "cont ek" or sub == "cont kal" then
            local c = sub:match("^cont%s+(%S+)$")
            O.SetContinents(c)
            local lbl = (c == "ek" and WF.L("Eastern Kingdoms only", "Solo Reinos del Este"))
                or (c == "kal" and WF.L("Kalimdor only", "Solo Kalimdor"))
                or WF.L("Both continents", "Ambos continentes")
            WF.Print(string.format(WF.L("Orchestrator continents: %s", "Continentes de Orchestrator: %s"), lbl))
        elseif sub == "stay" then
            if O.UndoLastTransition and not O.UndoLastTransition() then
                if WF.Router and WF.Router.activeMapID and WF.char then
                    WF.char.orchPinnedMap = WF.Router.activeMapID
                    WF.Print(WF.L("Current zone pinned until finished.", "Zona actual fijada hasta terminarla."))
                    O.Recalculate(true)
                end
            end
        else
            O.Recalculate(true)
            if WF.RadarFrame and WF.RadarFrame.OpenTab then
                WF.RadarFrame.OpenTab("orch")
            end
        end
    elseif cmd == "atlas" then
        local A = WF.Atlas
        local N = WF.Nav
        local pInst, pwx, pwy
        if N then pInst, pwx, pwy = N.GetPlayerWorldPos() end
        local gx, gy
        if A and pwx and pwy then gx, gy = A.WorldToCell(pwx, pwy) end
        local cell = (A and pInst and gx and gy) and A.GetCell(pInst, gx, gy) or nil
        local pts = N and N.polyline and #N.polyline or 0
        WF.Print(string.format(
            "Atlas tiles: %d | inst=%s | cell=%s (%s,%s) | curve pts=%d",
            A and A.tileCount or 0, tostring(pInst), tostring(cell), tostring(gx), tostring(gy), pts
        ))
    elseif cmd == "debug clear" then
        if WF.db then WF.db._log = {} end
        WF.Print("Debug log cleared.")
    elseif cmd == "debug" then
        WF.db.debug = not WF.db.debug
        if WF.db.debug then
            local cls = select(2, UnitClass("player")) or "?"
            local lvl = UnitLevel("player") or 0
            local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player") or 0
            WF.Log("SESSION", string.format(
                "v%s | %s Lv%d map=%s | mode=%s elites=%s escorts=%s safe=%s atlas=%s armory=%s party=%s",
                tostring(WF.Version), tostring(cls), lvl, tostring(mapID),
                tostring(WF.db.mode), tostring(WF.db.elites), tostring(WF.db.escorts),
                tostring(WF.db.safeMobs), tostring(WF.db.atlasLens), tostring(WF.db.armoryLens), tostring(WF.db.partySync)
            ))
            WF.Print("Debug logging ON (SavedVariables\\Runepath.lua -> _log | /rp debug clear to reset).")
        else
            WF.Print("Debug logging OFF.")
        end
    elseif cmd == "help" then
        WF.Print(WF.L(
            "Commands: /rp (Map Radar), /rp orch (Orchestrator tab), /rp pause (Pause/Play), /rp guide (toggle HUD), /rp reset (reset positions)",
            "Comandos: /rp (Radar de Mapas), /rp orch (pestaña Orchestrator), /rp pause (Pausa/Play), /rp guide (mostrar/ocultar HUD), /rp reset (restablecer posiciones)"
        ))
    else
        if WF.RadarFrame then WF.RadarFrame.Toggle() end
    end
end

-- Friendly startup warning if LibForeverData is missing or disabled in the AddOns list
StaticPopupDialogs["RUNEPATH_MISSING_LFD"] = {
    text = WF.L(
        "|cFFE0B450Runepath — Missing Database|r\n\n|cFFFFFFFFLibForeverData|r is required for quest, NPC, and zone data.\n\nMake sure all 3 folders (Runepath, Runepath_Nav, LibForeverData) are extracted into Interface\\AddOns\\ and enabled in your AddOns menu.",
        "|cFFE0B450Runepath — Falta la base de datos|r\n\nSe necesita |cFFFFFFFFLibForeverData|r para cargar las misiones, NPCs y mapas.\n\nAsegúrate de descomprimir las 3 carpetas (Runepath, Runepath_Nav, LibForeverData) en Interface\\AddOns\\ y activarlas en la lista de AddOns."
    ),
    button1 = OKAY or "OK",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

WF.On("PLAYER_READY", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(2.0, function()
            if WF.Data and WF.Data.IsAvailable and not WF.Data.IsAvailable() then
                WF.Print(WF.L(
                    "LibForeverData is not loaded! Enable LibForeverData in your AddOns list.",
                    "¡LibForeverData no está cargada! Activa LibForeverData en tu lista de AddOns."
                ))
                if StaticPopup_Show then
                    StaticPopup_Show("RUNEPATH_MISSING_LFD")
                end
            end
        end)
    end
end)
