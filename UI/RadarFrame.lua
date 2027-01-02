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
            if p.isLight then
                WF.Theme.StyleBox(self, { 0.43, 0.28, 0.13, 0.96 }, { 0.86, 0.66, 0.28, 1.00 }, math.max(0.94, op))
                self.label:SetTextColor(1.00, 0.95, 0.78)
                WF.Theme.ApplyFontShadow(self.label, false)
                self.glow:SetColorTexture(0.95, 0.78, 0.36, 0.95)
            else
                WF.Theme.StyleBox(self, { p.accent[1] * 0.22, p.accent[2] * 0.22, p.accent[3] * 0.22, 0.95 }, p.accent, op)
                self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
                WF.Theme.ApplyFontShadow(self.label, false)
                self.glow:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.95)
            end
        else
            WF.Theme.StyleBox(self, { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, 0)
            self.label:SetTextColor(p.isLight and 0.22 or p.textDim[1], p.isLight and 0.13 or p.textDim[2], p.isLight and 0.06 or p.textDim[3])
            WF.Theme.ApplyFontShadow(self.label, p.isLight)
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
            WF.Theme.StyleBox(self, p.cardHover, p.border, p.isLight and 0.88 or 0.72)
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            WF.Theme.ApplyFontShadow(self.label, p.isLight)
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
frame:SetSize(512, 604)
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

local btnClose = WF.Theme.CreateCloseButton(header, 24, function() frame:Hide() end)
btnClose:SetPoint("RIGHT", header, "RIGHT", -10, 0)

-- =============================================================================
-- Segmented Pill Navigation Rail (5 Tabs: Zones | Orchestrator | Active | Services | Settings)
-- =============================================================================
local navRail = CreateFrame("Frame", nil, frame, "BackdropTemplate")
navRail:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 10, -8)
navRail:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -10, -8)
navRail:SetHeight(32)

local tabRadar = CreateNavTab(navRail, 91, 26, WF.L("Zones", "Zonas"))
tabRadar:SetPoint("LEFT", navRail, "LEFT", 4, 0)
AttachTip(tabRadar,
    "Zone Radar", "Radar de Zonas",
    "Browse all leveling zones sorted by available quests so you always know where to level next.",
    "Explora todas las zonas ordenadas por misiones disponibles para saber siempre dónde subir.")

local tabOrch = CreateNavTab(navRail, 106, 26, "Wayfinder")
WF.Theme.SetFont(tabOrch.label, 10.5)
tabOrch:SetPoint("LEFT", tabRadar, "RIGHT", 3, 0)
AttachTip(tabOrch,
    "Runepath Wayfinder", "Runepath Wayfinder",
    "Smart cross-zone director: ranks zones by real profitability (XP, density, chains, flight cost) and tells you when to jump.",
    "Director inteligente entre zonas: ordena mapas por rentabilidad real (XP, densidad, cadenas y viaje) y te avisa cuándo saltar.")

local tabActive = CreateNavTab(navRail, 91, 26, WF.L("Active", "Activas"))
tabActive:SetPoint("LEFT", tabOrch, "RIGHT", 3, 0)
AttachTip(tabActive,
    "Active Quests", "Misiones Activas",
    "Shows your active quests in this zone. Click any quest to aim directly or announce it to your party.",
    "Muestra tus misiones activas en esta zona. Haz clic para apuntar directo o anunciarla al grupo.")

local tabServices = CreateNavTab(navRail, 91, 26, WF.L("Services", "Servicios"))
tabServices:SetPoint("LEFT", tabActive, "RIGHT", 3, 0)
AttachTip(tabServices,
    "Nearby Services", "Servicios Cercanos",
    "Repair, sell, visit the Auction House, Flight Master, or train skills — Runepath guides you there and back.",
    "Reparar, vender, Subasta, Maestro de Vuelo o instructores: Runepath te guía ida y vuelta.")

local tabSettings = CreateNavTab(navRail, 91, 26, WF.L("Settings", "Ajustes"))
tabSettings:SetPoint("LEFT", tabServices, "RIGHT", 3, 0)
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

local btnOpenCur = WF.Theme.CreateButton(actionBar, 176, 24, WF.L("Open Current Zone", "Abrir Zona Actual"))
btnOpenCur:SetPoint("LEFT", actionBar, "LEFT", 0, 0)
AttachTip(btnOpenCur,
    "Open Current Zone Guide", "Abrir guía de esta zona",
    "Loads the leveling guide for the exact map where your character is standing right now.",
    "Abre la guía de leveo del mapa exacto en el que está tu personaje ahora mismo.")

local btnSameCont = WF.Theme.CreateButton(actionBar, 158, 24, WF.L("My Continent 1st", "Mi Continente 1º"))
btnSameCont:SetPoint("LEFT", btnOpenCur, "RIGHT", 6, 0)
AttachTip(btnSameCont,
    "Prioritize My Continent", "Mi Continente Primero",
    "Keeps zones on your current continent at the top of the list so you avoid unnecessary boat trips.",
    "Coloca primero los mapas de tu continente actual para evitarte viajes largos en barco o zepelín.")

local btnReturnGuide = WF.Theme.CreateButton(actionBar, 158, 24, WF.L("Return to Guide", "Volver a la Guía"))
btnReturnGuide:SetPoint("LEFT", btnOpenCur, "RIGHT", 6, 0)
btnReturnGuide:Hide()
AttachTip(btnReturnGuide,
    "Return to Automatic Guide", "Volver a la guía automática",
    "Cancels your manual destination or service stop and resumes your normal leveling route.",
    "Cancela el destino manual o la parada en un servicio y vuelve al siguiente paso automático.")

local btnAbandon = WF.Theme.CreateButton(actionBar, 142, 24, WF.L("Abandon Zone", "Abandonar Zona"))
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

