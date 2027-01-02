-- =============================================================================
-- Runepath // Core Init, Defaults, Locale & Slash Commands
-- 100% Standalone In-Site Leveling Guide for World of Warcraft: Forever
-- =============================================================================

local ADDON_NAME, WF = ...
_G.Runepath = WF

WF.Name    = ADDON_NAME
WF.Version = "2.5.2"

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
    devMode          = false,      -- Hidden account-wide developer debug menu (/rp dev)
    navWatch         = false,      -- Zero-CPU automatic 3D route dropout black-box recorder (/rp navwatch)
    routePaused      = false,      -- Pause mode: hides custom arrow & marks HUD as paused
    minimapDots      = true,       -- Animated minimap route trail
    atlasLens        = true,       -- Full World Map clustered objective & spawn pins
    armoryLens       = true,       -- Smart class/spec gear upgrade advisor & quest reward scorer
    armoryRole       = "auto",     -- "auto" | "dps" | "tank" | "heal" override
    trailStyle       = "chevron",  -- "chevron" | "ribbon" | "diamond" | "dash"
    autoAimHere      = true,       -- Silent automatic nearby turn-in/accept prioritization (220 yd)
    hideBlizzTracker = false,      -- Hide Blizzard Objective Tracker cleanly
    tooltipCursor    = false,      -- Anchor default GameTooltip to mouse cursor
    useSPF           = false,      -- Optional: opt-in via /rp spf to delegate routing to Shortest Path Forever
    animations       = true,       -- Smooth modern UI transitions & quest-complete shimmer
    autoQuest        = true,       -- Auto-accept / auto-turn-in (hold Shift to pause)
    hereRadius       = 220,        -- Fixed optimal nearby detection radius (220 yd)
    -- Appearance
    locale           = "auto",     -- "auto" (client GetLocale) | "enUS" | "esES" | ...
    theme            = "codex",
    bgOpacity        = 0.98,
    guideLocked      = false,
    guideShown       = true,
    guideExpanded    = false,      -- Tactical HUD drawer collapsed by default
    arrowLocked      = false,
    arrowScale       = 1.25,       -- Custom Arrow scale (0.60 .. 2.00)
    minimapAngle           = 215,
    hideMinimap            = false,
    welcomeShown           = false, -- First-run welcome & quick-setup screen
    ignoreConflictWarnings = false, -- Silence addon overlap notices forever
    -- Companion helpers
    companionEnabled       = true,
    companionLowRank       = true,
    companionLeftover      = true,
    companionBooks         = true,
    companionBuffThanks    = true,
    companionBranding      = true,
    autoBuffThanks         = false,
    ignoredLowRank         = {},
}

