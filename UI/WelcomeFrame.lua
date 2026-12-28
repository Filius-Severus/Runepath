-- =============================================================================
-- Runepath // WelcomeFrame (Interactive 5-Step Onboarding Wizard)
-- Sleek, theme-reactive first-run setup guide with plain-language mode explanations,
-- live visual theme preview, and instant /rp setup replay.
-- =============================================================================

local _, WF = ...

local Welcome = {}
WF.WelcomeFrame = Welcome

local LOGO_TEX = "Interface\\AddOns\\Runepath\\Media\\welcome_logo.png"
local TOTAL_STEPS = 5
local currentStep = 1
local W = {} -- grouped widget references (keeps upvalue count low)

local frame = CreateFrame("Frame", "RunepathWelcomeFrame", UIParent, "BackdropTemplate")
frame:SetSize(576, 466)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 22)
frame:SetFrameStrata("DIALOG")
frame:SetFrameLevel(120)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
if UISpecialFrames then
    table.insert(UISpecialFrames, "RunepathWelcomeFrame")
end

local bgArt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
bgArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
bgArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)

local function GetActiveModeId()
    if WF.GetGuideMode then return WF.GetGuideMode() end
    if WF.db and WF.db.orchestrator ~= false then return "orch" end
    if WF.db and WF.db.guideMode == "manual" then return "manual" end
    return "zones"
end

local function SetGuideMode(newMode)
    if not WF.db then return end
    if WF.SetGuideMode then
        WF.SetGuideMode(newMode, { silent = true, deferRebuild = true })
    else
        WF.db.orchestrator = (newMode == "orch")
        WF.db.guideMode = (newMode == "manual") and "manual" or "auto"
        if WF.Services and WF.Services.journey and WF.Services.journey.isAuto then
            WF.Services.journey = nil
        end
        WF.Emit("OPTIONS_CHANGED")
    end
    Welcome.Refresh()
end

local function MarkShownAndClose(applyChanges)
    if WF.db then WF.db.welcomeShown = true end
    frame:Hide()
    if applyChanges then
        if WF.Auto and WF.Auto.ApplyHideBlizzTracker and WF.db then
            WF.Auto.ApplyHideBlizzTracker(not WF.db.hideBlizzTracker)
        end
        if WF.GuideFrame and WF.GuideFrame.ApplyTheme then WF.GuideFrame.ApplyTheme() end
        if WF.RadarFrame and WF.RadarFrame.ApplyTheme then WF.RadarFrame.ApplyTheme() end
        if WF.Router and WF.Router.Rebuild then WF.Router.Rebuild(false, true) end
        if WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled() and WF.Orchestrator.Recalculate then
            WF.Orchestrator.Recalculate(true)
        end
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
        if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
    end
end

frame:SetScript("OnHide", function()
    if WF.db then WF.db.welcomeShown = true end
end)

-- =============================================================================
-- Header Bar (inherits dark leather codex_header.png on Grimorio)
-- =============================================================================
local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
header:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
header:SetHeight(54)
W.header = header

local headerArt = header:CreateTexture(nil, "BACKGROUND", nil, 2)
headerArt:SetPoint("TOPLEFT", header, "TOPLEFT", 1, -1)
headerArt:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", -1, 1)
W.headerArt = headerArt

local logo = header:CreateTexture(nil, "ARTWORK")
logo:SetTexture(LOGO_TEX)
logo:SetSize(36, 36)
logo:SetPoint("LEFT", header, "LEFT", 10, 0)

local titleLbl = header:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(titleLbl, 14)
titleLbl:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -3)
titleLbl:SetText("RUNEPATH")
W.titleLbl = titleLbl

local subHdrLbl = header:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(subHdrLbl, 10)
subHdrLbl:SetPoint("TOPLEFT", titleLbl, "BOTTOMLEFT", 0, -2)
subHdrLbl:SetText(WF.L("Quick Setup", "Configuración rápida") .. "  •  v" .. tostring(WF.Version or "2.1.5"))
W.subHdrLbl = subHdrLbl

local btnClose = WF.Theme.CreateCloseButton(header, 22, function() MarkShownAndClose(true) end)
btnClose:SetPoint("RIGHT", header, "RIGHT", -10, 0)
W.btnClose = btnClose

-- =============================================================================
-- Step Progress Strip (5 clickable dots + bar + "1 / 5")
-- =============================================================================
local progBar = CreateFrame("Frame", nil, frame)
progBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 20, -8)
progBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -20, -8)
progBar:SetHeight(24)

local trackBg = progBar:CreateTexture(nil, "BACKGROUND")
trackBg:SetHeight(3)
trackBg:SetPoint("LEFT", progBar, "LEFT", 12, 0)
trackBg:SetPoint("RIGHT", progBar, "RIGHT", -60, 0)
W.trackBg = trackBg

local trackFill = progBar:CreateTexture(nil, "ARTWORK")
trackFill:SetHeight(3)
trackFill:SetPoint("LEFT", trackBg, "LEFT", 0, 0)
W.trackFill = trackFill

local stepCounter = progBar:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(stepCounter, 10.5)
stepCounter:SetPoint("RIGHT", progBar, "RIGHT", 0, 0)
stepCounter:SetJustifyH("RIGHT")
W.stepCounter = stepCounter