-- Orchestrator autopilot bar + Timeline Journey View (all grouped in orchUI to stay well under Lua 5.1's 60-upvalue limit)
local orchUI = {}
local ORCH_GOLD = { 0.96, 0.78, 0.30 }

local function OrchBlendGold(col, t)
    if not col then return ORCH_GOLD end
    local inv = 1 - t
    return { col[1] * inv + ORCH_GOLD[1] * t, col[2] * inv + ORCH_GOLD[2] * t, col[3] * inv + ORCH_GOLD[3] * t, col[4] or 1.0 }
end

local orchBar = CreateFrame("Frame", nil, actionBar)
orchBar:SetAllPoints(actionBar)
orchBar:Hide()
orchUI.bar = orchBar

local btnOrchToggle = WF.Theme.CreateButton(orchBar, 158, 24, "Wayfinder: ON")
btnOrchToggle:SetPoint("LEFT", orchBar, "LEFT", 0, 0)
orchUI.btnToggle = btnOrchToggle
AttachTip(btnOrchToggle,
    "Wayfinder Autopilot", "Autopiloto Wayfinder",
    "Always AUTO at a balanced pace. Picks the best zone, flies you there, and advances automatically when a block is done.",
    "Siempre en AUTO con ritmo equilibrado. Elige el mejor mapa, te lleva y salta solo al completar cada bloque.")

local btnContKal = WF.Theme.CreateButton(orchBar, 82, 24, WF.L("Kalimdor", "Solo KAL"))
btnContKal:SetPoint("RIGHT", orchBar, "RIGHT", 0, 0)
orchUI.btnContKal = btnContKal
AttachTip(btnContKal,
    "Kalimdor Only", "Solo Kalimdor",
    "Wayfinder plans your automatic route strictly inside Kalimdor.",
    "Wayfinder planifica tu ruta automática solo en Kalimdor.")

local btnContEK = WF.Theme.CreateButton(orchBar, 82, 24, WF.L("EK Only", "Solo RE"))
btnContEK:SetPoint("RIGHT", btnContKal, "LEFT", -4, 0)
orchUI.btnContEK = btnContEK
AttachTip(btnContEK,
    "Eastern Kingdoms Only", "Solo Reinos del Este",
    "Wayfinder plans your automatic route strictly inside Eastern Kingdoms.",
    "Wayfinder planifica tu ruta automática solo en Reinos del Este.")

local btnContBoth = WF.Theme.CreateButton(orchBar, 66, 24, WF.L("Both", "Ambos"))
btnContBoth:SetPoint("RIGHT", btnContEK, "LEFT", -4, 0)
orchUI.btnContBoth = btnContBoth
AttachTip(btnContBoth,
    "Both Continents", "Ambos continentes",
    "Crosses continents ONLY when a real multi-zone block awaits there (never for a single lone zone).",
    "Cruza de continente SOLO si allí te espera un bloque real de varias zonas (nunca por una sola).")

local orchContLbl = orchBar:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(orchContLbl, 10)
orchContLbl:SetPoint("RIGHT", btnContBoth, "LEFT", -6, 0)
orchContLbl:SetText(WF.L("Continents:", "Continentes:"))
orchUI.contLbl = orchContLbl

-- Dedicated Timeline Journey Panel (completely distinct from Zones table!)
local orchPanel = CreateFrame("Frame", nil, frame, "BackdropTemplate")
orchPanel:SetPoint("TOPLEFT", actionBar, "BOTTOMLEFT", 0, -7)
orchPanel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 34)
orchPanel:Hide()
orchUI.panel = orchPanel

local orchSubLbl = orchPanel:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(orchSubLbl, 10)
orchSubLbl:SetPoint("TOPLEFT", orchPanel, "TOPLEFT", 14, -10)
orchSubLbl:SetPoint("TOPRIGHT", orchPanel, "TOPRIGHT", -14, -10)
orchSubLbl:SetJustifyH("LEFT")
orchSubLbl:SetText(WF.L(
    "Balanced autopilot  •  Always AUTO  •  Jumps when a zone runs dry",
    "Autopiloto equilibrado  •  Siempre AUTO  •  Salta solo cuando una zona se exprime"
))
orchUI.subLbl = orchSubLbl

local orchSpine = orchPanel:CreateTexture(nil, "ARTWORK")
orchSpine:SetWidth(2)
orchSpine:SetPoint("TOPLEFT", orchPanel, "TOPLEFT", 22, -48)
orchSpine:SetPoint("BOTTOMLEFT", orchPanel, "BOTTOMLEFT", 22, 62)
orchUI.spine = orchSpine

local orchCards = {}
local CARD_SPECS = {
    { h = 92, y = -34,  tagEn = "NOW",   tagEs = "AHORA" },
    { h = 76, y = -138, tagEn = "NEXT",  tagEs = "SIGUIENTE" },
    { h = 64, y = -226, tagEn = "LATER", tagEs = "DESPUÉS" },
    { h = 64, y = -302, tagEn = "LATER", tagEs = "DESPUÉS" },
}
for i = 1, 4 do
    local sp = CARD_SPECS[i]
    local card = CreateFrame("Frame", nil, orchPanel, "BackdropTemplate")
    card:SetHeight(sp.h)
    card:SetPoint("TOPLEFT", orchPanel, "TOPLEFT", 38, sp.y)
    card:SetPoint("TOPRIGHT", orchPanel, "TOPRIGHT", -12, sp.y)

    local orb = orchPanel:CreateTexture(nil, "OVERLAY", nil, 2)
    local orbSz = (i == 1) and 12 or 8
    orb:SetSize(orbSz, orbSz)
    orb:SetPoint("CENTER", orchSpine, "CENTER", 0, 0)
    orb:ClearAllPoints()
    orb:SetPoint("CENTER", card, "LEFT", -16, 0)
    orb:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    card.orb = orb

    local tagLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(tagLbl, 9)
    tagLbl:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -8)
    tagLbl:SetText(WF.L(sp.tagEn, sp.tagEs))
    card.tagLbl = tagLbl

    local etaLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(etaLbl, 9.5)
    etaLbl:SetPoint("LEFT", tagLbl, "RIGHT", 8, 0)
    card.etaLbl = etaLbl

    local vPill = CreateFrame("Frame", nil, card, "BackdropTemplate")
    vPill:SetSize(92, 17)
    vPill:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -7)
    local vTxt = vPill:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(vTxt, 9)
    vTxt:SetPoint("CENTER", 0, 0)
    vPill.txt = vTxt
    card.vPill = vPill

    local nameLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(nameLbl, (i == 1) and 14 or 12.5)
    nameLbl:SetPoint("TOPLEFT", tagLbl, "BOTTOMLEFT", 0, -4)
    nameLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    nameLbl:SetJustifyH("LEFT")
    nameLbl:SetWordWrap(false)
    card.nameLbl = nameLbl

    local metaLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(metaLbl, 10)
    metaLbl:SetPoint("TOPLEFT", nameLbl, "BOTTOMLEFT", 0, -4)
    metaLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    metaLbl:SetJustifyH("LEFT")
    metaLbl:SetWordWrap(false)
    card.metaLbl = metaLbl

    if i == 1 then
        local pBg = card:CreateTexture(nil, "ARTWORK")
        pBg:SetHeight(4)
        pBg:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 18)
        pBg:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -12, 18)
        pBg:SetColorTexture(0.18, 0.20, 0.26, 0.55)
        card.pBg = pBg

        local pFill = card:CreateTexture(nil, "OVERLAY")
        pFill:SetHeight(4)
        pFill:SetPoint("BOTTOMLEFT", pBg, "BOTTOMLEFT", 0, 0)
        pFill:SetWidth(2)
        card.pFill = pFill

        local footLbl = card:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(footLbl, 9.5)
        footLbl:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 5)
        footLbl:SetPoint("RIGHT", card, "RIGHT", -84, 0)
        footLbl:SetJustifyH("LEFT")
        footLbl:SetWordWrap(false)
        card.footLbl = footLbl

        local btnUnpin = WF.Theme.CreateButton(card, 72, 18, WF.L("Unpin", "Soltar"))
        btnUnpin:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 4)
        btnUnpin:Hide()
        btnUnpin:SetScript("OnClick", function()
            if WF.Orchestrator and WF.Orchestrator.UnpinCurrentZone then
                WF.Orchestrator.UnpinCurrentZone()
            end
            RF.Refresh()
        end)
        card.btnUnpin = btnUnpin
    end

    card.spec = sp
    orchCards[i] = card
