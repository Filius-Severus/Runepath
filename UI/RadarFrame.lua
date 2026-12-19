-- =============================================================================
-- Runepath // RadarFrame (/rp)
-- Modern 4-Tab Glass Dashboard:
--   1. Zones    (Full-height zone radar with progress micro-bars & AH tips)
--   2. Active   (Full-height active quests with 1-click turn-in & party announce)
--   3. Services (2-column town & profession service navigator)
--   4. Settings (Clean grouped cards with Pill Switches, Theme Swatches & Sliders)
-- =============================================================================

local _, WF = ...

local RF = {}
WF.RadarFrame = RF

local currentTab = "radar" -- "radar" | "active" | "services" | "settings"

-- Friendly plain-language tooltip helper for every control
local function AttachTip(widget, titleEn, titleEs, descEn, descEs, anchor)
    widget:HookScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        GameTooltip:SetOwner(self, anchor or "ANCHOR_TOP")
        GameTooltip:AddLine(WF.L(titleEn, titleEs), p.accent[1], p.accent[2], p.accent[3])
        if descEn then
            GameTooltip:AddLine(WF.L(descEn, descEs), 0.90, 0.91, 0.94, true)
        end
        GameTooltip:Show()
    end)
    widget:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Segmented Pill Tab helper
local function CreateNavTab(parent, w, h, text)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)
    btn._active = false

    local lbl = btn:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(lbl, 11)
    lbl:SetPoint("LEFT", btn, "LEFT", 4, 0)
    lbl:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
    lbl:SetJustifyH("CENTER")
    lbl:SetWordWrap(false)
    lbl:SetText(text)
    btn.label = lbl

    local glow = btn:CreateTexture(nil, "OVERLAY", nil, 2)
    glow:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 10, 1)
    glow:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -10, 1)
    glow:SetHeight(2)
    btn.glow = glow

    btn.ApplyTheme = function(self)
        local p = WF.Theme.Get()
        local op = math.max(0.70, WF.Theme.GetOpacity())
        if self._active then
            WF.Theme.StyleBox(self, { p.accent[1] * 0.22, p.accent[2] * 0.22, p.accent[3] * 0.22, 0.95 }, p.accent, op)
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            self.glow:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.95)
        else
            WF.Theme.StyleBox(self, { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, 0)
            self.label:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            self.glow:SetColorTexture(0, 0, 0, 0)
        end
    end

    btn.SetActive = function(self, active)
        self._active = active and true or false
        self:ApplyTheme()
    end

    btn:SetScript("OnEnter", function(self)
        if not self._active then
            local p = WF.Theme.Get()
            WF.Theme.StyleBox(self, p.cardHover, p.border, 0.72)
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self:ApplyTheme()
    end)

    return btn
end

-- =============================================================================
-- Main Window (Compact 512 x 548)
-- =============================================================================
local frame = CreateFrame("Frame", "RunepathRadarFrame", UIParent, "BackdropTemplate")
frame:SetSize(512, 576)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
frame:SetFrameStrata("DIALOG")
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

if type(UISpecialFrames) == "table" then
    table.insert(UISpecialFrames, "RunepathRadarFrame")
end

frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if WF.db then
        local pt, _, relPt, x, y = self:GetPoint()
        WF.db.radarPos = { pt = pt, relPt = relPt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    end
end)

-- Bespoke atmospheric theme artwork layer clipped inside rounded border
local radarArt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
radarArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
radarArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)

-- =============================================================================
-- Luxury Header (52 px) with Runepath Crest Emblem
-- =============================================================================
local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
header:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
header:SetHeight(50)

local logoFrame = CreateFrame("Frame", nil, header, "BackdropTemplate")
logoFrame:SetSize(34, 34)
logoFrame:SetPoint("LEFT", header, "LEFT", 10, 0)

local logoTex = logoFrame:CreateTexture(nil, "ARTWORK")
logoTex:SetPoint("TOPLEFT", logoFrame, "TOPLEFT", 2, -2)
logoTex:SetPoint("BOTTOMRIGHT", logoFrame, "BOTTOMRIGHT", -2, 2)
logoTex:SetTexture("Interface\\AddOns\\Runepath\\Media\\welcome_logo.png")
logoTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local titleLbl = header:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(titleLbl, 15)
titleLbl:SetPoint("TOPLEFT", logoFrame, "TOPRIGHT", 10, -2)
titleLbl:SetText("RUNEPATH")

local subLbl = header:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(subLbl, 10)
subLbl:SetPoint("TOPLEFT", titleLbl, "BOTTOMLEFT", 0, -2)
subLbl:SetText(WF.L("Standalone Guide  •  v" .. WF.Version, "Guía Independiente  •  v" .. WF.Version))

local badgePill = CreateFrame("Frame", nil, header, "BackdropTemplate")
badgePill:SetSize(124, 22)
badgePill:SetPoint("RIGHT", header, "RIGHT", -40, 0)

local playerBadge = badgePill:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(playerBadge, 11)
playerBadge:SetPoint("CENTER", badgePill, "CENTER", 0, 0)

local btnClose = WF.Theme.CreateButton(header, 24, 24, "×")
btnClose:SetPoint("RIGHT", header, "RIGHT", -10, 0)
btnClose:SetScript("OnClick", function() frame:Hide() end)

-- =============================================================================
-- Segmented Pill Navigation Rail (4 Tabs: Zones | Active | Services | Settings)
-- =============================================================================
local navRail = CreateFrame("Frame", nil, frame, "BackdropTemplate")
navRail:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 10, -8)
navRail:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -10, -8)
navRail:SetHeight(32)

local tabRadar = CreateNavTab(navRail, 118, 26, WF.L("Zones", "Zonas"))
tabRadar:SetPoint("LEFT", navRail, "LEFT", 4, 0)
AttachTip(tabRadar,
    "Zone Radar", "Radar de Zonas",
    "Browse all leveling zones sorted by available quests so you always know where to level next.",
    "Explora todas las zonas ordenadas por misiones disponibles para saber siempre dónde subir.")

local tabActive = CreateNavTab(navRail, 118, 26, WF.L("Active", "Activas"))
tabActive:SetPoint("LEFT", tabRadar, "RIGHT", 4, 0)
AttachTip(tabActive,
    "Active Quests", "Misiones Activas",
    "Shows your active quests in this zone. Click any quest to aim directly or announce it to your party.",
    "Muestra tus misiones activas en esta zona. Haz clic para apuntar directo o anunciarla al grupo.")

local tabServices = CreateNavTab(navRail, 118, 26, WF.L("Services", "Servicios"))
tabServices:SetPoint("LEFT", tabActive, "RIGHT", 4, 0)
AttachTip(tabServices,
    "Nearby Services", "Servicios Cercanos",
    "Repair, sell, visit the Auction House, Flight Master, or train skills — Runepath guides you there and back.",
    "Reparar, vender, Subasta, Maestro de Vuelo o instructores: Runepath te guía ida y vuelta.")

local tabSettings = CreateNavTab(navRail, 118, 26, WF.L("Settings", "Ajustes"))
tabSettings:SetPoint("LEFT", tabServices, "RIGHT", 4, 0)
AttachTip(tabSettings,
    "Settings & Themes", "Ajustes y Temas",
    "Configure quest filters, navigation overlays, minimap trail styles, visual themes, and sliders.",
    "Configura filtros de misiones, navegación, estilos de minimapa, temas visuales y transparencia.")

-- =============================================================================
-- Context Action Bar (shown on Zones / Active / Services tabs)
-- =============================================================================
local actionBar = CreateFrame("Frame", nil, frame)
actionBar:SetPoint("TOPLEFT", navRail, "BOTTOMLEFT", 0, -7)
actionBar:SetPoint("TOPRIGHT", navRail, "BOTTOMRIGHT", 0, -7)
actionBar:SetHeight(24)

local btnOpenCur = WF.Theme.CreateButton(actionBar, 190, 24, WF.L("Open Current Zone", "Abrir Zona Actual"))
btnOpenCur:SetPoint("LEFT", actionBar, "LEFT", 0, 0)
AttachTip(btnOpenCur,
    "Open Current Zone Guide", "Abrir guía de esta zona",
    "Loads the leveling guide for the exact map where your character is standing right now.",
    "Abre la guía de leveo del mapa exacto en el que está tu personaje ahora mismo.")