local stepDots = {}
for i = 1, TOTAL_STEPS do
    local d = CreateFrame("Button", nil, progBar, "BackdropTemplate")
    d:SetSize(20, 20)
    local lbl = d:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(lbl, 9.5)
    lbl:SetAllPoints(d)
    lbl:SetJustifyH("CENTER")
    lbl:SetJustifyV("MIDDLE")
    lbl:SetText(tostring(i))
    d.lbl = lbl
    d:SetScript("OnClick", function()
        currentStep = i
        Welcome.Refresh()
    end)
    stepDots[i] = d
end
W.stepDots = stepDots

-- Divider below progress strip
local topDiv = frame:CreateTexture(nil, "ARTWORK")
topDiv:SetHeight(1)
topDiv:SetPoint("TOPLEFT", progBar, "BOTTOMLEFT", -6, -6)
topDiv:SetPoint("TOPRIGHT", progBar, "BOTTOMRIGHT", 6, -6)
W.topDiv = topDiv

-- Page container
local content = CreateFrame("Frame", nil, frame)
content:SetPoint("TOPLEFT", topDiv, "BOTTOMLEFT", 0, -10)
content:SetPoint("TOPRIGHT", topDiv, "BOTTOMRIGHT", 0, -10)
content:SetHeight(304)

local pages = {}
for i = 1, TOTAL_STEPS do
    local pg = CreateFrame("Frame", nil, content)
    pg:SetAllPoints(content)
    pg:Hide()
    pages[i] = pg
end
W.pages = pages

local function MakePageHeader(pg, heading, sub)
    local h = pg:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(h, 13.5)
    h:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, 0)
    h:SetPoint("TOPRIGHT", pg, "TOPRIGHT", -6, 0)
    h:SetJustifyH("LEFT")
    h:SetText(heading)

    local s = pg:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(s, 10)
    s:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    s:SetPoint("TOPRIGHT", pg, "TOPRIGHT", -6, 0)
    s:SetJustifyH("LEFT")
    s:SetWordWrap(true)
    s:SetText(sub)
    return h, s
end

-- =============================================================================
-- STEP 1: Choose Your Guide Mode (plain-language cards + Orchestrator continents)
-- =============================================================================
do
    local pg = pages[1]
    W.p1Title, W.p1Sub = MakePageHeader(
        pg,
        WF.L("How do you want me to guide you?", "¿Cómo quieres que te guíe?"),
        WF.L("Pick your style — you can switch modes anytime from the Guide HUD.", "Elige tu estilo — puedes cambiar de modo cuando quieras desde la caja de la guía.")
    )

    local MODES = {
        {
            id    = "orch",
            title = WF.L("Orchestrator", "Orchestrator"),
            badge = WF.L("RECOMMENDED", "RECOMENDADO"),
            desc  = WF.L(
                "You just play; I handle the route. I pick the best zone for your level, guide every step, and tell you before switching when a map runs dry. Want to finish a zone? Just click Stay Here.",
                "Tú solo juega; yo me encargo de la ruta. Elijo el mejor mapa para tu nivel, te guío paso a paso y te aviso antes de cambiar cuando ya no compensa. Si quieres quedarte, pulsa Quedarme aquí."
            ),
        },
        {
            id    = "zones",
            title = WF.L("Zones", "Zonas"),
            badge = nil,
            desc  = WF.L(
                "You pick the map and I optimize everything inside it. I will never switch zones on my own — open /rp whenever you want to head somewhere new.",
                "Tú eliges el mapa y yo optimizo todo lo que hay dentro. No te cambiaré de zona por mi cuenta: cuando quieras irte a otro sitio, abres /rp y eliges el siguiente."
            ),
        },
        {
            id    = "manual",
            title = WF.L("Manual", "Manual"),
            badge = nil,
            desc  = WF.L(
                "Great if you already picked your quests or play in a group. I will not ask you to pick new quests — I only order and guide what is already in your log.",
                "Ideal si ya llevas tus misiones cogidas o juegas en grupo. No te mando coger misiones nuevas: solo te ordeno y guío para completar y entregar lo que ya tienes."
            ),
        },
    }

    W.modeCards = {}
    for idx, m in ipairs(MODES) do
        local c = CreateFrame("Button", nil, pg, "BackdropTemplate")
        c:SetSize(528, 68)
        c:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, -42 - (idx - 1) * 74)
        c._modeId = m.id

        local dot = c:CreateTexture(nil, "OVERLAY", nil, 2)
        dot:SetSize(12, 12)
        dot:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -12)
        dot:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        c.dot = dot

        local t = c:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(t, 12)
        t:SetPoint("LEFT", dot, "RIGHT", 8, 0)
        t:SetText(m.title)
        c.title = t

        if m.badge then
            local badge = CreateFrame("Frame", nil, c, "BackdropTemplate")
            badge:SetSize(102, 17)
            badge:SetPoint("LEFT", t, "RIGHT", 8, 0)
            local bl = badge:CreateFontString(nil, "OVERLAY")
            WF.Theme.SetFont(bl, 8.5)
            bl:SetAllPoints(badge)
            bl:SetJustifyH("CENTER")
            bl:SetJustifyV("MIDDLE")
            bl:SetText(m.badge)
            badge.lbl = bl
            c.badge = badge
        end

        local d = c:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(d, 9.5)
        d:SetPoint("TOPLEFT", c, "TOPLEFT", 32, -29)
        d:SetPoint("RIGHT", c, "RIGHT", -12, 0)
        d:SetJustifyH("LEFT")
        d:SetWordWrap(true)
        d:SetText(m.desc)
        c.desc = d

        c:SetScript("OnClick", function() SetGuideMode(m.id) end)
        W.modeCards[idx] = c
    end

    -- Inline continent selector (shown only when Orchestrator is selected)
    local contRow = CreateFrame("Frame", nil, pg)
    contRow:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, -266)
    contRow:SetPoint("TOPRIGHT", pg, "TOPRIGHT", -6, -266)
    contRow:SetHeight(28)
    W.contRow = contRow

    local contLbl = contRow:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(contLbl, 10)
    contLbl:SetPoint("LEFT", contRow, "LEFT", 2, 0)
    contLbl:SetText(WF.L("Where should Orchestrator route you?", "¿Por dónde quieres que te lleve Orchestrator?"))
    W.contLbl = contLbl

    W.contBtns = {}
    local CONTS = {
        { id = "both", label = WF.L("Both", "Ambos"),      w = 78 },
        { id = "ek",   label = WF.L("EK Only", "Solo RE"), w = 86 },
        { id = "kal",  label = WF.L("Kalimdor", "Solo KAL"), w = 86 },
    }
    for i = #CONTS, 1, -1 do
        local info = CONTS[i]
        local b = WF.Theme.CreateButton(contRow, info.w, 24, info.label)
        if i == #CONTS then
            b:SetPoint("RIGHT", contRow, "RIGHT", 0, 0)
        else
            b:SetPoint("RIGHT", W.contBtns[i + 1], "LEFT", -6, 0)
        end
        b._contId = info.id
        b:SetScript("OnClick", function()
            if WF.Orchestrator and WF.Orchestrator.SetContinents then
                WF.Orchestrator.SetContinents(info.id)
            elseif WF.db then
                WF.db.orchestratorContinents = info.id
            end
            Welcome.Refresh()
        end)
        W.contBtns[i] = b
    end