end
orchUI.cards = orchCards

local orchBlockFooter = CreateFrame("Frame", nil, orchPanel, "BackdropTemplate")
orchBlockFooter:SetHeight(28)
orchBlockFooter:SetPoint("BOTTOMLEFT", orchPanel, "BOTTOMLEFT", 12, 10)
orchBlockFooter:SetPoint("BOTTOMRIGHT", orchPanel, "BOTTOMRIGHT", -12, 10)
local orchBlockTxt = orchBlockFooter:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(orchBlockTxt, 10)
orchBlockTxt:SetPoint("CENTER", 0, 0)
orchUI.blockFooter = orchBlockFooter
orchUI.blockTxt = orchBlockTxt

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
    local b = WF.Theme.CreateButton(cardNav, 90, 20, WF.L(st.en, st.es))
    WF.Theme.SetFont(b.label, 10)
    local rightOff = -10 - (#TRAIL_STYLES - idx) * 93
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

-- Card 3: Appearance & Themes (192 px for 4x4 grid incl. Grimorio + sliders)
local cardTheme = CreateFrame("Frame", nil, settingsPanel, "BackdropTemplate")
cardTheme:SetPoint("TOPLEFT", cardNav, "BOTTOMLEFT", 0, -8)
cardTheme:SetPoint("TOPRIGHT", cardNav, "BOTTOMRIGHT", 0, -8)
cardTheme:SetHeight(192)

local btnAnimations = WF.Theme.CreatePillSwitch(cardTheme, 146, 20, WF.L("Animations", "Animaciones"))
btnAnimations:SetPoint("TOPRIGHT", cardTheme, "TOPRIGHT", -10, -9)
btnAnimations:SetScript("OnClick", function()
    if WF.db then WF.db.animations = (WF.db.animations == false) end
    RF.Refresh()
end)

local btnLanguage = WF.Theme.CreateButton(cardTheme, 96, 20, WF.L("Language", "Idioma"))
btnLanguage:SetPoint("RIGHT", btnAnimations, "LEFT", -6, 0)
WF.Theme.SetFont(btnLanguage.label, 9.5)
AttachTip(btnLanguage,
    "Language", "Idioma",
    "Auto-detects your WoW client language by default. Click to switch Runepath to any of the 10 supported languages instantly.",
    "Autodetecta el idioma de tu cliente WoW por defecto. Haz clic para cambiar Runepath al instante a cualquiera de los 10 idiomas.")

-- Hidden Developer Debug Button + Popup (ONLY visible when WF.db.devMode == true via /rp dev!)
local btnDevDebug = WF.Theme.CreateButton(cardTheme, 58, 20, "Debug")
btnDevDebug:SetPoint("RIGHT", btnLanguage, "LEFT", -6, 0)
WF.Theme.SetFont(btnDevDebug.label, 9.5)
btnDevDebug:Hide()

local debugPopup = CreateFrame("Frame", "RunepathDebugPopup", UIParent, "BackdropTemplate")
debugPopup:SetSize(324, 214)
debugPopup:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
debugPopup:SetFrameStrata("DIALOG")
debugPopup:SetFrameLevel(132)
debugPopup:SetClampedToScreen(true)
debugPopup:EnableMouse(true)
debugPopup:Hide()
if UISpecialFrames then
    table.insert(UISpecialFrames, "RunepathDebugPopup")
end

local dpHdr = CreateFrame("Frame", nil, debugPopup, "BackdropTemplate")
dpHdr:SetPoint("TOPLEFT", debugPopup, "TOPLEFT", 3, -3)
dpHdr:SetPoint("TOPRIGHT", debugPopup, "TOPRIGHT", -3, -3)
dpHdr:SetHeight(28)

local dpTitle = dpHdr:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(dpTitle, 11.5)
dpTitle:SetPoint("LEFT", dpHdr, "LEFT", 10, 0)
dpTitle:SetText("RUNEPATH  •  DEBUG")

local dpClose = WF.Theme.CreateCloseButton(dpHdr, 20, function() debugPopup:Hide() end)
dpClose:SetPoint("RIGHT", dpHdr, "RIGHT", -5, 0)

local dpNavWatch = WF.Theme.CreatePillSwitch(debugPopup, 300, 24, WF.L("Nav Black Box (Auto Dropout Log)", "Caja Negra Nav (Auto-registro caídas)"))
dpNavWatch:SetPoint("TOPLEFT", dpHdr, "BOTTOMLEFT", 9, -10)

local dpChatDbg = WF.Theme.CreatePillSwitch(debugPopup, 300, 24, WF.L("Verbose Chat Logs (/rp debug)", "Logs detallados en chat (/rp debug)"))
dpChatDbg:SetPoint("TOPLEFT", dpNavWatch, "BOTTOMLEFT", 0, -6)

local dpStats = debugPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(dpStats, 10)
dpStats:SetPoint("TOPLEFT", dpChatDbg, "BOTTOMLEFT", 2, -10)
dpStats:SetPoint("RIGHT", debugPopup, "RIGHT", -12, 0)
dpStats:SetJustifyH("LEFT")

local dpBtnDump = WF.Theme.CreateButton(debugPopup, 146, 24, WF.L("Save Dump", "Guardar Dump"))
dpBtnDump:SetPoint("TOPLEFT", dpStats, "BOTTOMLEFT", -2, -10)

local dpBtnNavBug = WF.Theme.CreateButton(debugPopup, 146, 24, WF.L("Capture NavBug", "Capturar NavBug"))
dpBtnNavBug:SetPoint("LEFT", dpBtnDump, "RIGHT", 8, 0)

local dpBtnClear = WF.Theme.CreateButton(debugPopup, 146, 24, WF.L("Clear Logs", "Limpiar Logs"))
dpBtnClear:SetPoint("TOPLEFT", dpBtnDump, "BOTTOMLEFT", 0, -8)

local dpBtnReload = WF.Theme.CreateButton(debugPopup, 146, 24, "Reload UI")
dpBtnReload:SetPoint("LEFT", dpBtnClear, "RIGHT", 8, 0)

local function RefreshDebugPopup()
    local p = WF.Theme.Get()
    local op = math.max(0.92, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(debugPopup, p.bg, p.accent, op)
    WF.Theme.StyleBox(dpHdr, p.header, p.border, op)
    dpTitle:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    dpClose:ApplyTheme()
    dpNavWatch:SetActive(WF.db and WF.db.navWatch == true, false)
    dpChatDbg:SetActive(WF.db and WF.db.debug == true, false)
    dpBtnDump:ApplyTheme()
    dpBtnNavBug:ApplyTheme()
    dpBtnClear:ApplyTheme()
    dpBtnReload:ApplyTheme()
    local nW = (WF.db and type(WF.db._navWatch) == "table") and #WF.db._navWatch or 0
    local nR = (WF.db and type(WF.db._navReports) == "table") and #WF.db._navReports or 0
    local nP = (WF.db and type(WF.db._polyLog) == "table") and #WF.db._polyLog or 0
    dpStats:SetText(string.format("NavWatch: %d   ·   NavBugs: %d   ·   PolyLog: %d", nW, nR, nP))
    dpStats:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
end

dpNavWatch:SetScript("OnClick", function()
    if WF.db then WF.db.navWatch = not WF.db.navWatch end
    RefreshDebugPopup()
end)
dpChatDbg:SetScript("OnClick", function()
    if WF.db then WF.db.debug = not WF.db.debug end
    RefreshDebugPopup()
end)
-- Optional short-note popup when clicking Save Dump or Capture NavBug
local notePopup = CreateFrame("Frame", "RunepathDebugNotePopup", UIParent, "BackdropTemplate")
notePopup:SetSize(336, 122)
notePopup:SetPoint("CENTER", UIParent, "CENTER", 0, 50)
notePopup:SetFrameStrata("FULLSCREEN_DIALOG")
notePopup:SetFrameLevel(160)
notePopup:SetClampedToScreen(true)
notePopup:EnableMouse(true)
notePopup:Hide()
if UISpecialFrames then
    table.insert(UISpecialFrames, "RunepathDebugNotePopup")
end

local npTitle = notePopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(npTitle, 11.5)
npTitle:SetPoint("TOPLEFT", notePopup, "TOPLEFT", 12, -10)
npTitle:SetPoint("RIGHT", notePopup, "RIGHT", -12, 0)
npTitle:SetJustifyH("LEFT")

local npSub = notePopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(npSub, 9.5)
npSub:SetPoint("TOPLEFT", npTitle, "BOTTOMLEFT", 0, -4)
npSub:SetPoint("RIGHT", notePopup, "RIGHT", -12, 0)
npSub:SetJustifyH("LEFT")
npSub:SetText(WF.L("Short description (optional — leave empty and press OK):",
                   "Breve descripción (opcional — déjalo vacío y pulsa OK):"))

local npBoxBg = CreateFrame("Frame", nil, notePopup, "BackdropTemplate")
npBoxBg:SetPoint("TOPLEFT", npSub, "BOTTOMLEFT", 0, -8)
npBoxBg:SetPoint("RIGHT", notePopup, "RIGHT", -12, 0)
npBoxBg:SetHeight(24)

local npEdit = CreateFrame("EditBox", nil, npBoxBg)
npEdit:SetPoint("TOPLEFT", npBoxBg, "TOPLEFT", 6, -2)
npEdit:SetPoint("BOTTOMRIGHT", npBoxBg, "BOTTOMRIGHT", -6, 2)
npEdit:SetAutoFocus(false)
npEdit:SetMaxLetters(180)
WF.Theme.SetFont(npEdit, 10)

local npBtnOk = WF.Theme.CreateButton(notePopup, 96, 22, "OK")
npBtnOk:SetPoint("BOTTOMRIGHT", notePopup, "BOTTOMRIGHT", -12, 10)

local npBtnCancel = WF.Theme.CreateButton(notePopup, 96, 22, WF.L("Cancel", "Cancelar"))
npBtnCancel:SetPoint("RIGHT", npBtnOk, "LEFT", -8, 0)

local pendingNoteAction = nil
local function SubmitDebugNote()
    local txt = (npEdit:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local act = pendingNoteAction
    pendingNoteAction = nil
    notePopup:Hide()
    if act == "dump" then
        if WF.SaveSnapshot then WF.SaveSnapshot(txt) end
        WF.Print(WF.L("Diagnostic dump saved (/reload to flush to disk).", "Dump guardado (haz /reload para escribirlo en disco)."))
    elseif act == "navbug" then
        if SlashCmdList and SlashCmdList["RUNEPATH"] then
            SlashCmdList["RUNEPATH"](txt ~= "" and ("navbug " .. txt) or "navbug")
        end
    end
    RefreshDebugPopup()
end

local function OpenDebugNotePopup(action, titleText)
    pendingNoteAction = action
    local p = WF.Theme.Get()
    local op = math.max(0.95, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(notePopup, p.bg, p.accent, op)
    WF.Theme.StyleBox(npBoxBg, p.card, p.border, 0.96)
    npTitle:SetText(titleText)
    npTitle:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    npSub:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    npEdit:SetTextColor(p.text[1], p.text[2], p.text[3])
    npBtnOk:ApplyTheme()
    npBtnCancel:ApplyTheme()
    npEdit:SetText("")
    notePopup:Show()
    notePopup:Raise()
    npEdit:SetFocus()
end

npBtnOk:SetScript("OnClick", SubmitDebugNote)
npBtnCancel:SetScript("OnClick", function()
    pendingNoteAction = nil
    notePopup:Hide()
end)
npEdit:SetScript("OnEnterPressed", SubmitDebugNote)
npEdit:SetScript("OnEscapePressed", function()
    pendingNoteAction = nil
    notePopup:Hide()
end)

dpBtnDump:SetScript("OnClick", function()
    OpenDebugNotePopup("dump", WF.L("Save Dump", "Guardar Dump"))
end)
dpBtnNavBug:SetScript("OnClick", function()
    OpenDebugNotePopup("navbug", WF.L("Capture NavBug", "Capturar NavBug"))
end)
dpBtnClear:SetScript("OnClick", function()
    if WF.db then
        WF.db._navWatch = {}
        WF.db._navReports = {}
        WF.db._polyLog = {}
    end
    WF.Print(WF.L("NavWatch, NavBugs & PolyLog cleared.", "Caja Negra, NavBugs y PolyLog limpiados."))
    RefreshDebugPopup()
end)
dpBtnReload:SetScript("OnClick", function()
    if C_UI and C_UI.Reload then
        C_UI.Reload()
    elseif ReloadUI then
        ReloadUI()
    end
end)

function RF.ToggleDebugPopup()
    if debugPopup:IsShown() then
        debugPopup:Hide()
    else
        RefreshDebugPopup()
        if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(debugPopup, "pop") else debugPopup:Show() end
    end
end

btnDevDebug:SetScript("OnClick", function()
    RF.ToggleDebugPopup()
end)

-- Sleek In-Game Language Picker Popup (Auto + all 10 official WoW languages)
local langPopup = CreateFrame("Frame", "RunepathLangPopup", UIParent, "BackdropTemplate")
langPopup:SetSize(316, 184)
langPopup:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
langPopup:SetFrameStrata("DIALOG")
langPopup:SetFrameLevel(130)
langPopup:SetClampedToScreen(true)
langPopup:EnableMouse(true)
langPopup:Hide()
if UISpecialFrames then
    table.insert(UISpecialFrames, "RunepathLangPopup")
end

local lpHdr = CreateFrame("Frame", nil, langPopup, "BackdropTemplate")
lpHdr:SetPoint("TOPLEFT", langPopup, "TOPLEFT", 3, -3)
lpHdr:SetPoint("TOPRIGHT", langPopup, "TOPRIGHT", -3, -3)
lpHdr:SetHeight(34)

local lpHdrArt = lpHdr:CreateTexture(nil, "BACKGROUND", nil, 2)
lpHdrArt:SetPoint("TOPLEFT", lpHdr, "TOPLEFT", 1, -1)
lpHdrArt:SetPoint("BOTTOMRIGHT", lpHdr, "BOTTOMRIGHT", -1, 1)

local lpTitle = lpHdr:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(lpTitle, 11.5)
lpTitle:SetPoint("LEFT", lpHdr, "LEFT", 12, 0)
lpTitle:SetText(WF.L("Choose Language", "Elegir idioma"))

local lpClose = WF.Theme.CreateCloseButton(lpHdr, 20, function() langPopup:Hide() end)
lpClose:SetPoint("RIGHT", lpHdr, "RIGHT", -8, 0)

local langBtns = {}
do
    local LATIN_CODES = {
        enUS = true, esES = true, esMX = true,
        deDE = true, frFR = true, ptBR = true,
    }
    local opts = WF.LOCALE_OPTIONS or {}
    local idxGrid = 0
    for _, opt in ipairs(opts) do
        if opt.code == "auto" then
            local b = WF.Theme.CreateButton(langPopup, 292, 26, WF.L("Auto (Client)", "Auto (Cliente)"))
            b:SetPoint("TOPLEFT", lpHdr, "BOTTOMLEFT", 9, -10)
            b._langCode = "auto"
            b:SetScript("OnClick", function()
                langPopup:Hide()
                if WF.ApplyLocale then WF.ApplyLocale("auto") end
            end)
            langBtns[#langBtns + 1] = b
        elseif LATIN_CODES[opt.code] then
            idxGrid = idxGrid + 1
            local col = (idxGrid - 1) % 2
            local row = math.floor((idxGrid - 1) / 2)
            local b = WF.Theme.CreateButton(langPopup, 142, 26, opt.short .. "  ·  " .. opt.label)
            b:SetPoint("TOPLEFT", lpHdr, "BOTTOMLEFT", 9 + col * 150, -46 - row * 31)
            WF.Theme.SetFont(b.label, 10)
            b._langCode = opt.code
            b:SetScript("OnClick", function()
                langPopup:Hide()
                if WF.ApplyLocale then WF.ApplyLocale(opt.code) end
            end)
            langBtns[#langBtns + 1] = b
        end
    end
end

local function RefreshLangPopup()
    local p = WF.Theme.Get()
    local op = math.max(0.90, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(langPopup, p.bg, p.accent, op)
    WF.Theme.StyleBox(lpHdr, p.header, p.border, 0.98)
    if p.headerArt then
        lpHdrArt:SetTexture(p.headerArt)
        lpHdrArt:SetAlpha(0.95)
        lpHdrArt:Show()
    else
        lpHdrArt:Hide()
    end
    lpTitle:SetText(WF.L("Choose Language", "Elegir idioma"))
    lpTitle:SetTextColor(p.isLight and 0.98 or p.accent[1], p.isLight and 0.89 or p.accent[2], p.isLight and 0.66 or p.accent[3])
    WF.Theme.ApplyFontShadow(lpTitle, false)
    lpClose:ApplyTheme()
    local pref = (WF.db and WF.db.locale) or "auto"
    for _, b in ipairs(langBtns) do
        if b._langCode == "auto" then
            local cl = (GetLocale and GetLocale()) or "enUS"
            b.label:SetText(WF.L("Auto (Client)", "Auto (Cliente)") .. "  [" .. cl .. "]")
        end
        b:SetActive(pref == b._langCode, p.accent)
    end
end

function RF.ShowLangPopup()
    RefreshLangPopup()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(langPopup, "pop") else langPopup:Show() end
end

btnLanguage:SetScript("OnClick", function()
    if langPopup:IsShown() then langPopup:Hide() else RF.ShowLangPopup() end
end)

local secTheme = cardTheme:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(secTheme, 10)
secTheme:SetPoint("TOPLEFT", cardTheme, "TOPLEFT", 12, -13)
secTheme:SetPoint("RIGHT", btnLanguage, "LEFT", -8, 0)
secTheme:SetJustifyH("LEFT")
secTheme:SetWordWrap(false)
secTheme:SetText(WF.L("APPEARANCE & THEMES", "APARIENCIA Y TEMAS"))

local themeBtns = {}
for idx, id in ipairs(WF.Theme.ORDER) do
    local col = (idx - 1) % 4
    local row = math.floor((idx - 1) / 4)
    local b = WF.Theme.CreateButton(cardTheme, 112, 24, WF.Theme.GetName(id))
    b:SetPoint("TOPLEFT", secTheme, "BOTTOMLEFT", col * 118, -10 - row * 28)
    b._themeId = id

    -- Live accent color preview swatch dot on left of each theme button
    local pal = WF.Theme.PALETTES[id]
    local sw = b:CreateTexture(nil, "OVERLAY", nil, 2)
    sw:SetSize(6, 6)
    sw:SetPoint("LEFT", b, "LEFT", 5, 0)
    sw:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    if pal and pal.accent then
        sw:SetVertexColor(pal.accent[1], pal.accent[2], pal.accent[3], 1.0)
    end
    WF.Theme.SetFont(b.label, 9)
    b.label:ClearAllPoints()
    b.label:SetPoint("LEFT", sw, "RIGHT", 3, 0)
    b.label:SetPoint("RIGHT", b, "RIGHT", -2, 0)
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

    local verdictPill = CreateFrame("Frame", nil, row, "BackdropTemplate")
    verdictPill:SetSize(84, 17)
    verdictPill:SetPoint("RIGHT", actBtn, "LEFT", -8, 1)
    local verdictTxt = verdictPill:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(verdictTxt, 9.0)
    verdictTxt:SetPoint("CENTER", 0, 0)
    verdictPill.txt = verdictTxt
    verdictPill:Hide()
    row.verdictPill = verdictPill

    row:SetScript("OnClick", function(self)
        if self._activeStep then
            WF.Nav.SetManualTarget(self._activeStep)
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Aiming at: ", "Apuntando a: ") .. tostring(self._activeStep.title))
        elseif self._orchEntry and WF.Orchestrator then
            WF.Orchestrator.JumpToZone(self._orchEntry.mapID)
            RF.Refresh()
        end
    end)
    actBtn:SetScript("OnClick", function()
        if row._orchEntry and WF.Orchestrator then
            WF.Orchestrator.JumpToZone(row._orchEntry.mapID)
            RF.Refresh()
        elseif row._ev then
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
            if WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled() then
                WF.Orchestrator.JumpToZone(targetMap)
            else
                WF.Router.SetActiveMap(targetMap)
                if WF.db then WF.db.guideShown = true end
                if _G.RunepathGuideFrame then _G.RunepathGuideFrame:Show() end
            end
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
        if self._orchEntry then
            local o = self._orchEntry
            local vc = o.verdictColor or p.accent
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(string.format("%s  [%d-%d]", o.name or "?", o.minLevel or 1, o.maxLevel or 60), p.accent[1], p.accent[2], p.accent[3])
            GameTooltip:AddLine(tostring(o.verdictLabel or ""), vc[1], vc[2], vc[3])
            local oNow = o.availNow or 0
            local oChain = (o.availChain or 0) + (o.availUnlockedByActive or 0)
            local oAvailTxt = (oChain > 0)
                and string.format(WF.L("%d now (+%d chain)", "%d ya (+%d cad.)"), oNow, oChain)
                or string.format(WF.L("%d now", "%d ya"), oNow)
            GameTooltip:AddLine(string.format(
                WF.L("Ready: |cFF44EE88%d|r  |  Active: |cFF46DCC8%d|r  |  Open: |cFFFFDF6B%s|r",
                     "Listas: |cFF44EE88%d|r  |  Activas: |cFF46DCC8%d|r  |  Abiertas: |cFFFFDF6B%s|r"),
                o.ready or 0, o.active or 0, oAvailTxt
            ), 0.92, 0.92, 0.94)
            GameTooltip:AddLine(string.format(
                WF.L("Travel: %s  |  Spread: %dy  |  Score: %d",
                     "Viaje: %s  |  Dispersión: %dy  |  Puntos: %d"),
                tostring(o.travelLabel or "?"), o.avgSpread or 0, o.score or 0
            ), 0.78, 0.84, 0.92)
            if o.hasChain then
                GameTooltip:AddLine(WF.L("Contains follow-up quest chains.", "Incluye cadenas de misiones."), 0.72, 0.92, 0.76)
            end
            if WF.char and WF.char.orchPinnedMap == o.mapID then
                GameTooltip:AddLine(WF.L("Pinned: Wayfinder will let you finish this zone.", "Fijada: Wayfinder te dejará terminarla."), 1.0, 0.84, 0.36, true)
            end
            GameTooltip:AddLine(WF.L("Click to route straight to this zone.", "Clic para ir directo a esta zona."), 0.68, 0.74, 0.82)
            GameTooltip:Show()
        elseif ev then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(string.format("%s  [%d-%d]", ev.zone.name, ev.zone.minLevel, ev.zone.maxLevel), p.accent[1], p.accent[2], p.accent[3])
            GameTooltip:AddLine(string.format(
                WF.L("Available: |cFF44FF44%d|r  |  Active: |cFF46DCC8%d|r  |  Done: %d/%d",
                     "Disponibles: |cFF44FF44%d|r  |  Activas: |cFF46DCC8%d|r  |  Hechas: %d/%d"),
                ev.avail, ev.active, ev.done, ev.total
            ), 0.9, 0.9, 0.9)
            local evChain = (ev.availChain or 0) + (ev.availUnlockedByActive or 0)
            if evChain > 0 then
                GameTooltip:AddLine(string.format(
                    WF.L("  Now: %d  |  Follow-up chains: %d",
                         "  Ahora mismo: %d  |  En cadena: %d"),
                    ev.availNow or 0, evChain
                ), 0.72, 0.88, 0.74)
            end
            local orchMap = WF.Orchestrator and WF.Orchestrator.GetZoneEvalMap and WF.Orchestrator.GetZoneEvalMap()
            local oe = orchMap and ev.zone and orchMap[ev.zone.mapID]
            if oe then
                local vc = oe.verdictColor or p.accent
                GameTooltip:AddLine(string.format(
                    "%s  •  %s  (%d pts)",
                    tostring(oe.verdictLabel or ""), tostring(oe.travelLabel or ""), oe.score or 0
                ), vc[1], vc[2], vc[3])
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
        local sel = (self._ev and self._ev.isSelected) or (self._orchEntry and WF.Router and WF.Router.activeMapID == self._orchEntry.mapID)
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
        if WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled() then
            WF.Orchestrator.JumpToZone(curMap)
        else
            WF.Router.SetActiveMap(curMap)
            if WF.db then WF.db.guideShown = true end
            if _G.RunepathGuideFrame then _G.RunepathGuideFrame:Show() end
        end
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
btnRefresh:SetScript("OnClick", function()
    WF.Router.Rebuild()
    if WF.Orchestrator and WF.Orchestrator.Recalculate then
        WF.Orchestrator.Recalculate(true)
    end
    RF.Refresh()
end)

tabRadar:SetScript("OnClick",    function() currentTab = "radar";    RF.Refresh() end)
tabOrch:SetScript("OnClick",     function() currentTab = "orch"; if WF.Orchestrator then WF.Orchestrator.Recalculate(true) end; RF.Refresh() end)
tabActive:SetScript("OnClick",   function() currentTab = "active";   RF.Refresh() end)
tabServices:SetScript("OnClick", function() currentTab = "services"; RF.Refresh() end)
tabSettings:SetScript("OnClick", function() currentTab = "settings"; RF.Refresh() end)

btnOrchToggle:SetScript("OnClick", function()
    local isOrch = (WF.GetGuideMode and WF.GetGuideMode() == "orch")
        or (WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled())
    local targetMode = isOrch and "zones" or "orch"
    if WF.SetGuideMode then
        WF.SetGuideMode(targetMode)
    elseif WF.Orchestrator then
        WF.Orchestrator.SetEnabled(not isOrch)
        if WF.GuideFrame and WF.GuideFrame.ApplyTheme then WF.GuideFrame.ApplyTheme() end
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
        RF.Refresh()
    end
end)
btnContBoth:SetScript("OnClick", function() if WF.Orchestrator then WF.Orchestrator.SetContinents("both") end; RF.Refresh() end)
btnContEK:SetScript("OnClick",   function() if WF.Orchestrator then WF.Orchestrator.SetContinents("ek") end; RF.Refresh() end)
btnContKal:SetScript("OnClick",  function() if WF.Orchestrator then WF.Orchestrator.SetContinents("kal") end; RF.Refresh() end)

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
    if not header._rpHeaderArt then
        local ha = header:CreateTexture(nil, "BACKGROUND", nil, 2)
        ha:SetPoint("TOPLEFT", header, "TOPLEFT", 2, -2)
        ha:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", -2, 2)
        header._rpHeaderArt = ha
    end
    if p.headerArt then
        header._rpHeaderArt:SetTexture(p.headerArt)
        header._rpHeaderArt:SetAlpha(0.96)
        header._rpHeaderArt:Show()
    else
        header._rpHeaderArt:Hide()
    end
    WF.Theme.ApplyGlassSheen(header, p.accent, p.headerArt and 0.10 or 0.26)
    WF.Theme.ApplyFontShadow(titleLbl, false)
    WF.Theme.ApplyFontShadow(subLbl, false)
    WF.Theme.ApplyFontShadow(playerBadge, false)
    WF.Theme.StyleBox(logoFrame, p.card, p.accent, 0.94)
    WF.Theme.StyleBox(badgePill, p.card, p.border, 0.88)

    local surf = p.surface or p.header
    WF.Theme.StyleBox(navRail, surf, p.border, p.isLight and 0.72 or (op * 0.78))
    WF.Theme.StyleBox(scrollBg, surf, p.border, p.isLight and 0.56 or (op * 0.74))

    WF.Theme.StyleBox(cardFilters, surf, p.border, p.isLight and 0.72 or (op * 0.76))
    WF.Theme.ApplyGlassSheen(cardFilters, p.accent, p.isLight and 0.06 or 0.16)
    WF.Theme.StyleBox(cardNav, surf, p.border, p.isLight and 0.72 or (op * 0.76))
    WF.Theme.ApplyGlassSheen(cardNav, p.accent, p.isLight and 0.06 or 0.16)
    WF.Theme.StyleBox(cardTheme, surf, p.border, p.isLight and 0.72 or (op * 0.76))
    WF.Theme.ApplyGlassSheen(cardTheme, p.accent, p.isLight and 0.06 or 0.16)

    titleLbl:SetTextColor(p.headerArt and 0.96 or p.accent[1], p.headerArt and 0.82 or p.accent[2], p.headerArt and 0.48 or p.accent[3])
    subLbl:SetTextColor(p.headerArt and 0.82 or p.textDim[1], p.headerArt and 0.72 or p.textDim[2], p.headerArt and 0.56 or p.textDim[3])
    playerBadge:SetTextColor(p.headerArt and 0.96 or p.text[1], p.headerArt and 0.92 or p.text[2], p.headerArt and 0.82 or p.text[3])
    svcHintLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    orchUI.contLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

    secFilters:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    secNav:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    trailLabel:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    secTheme:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    for _, fs in ipairs({ secFilters, secNav, trailLabel, secTheme, svcHintLbl, orchUI.contLbl, opLabel, opValText, arrLabel, arrValText, footerLbl }) do
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end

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
    end
    btnTooltipCursor:SetActive(cfg.tooltipCursor == true)
    btnAnimations:SetActive(cfg.animations ~= false)
    local langCode = (WF.GetLocaleShortLabel and WF.GetLocaleShortLabel()) or "EN"
    btnLanguage.label:SetText(WF.L("Language", "Idioma") .. ": " .. langCode)
    btnLanguage:ApplyTheme()
    if langPopup:IsShown() then RefreshLangPopup() end
    if WF.db and WF.db.devMode then
        btnDevDebug:ApplyTheme()
        btnDevDebug:Show()
    else
        btnDevDebug:Hide()
        if debugPopup:IsShown() then debugPopup:Hide() end
    end
    if debugPopup:IsShown() then RefreshDebugPopup() end

    local curTrail = cfg.trailStyle or "chevron"
    for _, b in ipairs(trailBtns) do
        b:SetActive(curTrail == b._trailId)
    end
    for _, b in ipairs(themeBtns) do
        b.label:SetText(WF.Theme.GetName(b._themeId))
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

    -- Update 5 Nav Tabs
    local orchOn = WF.Orchestrator and WF.Orchestrator.IsEnabled()
    tabRadar.label:SetText(string.format("%s (%d)", WF.L("Zones", "Zonas"), #ranked))
    tabOrch.label:SetText(orchOn and "Wayfinder •" or "Wayfinder")
    if readyCount > 0 then
        tabActive.label:SetText(string.format("%s (%d | |cFF44FF66%d!|r)", WF.L("Active", "Activas"), #activeSteps, readyCount))
    else
        tabActive.label:SetText(string.format("%s (%d)", WF.L("Active", "Activas"), #activeSteps))
    end
    tabServices.label:SetText(WF.L("Services", "Servicios"))
    tabSettings.label:SetText(WF.L("Settings", "Ajustes"))

    tabRadar:SetActive(currentTab == "radar")
    tabOrch:SetActive(currentTab == "orch")
    tabActive:SetActive(currentTab == "active")
    tabServices:SetActive(currentTab == "services")
    tabSettings:SetActive(currentTab == "settings")

    -- Toggle Settings Panel vs Timeline Panel vs Scroll List
    local isSettings = (currentTab == "settings")
    local isOrch = (currentTab == "orch")
    settingsPanel:SetShown(isSettings)
    actionBar:SetShown(not isSettings)
    scrollBg:SetShown(not isSettings and not isOrch)
    orchUI.bar:SetShown(isOrch)
    orchUI.panel:SetShown(isOrch)

    if isOrch then
        local cId = (WF.Orchestrator and WF.Orchestrator.GetContinents and WF.Orchestrator.GetContinents()) or "both"
        local gAcc = p.isLight and p.accent or OrchBlendGold(p.accent, 0.58)
        local orchInk = p.isLight and p.accent or ORCH_GOLD
        orchUI.btnToggle.label:SetText(orchOn and "Wayfinder: ON" or "Wayfinder: OFF")
        orchUI.btnToggle:SetActive(orchOn, orchOn and ORCH_GOLD or p.accent)
        orchUI.btnContBoth:SetActive(cId == "both", gAcc)
        orchUI.btnContEK:SetActive(cId == "ek", gAcc)
        orchUI.btnContKal:SetActive(cId == "kal", gAcc)

        local surf = p.surface or p.header
        local op = math.max(0.76, WF.Theme.GetOpacity())
        WF.Theme.StyleBox(orchUI.panel, orchOn and OrchBlendGold(surf, 0.08) or surf, orchOn and OrchBlendGold(p.border, 0.45) or p.border, p.isLight and 0.74 or op)
        orchUI.subLbl:SetTextColor(p.isLight and p.textDim[1] or (orchOn and 0.94 or p.textDim[1]), p.isLight and p.textDim[2] or (orchOn and 0.85 or p.textDim[2]), p.isLight and p.textDim[3] or (orchOn and 0.62 or p.textDim[3]))
        WF.Theme.ApplyFontShadow(orchUI.subLbl, p.isLight)
        orchUI.spine:SetColorTexture(gAcc[1], gAcc[2], gAcc[3], orchOn and 0.55 or 0.20)

        local rm = (WF.Orchestrator and WF.Orchestrator.GetRoadmap and WF.Orchestrator.GetRoadmap()) or {}
        local pinnedMap = WF.char and WF.char.orchPinnedMap
        for i = 1, 4 do
            local card = orchUI.cards[i]
            local e = rm[i]
            if e then
                local vc = e.verdictColor or gAcc
                local isNow = (i == 1)
                card:SetAlpha(orchOn and 1.0 or 0.55)
                WF.Theme.StyleBox(
                    card,
                    isNow and OrchBlendGold(p.bg, 0.14) or p.card,
                    isNow and OrchBlendGold(p.border, 0.62) or p.border,
                    0.94
                )
                local orbCol = isNow and orchInk or (p.isLight and { vc[1] * 0.68, vc[2] * 0.68, vc[3] * 0.68 } or vc)
                card.orb:SetVertexColor(orbCol[1], orbCol[2], orbCol[3], orchOn and 1.0 or 0.5)
                card.tagLbl:SetTextColor(isNow and orchInk[1] or p.textDim[1], isNow and orchInk[2] or p.textDim[2], isNow and orchInk[3] or p.textDim[3])
                card.etaLbl:SetText(tostring(e.travelLabel or ""))
                card.etaLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

                if p.isLight then
                    local pillBdr = { vc[1] * 0.72, vc[2] * 0.72, vc[3] * 0.72, 0.95 }
                    WF.Theme.StyleBox(card.vPill, { vc[1] * 0.22, vc[2] * 0.22, vc[3] * 0.22, 0.96 }, pillBdr, 0.96)
                    card.vPill.txt:SetText(tostring(e.verdictLabel or ""))
                    card.vPill.txt:SetTextColor(math.min(1, vc[1] * 0.85 + 0.18), math.min(1, vc[2] * 0.85 + 0.18), math.min(1, vc[3] * 0.85 + 0.18))
                    WF.Theme.ApplyFontShadow(card.vPill.txt, false)
                else
                    WF.Theme.StyleBox(card.vPill, { vc[1] * 0.16, vc[2] * 0.16, vc[3] * 0.16, 0.95 }, vc, 0.95)
                    card.vPill.txt:SetText(tostring(e.verdictLabel or ""))
                    card.vPill.txt:SetTextColor(vc[1], vc[2], vc[3])
                    WF.Theme.ApplyFontShadow(card.vPill.txt, false)
                end

                card.nameLbl:SetText(WF.Theme.TintInline(string.format("%s |cFF8A94A6[%d-%d]|r", tostring(e.name or "?"), e.minLevel or 1, e.maxLevel or 60)))
                card.nameLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
                WF.Theme.ApplyFontShadow(card.nameLbl, p.isLight)
                WF.Theme.ApplyFontShadow(card.tagLbl, p.isLight)
                WF.Theme.ApplyFontShadow(card.etaLbl, p.isLight)
                WF.Theme.ApplyFontShadow(card.metaLbl, p.isLight)

                local parts = {}
                if (e.ready or 0) > 0 then parts[#parts + 1] = string.format("|cFF44EE88%d %s|r", e.ready, WF.L("ready", "listas")) end
                if (e.active or 0) > 0 then parts[#parts + 1] = string.format("|cFF46DCC8%d %s|r", e.active, WF.L("act", "act")) end
                local cNow = (e.availNow ~= nil) and e.availNow or (e.avail or 0)
                local cChain = (e.availChain or 0) + (e.availUnlockedByActive or 0)
                if cChain > 0 then
                    parts[#parts + 1] = string.format(
                        WF.L("|cFFFFDF6B%d now|r |cFF9AA0AA(+%d)|r", "|cFFFFDF6B%d ya|r |cFF9AA0AA(+%d)|r"),
                        cNow, cChain
                    )
                else
                    parts[#parts + 1] = string.format(
                        "|cFFFFDF6B%d %s|r", cNow, WF.L("now", "ya")
                    )
                end
                if e.avgSpread and e.avgSpread > 0 then
                    parts[#parts + 1] = string.format("%dy", e.avgSpread)
                end
                card.metaLbl:SetText(WF.Theme.TintInline(table.concat(parts, "  •  ")))

                if isNow and card.pBg and card.pFill then
                    local pct = (e.total and e.total > 0) and math.min(1, (e.done or 0) / e.total) or 0
                    local barW = math.max(10, (card.pBg:GetWidth() or 400))
                    card.pFill:SetWidth(math.max(2, math.floor(barW * pct)))
                    card.pFill:SetColorTexture(gAcc[1], gAcc[2], gAcc[3], 0.95)
                    local isPinned = (pinnedMap ~= nil and pinnedMap == e.mapID)
                    if isPinned then
                        card.footLbl:SetText(WF.L("Pinned — finishing this zone before jumping.", "Fijada — terminando esta zona antes de saltar."))
                        card.footLbl:SetTextColor(orchInk[1], orchInk[2], orchInk[3])
                        card.btnUnpin:Show()
                        card.btnUnpin:ApplyTheme()
                    else
                        card.footLbl:SetText(string.format(
                            WF.L("Auto-jumps when <= 4 scattered quests remain (%d%% done)",
                                 "Salto automático al quedar <= 4 dispersas (%d%% hecho)"),
                            math.floor(pct * 100 + 0.5)
                        ))
                        card.footLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
                        card.btnUnpin:Hide()
                    end
                end
                card:Show()
                card.orb:Show()
            else
                card:Hide()
                card.orb:Hide()
            end
        end

        local ekB = WF.Orchestrator and WF.Orchestrator.GetContinentBlock and WF.Orchestrator.GetContinentBlock("EK")
        local kalB = WF.Orchestrator and WF.Orchestrator.GetContinentBlock and WF.Orchestrator.GetContinentBlock("KAL")
        WF.Theme.StyleBox(orchUI.blockFooter, p.bg, OrchBlendGold(p.border, 0.35), 0.90)
        orchUI.blockTxt:SetText(WF.Theme.TintInline(string.format(
            "|cFFFFD86B%s:|r %d %s (%d)    •    |cFFFFD86B%s:|r %d %s (%d)",
            WF.L("EK", "RE"), ekB and ekB.goodZones or 0, WF.L("zones", "zonas"), ekB and ekB.totalRem or 0,
            WF.L("KAL", "KAL"), kalB and kalB.goodZones or 0, WF.L("zones", "zonas"), kalB and kalB.totalRem or 0
        )))
        orchUI.blockTxt:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(orchUI.blockTxt, p.isLight)
    end

    local hasManual = WF.Nav and WF.Nav.manualTarget ~= nil
    if not isSettings then
        local isSvc = (currentTab == "services")
        btnOpenCur:SetShown(not isSvc and not isOrch)
        btnAbandon:SetShown(not isSvc and not isOrch)
        btnSameCont:SetShown(currentTab == "radar")
        btnSameCont:SetActive(cfg.sameContFirst ~= false)
        svcHintLbl:SetShown(isSvc and not hasManual)
        btnReturnGuide:SetShown(currentTab ~= "radar" and not isOrch and hasManual)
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
            row._orchEntry = nil
            row.verdictPill:Hide()
            row.name:SetWidth(154)
            row.mid:SetWidth(40)
            row.rightLbl:SetWidth(90)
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
            row.tag:SetText(WF.Theme.TintInline(ev.sameContinent and ("|cFF" .. WF.Theme.RgbToHex(p.accent) .. cTag .. "|r") or ("|cFF7A8290" .. cTag .. "|r")))

            local pre = ev.isCurrentMap and ("|cFF" .. WF.Theme.RgbToHex(p.ok) .. "• |r") or ""
            row.name:SetText(pre .. ev.zone.name)
            row.name:SetTextColor(p.text[1], p.text[2], p.text[3])
            WF.Theme.ApplyFontShadow(row.tag, p.isLight)
            WF.Theme.ApplyFontShadow(row.name, p.isLight)
            WF.Theme.ApplyFontShadow(row.mid, p.isLight)
            WF.Theme.ApplyFontShadow(row.rightLbl, p.isLight)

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
            row.rightLbl:SetText(WF.Theme.TintInline(#parts > 0 and table.concat(parts, "  ") or "|cFF5A606A—|r"))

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
            row._orchEntry = nil
            row.verdictPill:Hide()
            row.name:SetWidth(154)
            row.mid:SetWidth(40)
            row.rightLbl:SetWidth(90)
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

WF.On("ORCH_UPDATED", function()
    if frame:IsShown() and currentTab == "orch" then
        RF.Refresh()
    end
end)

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