local btnSameCont = WF.Theme.CreateButton(actionBar, 146, 24, WF.L("My Continent 1st", "Mi Continente 1º"))
btnSameCont:SetPoint("LEFT", btnOpenCur, "RIGHT", 6, 0)
AttachTip(btnSameCont,
    "Prioritize My Continent", "Mi Continente Primero",
    "Keeps zones on your current continent at the top of the list so you avoid unnecessary boat trips.",
    "Coloca primero los mapas de tu continente actual para evitarte viajes largos en barco o zepelín.")

local btnReturnGuide = WF.Theme.CreateButton(actionBar, 146, 24, WF.L("Return to Guide", "Volver a la Guía"))
btnReturnGuide:SetPoint("LEFT", btnOpenCur, "RIGHT", 6, 0)
btnReturnGuide:Hide()
AttachTip(btnReturnGuide,
    "Return to Automatic Guide", "Volver a la guía automática",
    "Cancels your manual destination or service stop and resumes your normal leveling route.",
    "Cancela el destino manual o la parada en un servicio y vuelve al siguiente paso automático.")

local btnAbandon = WF.Theme.CreateButton(actionBar, 140, 24, WF.L("Abandon Zone", "Abandonar Zona"))
btnAbandon:SetPoint("RIGHT", actionBar, "RIGHT", 0, 0)
AttachTip(btnAbandon,
    "Abandon Active Zone Quests", "Abandonar misiones de esta zona",
    "Abandons all active quests you currently have in this zone. Always asks for confirmation first.",
    "Abandona todas las misiones activas que tengas en este mapa. Siempre pide confirmación antes.")

local svcHintLbl = actionBar:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(svcHintLbl, 11)
svcHintLbl:SetPoint("LEFT", actionBar, "LEFT", 4, 0)
svcHintLbl:SetText(WF.L("Pick a service to navigate there & auto-return:", "Elige un servicio para ir y volver automáticamente:"))
svcHintLbl:Hide()

-- =============================================================================
-- Scroll Container (Zones / Active / Services) — Full Height!
-- =============================================================================
local scrollBg = CreateFrame("Frame", nil, frame, "BackdropTemplate")
scrollBg:SetPoint("TOPLEFT", actionBar, "BOTTOMLEFT", 0, -7)
scrollBg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 34)

local scrollFrame = CreateFrame("ScrollFrame", "RunepathRadarScroll", scrollBg, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", scrollBg, "TOPLEFT", 6, -6)
scrollFrame:SetPoint("BOTTOMRIGHT", scrollBg, "BOTTOMRIGHT", -26, 6)

local scrollChild = CreateFrame("Frame", nil, scrollFrame)
scrollChild:SetSize(454, 1)
scrollFrame:SetScrollChild(scrollChild)

-- 1-click "Turn in ready (N)" emerald bar inside the Active tab
local btnTurnInReady = WF.Theme.CreateButton(scrollChild, 450, 28, WF.L("Turn in ready", "Entregar listas"))
btnTurnInReady:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2, -2)
btnTurnInReady:Hide()
btnTurnInReady:SetScript("OnClick", function(self)
    if self._firstReady then
        WF.Nav.SetManualTarget(self._firstReady)
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
        WF.Print(WF.L("Heading to turn in: ", "Yendo a entregar: ") .. tostring(self._firstReady.title))
        RF.Refresh()
    end
end)

-- =============================================================================
-- Dedicated Settings Panel (Tab 4 — Clean Grouped Glass Cards!)
-- =============================================================================
local settingsPanel = CreateFrame("Frame", nil, frame)
settingsPanel:SetPoint("TOPLEFT", navRail, "BOTTOMLEFT", 0, -8)
settingsPanel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 34)
settingsPanel:Hide()

-- Card 1: Quest Filters (88 px)
local cardFilters = CreateFrame("Frame", nil, settingsPanel, "BackdropTemplate")
cardFilters:SetPoint("TOPLEFT", settingsPanel, "TOPLEFT", 0, 0)
cardFilters:SetPoint("TOPRIGHT", settingsPanel, "TOPRIGHT", 0, 0)
cardFilters:SetHeight(88)

local secFilters = cardFilters:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(secFilters, 10)
secFilters:SetPoint("TOPLEFT", cardFilters, "TOPLEFT", 12, -8)
secFilters:SetText(WF.L("QUEST FILTERS", "FILTROS DE MISIONES"))

local btnModeNormal = WF.Theme.CreateButton(cardFilters, 151, 24, WF.L("Green + Yellow", "Verdes + Amarillas"))
btnModeNormal:SetPoint("TOPLEFT", secFilters, "BOTTOMLEFT", 0, -6)

local btnModeOrange = WF.Theme.CreateButton(cardFilters, 151, 24, WF.L("+ Orange (+4)", "+ Naranjas (+4)"))
btnModeOrange:SetPoint("LEFT", btnModeNormal, "RIGHT", 6, 0)

local btnModeAll = WF.Theme.CreateButton(cardFilters, 151, 24, WF.L("All (+Grey)", "Todas (+Grises)"))
btnModeAll:SetPoint("LEFT", btnModeOrange, "RIGHT", 6, 0)

local btnElites = WF.Theme.CreatePillSwitch(cardFilters, 229, 24, WF.L("Opt / Elites", "Opt / Élites"))
btnElites:SetPoint("TOPLEFT", btnModeNormal, "BOTTOMLEFT", 0, -6)

local btnEscorts = WF.Theme.CreatePillSwitch(cardFilters, 230, 24, WF.L("Escort Quests", "Misiones Escolta"))
btnEscorts:SetPoint("LEFT", btnElites, "RIGHT", 6, 0)

-- Card 2: Navigation & HUD (172 px)
local cardNav = CreateFrame("Frame", nil, settingsPanel, "BackdropTemplate")
cardNav:SetPoint("TOPLEFT", cardFilters, "BOTTOMLEFT", 0, -8)
cardNav:SetPoint("TOPRIGHT", cardFilters, "BOTTOMRIGHT", 0, -8)
cardNav:SetHeight(172)

local secNav = cardNav:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(secNav, 10)
secNav:SetPoint("TOPLEFT", cardNav, "TOPLEFT", 12, -8)
secNav:SetText(WF.L("NAVIGATION & HUD", "NAVEGACIÓN E INTERFAZ"))

local btnNav3D = WF.Theme.CreatePillSwitch(cardNav, 229, 24, WF.L("3D Navigation", "Navegación 3D"))
btnNav3D:SetPoint("TOPLEFT", secNav, "BOTTOMLEFT", 0, -6)

local btnArrow = WF.Theme.CreatePillSwitch(cardNav, 230, 24, WF.L("Custom Arrow", "Flecha Custom"))
btnArrow:SetPoint("LEFT", btnNav3D, "RIGHT", 6, 0)

local btnDots = WF.Theme.CreatePillSwitch(cardNav, 229, 24, WF.L("Minimap Route", "Ruta Minimapa"))
btnDots:SetPoint("TOPLEFT", btnNav3D, "BOTTOMLEFT", 0, -5)

local btnHideBlizz = WF.Theme.CreatePillSwitch(cardNav, 230, 24, WF.L("Hide Blizz Tracker", "Ocultar Tracker Blizz"))
btnHideBlizz:SetPoint("LEFT", btnDots, "RIGHT", 6, 0)

local btnArmoryLens = WF.Theme.CreatePillSwitch(cardNav, 229, 24, WF.L("Armory Lens", "Armory Lens"))
btnArmoryLens:SetPoint("TOPLEFT", btnDots, "BOTTOMLEFT", 0, -5)

local btnAtlasLens = WF.Theme.CreatePillSwitch(cardNav, 230, 24, WF.L("Atlas Lens", "Atlas Lens"))
btnAtlasLens:SetPoint("LEFT", btnArmoryLens, "RIGHT", 6, 0)

local btnToggleHUD = WF.Theme.CreatePillSwitch(cardNav, 229, 24, WF.L("Show Guide HUD", "Mostrar caja guía"))
btnToggleHUD:SetPoint("TOPLEFT", btnArmoryLens, "BOTTOMLEFT", 0, -5)

local btnTooltipCursor = WF.Theme.CreatePillSwitch(cardNav, 230, 24, WF.L("Tooltip at Cursor", "Tooltip en cursor"))
btnTooltipCursor:SetPoint("LEFT", btnToggleHUD, "RIGHT", 6, 0)