end

-- =============================================================================
-- STEP 2: Quest Difficulty & Optional Types
-- =============================================================================
do
    local pg = pages[2]
    W.p2Title, W.p2Sub = MakePageHeader(
        pg,
        WF.L("Which quests do you want to see?", "¿Qué misiones quieres ver?"),
        WF.L("Balances leveling speed, challenge, and completionism.", "Equilibra velocidad de subida, dificultad y completismo.")
    )

    local DIFFS = {
        {
            id    = "normal",
            title = WF.L("Green + Yellow", "Verdes + Amarillas"),
            desc  = WF.L("Recommended. Best pace and smooth solo leveling.", "Recomendado. Mejor ritmo y leveo en solitario cómodo."),
        },
        {
            id    = "orange",
            title = WF.L("+ Orange (+4)", "+ Naranjas (+4)"),
            desc  = WF.L("Pushes into tougher quests up to 4 levels above you.", "Incluye misiones más exigentes hasta 4 niveles por encima."),
        },
        {
            id    = "all",
            title = WF.L("All (+Grey)", "Todas (+Grises)"),
            desc  = WF.L("Completionist mode: shows low-level grey quests too.", "Modo completista: muestra también las misiones grises."),
        },
    }
    W.diffCards = {}
    for idx, m in ipairs(DIFFS) do
        local c = CreateFrame("Button", nil, pg, "BackdropTemplate")
        c:SetSize(170, 88)
        c:SetPoint("TOPLEFT", pg, "TOPLEFT", 6 + (idx - 1) * 179, -52)
        c._mode = m.id

        local t = c:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(t, 11)
        t:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -14)
        t:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -14)
        t:SetJustifyH("CENTER")
        t:SetText(m.title)
        c.title = t

        local d = c:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(d, 9.5)
        d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
        d:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, 0)
        d:SetJustifyH("CENTER")
        d:SetWordWrap(true)
        d:SetText(m.desc)
        c.desc = d

        c:SetScript("OnClick", function()
            if WF.db then WF.db.mode = m.id end
            WF.Emit("OPTIONS_CHANGED")
            Welcome.Refresh()
        end)
        W.diffCards[idx] = c
    end

    local function MakeToggleCard(parent, yOff, key, titleTxt, descTxt)
        local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        card:SetSize(528, 60)
        card:SetPoint("TOPLEFT", parent, "TOPLEFT", 6, yOff)

        local sw = WF.Theme.CreatePillSwitch(card, 204, 24, titleTxt)
        sw:SetPoint("LEFT", card, "LEFT", 12, 0)

        local ds = card:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(ds, 9.5)
        ds:SetPoint("LEFT", sw, "RIGHT", 14, 0)
        ds:SetPoint("RIGHT", card, "RIGHT", -12, 0)
        ds:SetJustifyH("LEFT")
        ds:SetWordWrap(true)
        ds:SetText(descTxt)

        sw:SetScript("OnClick", function()
            if not WF.db then return end
            WF.db[key] = (WF.db[key] ~= true)
            WF.Emit("OPTIONS_CHANGED")
            Welcome.Refresh()
        end)
        return { card = card, sw = sw, desc = ds, key = key }
    end

    W.p2Toggles = {
        MakeToggleCard(pg, -156, "elites",
            WF.L("Opt / Elites", "Opt / Élites"),
            WF.L("Include group and elite quests that may require help from other players.",
                 "Incluye misiones de grupo y élite que suelen necesitar ayuda.")),
        MakeToggleCard(pg, -226, "escorts",
            WF.L("Escort Quests", "Misiones Escolta"),
            WF.L("Include NPC escort and rescue quests. Turn off if you prefer skipping slow escorts.",
                 "Incluye escoltas y rescates. Desactívalo si prefieres evitar escoltas lentas.")),
    }