local CHAR_DEFAULTS = {
    activeMapID      = nil,
    skippedQuests    = {},
    orchPinnedMap    = nil,
    orchDismissedKey = nil,
    orchCommittedMap = nil,
    activeDungeonPrep = nil, -- persistent { key, en, es, mapID, x, y, mode, chainQ, chainTitle, autoPaused }
    activeTempTravel  = nil, -- persistent per-character Services/Places travel destination
    hiddenDungeonPills = {}, -- per-character dungeons hidden from ZoneDungeonPill via right-click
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

local bootT0 = (debugprofilestop and debugprofilestop()) or 0
WF._perfMarks = {}
WF._perfMeta  = {}
local function PerfNow()
    if debugprofilestop then
        return math.floor((debugprofilestop() - bootT0) * 10 + 0.5) / 10
    end
    return 0
end
function WF.PerfMark(tag, ms, extra)
    local t = PerfNow()
    local row = { tag = tag, t = t }
    if ms ~= nil then row.ms = math.floor(ms * 10 + 0.5) / 10 end
    if extra ~= nil then row.info = tostring(extra) end
    WF._perfMarks[#WF._perfMarks + 1] = row
    if WF.db and WF.db.debug then
        WF.db._perf = {
            at     = (date and date("%Y-%m-%d %H:%M:%S")) or "",
            marks  = WF._perfMarks,
            meta   = WF._perfMeta,
        }
    end
end
function WF.PerfPrint()
    WF.Print(WF.L("Boot profile (ms since ADDON_LOADED):", "Perfil de arranque (ms desde ADDON_LOADED):"))
    for i = 1, #WF._perfMarks do
        local m = WF._perfMarks[i]
        local d = m.ms and string.format(" (dur=%.1fms)", m.ms) or ""
        local e = m.info and (" [" .. m.info .. "]") or ""
        WF.Print(string.format("  +%.1fms %s%s%s", m.t or 0, tostring(m.tag), d, e))
    end
    if next(WF._perfMeta) then
        local parts = {}
        for k, v in pairs(WF._perfMeta) do parts[#parts + 1] = k .. "=" .. tostring(v) end
        table.sort(parts)
        WF.Print("  " .. table.concat(parts, " | "))
    end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:RegisterEvent("PLAYER_ENTERING_WORLD")
boot:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        bootT0 = (debugprofilestop and debugprofilestop()) or 0
        WF.InitDB()
        if WF.ApplyLocale and WF.db and WF.db.locale and WF.db.locale ~= "auto" then
            WF.ApplyLocale(WF.db.locale, true)
        end
        WF.PerfMark("DB_READY")
        WF.Emit("DB_READY")
    elseif event == "PLAYER_LOGIN" then
        WF.InitDB()
        WF.PerfMark("PLAYER_READY")
        WF.Emit("PLAYER_READY")
    elseif event == "PLAYER_ENTERING_WORLD" then
        WF.PerfMark("WORLD_ENTER")
        WF.Emit("WORLD_ENTER")
    end
end)

SLASH_RUNEPATH1 = "/rp"
SLASH_RUNEPATH2 = "/runepath"
SlashCmdList["RUNEPATH"] = function(msg)
    local origMsg = strtrim(msg or "")
    local cmd = origMsg:lower()
    if cmd == "guide" or cmd == "g" then
        if WF.GuideFrame then WF.GuideFrame.Toggle() end
    elseif cmd == "welcome" or cmd == "setup" then
        if WF.WelcomeFrame then WF.WelcomeFrame.Show(1) end
    elseif cmd == "lang" or cmd == "language" or cmd == "idioma" then
        if WF.RadarFrame and WF.RadarFrame.ShowLangPopup then WF.RadarFrame.ShowLangPopup() end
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
    elseif cmd == "db" or cmd:sub(1, 3) == "db " then
        local prov = WF.Data and WF.Data.GetProviderName and WF.Data.GetProviderName() or "Runepath_Data"
        local st = WF.Data and WF.Data.GetRunepathDataStats and WF.Data.GetRunepathDataStats() or nil
        WF.Print("DB: " .. prov)
        if st then
            WF.Print(string.format(
                "Runepath_Data -> loaded=%s | hits Q:%d N:%d O:%d I:%d | misses Q:%d N:%d O:%d I:%d",
                tostring(st.loaded),
                st.hits.quest, st.hits.npc, st.hits.object, st.hits.item,
                st.misses.quest, st.misses.npc, st.misses.object, st.misses.item
            ))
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
    elseif cmd == "dev" then
        if not WF.db then return end
        WF.db.devMode = not WF.db.devMode
        WF.Print(WF.db.devMode
            and WF.L("Developer Debug button enabled in /rp -> Settings (account-wide).",
                     "Botón Debug activado en /rp -> Ajustes (en toda tu cuenta).")
            or  WF.L("Developer Debug button hidden.", "Botón Debug ocultado."))
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
    elseif cmd == "navwatch" or cmd:sub(1, 9) == "navwatch " then
        if not WF.db then return end
        local sub = strtrim(cmd:sub(9))
        if sub == "on" then
            WF.db.navWatch = true
            WF.Print(WF.L("Nav Watchdog (black box) ENABLED (0 ms idle).", "Caja negra de navegación ACTIVADA (0 ms en reposo)."))
        elseif sub == "off" then
            WF.db.navWatch = false
            WF.Print(WF.L("Nav Watchdog (black box) DISABLED.", "Caja negra de navegación DESACTIVADA."))
        elseif sub == "clear" then
            WF.db._navWatch = {}
            WF.Print(WF.L("Nav Watchdog log cleared.", "Registro de caja negra borrado."))
        elseif sub == "list" then
            local list = WF.db._navWatch or {}
            WF.Print(string.format(WF.L("Nav Watchdog incidents: %d (SavedVariables -> _navWatch)",
                "Incidentes en caja negra: %d (SavedVariables -> _navWatch)"), #list))
            for i = math.max(1, #list - 4), #list do
                local e = list[i]
                WF.Print(string.format("  #%d [%s] %s (%s->%s) rsn=%s dur=%ss mov=%sy",
                    i, tostring(e.at), tostring(e.zone), tostring(e.fromKind), tostring(e.toKind),
                    tostring(e.reason), tostring(e.durationSec or "?"), tostring(e.movedYd or "?")))
            end
        else
            WF.db.navWatch = not WF.db.navWatch
            WF.Print(WF.db.navWatch
                and WF.L("Nav Watchdog (black box) ENABLED (0 ms idle).", "Caja negra de navegación ACTIVADA (0 ms en reposo).")
                or  WF.L("Nav Watchdog (black box) DISABLED.", "Caja negra de navegación DESACTIVADA."))
        end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
    elseif cmd == "navbug" or cmd:sub(1, 7) == "navbug " then
        if not WF.db then return end
        local arg = strtrim(origMsg:sub(7))
        local argLow = arg:lower()
        if argLow == "clear" then
            WF.db._navReports = {}
            WF.Print(WF.L("Saved navigation reports cleared.", "Reportes de navegación borrados."))
        elseif argLow == "list" then
            local reps = WF.db._navReports or {}
            WF.Print(string.format(WF.L("Saved nav reports: %d (in SavedVariables\\Runepath.lua -> _navReports)",
                "Reportes de nav guardados: %d (en SavedVariables\\Runepath.lua -> _navReports)"), #reps))
            for i = math.max(1, #reps - 2), #reps do
                local r = reps[i]
                WF.Print(string.format("  #%d [%s] %s/%s: %s", i, tostring(r.at), tostring(r.zone), tostring(r.subzone),
                    (r.note and r.note ~= "") and r.note or "(sin nota)"))
            end
        else
            WF.db._navReports = WF.db._navReports or {}
            local reps = WF.db._navReports
            local r1 = function(v) return (type(v) == "number") and (math.floor(v * 10 + 0.5) / 10) or nil end
            local pInst, pwx, pwy, pMap = nil, nil, nil, nil
            local px, py = nil, nil
            if WF.Nav and WF.Nav.GetPlayerWorldPos then
                pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
            end
            if WF.Engine and WF.Engine.GetPlayerPosition then
                local m2, x2, y2 = WF.Engine.GetPlayerPosition()
                if not pMap then pMap = m2 end
                px, py = x2, y2
            end
            local ax, ay = nil, nil
            if type(pwx) == "number" and type(pwy) == "number" then
                local ts = 533.3333333333334
                local orig = 32 * ts
                ax = math.floor((orig - pwy) / ts)
                ay = math.floor((orig - pwx) / ts)
            end
            local facing = (GetPlayerFacing and GetPlayerFacing()) or nil
            local outRaw = IsOutdoors and IsOutdoors()
            local swimRaw = IsSwimming and IsSwimming()
            local fallRaw = IsFalling and IsFalling()
            local rec = {
                at       = (date and date("%Y-%m-%d %H:%M:%S")) or "",
                note     = arg,
                zone     = (GetZoneText and GetZoneText()) or "",
                subzone  = (GetSubZoneText and GetSubZoneText()) or "",
                mapID    = pMap,
                x        = r1(px),
                y        = r1(py),
                instID   = pInst,
                wx       = r1(pwx),
                wy       = r1(pwy),
                trackedZ = r1(WF.Nav and WF.Nav.GetTrackedZ and WF.Nav.GetTrackedZ() or nil),
                tile     = (ax and ay) and (ax .. "," .. ay) or nil,
                indoors  = (outRaw ~= nil and not WF.IsSecret(outRaw)) and (not outRaw) or nil,
                swimming = (swimRaw ~= nil and not WF.IsSecret(swimRaw)) and (swimRaw and true or false) or false,
                falling  = (fallRaw ~= nil and not WF.IsSecret(fallRaw)) and (fallRaw and true or false) or false,
                facing   = facing and math.floor(math.deg(facing) + 0.5) or nil,
            }
            local t = WF.Nav and WF.Nav.target
            if t then
                rec.target = {
                    title    = t.title or t.name or "",
                    kind     = t.kind,
                    service  = t.service,
                    questID  = t.questID,
                    mapID    = t.mapID,
                    x        = r1(t.x),
                    y        = r1(t.y),
                    wz       = r1(t.wz),
                    dist     = r1(WF.Nav.distance),
                    targetZ  = r1(WF.Nav.targetZ),
                    deltaZ   = r1(WF.Nav.targetDeltaZ),
                    source   = WF.Nav.routeSource,
                    fallback = WF.Nav.routeFallbackLevel,
                }
            end
            local poly = WF.Nav and WF.Nav.polyline
            if poly and #poly > 0 then
                rec.ptsCount = #poly
                rec.headPts = {}
                for i = 1, math.min(12, #poly) do
                    local pt = poly[i]
                    rec.headPts[i] = { wx = r1(pt.wx), wy = r1(pt.wy), wz = r1(pt.wz) }
                end
            end
            local plog = WF.db._polyLog
            if plog and #plog > 0 then
                local lp = plog[#plog]
                rec.lastPoly = {
                    at = lp.at, ok = lp.ok, reason = lp.reason,
                    spZ = lp.spZ, gpZ = lp.gpZ, fromZ = lp.fromZ, goalZ = lp.goalZ,
                    dist = lp.dist, tc = lp.tileChanges, w = lp.waterInPath, ms = lp.ms,
                }
            end
            reps[#reps + 1] = rec
            while #reps > 200 do table.remove(reps, 1) end
            WF.Print(string.format(
                WF.L("Nav bug #%d saved (%s / %s). It writes to disk on /reload or logout.",
                     "Reporte de nav #%d guardado (%s / %s). Se guarda en disco al hacer /reload o salir."),
                #reps, rec.zone, rec.subzone
            ))
        end
    elseif cmd == "dungeonpills" or cmd == "dpills" then
        if WF.ZoneDungeonPill and WF.ZoneDungeonPill.ResetHidden then
            WF.ZoneDungeonPill.ResetHidden()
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
                if WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep() and WF.DungeonPrep.StopTracking then
                    WF.DungeonPrep.StopTracking(true)
                end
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
    elseif cmd == "unskip" or cmd == "restore" or cmd == "unskip zone" or cmd == "restore zone" then
        local R = WF.Router
        if not R then
            WF.Print("Router module not loaded.")
            return
        end
        local zoneOnly = cmd:find("zone", 1, true) and true or false
        local n
        if zoneOnly and R.activeMapID and R.ClearSkippedInMap then
            n = R.ClearSkippedInMap(R.activeMapID) or 0
            WF.Print(string.format(
                WF.L("Restored %d skipped %s in this zone and restarted the guide.",
                     "Se restauraron %d %s omitidas en esta zona y se reinició la guía."),
                n, n == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
            ))
        elseif R.ClearSkipped then
            n = R.ClearSkipped() or 0
            WF.Print(string.format(
                WF.L("Restored %d skipped %s across all zones and restarted the guide.",
                     "Se restauraron %d %s omitidas en todas las zonas y se reinició la guía."),
                n, n == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
            ))
        end
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
    elseif cmd:sub(1, 4) == "orch" or cmd:sub(1, 9) == "wayfinder" or cmd:sub(1, 2) == "wf" then
        local O = WF.Orchestrator
        if not O then
            WF.Print("Wayfinder module not loaded.")
            return
        end
        local sub = (cmd:match("^%S+%s+(.+)$") or ""):lower()
        if sub == "on" then
            if WF.SetGuideMode then WF.SetGuideMode("orch") else O.SetEnabled(true) end
        elseif sub == "off" then
            if WF.SetGuideMode then WF.SetGuideMode("zones") else O.SetEnabled(false) end
        elseif sub == "cont both" or sub == "cont ek" or sub == "cont kal" then
            local c = sub:match("^cont%s+(%S+)$")
            O.SetContinents(c)
            local lbl = (c == "ek" and WF.L("Eastern Kingdoms only", "Solo Reinos del Este"))
                or (c == "kal" and WF.L("Kalimdor only", "Solo Kalimdor"))
                or WF.L("Both continents", "Ambos continentes")
            WF.Print(string.format(WF.L("Wayfinder continents: %s", "Continentes de Wayfinder: %s"), lbl))
        elseif sub == "stay" then
            if O.UndoLastTransition and not O.UndoLastTransition() then
                if WF.Router and WF.Router.activeMapID and WF.char then
                    WF.char.orchPinnedMap = WF.Router.activeMapID
                    WF.Print(WF.L("Current zone pinned until finished.", "Zona actual fijada hasta terminarla."))
                    O.Recalculate(true)
                end
            end
        elseif sub == "diag" then
            local diag = O.GetDiagString and O.GetDiagString() or "no data"
            WF.Print("[ORCH] " .. diag)
            if WF.SaveSnapshot then WF.SaveSnapshot() end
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
    elseif cmd == "perf" then
        if WF.PerfPrint then WF.PerfPrint() end
    elseif cmd == "armory" or cmd == "gear" or cmd:sub(1, 7) == "armory " or cmd:sub(1, 5) == "gear " then
        if WF.ArmoryLens and WF.ArmoryLens.HandleSlash then
            local rawMsg = (msg or ""):match("^%s*(.-)%s*$") or ""
            local sub = rawMsg:gsub("^%S+%s*", "")
            WF.ArmoryLens.HandleSlash(sub)
        else
            WF.Print("ArmoryLens is not loaded.")
        end
    elseif cmd == "dungeonbug" or cmd:sub(1, 11) == "dungeonbug " or cmd == "dbug" or cmd:sub(1, 5) == "dbug " then
        if not WF.db then return end
        local prefixLen = (cmd:sub(1, 4) == "dbug") and 5 or 11
        local arg = strtrim(origMsg:sub(prefixLen))
        local argLow = arg:lower()
        if argLow == "clear" then
            WF.db._dungeonReports = {}
            WF.Print(WF.L("Saved dungeon reports cleared.", "Reportes de mazmorra borrados."))
        elseif argLow == "list" then
            local reps = WF.db._dungeonReports or {}
            WF.Print(string.format(WF.L("Saved dungeon reports: %d (in SavedVariables\\Runepath.lua -> _dungeonReports)",
                "Reportes de mazmorra guardados: %d (en SavedVariables\\Runepath.lua -> _dungeonReports)"), #reps))
            for i = math.max(1, #reps - 2), #reps do
                local r = reps[i]
                WF.Print(string.format("  #%d [%s] %s: %s", i, tostring(r.at), tostring(r.dungeonKey or "?"),
                    (r.note and r.note ~= "") and r.note or "(sin nota)"))
            end
        else
            WF.db._dungeonReports = WF.db._dungeonReports or {}
            local reps = WF.db._dungeonReports
            local pMap, px, py = nil, nil, nil
            if WF.Engine and WF.Engine.GetPlayerPosition then
                pMap, px, py = WF.Engine.GetPlayerPosition()
            end
            local mt = WF.Nav and WF.Nav.manualTarget or nil
            local mtSnap = mt and {
                questID       = mt.questID,
                title         = mt.title,
                service       = mt.service,
                isDungeonPrep = mt.isDungeonPrep and true or false,
                npcId         = mt.npcId,
                npcName       = mt.npcName,
                mapID         = mt.mapID,
                x             = mt.x,
                y             = mt.y,
            } or nil
            local dpSnap = (WF.DungeonPrep and WF.DungeonPrep.GetDebugSnapshot and WF.DungeonPrep.GetDebugSnapshot()) or {}
            local r1 = function(v) return (type(v) == "number") and (math.floor(v * 10 + 0.5) / 10) or nil end
            local cls = UnitClass and select(2, UnitClass("player")) or "?"
            local race = UnitRace and select(2, UnitRace("player")) or "?"
            local rep = {
                at              = (date and date("%Y-%m-%d %H:%M:%S")) or "",
                version         = tostring(WF.Version or "?"),
                note            = arg,
                faction         = (UnitFactionGroup and UnitFactionGroup("player")) or "?",
                race            = race,
                class           = cls,
                level           = (UnitLevel and UnitLevel("player")) or 0,
                mapID           = pMap,
                zone            = (GetZoneText and GetZoneText()) or "",
                subzone         = (GetSubZoneText and GetSubZoneText()) or "",
                x               = r1(px),
                y               = r1(py),
                dungeonKey      = dpSnap.dungeonKey,
                dungeonName     = dpSnap.dungeonName,
                queueActive     = dpSnap.queueActive,
                missing         = dpSnap.missing,
                active          = dpSnap.active,
                done            = dpSnap.done,
                chains          = dpSnap.chains,
                quests          = dpSnap.quests,
                manualTarget    = mtSnap,
                routePaused     = WF.db.routePaused and true or false,
                tempTravel      = (WF.Places and WF.Places.tempTravel) and true or false,
                autoPaused      = (WF.Places and WF.Places.autoPaused) and true or false,
                elites          = WF.db.elites and true or false,
                escorts         = WF.db.escorts and true or false,
                autoQuest       = WF.db.autoQuest and true or false,
                companionOn     = (WF.db.companionEnabled ~= false),
                popupShown      = (WF.CompanionPopup and WF.CompanionPopup.IsShown and WF.CompanionPopup.IsShown()) and true or false,
                popupPriority   = (WF.CompanionPopup and WF.CompanionPopup.GetPriority and WF.CompanionPopup.GetPriority()) or 0,
            }
            reps[#reps + 1] = rep
            while #reps > 30 do table.remove(reps, 1) end
            WF.Print(string.format(WF.L(
                "Dungeon report #%d saved [%s | %d miss, %d chain]. Type /reload to flush to disk.",
                "Reporte de mazmorra #%d guardado [%s | %d pend., %d cad.]. Escribe /reload para guardarlo en disco."
            ), #reps, tostring(rep.dungeonKey or "none"), rep.missing or 0, rep.chains or 0))
        end
    elseif cmd == "ranks" or cmd == "lowrank" then
        if WF.db and WF.db.companionEnabled == false then
            WF.Print(WF.L("Companion is disabled (/rp companion on).", "Companion está desactivado (/rp companion on)."))
        elseif WF.Companion and WF.Companion.ScanLowRanks then
            local found = WF.Companion.ScanLowRanks(true)
            if #found == 0 then
                WF.Print(WF.L("All spells on your bars are max rank!", "¡Todos los hechizos de tus barras están al rango máximo!"))
            end
        end
    elseif cmd == "leftover" or cmd == "bags" then
        if WF.db and WF.db.companionEnabled == false then
            WF.Print(WF.L("Companion is disabled (/rp companion on).", "Companion está desactivado (/rp companion on)."))
        elseif WF.Companion and WF.Companion.ScanLeftoverItems then
            local found = WF.Companion.ScanLeftoverItems(true)
            if #found == 0 then
                WF.Print(WF.L("No leftover quest items found in your bags.", "No hay objetos de misión sobrantes en tus bolsas."))
            end
        end
    elseif cmd == "books" then
        if WF.db and WF.db.companionEnabled == false then
            WF.Print(WF.L("Companion is disabled (/rp companion on).", "Companion está desactivado (/rp companion on)."))
        elseif WF.Companion and WF.Companion.CheckProximity then
            local bk, dist = WF.Companion.CheckProximity(true)
            if not bk then
                WF.Print(WF.L("No Library Books or chests found nearby on this map.", "No hay libros ni cofres cerca en este mapa."))
            else
                WF.Print(string.format(WF.L("Nearest: %s (~%d yd)", "Más cercano: %s (~%d yd)"), bk.name, dist or 0))
            end
        end
    elseif cmd == "dungprep" or cmd:sub(1, 9) == "dungprep " then
        local dKey = (cmd:sub(10) or ""):match("^%s*(%S+)") or "zf"
        local found = nil
        if WF.Places and WF.Places.DUNGEONS then
            for i = 1, #WF.Places.DUNGEONS do
                local d = WF.Places.DUNGEONS[i]
                if d.key == dKey then found = d; break end
            end
        end
        if found and WF.DungeonPrep and WF.DungeonPrep.GetQuestsForDungeon then
            local prep = WF.DungeonPrep.GetQuestsForDungeon(found)
            if prep and WF.CompanionPopup and WF.CompanionPopup.ShowDungeonPrep then
                WF.CompanionPopup.ShowDungeonPrep(prep)
                WF.Print(string.format("DungeonPrep [%s]: missing=%d active=%d done=%d", dKey, prep.missing, prep.active, prep.done))
            else
                WF.Print("DungeonPrep: no quests found for " .. dKey)
            end
        else
            WF.Print("Usage: /rp dungprep <key> (e.g. zf, brd, dm, bfd, smcat, mara)")
        end
    elseif cmd == "companion" or cmd:sub(1, 10) == "companion " then
        if not WF.db then return end
        local sub = (cmd:sub(11) or ""):match("^%s*(.-)%s*$") or ""
        if sub == "branding" then
            WF.db.companionBranding = (WF.db.companionBranding == false)
            WF.Print("Companion social branding: " .. (WF.db.companionBranding and "ON" or "OFF"))
        elseif sub == "autobuff" then
            WF.db.autoBuffThanks = (WF.db.autoBuffThanks ~= true)
            WF.Print("Auto buff thanks: " .. (WF.db.autoBuffThanks and "ON" or "OFF"))
            if WF.db.autoBuffThanks then
                WF.Print(WF.L("Note: On WoW Forever, whispers outside a click may be blocked by the client.", "Nota: en WoW Forever, los susurros automáticos fuera de un clic pueden ser bloqueados por el cliente."))
            end
        elseif sub == "off" then
            WF.db.companionEnabled = false
            if WF.DungeonPrep and WF.DungeonPrep.StopTracking then WF.DungeonPrep.StopTracking(true) end
            WF.Print("Runepath Companion helpers OFF.")
        elseif sub == "on" then
            WF.db.companionEnabled = true
            WF.Print("Runepath Companion helpers ON.")
        else
            WF.Print(WF.L(
                "Companion: /rp ranks | /rp leftover | /rp books | /rp dungprep <zf|brd|dm...> | /rp companion <on|off|branding|autobuff>",
                "Companion: /rp ranks | /rp leftover | /rp books | /rp dungprep <zf|brd|dm...> | /rp companion <on|off|branding|autobuff>"
            ))
        end
    elseif cmd == "dump clear" then
        if WF.db then WF.db._snapshot = nil end
        WF.Print("Diagnostic snapshot cleared from SavedVariables.")
    elseif cmd == "dump" then
        if WF.SaveSnapshot then
            WF.SaveSnapshot()
            WF.Print("Full diagnostic snapshot saved to SavedVariables\\Runepath.lua (_snapshot). Run /reload to flush to disk.")
        end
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
            "Commands: /rp (Map Radar), /rp wayfinder (Wayfinder tab), /rp setup (Setup Wizard), /rp ranks | leftover | books | dungprep <key> | dungeonbug [note] | dungeonpills | companion <on|off|branding|autobuff>, /rp navbug [note], /rp unskip, /rp pause, /rp guide, /rp reset",
            "Comandos: /rp (Radar), /rp wayfinder (Wayfinder), /rp setup (Asistente), /rp ranks | leftover | books | dungprep <clave> | dungeonbug [nota] | dungeonpills | companion <on|off|branding|autobuff>, /rp navbug [nota], /rp unskip, /rp pause, /rp guide, /rp reset"
        ))
    else
        if WF.RadarFrame then WF.RadarFrame.Toggle() end
    end
end

-- Full diagnostic snapshot persisted to RunepathDB._snapshot (SavedVariables\Runepath.lua)
local lastManualDumpAt = 0
function WF.SaveSnapshot(note, isAutoLogout)
    if not WF.db then return end
    local nowT = (GetTime and GetTime()) or 0
    if isAutoLogout and lastManualDumpAt > 0 and (nowT - lastManualDumpAt) < 120 then
        return
    end
    if not isAutoLogout then
        lastManualDumpAt = nowT
    end
    local snap = {
        at      = (date and date("%Y-%m-%d %H:%M:%S")) or "",
        version = tostring(WF.Version or "?"),
        note    = (type(note) == "string" and note ~= "") and note or nil,
    }

    local pMap, px, py = nil, nil, nil
    if WF.Engine and WF.Engine.GetPlayerPosition then
        pMap, px, py = WF.Engine.GetPlayerPosition()
    end
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end
    snap.player = {
        name    = (UnitName and UnitName("player")) or "?",
        class   = select(2, UnitClass("player")) or "?",
        faction = (UnitFactionGroup and UnitFactionGroup("player")) or "?",
        level   = (UnitLevel and UnitLevel("player")) or 0,
        mapID   = pMap,
        mapName = (pMap and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(pMap)) or "",
        x       = px and math.floor(px * 10 + 0.5) / 10 or nil,
        y       = py and math.floor(py * 10 + 0.5) / 10 or nil,
        instID  = pInst,
        wx      = pwx and math.floor(pwx + 0.5) or nil,
        wy      = pwy and math.floor(pwy + 0.5) or nil,
        guid    = (UnitGUID and UnitGUID("player")) or nil,
    }

    snap.config = {
        guideMode              = WF.db.guideMode,
        mode                   = WF.db.mode,
        elites                 = WF.db.elites,
        escorts                = WF.db.escorts,
        safeMobs               = WF.db.safeMobs,
        orchestrator           = WF.db.orchestrator,
        orchestratorContinents = WF.db.orchestratorContinents,
        routePaused            = WF.db.routePaused,
        atlasLens              = WF.db.atlasLens,
        armoryLens             = WF.db.armoryLens,
        partySync              = WF.db.partySync,
        rpDataStats            = WF.Data and WF.Data.GetRunepathDataStats and WF.Data.GetRunepathDataStats() or nil,
        dataProvider           = WF.Data and WF.Data.GetProviderName and WF.Data.GetProviderName() or nil,
    }
    if WF.char then
        snap.char = {
            activeMapID           = WF.char.activeMapID,
            orchPinnedMap         = WF.char.orchPinnedMap,
            orchCrossContDeclined = WF.char.orchCrossContDeclined,
            skippedQuests         = WF.char.skippedQuests,
        }
    end

    local qLog = {}
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local hdr = ""
        for i = 1, (C_QuestLog.GetNumQuestLogEntries() or 0) do
            local info = C_QuestLog.GetInfo(i)
            if info then
                if info.isHeader then
                    hdr = (not WF.IsSecret(info.title) and info.title) or ""
                elseif not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
                    local ready = WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(info.questID) or false
                    local objs = {}
                    if WF.Data and WF.Data.GetLiveObjectives then
                        for _, o in ipairs(WF.Data.GetLiveObjectives(info.questID) or {}) do
                            objs[#objs + 1] = tostring(o.text or "") .. (o.finished and " [OK]" or "")
                        end
                    end
                    qLog[#qLog + 1] = {
                        id     = info.questID,
                        title  = (not WF.IsSecret(info.title) and info.title) or "",
                        level  = info.level,
                        header = hdr,
                        ready  = ready,
                        objs   = objs,
                    }
                end
            end
        end
    end
    snap.questLog = qLog

    if WF.Router then
        local stepsOut = {}
        for i = 1, math.min(#(WF.Router.steps or {}), 25) do
            local s = WF.Router.steps[i]
            stepsOut[#stepsOut + 1] = {
                idx            = i,
                kind           = s.kind,
                questID        = s.questID,
                title          = s.title,
                level          = s.level,
                mobMax         = s.mobMax,
                mapID          = s.mapID,
                x              = s.x and math.floor(s.x * 10 + 0.5) / 10 or nil,
                y              = s.y and math.floor(s.y * 10 + 0.5) / 10 or nil,
                isOverLevel    = s.isOverLevel,
                crossMapTurnIn = s.crossMapTurnIn,
                turnInMapID    = s.turnInMapID,
                isBreadcrumb   = s.isBreadcrumb,
                isPassive      = s.isPassiveGather,
            }
        end
        local ev = WF.Router.zoneEval
        snap.router = {
            activeMapID = WF.Router.activeMapID,
            zoneEval    = ev and {
                avail      = ev.avail,
                availNow   = ev.availNow,
                availUnl   = ev.availUnlockedByActive,
                availChain = ev.availChain,
                active     = ev.active,
                ready      = ev.ready,
                done       = ev.done,
                total      = ev.total,
                orange     = ev.orange,
                yellow     = ev.yellow,
                green      = ev.green,
                grey       = ev.grey,
                comfyAvail = ev.comfyAvail,
                toughAvail = ev.toughAvail,
                hiddenOpt  = ev.hiddenOpt,
                hiddenHigh = ev.hiddenHigh,
                hiddenGrey = ev.hiddenGrey,
                hiddenPre  = ev.hiddenPre,
            } or nil,
            steps       = stepsOut,
            nearbyCount = WF.Router.nearby and #WF.Router.nearby or 0,
        }
    end

    snap.group = {
        inGroup    = (IsInGroup and IsInGroup()) and true or false,
        isRaid     = (IsInRaid and IsInRaid()) and true or false,
        members    = (GetNumGroupMembers and GetNumGroupMembers()) or 0,
        allyUnit   = WF.Places and WF.Places.allyUnit or nil,
        allyName   = WF.Places and WF.Places.allyName or nil,
        tempTravel = WF.Places and WF.Places.tempTravel or false,
    }

    if WF.Nav then
        local t = WF.Nav.target
        local mt = WF.Nav.manualTarget
        local j = WF.Services and WF.Services.journey
        local poly = WF.Nav.polyline
        local polyHead = nil
        if type(poly) == "table" and #poly > 0 then
            polyHead = {}
            for pi = 1, math.min(6, #poly) do
                local v = poly[pi]
                polyHead[pi] = {
                    wx   = v.wx and (math.floor(v.wx * 10 + 0.5) / 10) or nil,
                    wy   = v.wy and (math.floor(v.wy * 10 + 0.5) / 10) or nil,
                    wz   = v.wz and (math.floor(v.wz * 10 + 0.5) / 10) or nil,
                    jump = v.jump,
                }
            end
        end
        local pInstNow = (WF.Nav.GetPlayerWorldPos and select(1, WF.Nav.GetPlayerWorldPos())) or nil
        snap.nav = {
            distance      = WF.Nav.distance and math.floor(WF.Nav.distance + 0.5) or nil,
            arrived       = WF.Nav.arrived,
            sameMap       = WF.Nav.sameMap,
            routeKind     = WF.Nav.routeKind,
            fallbackLevel = WF.Nav.fallbackLevel,
            isProvisional = WF.Nav.isProvisional,
            complete      = WF.Nav.complete,
            endpointGapYd = WF.Nav.endpointGapYd and (math.floor(WF.Nav.endpointGapYd * 10 + 0.5) / 10) or nil,
            trackedZ      = (WF.Nav.GetTrackedZ and WF.Nav.GetTrackedZ()) or nil,
            targetZ       = WF.Nav.targetZ,
            is3DReady     = (pInstNow ~= nil and WF.PathEngine and WF.PathEngine.Is3DReady and WF.PathEngine.Is3DReady(pInstNow)) and true or false,
            polyCount     = poly and #poly or 0,
            polyHead      = polyHead,
            mm            = WF.MinimapTrail and WF.MinimapTrail.GetDebugInfo and WF.MinimapTrail.GetDebugInfo() or nil,
            target        = t and { kind = t.kind, questID = t.questID, title = t.title, mapID = t.mapID, x = t.x, y = t.y } or nil,
            manualTarget  = mt and { kind = mt.kind, service = mt.service, questID = mt.questID, npcName = mt.npcName, title = mt.title, mapID = mt.mapID } or nil,
            journey       = j and { stage = j.stage, isAuto = j.isAuto, destFM = j.destFM and { id = j.destFM.id, name = j.destFM.name, mapID = j.destFM.mapID } or nil } or nil,
            tempTravel    = WF.Places and WF.Places.tempTravel or false,
        }
    end

    if WF.Orchestrator then
        local O = WF.Orchestrator
        if O.Recalculate then O.Recalculate(true) end
        local zones = {}
        for _, z in pairs(O.byMap or {}) do
            zones[#zones + 1] = {
                mapID       = z.mapID,
                name        = z.name,
                cont        = z.continent,
                minL        = z.minLevel,
                maxL        = z.maxLevel,
                comfy       = z.comfyAvail,
                tough       = z.toughAvail,
                avail       = z.avail,
                availNow    = z.availNow,
                active      = z.active,
                ready       = z.ready,
                done        = z.done,
                total       = z.total,
                grey        = z.grey,
                yellow      = z.yellow,
                green       = z.green,
                score       = z.score,
                verdict     = z.verdict,
                travelTier  = z.travelTier,
                travelLabel = z.travelLabel,
            }
        end
        table.sort(zones, function(a, b) return (a.score or 0) > (b.score or 0) end)
        local adv = O.pendingAdvice
        local ltr = O.lastTransition
        local blockSummary = nil
        if type(O.blocks) == "table" then
            blockSummary = {}
            local bn = 0
            for _, b in pairs(O.blocks) do
                bn = bn + 1
                if bn <= 15 and type(b) == "table" then
                    blockSummary[#blockSummary + 1] = {
                        name   = b.name,
                        mapID  = b.mapID,
                        score  = b.score,
                        avail  = b.avail,
                        comfy  = b.comfyAvail,
                        active = b.active,
                        ready  = b.ready,
                    }
                end
            end
        end
        snap.orchestrator = {
            lastDiag       = O._lastDiag,
            pendingAdvice  = adv and { target = adv.target and adv.target.name, targetMap = adv.target and adv.target.mapID, cont = adv.targetCont, reason = adv.reason, blockSummary = adv.blockSummary } or nil,
            lastTransition = ltr and { from = ltr.fromName, to = ltr.target and ltr.target.name, reason = ltr.reason } or nil,
            blocks         = blockSummary,
            zones          = zones,
        }
    end

    WF.db._snapshot = snap
end

local snapEv = CreateFrame and CreateFrame("Frame") or nil
if snapEv and snapEv.RegisterEvent then
    snapEv:RegisterEvent("PLAYER_LOGOUT")
    snapEv:SetScript("OnEvent", function()
        if WF.db and WF.db.debug and WF.SaveSnapshot then
            pcall(WF.SaveSnapshot, nil, true)
        end
    end)
end

-- Friendly startup warning if Runepath_Data is missing or disabled in the AddOns list
StaticPopupDialogs["RUNEPATH_MISSING_DATA"] = {
    text = WF.L(
        "|cFFE0B450Runepath — Missing Database|r\n\n|cFFFFFFFFRunepath_Data|r is required for quest, NPC, and zone data.\n\nMake sure all 4 folders (Runepath, Runepath_Data, Runepath_PolyEK, Runepath_PolyKAL) are extracted into Interface\\AddOns\\ and enabled in your AddOns menu.",
        "|cFFE0B450Runepath — Falta la base de datos|r\n\nSe necesita |cFFFFFFFFRunepath_Data|r para cargar las misiones, NPCs y mapas.\n\nAsegúrate de descomprimir las 4 carpetas (Runepath, Runepath_Data, Runepath_PolyEK, Runepath_PolyKAL) en Interface\\AddOns\\ y activarlas en la lista de AddOns."
    ),
    button1 = OKAY or "OK",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- =============================================================================
-- Single Source of Truth for Guide Mode ("orch" | "zones" | "manual")
-- Keeps WF.db.orchestrator and WF.db.guideMode strictly synchronized and runs
-- one deterministic transition across Orchestrator, Router, Nav, HUD, and /rp.
-- =============================================================================
function WF.GetGuideMode()
    if not WF.db then return "orch" end
    if WF.db.orchestrator ~= false then return "orch" end
    if WF.db.guideMode == "manual" then return "manual" end
    return "zones"
end

function WF.SetGuideMode(newMode, opts)
    if not WF.db then return end
    if newMode ~= "manual" and newMode ~= "zones" and newMode ~= "orch" then return end
    opts = opts or {}

    local prevMode = WF.GetGuideMode()
    local wantOrch = (newMode == "orch")
    local wantGuide = (newMode == "manual") and "manual" or "auto"

    if (not opts.force) and (not opts.deferRebuild) and prevMode == newMode then
        return
    end

    WF.db.orchestrator = wantOrch
    WF.db.guideMode = wantGuide

    -- Clear stale auto-travel / incompatible manual focus cleanly
    if WF.Services and WF.Services.journey and WF.Services.journey.isAuto then
        WF.Services.journey = nil
        if WF.Nav then WF.Nav.manualTarget = nil end
    elseif wantGuide == "manual" and WF.Nav and WF.Nav.manualTarget and WF.Nav.manualTarget.kind == "accept" then
        WF.Nav.manualTarget = nil
    end
    if (not opts.deferRebuild) and WF.Services and WF.Services.ResetDismissed then
        WF.Services.ResetDismissed()
    end

    -- Clear stale mode-specific popups and Orchestrator state immediately
    if not wantOrch then
        if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then
            WF.OrchestratorPopup.Hide()
        end
        if WF.Orchestrator and WF.Orchestrator.ClearTransientState then
            WF.Orchestrator.ClearTransientState()
        end
    end
    if wantGuide == "manual" and WF.GuideFrame and WF.GuideFrame.HideModePopups then
        WF.GuideFrame.HideModePopups()
    end

    if opts.deferRebuild then
        WF.Emit("OPTIONS_CHANGED")
        return
    end

    if WF.Orchestrator and WF.Orchestrator.SetEnabled then
        WF.Orchestrator.SetEnabled(wantOrch, {
            skipRebuild = true,
            preservePin = (opts.preservePin ~= false),
        })
    end

    if WF.Router and WF.Router.ResetDecisionState then
        WF.Router.ResetDecisionState()
    elseif WF.Router and WF.Router.InvalidateWalkCache then
        WF.Router.InvalidateWalkCache()
    end
    if WF.Router and WF.Router.Rebuild then
        WF.Router.Rebuild(false, true)
    end
    if wantOrch and WF.Orchestrator and WF.Orchestrator.Recalculate then
        WF.Orchestrator.Recalculate(true)
    end

    if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if WF.WorldMapTrail and WF.WorldMapTrail.Draw then WF.WorldMapTrail.Draw() end
    if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end

    if WF.GuideFrame then
        if WF.GuideFrame.ApplyTheme then WF.GuideFrame.ApplyTheme() end
        if WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
    end
    if WF.RadarFrame and WF.RadarFrame.Refresh then
        WF.RadarFrame.Refresh()
    end

    if not opts.silent then
        if newMode == "manual" then
            WF.Print(WF.L("Manual mode: routing only the quests you accept.",
                          "Modo Manual: Runepath optimiza solo las misiones que aceptes."))
        elseif newMode == "zones" then
            WF.Print(WF.L("Zones mode: you pick the map, Runepath routes inside it.",
                          "Modo Zonas: tú eliges el mapa y Runepath hace la ruta dentro."))
        else
            WF.Print(WF.L("Wayfinder ON: full autopilot across your chosen continents.",
                          "Wayfinder ACTIVO: autopiloto total en los continentes elegidos."))
        end
    end
end

WF.On("PLAYER_READY", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(2.0, function()
            if WF.Data and WF.Data.IsAvailable and not WF.Data.IsAvailable() then
                WF.Print(WF.L(
                    "Runepath_Data is not loaded! Enable Runepath_Data in your AddOns list.",
                    "¡Runepath_Data no está cargada! Activa Runepath_Data en tu lista de AddOns."
                ))
                if StaticPopup_Show then
                    StaticPopup_Show("RUNEPATH_MISSING_DATA")
                end
            end
        end)
    end
end)