local trailLabel = cardNav:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(trailLabel, 10)
trailLabel:SetPoint("TOPLEFT", btnToggleHUD, "BOTTOMLEFT", 0, -9)
trailLabel:SetJustifyH("LEFT")
trailLabel:SetWordWrap(false)
trailLabel:SetText(WF.L("MINIMAP STYLE", "ESTILO MINIMAPA"))

local TRAIL_STYLES = {
    { id = "chevron", en = "Chevrons »", es = "Chevrons »" },
    { id = "ribbon",  en = "Laser Line", es = "Cinta Luz"  },
    { id = "diamond", en = "Crystals",   es = "Cristales"  },
    { id = "dash",    en = "Tactical —", es = "Trazos —"   },
}
local trailBtns = {}
for idx, st in ipairs(TRAIL_STYLES) do
    local b = WF.Theme.CreateButton(cardNav, 84, 20, WF.L(st.en, st.es))
    local rightOff = -12 - (#TRAIL_STYLES - idx) * 88
    b:SetPoint("RIGHT", cardNav, "RIGHT", rightOff, 0)
    b:SetPoint("TOP", btnToggleHUD, "BOTTOM", 0, -6)
    b._trailId = st.id
    b:SetScript("OnClick", function()
        if WF.db then WF.db.trailStyle = st.id end
        if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
        RF.Refresh()
    end)
    trailBtns[idx] = b
end
trailLabel:SetPoint("RIGHT", trailBtns[1], "LEFT", -6, 0)

-- Card 3: Appearance & Themes (164 px for 4x3 themes + sliders)
local cardTheme = CreateFrame("Frame", nil, settingsPanel, "BackdropTemplate")
cardTheme:SetPoint("TOPLEFT", cardNav, "BOTTOMLEFT", 0, -8)
cardTheme:SetPoint("TOPRIGHT", cardNav, "BOTTOMRIGHT", 0, -8)
cardTheme:SetHeight(164)

local btnAnimations = WF.Theme.CreatePillSwitch(cardTheme, 152, 20, WF.L("Smooth Animations", "Animaciones"))
btnAnimations:SetPoint("TOPRIGHT", cardTheme, "TOPRIGHT", -10, -4)
btnAnimations:SetScript("OnClick", function()
    if WF.db then WF.db.animations = (WF.db.animations == false) end
    RF.Refresh()
end)

local secTheme = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(secTheme, 10)
secTheme:SetPoint("TOPLEFT", cardTheme, "TOPLEFT", 12, -8)
secTheme:SetPoint("RIGHT", btnAnimations, "LEFT", -8, 0)
secTheme:SetJustifyH("LEFT")
secTheme:SetWordWrap(false)
secTheme:SetText(WF.L("APPEARANCE & THEMES", "APARIENCIA Y TEMAS"))

local themeBtns = {}
for idx, id in ipairs(WF.Theme.ORDER) do
    local col = (idx - 1) % 4
    local row = math.floor((idx - 1) / 4)
    local b = WF.Theme.CreateButton(cardTheme, 112, 24, WF.Theme.GetName(id))
    b:SetPoint("TOPLEFT", secTheme, "BOTTOMLEFT", col * 118, -6 - row * 28)
    b._themeId = id

    -- Live accent color preview swatch dot on left of each theme button
    local pal = WF.Theme.PALETTES[id]
    local sw = b:CreateTexture(nil, "OVERLAY", nil, 2)
    sw:SetSize(8, 8)
    sw:SetPoint("LEFT", b, "LEFT", 8, 0)
    sw:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    if pal and pal.accent then
        sw:SetVertexColor(pal.accent[1], pal.accent[2], pal.accent[3], 1.0)
    end
    b.label:ClearAllPoints()
    b.label:SetPoint("LEFT", sw, "RIGHT", 5, 0)
    b.label:SetPoint("RIGHT", b, "RIGHT", -5, 0)
    b.label:SetJustifyH("LEFT")

    b:SetScript("OnClick", function()
        WF.Theme.Select(id)
        RF.ApplyTheme()
        RF.Refresh()
    end)
    AttachTip(b,
        WF.Theme.GetName(id), WF.Theme.GetName(id),
        "Applies this color palette, artwork, and map marker style to all Runepath windows.",
        "Aplica estos colores, fondo y estilo de iconos en el mapa a todas las ventanas de Runepath.")
    themeBtns[idx] = b
end

-- Opacity & Arrow Sliders inside bottom of Appearance card (pinned left & right so zero overflow in ANY language!)
local opLabel = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(opLabel, 10.5)
opLabel:SetPoint("BOTTOMLEFT", cardTheme, "BOTTOMLEFT", 12, 14)
opLabel:SetWidth(68)
opLabel:SetJustifyH("LEFT")
opLabel:SetWordWrap(false)
opLabel:SetText(WF.L("Opacity", "Opacidad"))

local opSlider = CreateFrame("Slider", "RunepathOpacitySlider", cardTheme, "BackdropTemplate")
opSlider:SetPoint("LEFT", opLabel, "RIGHT", 6, 0)
opSlider:SetSize(104, 14)
opSlider:SetOrientation("HORIZONTAL")
opSlider:SetMinMaxValues(0, 100)
opSlider:SetValueStep(5)
opSlider:SetObeyStepOnDrag(true)
opSlider:EnableMouse(true)

local opTrack = opSlider:CreateTexture(nil, "BACKGROUND")
opTrack:SetPoint("LEFT", opSlider, "LEFT", 0, 0)
opTrack:SetPoint("RIGHT", opSlider, "RIGHT", 0, 0)
opTrack:SetHeight(4)
opTrack:SetColorTexture(0.16, 0.18, 0.24, 0.90)

local opThumb = opSlider:CreateTexture(nil, "OVERLAY")
opThumb:SetSize(12, 12)
opThumb:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
opSlider:SetThumbTexture(opThumb)

local opValText = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(opValText, 10.5)
opValText:SetPoint("LEFT", opSlider, "RIGHT", 6, 0)
opValText:SetWidth(36)
opValText:SetJustifyH("LEFT")

local arrValText = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(arrValText, 10.5)
arrValText:SetPoint("BOTTOMRIGHT", cardTheme, "BOTTOMRIGHT", -12, 14)
arrValText:SetWidth(38)
arrValText:SetJustifyH("RIGHT")

local arrSlider = CreateFrame("Slider", "RunepathArrowSizeSlider", cardTheme, "BackdropTemplate")
arrSlider:SetPoint("RIGHT", arrValText, "LEFT", -6, 0)
arrSlider:SetSize(104, 14)
arrSlider:SetOrientation("HORIZONTAL")
arrSlider:SetMinMaxValues(60, 200)
arrSlider:SetValueStep(5)
arrSlider:SetObeyStepOnDrag(true)
arrSlider:EnableMouse(true)

local arrTrack = arrSlider:CreateTexture(nil, "BACKGROUND")
arrTrack:SetPoint("LEFT", arrSlider, "LEFT", 0, 0)
arrTrack:SetPoint("RIGHT", arrSlider, "RIGHT", 0, 0)
arrTrack:SetHeight(4)
arrTrack:SetColorTexture(0.16, 0.18, 0.24, 0.90)

local arrThumb = arrSlider:CreateTexture(nil, "OVERLAY")
arrThumb:SetSize(12, 12)
arrThumb:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
arrSlider:SetThumbTexture(arrThumb)

local arrLabel = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(arrLabel, 10.5)
arrLabel:SetPoint("RIGHT", arrSlider, "LEFT", -6, 0)
arrLabel:SetPoint("LEFT", opValText, "RIGHT", 6, 0)
arrLabel:SetJustifyH("RIGHT")
arrLabel:SetWordWrap(false)
arrLabel:SetText(WF.L("Arrow", "Flecha"))

-- Tooltips for Settings controls
btnHideBlizz:HookScript("OnEnter", function(self)
    local mgr, detail = nil, nil
    if WF.Auto and WF.Auto.GetBlizzTrackerConflictInfo then
        mgr, detail = WF.Auto.GetBlizzTrackerConflictInfo()
    end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if mgr then
        GameTooltip:AddLine(WF.L("Tracker managed by: ", "Tracker controlado por: ") .. mgr, 1.0, 0.78, 0.25)
        GameTooltip:AddLine(detail, 0.90, 0.86, 0.74, true)
        GameTooltip:AddLine(WF.L("Runepath yields automatically so addons never fight over the quest tracker.",
                                 "Runepath cede el control automáticamente para evitar conflictos entre addons."), 0.80, 0.82, 0.86, true)
    else
        GameTooltip:AddLine(WF.L("Hide Blizzard Quest Tracker", "Ocultar lista de misiones de Blizzard"), p.accent[1], p.accent[2], p.accent[3])
        GameTooltip:AddLine(WF.L("Hides the default right-side quest list to keep your screen clean while using Runepath.",
                                 "Oculta la lista lateral de misiones del juego para dejar tu pantalla más limpia."), 0.90, 0.91, 0.94, true)
    end
    GameTooltip:Show()
end)
btnHideBlizz:HookScript("OnLeave", function() GameTooltip:Hide() end)

AttachTip(btnModeNormal,
    "Green + Yellow Quests", "Misiones Verdes + Amarillas",
    "Recommended for smooth, safe leveling. Shows quests around your current level.",
    "Recomendado para subir cómodo y sin morir. Muestra misiones ideales para tu nivel actual.")
AttachTip(btnModeOrange,
    "Include Orange Quests (+4)", "Incluir Misiones Naranjas (+4)",
    "Adds quests up to 4 levels above you. More XP, but enemies hit harder.",
    "Añade misiones hasta 4 niveles por encima de ti. Dan más experiencia, pero los enemigos pegan más fuerte.")
AttachTip(btnModeAll,
    "Completionist (All + Grey)", "Completista (Todas + Grises)",
    "Shows every quest in the zone, including easy low-level grey quests.",
    "Muestra todas las misiones del mapa, incluso las fáciles de nivel bajo (grises).")
AttachTip(btnElites,
    "Optional & Elite Quests", "Misiones Opcionales y de Élite",
    "Include group, dungeon, or tough elite quests. Turn off if you prefer playing solo.",
    "Incluye misiones de grupo o contra enemigos élite muy fuertes. Déjalo apagado si prefieres jugar solo.")
AttachTip(btnEscorts,
    "Escort Quests", "Misiones de Escolta",
    "Include NPC escort and rescue quests in the guide. Turn off if you prefer skipping slow escorts.",
    "Incluye misiones de escoltar o rescatar NPCs en la guía. Desactívalo si prefieres saltarte las escoltas.")
AttachTip(btnNav3D,
    "3D Floating Waypoint", "Diamante 3D en pantalla",
    "Turns on Blizzard's 3D floating diamond that shows your destination and elevation in the world.",
    "Activa el diamante 3D flotante oficial del juego para ver exactamente dónde está tu objetivo.")
AttachTip(btnArrow,
    "Runepath 3D Arrow", "Flecha de Runepath",
    "Shows or hides Runepath's custom directional arrow and distance indicator on your screen.",
    "Muestra u oculta la flecha grande de Runepath con la distancia y dirección.")
AttachTip(btnDots,
    "Minimap Route Trail", "Ruta dibujada en el minimapa",
    "Draws a smooth 3D path on your minimap following roads and avoiding cliffs and mountains.",
    "Dibuja el camino 3D en tu minimapa siguiendo carreteras reales y rodeando montañas.")
AttachTip(btnArmoryLens,
    "Armory Lens (Gear Upgrades)", "Armory Lens (Mejoras de equipo)",
    "Detects better gear for your class and spec when looted and marks upgrade rewards on quest turn-ins.",
    "Detecta equipo mejor para tu clase y especialización al lotearlo y marca mejoras en recompensas.")
AttachTip(btnAtlasLens,
    "Atlas Lens (World Map)", "Atlas Lens (Mapa grande)",
    "Shows clustered objective spawns, drop chances, and level warnings on the World Map. Left-click any pin to reroute.",
    "Muestra grupos de objetivos, probabilidades de botín y avisos de nivel en el mapa grande.")
AttachTip(btnToggleHUD,
    "Show / Hide Guide HUD", "Mostrar / Ocultar caja de guía",
    "Quickly shows or hides the compact mission box under your minimap.",
    "Muestra u oculta rápidamente la cajita compacta de la guía debajo del minimapa.")
AttachTip(opSlider,
    "Background Opacity", "Transparencia del fondo",
    "Slide left for a see-through transparent HUD, or right for a solid background.",
    "Desliza a la izquierda para hacerlo más transparente, o a la derecha para un fondo más sólido.")
AttachTip(arrSlider,
    "Navigation Arrow Size", "Tamaño de la flecha",
    "Makes the floating directional arrow smaller or larger on your screen (60% - 200%).",
    "Hace más pequeña o más grande la flecha que te indica el camino en pantalla (60% - 200%).")

-- =============================================================================
-- Footer
-- =============================================================================
local btnRefresh = WF.Theme.CreateButton(frame, 84, 22, WF.L("Refresh", "Refrescar"))
btnRefresh:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 6)
AttachTip(btnRefresh,
    "Refresh Quests & Route", "Refrescar misiones y ruta",
    "Recalculates available quests and updates your navigation right away.",
    "Vuelve a comprobar tus misiones disponibles y actualiza la ruta al momento.")

local footerLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(footerLbl, 10)
footerLbl:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 11)
footerLbl:SetPoint("RIGHT", btnRefresh, "LEFT", -8, 0)
footerLbl:SetJustifyH("LEFT")
footerLbl:SetWordWrap(false)

-- Crisp native glowing color dot helper
local function ColorDot(r, g, b)
    return string.format(
        "|TInterface\\CHARACTERFRAME\\TempPortraitAlphaMask:7:7:0:0:64:64:0:64:0:64:%d:%d:%d|t",
        r, g, b
    )
end
local DOT_ORANGE = ColorDot(255, 136, 40)
local DOT_YELLOW = ColorDot(255, 218, 68)
local DOT_GREEN  = ColorDot(72, 224, 112)
local DOT_GREY   = ColorDot(145, 150, 160)

-- =============================================================================
-- Reusable Spacious Card Row Pool (Zones & Active Tabs — 34 px cards + progress bar)
-- =============================================================================
local rowPool = {}
local function GetRow(idx)
    if rowPool[idx] then return rowPool[idx] end
    local row = CreateFrame("Button", nil, scrollChild, "BackdropTemplate")
    row:SetSize(450, 34)

    -- Subtle 2px bottom progress micro-bar on zone cards
    local pBg = row:CreateTexture(nil, "ARTWORK", nil, 1)
    pBg:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 6, 2)
    pBg:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 2)
    pBg:SetHeight(2)
    pBg:SetColorTexture(0.18, 0.20, 0.26, 0.45)
    row.pBg = pBg

    local pFill = row:CreateTexture(nil, "OVERLAY", nil, 1)
    pFill:SetPoint("BOTTOMLEFT", pBg, "BOTTOMLEFT", 0, 0)
    pFill:SetHeight(2)
    pFill:SetWidth(1)
    row.pFill = pFill

    local tag = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(tag, 10)
    tag:SetPoint("LEFT", row, "LEFT", 8, 1)
    tag:SetWidth(32)
    tag:SetJustifyH("CENTER")
    row.tag = tag

    local name = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(name, 12)
    name:SetPoint("LEFT", tag, "RIGHT", 4, 1)
    name:SetWidth(154)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    row.name = name

    local mid = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(mid, 10)
    mid:SetPoint("LEFT", name, "RIGHT", 4, 1)
    mid:SetWidth(40)
    mid:SetJustifyH("CENTER")
    row.mid = mid

    local actBtn = WF.Theme.CreateButton(row, 54, 22, WF.L("Open", "Abrir"))
    actBtn:SetPoint("RIGHT", row, "RIGHT", -6, 1)
    row.actBtn = actBtn

    local pBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
    pBtn:SetSize(22, 22)
    pBtn:SetPoint("RIGHT", actBtn, "LEFT", -4, 0)
    pBtn.icon = pBtn:CreateTexture(nil, "OVERLAY")
    pBtn.icon:SetSize(12, 12)
    pBtn.icon:SetPoint("CENTER", 0, 0)
    pBtn.icon:SetTexture("Interface\\AddOns\\Runepath\\Media\\lens_talk.png")
    pBtn.ApplyTheme = function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.card, p.border, 0.90)
        self.icon:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 0.95)
    end
    pBtn:SetScript("OnClick", function()
        if row._activeStep and WF.Auto and WF.Auto.AnnounceStepToParty then
            WF.Auto.AnnounceStepToParty(row._activeStep)
        end
    end)
    pBtn:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
        self.icon:SetVertexColor(p.text[1], p.text[2], p.text[3], 1.0)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(WF.L("Announce to Party", "Anunciar al grupo"), p.accent[1], p.accent[2], p.accent[3])
        GameTooltip:AddLine(WF.L("Sends this quest and its live progress to party chat.",
                                 "Envía esta misión y su progreso en vivo al chat de grupo."), 0.90, 0.91, 0.94, true)
        GameTooltip:Show()
    end)
    pBtn:SetScript("OnLeave", function(self)
        self:ApplyTheme()
        GameTooltip:Hide()
    end)
    pBtn:Hide()
    row.btnParty = pBtn

    local rightLbl = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(rightLbl, 11)
    rightLbl:SetPoint("RIGHT", actBtn, "LEFT", -8, 1)
    rightLbl:SetWidth(90)
    rightLbl:SetJustifyH("RIGHT")
    row.rightLbl = rightLbl

    local activePill = CreateFrame("Frame", nil, row, "BackdropTemplate")
    activePill:SetSize(44, 17)
    activePill:SetPoint("RIGHT", rightLbl, "LEFT", -4, 0)
    WF.Theme.StyleBox(activePill, { 0.06, 0.22, 0.24, 0.85 }, { 0.27, 0.86, 0.78, 0.75 }, 0.95)
    local activeTxt = activePill:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(activeTxt, 10)
    activeTxt:SetPoint("CENTER", 0, 0)
    activeTxt:SetTextColor(0.45, 0.95, 0.88)
    activePill.txt = activeTxt
    activePill:Hide()
    row.activePill = activePill

    row:SetScript("OnClick", function(self)
        if self._activeStep then
            WF.Nav.SetManualTarget(self._activeStep)
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Aiming at: ", "Apuntando a: ") .. tostring(self._activeStep.title))
        end
    end)
    actBtn:SetScript("OnClick", function()
        if row._ev then
            local targetMap = row._ev.zone.mapID
            local isAlreadyOpen = (WF.Router.activeMapID == targetMap) and _G.RunepathGuideFrame and _G.RunepathGuideFrame:IsShown()
            if isAlreadyOpen and WF.Router.CountSkippedInMap and WF.Router.CountSkippedInMap(targetMap) > 0 then
                WF.Router.ClearSkippedInMap(targetMap)
                WF.Print(WF.L("Guide restarted: skipped quests restored.", "Guía reiniciada: misiones omitidas restauradas."))
                RF.Refresh()
                return
            end
            if isAlreadyOpen then
                local msg = string.format(
                    WF.L("The guide for %s is already open.", "La guía de %s ya está abierta."),
                    row._ev.zone.name
                )
                print("|cFFFF4444[Runepath]|r |cFFFF5555" .. msg .. "|r")
                if UIErrorsFrame and UIErrorsFrame.AddMessage then
                    UIErrorsFrame:AddMessage(msg, 1.0, 0.28, 0.28)
                end
                return
            end
            WF.Router.SetActiveMap(targetMap)
            if WF.db then WF.db.guideShown = true end
            if _G.RunepathGuideFrame then _G.RunepathGuideFrame:Show() end
            RF.Refresh()
        elseif row._activeStep then
            WF.Nav.SetManualTarget(row._activeStep)
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Aiming at: ", "Apuntando a: ") .. tostring(row._activeStep.title))
        end
    end)

    row:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
        local ev = self._ev
        if ev then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(string.format("%s  [%d-%d]", ev.zone.name, ev.zone.minLevel, ev.zone.maxLevel), p.accent[1], p.accent[2], p.accent[3])
            GameTooltip:AddLine(string.format(
                WF.L("Available: |cFF44FF44%d|r  |  Active: |cFF46DCC8%d|r  |  Done: %d/%d",
                     "Disponibles: |cFF44FF44%d|r  |  Activas: |cFF46DCC8%d|r  |  Hechas: %d/%d"),
                ev.avail, ev.active, ev.done, ev.total
            ), 0.9, 0.9, 0.9)
            if ev.availChain and ev.availChain > 0 then
                GameTooltip:AddLine(string.format(
                    WF.L("  Now: %d  |  Follow-up chains: %d",
                         "  Ahora mismo: %d  |  En cadena: %d"),
                    ev.availNow or 0, ev.availChain
                ), 0.72, 0.88, 0.74)
            end
            if (ev.hiddenOpt + ev.hiddenHigh + ev.hiddenGrey + ev.hiddenPre) > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(WF.L("Hidden by your filters:", "Ocultas por tus filtros:"), p.accent[1], p.accent[2], p.accent[3])
                GameTooltip:AddLine(string.format("  Opt / Elites: %d", ev.hiddenOpt), 0.8, 0.8, 0.8)
                GameTooltip:AddLine(string.format(WF.L("  High level: %d", "  Nivel alto: %d"), ev.hiddenHigh), 0.8, 0.8, 0.8)
                GameTooltip:AddLine(string.format(WF.L("  Grey: %d", "  Grises: %d"), ev.hiddenGrey), 0.8, 0.8, 0.8)
                GameTooltip:AddLine(string.format(WF.L("  Missing prereq: %d", "  Cadena previa: %d"), ev.hiddenPre), 0.8, 0.8, 0.8)
            end
            if WF.Auto and WF.Auto.GetZoneAuctionBuys then
                local ah = WF.Auto.GetZoneAuctionBuys(ev)
                if ah and #ah > 0 then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(WF.L("Suggested AH buys (your quests):", "Subasta recomendada (tus misiones):"), 1.0, 0.82, 0.25)
                    for k = 1, math.min(#ah, 6) do
                        local it = ah[k]
                        local prog = (it.have > 0) and string.format(" |cFF46DCC8(%d/%d)|r", it.have, it.need) or ""
                        GameTooltip:AddLine(string.format("  |cFFFFFFFF%dx %s|r%s", it.short, it.name, prog), 0.92, 0.92, 0.92)
                    end
                    if #ah > 6 then
                        GameTooltip:AddLine(string.format(WF.L("  ... and %d more", "  ... y %d más"), #ah - 6), 0.65, 0.68, 0.74)
                    end
                end
            end
            GameTooltip:Show()
        elseif self._activeStep then
            local st = self._activeStep
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(st.title or "", p.accent[1], p.accent[2], p.accent[3])
            if st.kind == "turnin" then
                GameTooltip:AddLine(WF.L("Status: Ready to turn in!", "Estado: ¡Lista para entregar!"), 0.30, 0.96, 0.52)
            else
                GameTooltip:AddLine(WF.L("Status: In progress", "Estado: En curso"), 1.0, 0.82, 0.30)
            end
            if st.npcName then
                GameTooltip:AddLine("NPC: " .. st.npcName, 0.9, 0.9, 0.9)
            end
            GameTooltip:AddLine(WF.L("Click to point your arrow straight to this quest.", "Haz clic para apuntar la flecha directo a esta misión."), 0.72, 0.82, 0.95, true)
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function(self)
        local p = WF.Theme.Get()
        local sel = (self._ev and self._ev.isSelected)
        local isReady = (self._activeStep and self._activeStep.kind == "turnin")
        WF.Theme.StyleBox(self, p.card, (sel and p.accent) or (isReady and p.ok) or p.border, 0.88)
        GameTooltip:Hide()
    end)

    rowPool[idx] = row
    return row
end

-- =============================================================================
-- Wire All Controls
-- =============================================================================
local syncingSliders = false
opSlider:SetScript("OnValueChanged", function(_, val)
    local pct = math.floor(val + 0.5)
    opValText:SetText(pct .. "%")
    if not syncingSliders then
        WF.Theme.SetOpacity(pct / 100)
    end
end)

arrSlider:SetScript("OnValueChanged", function(_, val)
    local pct = math.floor((val + 2.5) / 5) * 5
    arrValText:SetText(pct .. "%")
    if not syncingSliders and WF.db then
        WF.db.arrowScale = pct / 100
        if WF.Arrow and WF.Arrow.ApplyScale then
            WF.Arrow.ApplyScale()
        end
    end
end)

btnModeNormal:SetScript("OnClick", function() WF.db.mode = "normal"; WF.Router.Rebuild(); RF.Refresh() end)
btnModeOrange:SetScript("OnClick", function() WF.db.mode = "orange"; WF.Router.Rebuild(); RF.Refresh() end)
btnModeAll:SetScript("OnClick", function() WF.db.mode = "all"; WF.Router.Rebuild(); RF.Refresh() end)

btnElites:SetScript("OnClick", function() WF.db.elites = not WF.db.elites; WF.Router.Rebuild(); RF.Refresh() end)
btnEscorts:SetScript("OnClick", function() WF.db.escorts = (WF.db.escorts == false); WF.Emit("OPTIONS_CHANGED"); WF.Router.Rebuild(); RF.Refresh() end)

btnNav3D:SetScript("OnClick", function()
    WF.db.nav3D = not WF.db.nav3D
    if WF.Waypoint3D then WF.Waypoint3D.Apply() end
    RF.Refresh()
end)
btnArrow:SetScript("OnClick", function()
    WF.db.customArrow = not WF.db.customArrow
    if WF.Arrow then WF.Arrow.RefreshVisibility() end
    RF.Refresh()
end)
btnDots:SetScript("OnClick", function()
    WF.db.minimapDots = not WF.db.minimapDots
    if WF.MinimapTrail then WF.MinimapTrail.Refresh() end
    WF.Emit("OPTIONS_CHANGED")
    RF.Refresh()
end)
btnAtlasLens:SetScript("OnClick", function()
    WF.db.atlasLens = not WF.db.atlasLens
    if WF.AtlasLens then WF.AtlasLens.Invalidate() end
    WF.Emit("OPTIONS_CHANGED")
    RF.Refresh()
end)
btnArmoryLens:SetScript("OnClick", function()
    WF.db.armoryLens = not WF.db.armoryLens
    WF.Emit("OPTIONS_CHANGED")
    RF.Refresh()
end)

StaticPopupDialogs["RUNEPATH_TRACKER_CONFLICT"] = {
    text = WF.L(
        "Another addon is already managing Blizzard's Quest Tracker:\n\n|cFFFFD040%s|r\n%s\n\nDisable it in that addon first so addons never conflict.",
        "Otro addon ya está controlando el rastreador de misiones:\n\n|cFFFFD040%s|r\n%s\n\nDesactívalo primero en ese addon para evitar conflictos."
    ),
    button1 = OKAY or "OK",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

btnHideBlizz:SetScript("OnClick", function()
    local mgr, detail = nil, nil
    if WF.Auto and WF.Auto.GetBlizzTrackerConflictInfo then
        mgr, detail = WF.Auto.GetBlizzTrackerConflictInfo()
    end
    if mgr then
        StaticPopup_Show("RUNEPATH_TRACKER_CONFLICT", mgr, detail)
        RF.Refresh()
        return
    end
    WF.db.hideBlizzTracker = not WF.db.hideBlizzTracker
    if WF.Auto then WF.Auto.ApplyHideBlizzTracker(not WF.db.hideBlizzTracker) end
    RF.Refresh()
end)

btnTooltipCursor:SetScript("OnClick", function()
    WF.db.tooltipCursor = not WF.db.tooltipCursor
    RF.Refresh()
end)

btnSameCont:SetScript("OnClick", function() WF.db.sameContFirst = not WF.db.sameContFirst; RF.Refresh() end)
btnOpenCur:SetScript("OnClick", function()
    local curMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if curMap and WF.ZoneIndex.zones[curMap] then
        local isAlreadyOpen = (WF.Router.activeMapID == curMap) and _G.RunepathGuideFrame and _G.RunepathGuideFrame:IsShown()
        if isAlreadyOpen and WF.Router.CountSkippedInMap and WF.Router.CountSkippedInMap(curMap) > 0 then
            WF.Router.ClearSkippedInMap(curMap)
            WF.Print(WF.L("Guide restarted: skipped quests restored.", "Guía reiniciada: misiones omitidas restauradas."))
            RF.Refresh()
            return
        end
        if isAlreadyOpen then
            local msg = string.format(
                WF.L("The guide for %s is already open.", "La guía de %s ya está abierta."),
                WF.Data.GetMapName(curMap)
            )
            print("|cFFFF4444[Runepath]|r |cFFFF5555" .. msg .. "|r")
            if UIErrorsFrame and UIErrorsFrame.AddMessage then
                UIErrorsFrame:AddMessage(msg, 1.0, 0.28, 0.28)
            end
            return
        end
        WF.Router.SetActiveMap(curMap)
        if WF.db then WF.db.guideShown = true end
        if _G.RunepathGuideFrame then _G.RunepathGuideFrame:Show() end
        RF.Refresh()
    else
        WF.Print(WF.L("Current map has no standalone leveling zone.", "El mapa actual no es una zona de leveo."))
    end
end)
btnToggleHUD:SetScript("OnClick", function()
    if WF.GuideFrame then WF.GuideFrame.Toggle() end
    RF.Refresh()
end)
btnAbandon:SetScript("OnClick", function() if WF.Auto then WF.Auto.PromptAbandonActiveZone() end end)
btnRefresh:SetScript("OnClick", function() WF.Router.Rebuild(); RF.Refresh() end)

tabRadar:SetScript("OnClick",    function() currentTab = "radar";    RF.Refresh() end)
tabActive:SetScript("OnClick",   function() currentTab = "active";   RF.Refresh() end)
tabServices:SetScript("OnClick", function() currentTab = "services"; RF.Refresh() end)
tabSettings:SetScript("OnClick", function() currentTab = "settings"; RF.Refresh() end)

btnReturnGuide:SetScript("OnClick", function()
    if WF.Nav then WF.Nav.ClearManualTarget() end
    if WF.GuideFrame then WF.GuideFrame.Refresh() end
    WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
    RF.Refresh()
end)

-- Service definitions for the Services tab (spacious 2-column rounded grid)
local SERVICE_ITEMS = {
    { id = "repair",         en = "Repair",         es = "Reparar" },
    { id = "vendor",         en = "Vendor",         es = "Vendedor" },
    { id = "inn",            en = "Innkeeper",      es = "Posadero" },
    { id = "bank",           en = "Bank",           es = "Banco" },
    { id = "auction",        en = "Auction House",  es = "Subasta" },
    { id = "flight",         en = "Flight Master",  es = "Maestro Vuelo" },
    { id = "class",          en = "Class Trainer",  es = "Maestro Clase" },
    { id = "blacksmithing",  en = "Blacksmithing",  es = "Herrería" },
    { id = "tailoring",      en = "Tailoring",      es = "Sastrería" },
    { id = "alchemy",        en = "Alchemy",        es = "Alquimia" },
    { id = "enchanting",     en = "Enchanting",     es = "Encantamiento" },
    { id = "engineering",    en = "Engineering",    es = "Ingeniería" },
    { id = "leatherworking", en = "Leatherworking", es = "Peletería" },
    { id = "mining",         en = "Mining",         es = "Minería" },
    { id = "herbalism",      en = "Herbalism",      es = "Herboristería" },
    { id = "skinning",       en = "Skinning",       es = "Desuello" },
    { id = "firstaid",       en = "First Aid",      es = "Primeros Aux." },
    { id = "cooking",        en = "Cooking",        es = "Cocina" },
    { id = "fishing",        en = "Fishing",        es = "Pesca" },
}

local serviceBtns = {}
for idx, item in ipairs(SERVICE_ITEMS) do
    local col = (idx - 1) % 2
    local rowIdx = math.floor((idx - 1) / 2)
    local b = WF.Theme.CreateButton(scrollChild, 220, 28, WF.L(item.en, item.es))
    b:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2 + col * 228, -2 - rowIdx * 33)
    b._svc = item
    b:SetScript("OnClick", function()
        if WF.Services then
            WF.Services.Go(item.id, WF.L(item.en, item.es))
            RF.Refresh()
        end
    end)
    AttachTip(b,
        "Find Nearest: " .. item.en, "Buscar más cercano: " .. item.es,
        "Guides you to the closest friendly NPC for this service, and returns to your leveling guide automatically when you're done.",
        "Te guía hasta el NPC amigo más cercano de este servicio y vuelve solo a tu guía cuando termines.",
        "ANCHOR_RIGHT")
    b:Hide()
    serviceBtns[idx] = b
end

-- =============================================================================
-- ApplyTheme & Refresh
-- =============================================================================
function RF.ApplyTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.80, WF.Theme.GetOpacity())

    WF.Theme.StyleBox(frame, p.bg, p.accent, op)
    WF.Theme.ApplyArt(radarArt, op)
    WF.Theme.ApplyGlassSheen(frame, p.accent, 0.24)

    WF.Theme.StyleBox(header, p.header, p.border, op * 0.84)
    WF.Theme.ApplyGlassSheen(header, p.accent, 0.26)
    WF.Theme.StyleBox(logoFrame, p.card, p.accent, 0.94)
    WF.Theme.StyleBox(badgePill, p.card, p.border, 0.88)

    WF.Theme.StyleBox(navRail, p.header, p.border, op * 0.78)
    WF.Theme.StyleBox(scrollBg, p.header, p.border, op * 0.74)

    WF.Theme.StyleBox(cardFilters, p.header, p.border, op * 0.76)
    WF.Theme.ApplyGlassSheen(cardFilters, p.accent, 0.16)
    WF.Theme.StyleBox(cardNav, p.header, p.border, op * 0.76)
    WF.Theme.ApplyGlassSheen(cardNav, p.accent, 0.16)
    WF.Theme.StyleBox(cardTheme, p.header, p.border, op * 0.76)
    WF.Theme.ApplyGlassSheen(cardTheme, p.accent, 0.16)

    titleLbl:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    subLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    playerBadge:SetTextColor(p.text[1], p.text[2], p.text[3])
    svcHintLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

    secFilters:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    secNav:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    trailLabel:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    secTheme:SetTextColor(p.accent[1], p.accent[2], p.accent[3])

    opLabel:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    opValText:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    opThumb:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
    arrLabel:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    arrValText:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    arrThumb:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
    footerLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

    btnClose:ApplyTheme()
    btnOpenCur:SetActive(true, p.accent)
    btnAbandon:SetActive(false, p.danger)
    WF.Theme.StyleBox(btnAbandon, { 0.22, 0.06, 0.07, 0.94 }, p.danger, 0.94)
    btnAbandon.label:SetTextColor(1.0, 0.68, 0.66)
    btnRefresh:ApplyTheme()
end

function RF.Refresh()
    if not WF.db then return end
    local p = WF.Theme.Get()
    local cfg = WF.db

    local lvl = UnitLevel("player") or 1
    local _, fac = UnitFactionGroup("player")
    playerBadge:SetText(string.format("%s  •  %s %d", fac or "", WF.L("Lv", "Nv"), lvl))

    -- Sync Settings controls
    btnModeNormal:SetActive(cfg.mode == "normal")
    btnModeOrange:SetActive(cfg.mode == "orange")
    btnModeAll:SetActive(cfg.mode == "all")
    btnElites:SetActive(cfg.elites == true)
    btnEscorts:SetActive(cfg.escorts ~= false)

    btnNav3D:SetActive(cfg.nav3D == true)
    btnArrow:SetActive(cfg.customArrow == true)
    btnDots:SetActive(cfg.minimapDots == true)
    btnToggleHUD:SetActive(cfg.guideShown ~= false)
    btnArmoryLens:SetActive(cfg.armoryLens == true)
    btnAtlasLens:SetActive(cfg.atlasLens == true)

    local trkConflict = WF.Auto and WF.Auto.GetBlizzTrackerConflict and WF.Auto.GetBlizzTrackerConflict()
    if trkConflict then
        btnHideBlizz:SetWarning(true)
    else
        btnHideBlizz:SetActive(cfg.hideBlizzTracker == true)
    btnTooltipCursor:SetActive(cfg.tooltipCursor == true)
    btnAnimations:SetActive(cfg.animations ~= false)
    end

    local curTrail = cfg.trailStyle or "chevron"
    for _, b in ipairs(trailBtns) do
        b:SetActive(curTrail == b._trailId)
    end
    for _, b in ipairs(themeBtns) do
        b:SetActive(cfg.theme == b._themeId)
    end

    syncingSliders = true
    local opPct = math.floor(WF.Theme.GetOpacity() * 100 + 0.5)
    opSlider:SetValue(opPct)
    opValText:SetText(opPct .. "%")
    local arrPct = math.floor((((tonumber(cfg.arrowScale) or 1.25) * 100) + 2.5) / 5) * 5
    arrSlider:SetValue(arrPct)
    arrValText:SetText(arrPct .. "%")
    syncingSliders = false

    -- Compute ranked zones & active steps
    local ranked = WF.Router.BuildRankedZones()
    local activeSteps = {}
    local firstReady = nil
    local readyCount = 0
    if WF.Router.steps then
        for _, s in ipairs(WF.Router.steps) do
            if s.kind == "turnin" or s.kind == "objective" then
                activeSteps[#activeSteps + 1] = s
                if s.kind == "turnin" then
                    readyCount = readyCount + 1
                    if not firstReady then firstReady = s end
                end
            end
        end
    end

    -- Update 4 Nav Tabs
    tabRadar.label:SetText(string.format("%s (%d)", WF.L("Zones", "Zonas"), #ranked))
    if readyCount > 0 then
        tabActive.label:SetText(string.format("%s (%d | |cFF44FF66%d!|r)", WF.L("Active", "Activas"), #activeSteps, readyCount))
    else
        tabActive.label:SetText(string.format("%s (%d)", WF.L("Active", "Activas"), #activeSteps))
    end
    tabServices.label:SetText(WF.L("Services", "Servicios"))
    tabSettings.label:SetText(WF.L("Settings", "Ajustes"))

    tabRadar:SetActive(currentTab == "radar")
    tabActive:SetActive(currentTab == "active")
    tabServices:SetActive(currentTab == "services")
    tabSettings:SetActive(currentTab == "settings")

    -- Toggle Settings Panel vs Scroll List
    local isSettings = (currentTab == "settings")
    settingsPanel:SetShown(isSettings)
    actionBar:SetShown(not isSettings)
    scrollBg:SetShown(not isSettings)

    local hasManual = WF.Nav and WF.Nav.manualTarget ~= nil
    if not isSettings then
        local isSvc = (currentTab == "services")
        btnOpenCur:SetShown(not isSvc)
        btnAbandon:SetShown(not isSvc)
        btnSameCont:SetShown(currentTab == "radar")
        btnSameCont:SetActive(cfg.sameContFirst ~= false)
        svcHintLbl:SetShown(isSvc and not hasManual)
        btnReturnGuide:SetShown(currentTab ~= "radar" and hasManual)
        if hasManual then
            btnReturnGuide:ClearAllPoints()
            if isSvc then
                btnReturnGuide:SetPoint("RIGHT", actionBar, "RIGHT", 0, 0)
            else
                btnReturnGuide:SetPoint("LEFT", btnOpenCur, "RIGHT", 6, 0)
            end
            btnReturnGuide:SetActive(true, p.ok)
        end
    end

    btnTurnInReady._firstReady = firstReady
    btnTurnInReady:Hide()

    for _, sb in ipairs(serviceBtns) do
        sb:SetShown(currentTab == "services")
        if currentTab == "services" then
            local isCur = WF.Nav and WF.Nav.manualTarget and WF.Nav.manualTarget.service == sb._svc.id
            sb:SetActive(isCur, p.accent)
        end
    end

    local yOff = 0
    local countShown = 0

    if currentTab == "services" then
        yOff = math.ceil(#SERVICE_ITEMS / 2) * 33 + 8
    elseif currentTab == "radar" then
        for i, ev in ipairs(ranked) do
            countShown = i
            local row = GetRow(i)
            row._ev = ev
            row._activeStep = nil
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2, -yOff)
            WF.Theme.StyleBox(row, p.card, ev.isSelected and p.accent or p.border, 0.88)

            -- Zone completion micro-bar
            local pct = (ev.total and ev.total > 0) and math.min(1, (ev.done or 0) / ev.total) or 0
            row.pBg:Show()
            row.pFill:Show()
            row.pFill:SetWidth(math.max(1, math.floor(438 * pct)))
            row.pFill:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], ev.isSelected and 0.90 or 0.55)

            local cTag = WF.Data.FormatContinentTag(ev.zone.continent)
            row.tag:SetText(ev.sameContinent and ("|cFF" .. WF.Theme.RgbToHex(p.accent) .. cTag .. "|r") or ("|cFF7A8290" .. cTag .. "|r"))

            local pre = ev.isCurrentMap and ("|cFF" .. WF.Theme.RgbToHex(p.ok) .. "• |r") or ""
            row.name:SetText(pre .. ev.zone.name)
            row.name:SetTextColor(p.text[1], p.text[2], p.text[3])

            row.mid:SetText(string.format("%d-%d", ev.zone.minLevel, ev.zone.maxLevel))
            row.mid:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

            if ev.active > 0 then
                row.activePill.txt:SetText(string.format("%d %s", ev.active, WF.L("act", "act")))
                row.activePill:Show()
            else
                row.activePill:Hide()
            end

            local parts = {}
            if ev.orange > 0 then parts[#parts + 1] = DOT_ORANGE .. " |cFFFF9238" .. ev.orange .. "|r" end
            if ev.yellow > 0 then parts[#parts + 1] = DOT_YELLOW .. " |cFFFFDE58" .. ev.yellow .. "|r" end
            if ev.green > 0  then parts[#parts + 1] = DOT_GREEN  .. " |cFF52E57A" .. ev.green  .. "|r" end
            if ev.grey > 0   then parts[#parts + 1] = DOT_GREY   .. " |cFF969CA6" .. ev.grey   .. "|r" end
            row.rightLbl:SetText(#parts > 0 and table.concat(parts, "  ") or "|cFF5A606A—|r")

            row.actBtn.label:SetText(WF.L("Open", "Abrir"))
            row.actBtn:SetActive(ev.isSelected, p.accent)
            row.btnParty:Hide()
            row.rightLbl:ClearAllPoints()
            row.rightLbl:SetPoint("RIGHT", row.actBtn, "LEFT", -8, 1)
            row:Show()
            yOff = yOff + 38
        end
    elseif currentTab == "active" then
        if readyCount > 0 and firstReady then
            btnTurnInReady.label:SetText(string.format(
                WF.L("Turn in ready (%d)  —  %s", "Entregar listas (%d)  —  %s"),
                readyCount, tostring(firstReady.title or "")
            ))
            btnTurnInReady:SetActive(true, p.ok)
            btnTurnInReady:Show()
            yOff = 36
        end
        for i, st in ipairs(activeSteps) do
            countShown = i
            local row = GetRow(i)
            row._ev = nil
            row._activeStep = st
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2, -yOff)
            local isReady = (st.kind == "turnin")
            WF.Theme.StyleBox(row, p.card, isReady and p.ok or p.border, 0.88)
            row.pBg:Hide()
            row.pFill:Hide()
            row.activePill:Hide()

            row.tag:SetText(isReady and ("|cFF" .. WF.Theme.RgbToHex(p.ok) .. "OK|r") or ("|cFF" .. WF.Theme.RgbToHex(p.warn) .. "OBJ|r"))
            row.name:SetText(st.title or "")
            row.name:SetTextColor(p.text[1], p.text[2], p.text[3])
            row.mid:SetText(st.level and ("Lv " .. st.level) or "")
            row.mid:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            row.rightLbl:SetText((st.x and st.y) and string.format("%.1f, %.1f", st.x, st.y) or "")
            row.rightLbl:ClearAllPoints()
            row.rightLbl:SetPoint("RIGHT", row.btnParty, "LEFT", -6, 1)
            row.btnParty:ApplyTheme()
            row.btnParty:Show()
            row.actBtn.label:SetText(WF.L("Aim", "Guiar"))
            row.actBtn:SetActive(isReady, isReady and p.ok or p.accent)
            row:Show()
            yOff = yOff + 38
        end
    end

    for i = countShown + 1, #rowPool do
        rowPool[i]:Hide()
    end
    scrollChild:SetHeight(math.max(1, yOff))

    footerLbl:SetText(string.format(
        WF.L("Zones: %d  •  Data: %s", "Zonas: %d  •  Datos: %s"),
        #ranked, WF.Data.GetProviderName()
    ))
end

function RF.OpenTab(tabId)
    if tabId then currentTab = tabId end
    RF.ApplyTheme()
    RF.Refresh()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
end

function RF.Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        RF.ApplyTheme()
        RF.Refresh()
        if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
    end
end

function RF.ResetPosition()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    if WF.db then WF.db.radarPos = nil end
end

-- =============================================================================
-- Draggable Minimap Button (Left-click: Radar, Right-click: HUD)
-- =============================================================================
local mmBtn = CreateFrame("Button", "RunepathMinimapButton", Minimap, "BackdropTemplate")
mmBtn:SetSize(26, 26)
mmBtn:SetFrameStrata("MEDIUM")
mmBtn:SetFrameLevel(8)
mmBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mmBtn:RegisterForDrag("LeftButton")

local mmIcon = mmBtn:CreateTexture(nil, "ARTWORK")
mmIcon:SetPoint("TOPLEFT", mmBtn, "TOPLEFT", 2, -2)
mmIcon:SetPoint("BOTTOMRIGHT", mmBtn, "BOTTOMRIGHT", -2, 2)
mmIcon:SetTexture("Interface\\AddOns\\Runepath\\Media\\addon_icon.png")
mmIcon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
mmBtn.icon = mmIcon

local function UpdateMinimapPos()
    local angle = math.rad((WF.db and WF.db.minimapAngle) or 215)
    local halfW = (Minimap:GetWidth() or 140) * 0.5 + 6
    local halfH = (Minimap:GetHeight() or 140) * 0.5 + 6
    local cosA, sinA = math.cos(angle), math.sin(angle)
    local x, y
    if _G.GetMinimapShape and _G.GetMinimapShape() == "SQUARE" then
        local scaleX = (math.abs(cosA) > 0.001) and (halfW / math.abs(cosA)) or 9999
        local scaleY = (math.abs(sinA) > 0.001) and (halfH / math.abs(sinA)) or 9999
        local d = math.min(scaleX, scaleY)
        x, y = cosA * d, sinA * d
    else
        x, y = cosA * halfW, sinA * halfH
    end
    mmBtn:ClearAllPoints()
    mmBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

mmBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local s = Minimap:GetEffectiveScale()
        cx, cy = cx / s, cy / s
        if WF.db then WF.db.minimapAngle = math.deg(math.atan2(cy - my, cx - mx)) end
        UpdateMinimapPos()
    end)
end)
mmBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
mmBtn:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
        if WF.GuideFrame then WF.GuideFrame.Toggle() end
    else
        RF.Toggle()
    end
end)
mmBtn:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Runepath v" .. WF.Version, p.accent[1], p.accent[2], p.accent[3])
    if WF.Router and WF.Router.activeMapID then
        local zName = WF.Data.GetMapName(WF.Router.activeMapID)
        local readyN = 0
        if WF.Router.steps then
            for _, s in ipairs(WF.Router.steps) do
                if s.kind == "turnin" then readyN = readyN + 1 end
            end
        end
        GameTooltip:AddLine(WF.L("Zone: ", "Zona: ") .. zName, 0.82, 0.86, 0.92)
        if readyN > 0 then
            GameTooltip:AddLine(string.format(
                WF.L("Ready to turn in: %d", "Listas para entregar: %d"),
                readyN
            ), 0.30, 0.96, 0.52)
        end
        GameTooltip:AddLine(" ")
    end
    GameTooltip:AddLine(WF.L("Left-click: Radar & Settings (/rp)", "Clic izq: Radar y Ajustes (/rp)"), 0.9, 0.9, 0.9)
    GameTooltip:AddLine(WF.L("Right-click: Show/Hide Guide HUD", "Clic der: Mostrar/Ocultar HUD Guía"), 0.9, 0.9, 0.9)
    GameTooltip:Show()
end)
mmBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local function StyleMinimapBtn()
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(mmBtn, p.header, p.accent, 0.95)
end

WF.On("DB_READY", function()
    if WF.db and WF.db.radarPos then
        local rp = WF.db.radarPos
        frame:ClearAllPoints()
        frame:SetPoint(rp.pt or "CENTER", UIParent, rp.relPt or "CENTER", rp.x or 0, rp.y or 20)
    end
    UpdateMinimapPos()
    StyleMinimapBtn()
    if WF.db and WF.db.hideMinimap then mmBtn:Hide() else mmBtn:Show() end
    RF.ApplyTheme()
end)

WF.On("THEME_CHANGED", function()
    StyleMinimapBtn()
    RF.ApplyTheme()
    if frame:IsShown() then RF.Refresh() end
end)

WF.On("ROUTE_UPDATED", function()
    if frame:IsShown() then RF.Refresh() end
end)

WF.On("INDEX_READY", function()
    if frame:IsShown() then RF.Refresh() end
end)