end

-- =============================================================================
-- STEP 3: Smart Helpers & Automation
-- =============================================================================
do
    local pg = pages[3]
    W.p3Title, W.p3Sub = MakePageHeader(
        pg,
        WF.L("Smart helpers & automation", "Ayudas inteligentes y automatización"),
        WF.L("Turn on only what makes your leveling smoother.", "Activa solo lo que te haga el leveo más cómodo.")
    )

    local function MakeHelperCard(yOff, key, titleTxt, descTxt, onToggle)
        local card = CreateFrame("Frame", nil, pg, "BackdropTemplate")
        card:SetSize(528, 56)
        card:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, yOff)

        local sw = WF.Theme.CreatePillSwitch(card, 208, 24, titleTxt)
        sw:SetPoint("LEFT", card, "LEFT", 12, 0)

        local ds = card:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(ds, 9.5)
        ds:SetPoint("LEFT", sw, "RIGHT", 14, 0)
        ds:SetPoint("RIGHT", card, "RIGHT", -12, 0)
        ds:SetJustifyH("LEFT")
        ds:SetWordWrap(true)
        ds:SetText(descTxt)

        sw:SetScript("OnClick", function()
            if not WF.db then return end
            if onToggle then
                onToggle()
            else
                WF.db[key] = (WF.db[key] ~= true)
            end
            WF.Emit("OPTIONS_CHANGED")
            Welcome.Refresh()
        end)
        return { card = card, sw = sw, desc = ds, key = key }
    end

    W.p3Toggles = {
        MakeHelperCard(-46, "autoQuest",
            WF.L("Auto Accept/TurnIn", "Auto-Aceptar/Entr."),
            WF.L("Accepts and hands in quests automatically. Hold Shift anytime to pause it.",
                 "Acepta y entrega misiones al instante. Mantén Shift para pausarlo.")),
        MakeHelperCard(-108, "armoryLens",
            WF.L("Armory Lens", "Armory Lens"),
            WF.L("Detects gear upgrades in your bags and offers a clean 1-click Equip popup.",
                 "Detecta mejoras de equipo en tus bolsas con botón de equipar en 1 clic.")),
        MakeHelperCard(-170, "atlasLens",
            WF.L("Atlas Lens", "Atlas Lens"),
            WF.L("Shows clustered quest and objective pins across the full World Map (M).",
                 "Muestra pines agrupados de misiones y objetivos en el mapa del mundo (M).")),
        MakeHelperCard(-232, "hideBlizzTracker",
            WF.L("Hide Blizz Tracker", "Ocultar Tracker Blizz"),
            WF.L("Hides Blizzard's default tracker so only Runepath's guide stays on screen.",
                 "Oculta el rastreador de Blizzard para dejar solo la caja de Runepath."),
            function()
                if WF.Auto and WF.Auto.GetBlizzTrackerConflictInfo then
                    local mgr, detail = WF.Auto.GetBlizzTrackerConflictInfo()
                    if mgr then
                        StaticPopup_Show("RUNEPATH_TRACKER_CONFLICT", mgr, detail)
                        return
                    end
                end
                WF.db.hideBlizzTracker = (WF.db.hideBlizzTracker ~= true)
                if WF.Auto and WF.Auto.ApplyHideBlizzTracker then
                    WF.Auto.ApplyHideBlizzTracker(not WF.db.hideBlizzTracker)
                end
            end),
    }
end

-- =============================================================================
-- STEP 4: Visual Style & Navigation (Live Theme Preview!)
-- =============================================================================
do
    local pg = pages[4]
    W.p4Title, W.p4Sub = MakePageHeader(
        pg,
        WF.L("Style & navigation", "Aspecto y navegación"),
        WF.L("Click any theme to preview it live right here.", "Pulsa cualquier tema para verlo en vivo aquí mismo.")
    )

    W.themeBtns = {}
    for idx, id in ipairs(WF.Theme.ORDER) do
        local col = (idx - 1) % 4
        local row = math.floor((idx - 1) / 4)
        local b = WF.Theme.CreateButton(pg, 126, 24, WF.Theme.GetName(id))
        b:SetPoint("TOPLEFT", pg, "TOPLEFT", 6 + col * 134, -44 - row * 30)
        b._themeId = id

        local pal = WF.Theme.PALETTES[id]
        local sw = b:CreateTexture(nil, "OVERLAY", nil, 2)
        sw:SetSize(7, 7)
        sw:SetPoint("LEFT", b, "LEFT", 6, 0)
        sw:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        if pal and pal.accent then
            sw:SetVertexColor(pal.accent[1], pal.accent[2], pal.accent[3], 1.0)
        end
        WF.Theme.SetFont(b.label, 9.5)
        b.label:ClearAllPoints()
        b.label:SetPoint("LEFT", sw, "RIGHT", 4, 0)
        b.label:SetPoint("RIGHT", b, "RIGHT", -3, 0)
        b.label:SetJustifyH("LEFT")

        b:SetScript("OnClick", function()
            WF.Theme.Select(id)
            Welcome.ApplyTheme()
            Welcome.Refresh()
        end)
        W.themeBtns[idx] = b
    end

    local styleHdr = pg:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(styleHdr, 10)
    styleHdr:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, -184)
    styleHdr:SetText(WF.L("MINIMAP STYLE", "ESTILO MINIMAPA"))
    W.styleHdr = styleHdr

    local TRAIL_STYLES = {
        { id = "chevron", en = "Chevrons »", es = "Chevrons »" },
        { id = "ribbon",  en = "Laser Line", es = "Cinta Luz"  },
        { id = "diamond", en = "Crystals",   es = "Cristales"  },
        { id = "dash",    en = "Tactical —", es = "Trazos —"   },
    }
    W.trailBtns = {}
    for idx, st in ipairs(TRAIL_STYLES) do
        local b = WF.Theme.CreateButton(pg, 126, 24, WF.L(st.en, st.es))
        b:SetPoint("TOPLEFT", pg, "TOPLEFT", 6 + (idx - 1) * 134, -202)
        b._trailId = st.id
        b:SetScript("OnClick", function()
            if WF.db then WF.db.trailStyle = st.id end
            if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
            Welcome.Refresh()
        end)
        W.trailBtns[idx] = b
    end

    local swArrow = WF.Theme.CreatePillSwitch(pg, 258, 28, WF.L("Custom Arrow", "Flecha Custom"))
    swArrow:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, -248)
    swArrow:SetScript("OnClick", function()
        if WF.db then WF.db.customArrow = (WF.db.customArrow ~= true) end
        WF.Emit("OPTIONS_CHANGED")
        Welcome.Refresh()
    end)

    local swNav3D = WF.Theme.CreatePillSwitch(pg, 258, 28, WF.L("3D Navigation", "Navegación 3D"))
    swNav3D:SetPoint("LEFT", swArrow, "RIGHT", 12, 0)
    swNav3D:SetScript("OnClick", function()
        if WF.db then WF.db.nav3D = (WF.db.nav3D ~= true) end
        WF.Emit("OPTIONS_CHANGED")
        Welcome.Refresh()
    end)

    W.p4Arrow = swArrow
    W.p4Nav3D = swNav3D
end

-- =============================================================================
-- STEP 5: Summary & Reminder
-- =============================================================================
do
    local pg = pages[5]
    W.p5Title, W.p5Sub = MakePageHeader(
        pg,
        WF.L("You are all set!", "¡Todo listo para empezar!"),
        WF.L("Here is a quick summary of your setup:", "Aquí tienes un resumen rápido de tu configuración:")
    )

    local sumCard = CreateFrame("Frame", nil, pg, "BackdropTemplate")
    sumCard:SetSize(528, 134)
    sumCard:SetPoint("TOPLEFT", pg, "TOPLEFT", 6, -48)
    W.sumCard = sumCard

    W.sumRows = {}
    local ROW_KEYS = {
        WF.L("Mode:", "Modo:"),
        WF.L("Quests:", "Misiones:"),
        WF.L("Helpers:", "Ayudas:"),
        WF.L("Style:", "Estilo:"),
    }
    for i = 1, 4 do
        local kLbl = sumCard:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(kLbl, 10.5)
        kLbl:SetPoint("TOPLEFT", sumCard, "TOPLEFT", 16, -16 - (i - 1) * 28)
        kLbl:SetWidth(94)
        kLbl:SetJustifyH("LEFT")
        kLbl:SetText(ROW_KEYS[i])

        local vLbl = sumCard:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(vLbl, 10.5)
        vLbl:SetPoint("LEFT", kLbl, "RIGHT", 8, 0)
        vLbl:SetPoint("RIGHT", sumCard, "RIGHT", -16, 0)
        vLbl:SetJustifyH("LEFT")
        vLbl:SetWordWrap(false)

        W.sumRows[i] = { k = kLbl, v = vLbl }
    end

    local remCard = CreateFrame("Frame", nil, pg, "BackdropTemplate")
    remCard:SetSize(528, 56)
    remCard:SetPoint("TOPLEFT", sumCard, "BOTTOMLEFT", 0, -14)
    W.remCard = remCard

    local remLbl = remCard:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(remLbl, 10)
    remLbl:SetPoint("TOPLEFT", remCard, "TOPLEFT", 14, -10)
    remLbl:SetPoint("BOTTOMRIGHT", remCard, "BOTTOMRIGHT", -14, 10)
    remLbl:SetJustifyH("CENTER")
    remLbl:SetJustifyV("MIDDLE")
    remLbl:SetWordWrap(true)
    remLbl:SetText(WF.L(
        "You can change any setting anytime by clicking the RP minimap button or typing /rp.\nTo run this setup wizard again anytime, type /rp setup.",
        "Puedes cambiar cualquier ajuste cuando quieras pulsando el botón RP del minimapa o escribiendo /rp.\nSi quieres volver a abrir este asistente, escribe /rp setup."
    ))
    W.remLbl = remLbl
end

-- =============================================================================
-- Footer Navigation Bar
-- =============================================================================
local botDiv = frame:CreateTexture(nil, "ARTWORK")
botDiv:SetHeight(1)
botDiv:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 48)
botDiv:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 48)
W.botDiv = botDiv

local btnSkip = WF.Theme.CreateButton(frame, 84, 26, WF.L("Skip", "Saltar"))
btnSkip:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 16, 12)
btnSkip:SetScript("OnClick", function() MarkShownAndClose(true) end)
W.btnSkip = btnSkip

local btnNext = WF.Theme.CreateButton(frame, 184, 26, WF.L("Next", "Siguiente"))
btnNext:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 12)
btnNext:SetScript("OnClick", function()
    if currentStep < TOTAL_STEPS then
        currentStep = currentStep + 1
        Welcome.Refresh()
    else
        MarkShownAndClose(true)
    end
end)
W.btnNext = btnNext

local btnBack = WF.Theme.CreateButton(frame, 92, 26, WF.L("Back", "Atrás"))
btnBack:SetPoint("RIGHT", btnNext, "LEFT", -8, 0)
btnBack:SetScript("OnClick", function()
    if currentStep > 1 then
        currentStep = currentStep - 1
        Welcome.Refresh()
    end
end)
W.btnBack = btnBack

-- =============================================================================
-- Theme & Refresh
-- =============================================================================
local function LayoutProgressDots()
    local span = math.max(100, (trackBg:GetWidth() or 460))
    for i = 1, TOTAL_STEPS do
        local d = stepDots[i]
        d:ClearAllPoints()
        local frac = (i - 1) / (TOTAL_STEPS - 1)
        d:SetPoint("CENTER", trackBg, "LEFT", math.floor(span * frac + 0.5), 0)
    end
    local fillFrac = (currentStep - 1) / (TOTAL_STEPS - 1)
    trackFill:SetWidth(math.max(1, math.floor(span * fillFrac + 0.5)))
end

function Welcome.ApplyTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.88, WF.Theme.GetOpacity())
    local surf = p.surface or p.header

    WF.Theme.StyleBox(frame, p.bg, p.accent, op)
    WF.Theme.ApplyArt(bgArt, op)

    -- Header bar: dark bookbinder leather on Grimorio, p.header on dark themes
    WF.Theme.StyleBox(header, p.header, p.border, 0.98)
    if p.headerArt then
        W.headerArt:SetTexture(p.headerArt)
        W.headerArt:SetAlpha(0.95)
        W.headerArt:Show()
    else
        W.headerArt:Hide()
    end
    W.titleLbl:SetTextColor(p.isLight and 0.98 or p.accent[1], p.isLight and 0.89 or p.accent[2], p.isLight and 0.66 or p.accent[3])
    W.subHdrLbl:SetTextColor(p.isLight and 0.84 or p.textDim[1], p.isLight and 0.74 or p.textDim[2], p.isLight and 0.56 or p.textDim[3])
    WF.Theme.ApplyFontShadow(W.titleLbl, false)
    WF.Theme.ApplyFontShadow(W.subHdrLbl, false)
    W.btnClose:ApplyTheme()

    W.trackBg:SetColorTexture(p.border[1], p.border[2], p.border[3], 0.45)
    W.trackFill:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.95)
    W.stepCounter:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    WF.Theme.ApplyFontShadow(W.stepCounter, p.isLight)

    W.topDiv:SetColorTexture(p.border[1], p.border[2], p.border[3], 0.50)
    W.botDiv:SetColorTexture(p.border[1], p.border[2], p.border[3], 0.50)

    for _, fs in ipairs({
        W.p1Title, W.p2Title, W.p3Title, W.p4Title, W.p5Title,
        W.contLbl, W.styleHdr,
    }) do
        fs:SetTextColor(p.text[1], p.text[2], p.text[3])
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end
    for _, fs in ipairs({ W.p1Sub, W.p2Sub, W.p3Sub, W.p4Sub, W.p5Sub }) do
        fs:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end

    WF.Theme.StyleBox(W.sumCard, surf, p.border, 0.92)
    WF.Theme.StyleBox(W.remCard, p.isLight and { 0.87, 0.76, 0.55, 0.94 } or p.card, p.accent, 0.94)
    W.remLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    WF.Theme.ApplyFontShadow(W.remLbl, p.isLight)
    for _, r in ipairs(W.sumRows) do
        r.k:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
        r.v:SetTextColor(p.text[1], p.text[2], p.text[3])
        WF.Theme.ApplyFontShadow(r.k, p.isLight)
        WF.Theme.ApplyFontShadow(r.v, p.isLight)
    end

    W.btnSkip:ApplyTheme()
    W.btnBack:ApplyTheme()
    W.btnNext:SetActive(true, p.accent)
end

local function BuildSummaryText()
    local cfg = WF.db or {}
    local modeId = GetActiveModeId()
    local modeTxt
    if modeId == "orch" then
        local c = cfg.orchestratorContinents or "both"
        local cTxt = (c == "ek") and WF.L("EK Only", "Solo RE")
            or (c == "kal") and WF.L("Kalimdor", "Solo KAL")
            or WF.L("Both", "Ambos")
        modeTxt = "Orchestrator  (" .. cTxt .. ")"
    elseif modeId == "manual" then
        modeTxt = WF.L("Manual", "Manual")
    else
        modeTxt = WF.L("Zones", "Zonas")
    end

    local diffTxt = (cfg.mode == "orange") and WF.L("+ Orange (+4)", "+ Naranjas (+4)")
        or (cfg.mode == "all") and WF.L("All (+Grey)", "Todas (+Grises)")
        or WF.L("Green + Yellow", "Verdes + Amarillas")
    local qTxt = diffTxt
        .. "  •  " .. WF.L("Elites", "Élites") .. ": " .. (cfg.elites and "ON" or "OFF")
        .. "  •  " .. WF.L("Escorts", "Escoltas") .. ": " .. ((cfg.escorts ~= false) and "ON" or "OFF")

    local helpers = {}
    if cfg.autoQuest ~= false then helpers[#helpers + 1] = WF.L("Auto-Quest", "Auto-Misión") end
    if cfg.armoryLens ~= false then helpers[#helpers + 1] = "Armory Lens" end
    if cfg.atlasLens ~= false then helpers[#helpers + 1] = "Atlas Lens" end
    if cfg.hideBlizzTracker then helpers[#helpers + 1] = WF.L("Clean HUD", "HUD limpio") end
    local hTxt = (#helpers > 0) and table.concat(helpers, "  •  ") or WF.L("None", "Ninguna")

    local tName = WF.Theme.GetName(cfg.theme or "codex")
    local stMap = {
        chevron = WF.L("Chevrons »", "Chevrons »"),
        ribbon  = WF.L("Laser Line", "Cinta Luz"),
        diamond = WF.L("Crystals", "Cristales"),
        dash    = WF.L("Tactical —", "Trazos —"),
    }
    local sTxt = tName .. "  •  " .. (stMap[cfg.trailStyle or "chevron"] or stMap.chevron)
        .. ((cfg.customArrow ~= false) and ("  •  " .. WF.L("Arrow", "Flecha")) or "")

    return modeTxt, qTxt, hTxt, sTxt
end

function Welcome.Refresh()
    local cfg = WF.db or {}
    local p = WF.Theme.Get()
    local surf = p.surface or p.header

    for i = 1, TOTAL_STEPS do
        pages[i]:SetShown(i == currentStep)
        local d = stepDots[i]
        if i == currentStep then
            WF.Theme.StyleBox(d, p.accent, p.isLight and { 0.36, 0.22, 0.08, 1 } or p.text, 0.98)
            d.lbl:SetTextColor(1.0, 0.97, 0.88)
            WF.Theme.ApplyFontShadow(d.lbl, false)
        elseif i < currentStep then
            WF.Theme.StyleBox(d, p.isLight and { 0.43, 0.28, 0.13, 0.95 } or { p.accent[1] * 0.35, p.accent[2] * 0.35, p.accent[3] * 0.35, 0.95 }, p.accent, 0.96)
            d.lbl:SetTextColor(1.0, 0.95, 0.80)
            WF.Theme.ApplyFontShadow(d.lbl, false)
        else
            WF.Theme.StyleBox(d, p.card, p.border, 0.90)
            d.lbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            WF.Theme.ApplyFontShadow(d.lbl, p.isLight)
        end
    end
    W.stepCounter:SetText(string.format("%d / %d", currentStep, TOTAL_STEPS))
    LayoutProgressDots()

    -- Step 1: mode cards + continent selector
    local activeMode = GetActiveModeId()
    W.subHdrLbl:SetText(WF.L("Quick Setup", "Configuración rápida") .. "  •  v" .. tostring(WF.Version or "2.1.5"))
    for _, c in ipairs(W.modeCards) do
        local sel = (c._modeId == activeMode)
        if c._modeId == "orch" then
            c.title:SetText("Orchestrator")
        elseif c._modeId == "zones" then
            c.title:SetText(WF.L("Zones", "Zonas"))
        else
            c.title:SetText(WF.L("Manual", "Manual"))
        end
        if sel then
            WF.Theme.StyleBox(c, p.isLight and { 0.86, 0.74, 0.50, 0.96 } or { p.accent[1] * 0.20, p.accent[2] * 0.20, p.accent[3] * 0.20, 0.96 }, p.accent, 0.98)
            c.dot:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
            c.title:SetTextColor(p.isLight and 0.14 or p.text[1], p.isLight and 0.08 or p.text[2], p.isLight and 0.03 or p.text[3])
        else
            WF.Theme.StyleBox(c, surf, p.border, 0.88)
            c.dot:SetVertexColor(p.border[1], p.border[2], p.border[3], 0.55)
            c.title:SetTextColor(p.text[1], p.text[2], p.text[3])
        end
        c.desc:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(c.title, p.isLight)
        WF.Theme.ApplyFontShadow(c.desc, p.isLight)
        if c.badge then
            WF.Theme.StyleBox(c.badge, p.isLight and { 0.43, 0.28, 0.13, 0.96 } or { p.accent[1] * 0.30, p.accent[2] * 0.30, p.accent[3] * 0.30, 0.95 }, p.accent, 0.98)
            c.badge.lbl:SetTextColor(p.isLight and 1.0 or p.accent[1], p.isLight and 0.94 or p.accent[2], p.isLight and 0.76 or p.accent[3])
            WF.Theme.ApplyFontShadow(c.badge.lbl, false)
        end
    end
    W.contRow:SetShown(activeMode == "orch")
    local curCont = cfg.orchestratorContinents or "both"
    for _, b in ipairs(W.contBtns) do
        b:SetActive(curCont == b._contId, p.accent)
    end

    -- Step 2: difficulty cards + toggles
    local curDiff = cfg.mode or "normal"
    for _, c in ipairs(W.diffCards) do
        local sel = (c._mode == curDiff)
        if sel then
            WF.Theme.StyleBox(c, p.isLight and { 0.86, 0.74, 0.50, 0.96 } or { p.accent[1] * 0.20, p.accent[2] * 0.20, p.accent[3] * 0.20, 0.96 }, p.accent, 0.98)
        else
            WF.Theme.StyleBox(c, surf, p.border, 0.88)
        end
        c.title:SetTextColor(p.text[1], p.text[2], p.text[3])
        c.desc:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(c.title, p.isLight)
        WF.Theme.ApplyFontShadow(c.desc, p.isLight)
    end
    for _, t in ipairs(W.p2Toggles) do
        WF.Theme.StyleBox(t.card, surf, p.border, 0.88)
        t.desc:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(t.desc, p.isLight)
        local on = (t.key == "escorts") and (cfg.escorts ~= false) or (cfg[t.key] == true)
        t.sw:SetActive(on, p.accent)
    end

    -- Step 3: helper toggles
    for _, t in ipairs(W.p3Toggles) do
        WF.Theme.StyleBox(t.card, surf, p.border, 0.88)
        t.desc:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(t.desc, p.isLight)
        local on = (t.key == "hideBlizzTracker") and (cfg.hideBlizzTracker == true) or (cfg[t.key] ~= false)
        t.sw:SetActive(on, p.accent)
    end

    -- Step 4: theme grid + minimap style + nav switches
    for _, b in ipairs(W.themeBtns) do
        b.label:SetText(WF.Theme.GetName(b._themeId))
        b:SetActive(cfg.theme == b._themeId, p.accent)
    end
    for _, b in ipairs(W.trailBtns) do
        b:SetActive((cfg.trailStyle or "chevron") == b._trailId, p.accent)
    end
    W.p4Arrow:SetActive(cfg.customArrow ~= false, p.accent)
    W.p4Nav3D:SetActive(cfg.nav3D ~= false, p.accent)

    -- Step 5: summary
    if currentStep == TOTAL_STEPS then
        local m, q, h, s = BuildSummaryText()
        W.sumRows[1].v:SetText(m)
        W.sumRows[2].v:SetText(q)
        W.sumRows[3].v:SetText(h)
        W.sumRows[4].v:SetText(s)
    end

    -- Footer buttons
    W.btnBack:SetShown(currentStep > 1)
    if currentStep == TOTAL_STEPS then
        W.btnNext.label:SetText(WF.L("Start My Adventure", "¡Comenzar mi aventura!"))
        W.btnNext:SetWidth(204)
        W.btnNext:SetActive(true, p.ok)
        W.btnSkip:Hide()
    else
        W.btnNext.label:SetText(WF.L("Next", "Siguiente"))
        W.btnNext:SetWidth(122)
        W.btnNext:SetActive(true, p.accent)
        W.btnSkip:Show()
    end
end

function Welcome.IsShown()
    return frame:IsShown()
end

function Welcome.Show(startStep)
    currentStep = tonumber(startStep) or 1
    if currentStep < 1 or currentStep > TOTAL_STEPS then currentStep = 1 end
    Welcome.ApplyTheme()
    Welcome.Refresh()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
    -- Recalculate dot positions after layout frame width settles
    if C_Timer and C_Timer.After then
        C_Timer.After(0, LayoutProgressDots)
    end
end

WF.On("THEME_CHANGED", function()
    if frame:IsShown() then
        Welcome.ApplyTheme()
        Welcome.Refresh()
    end
end)

WF.On("OPTIONS_CHANGED", function()
    if frame:IsShown() then Welcome.Refresh() end
end)

-- Auto-show once on first run after login settles
local promptedOnce = false
WF.On("WORLD_ENTER", function()
    if promptedOnce then return end
    promptedOnce = true
    C_Timer.After(1.4, function()
        if WF.db and not WF.db.welcomeShown then
            Welcome.Show(1)
        end
    end)
end)
