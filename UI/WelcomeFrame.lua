-- =============================================================================
-- Runepath // WelcomeFrame
-- First-time welcome & quick-setup screen with live visual theme preview.
-- Shown once on first run (and anytime via /rp welcome).
-- =============================================================================

local _, WF = ...

local Welcome = {}
WF.WelcomeFrame = Welcome

local LOGO_TEX = "Interface\\AddOns\\Runepath\\Media\\welcome_logo.png"

local frame = CreateFrame("Frame", "RunepathWelcomeFrame", UIParent, "BackdropTemplate")
frame:SetSize(548, 706)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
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

local function MarkShownAndClose()
    if WF.db then WF.db.welcomeShown = true end
    frame:Hide()
end

frame:SetScript("OnHide", function()
    if WF.db then WF.db.welcomeShown = true end
end)

-- Top Hero: Version tag, Close button & HD Runepath Logo
local verLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(verLbl, 10)
verLbl:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -12)
verLbl:SetText("v" .. tostring(WF.Version or "1.2.0-beta"))

local btnClose = WF.Theme.CreateButton(frame, 22, 22, "X")
btnClose:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -10)
btnClose:SetScript("OnClick", MarkShownAndClose)

local logo = frame:CreateTexture(nil, "ARTWORK")
logo:SetTexture(LOGO_TEX)
logo:SetSize(136, 136)
logo:SetPoint("TOP", frame, "TOP", 0, -8)

-- Card 1: Thank-you message & concise feature overview
local introCard = CreateFrame("Frame", nil, frame, "BackdropTemplate")
introCard:SetSize(518, 198)
introCard:SetPoint("TOP", frame, "TOP", 0, -148)

local thankLbl = introCard:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(thankLbl, 16)
thankLbl:SetPoint("TOPLEFT", introCard, "TOPLEFT", 14, -11)
thankLbl:SetPoint("TOPRIGHT", introCard, "TOPRIGHT", -14, -11)
thankLbl:SetJustifyH("CENTER")
thankLbl:SetText(WF.L("Thank you for choosing Runepath!", "¡Gracias por usar Runepath!"))

local subLbl = introCard:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(subLbl, 12.5)
subLbl:SetPoint("TOPLEFT", thankLbl, "BOTTOMLEFT", 0, -5)
subLbl:SetPoint("TOPRIGHT", thankLbl, "BOTTOMRIGHT", 0, -5)
subLbl:SetJustifyH("CENTER")
subLbl:SetWordWrap(true)
subLbl:SetText(WF.L(
    "Your lightweight, standalone leveling companion for WoW Forever. Here is what Runepath brings to your journey:",
    "Tu guía ligera e independiente para subir de nivel en WoW Forever. Esto es lo que Runepath te ofrece:"
))

local FEATURE_LINES = {
    {
        en = "• Smart Zone Routes — Road-aware guidance, 3D diamond, HD arrow & minimap trail.",
        es = "• Rutas Inteligentes — Guía por carreteras reales, diamante 3D, flecha HD y ruta en minimapa.",
    },
    {
        en = "• Atlas Lens (World Map) — Organic spawn territories, drop chances & click-to-reroute.",
        es = "• Atlas Lens (Mapa grande) — Zonas reales de objetivos, % de botín y clic para guiarte.",
    },
    {
        en = "• Smart Automation — Auto-accept/turn-in (hold Shift to pause) & level-filter safety guard.",
        es = "• Automatización Segura — Acepta/entrega automático (Shift para pausar) y aviso de nivel alto.",
    },
    {
        en = "• Town Services & Radar — One-click directions to trainers, vendors, mailboxes & flights.",
        es = "• Servicios y Radar — Un clic para ir a instructores, vendedores, buzón o maestro de vuelo.",
    },
}

local featLabels = {}
local prevAnchor = subLbl
for i, item in ipairs(FEATURE_LINES) do
    local fs = introCard:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(fs, 12)
    fs:SetPoint("TOPLEFT", prevAnchor, "BOTTOMLEFT", 0, (i == 1) and -8 or -6)
    fs:SetPoint("RIGHT", introCard, "RIGHT", -14, 0)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(WF.L(item.en, item.es))
    featLabels[i] = fs
    prevAnchor = fs
end

-- Card 2: Quick Setup (Difficulty Filter, Elites Toggle & Live Theme Preview)
local setupCard = CreateFrame("Frame", nil, frame, "BackdropTemplate")
setupCard:SetSize(518, 272)
setupCard:SetPoint("TOP", introCard, "BOTTOM", 0, -10)

local setupHdr = setupCard:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(setupHdr, 11)
setupHdr:SetPoint("TOPLEFT", setupCard, "TOPLEFT", 14, -10)
setupHdr:SetText(WF.L("QUICK SETUP — CHOOSE YOUR PLAYSTYLE", "CONFIGURACIÓN RÁPIDA — ELIGE TU ESTILO"))

local qLbl = setupCard:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(qLbl, 12.5)
qLbl:SetPoint("TOPLEFT", setupHdr, "BOTTOMLEFT", 0, -7)
qLbl:SetText(WF.L("1. Quest Difficulty Filter:", "1. Filtro de dificultad de misiones:"))

local btnNormal = WF.Theme.CreateButton(setupCard, 158, 25, WF.L("Green + Yellow", "Verdes + Amarillas"))
btnNormal:SetPoint("TOPLEFT", qLbl, "BOTTOMLEFT", 0, -6)

local btnOrange = WF.Theme.CreateButton(setupCard, 158, 25, WF.L("+4 Orange", "+4 Naranjas"))
btnOrange:SetPoint("LEFT", btnNormal, "RIGHT", 8, 0)

local btnAll = WF.Theme.CreateButton(setupCard, 158, 25, WF.L("All (+Grey)", "Todas (+Grises)"))
btnAll:SetPoint("LEFT", btnOrange, "RIGHT", 8, 0)

-- LED Toggle for Optional / Elite Quests
local btnElites = WF.Theme.CreateButton(setupCard, 490, 25, WF.L("Optional / Elite Quests", "Misiones Opcionales / Élite"))
btnElites:SetPoint("TOPLEFT", btnNormal, "BOTTOMLEFT", 0, -8)
btnElites.dot = btnElites:CreateTexture(nil, "OVERLAY")
btnElites.dot:SetSize(7, 7)
btnElites.dot:SetPoint("LEFT", btnElites, "LEFT", 10, 0)
btnElites.label:ClearAllPoints()
btnElites.label:SetPoint("LEFT", btnElites.dot, "RIGHT", 8, 0)
btnElites.label:SetPoint("RIGHT", btnElites, "RIGHT", -8, 0)
btnElites.label:SetJustifyH("LEFT")

local tLbl = setupCard:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(tLbl, 12.5)
tLbl:SetPoint("TOPLEFT", btnElites, "BOTTOMLEFT", 0, -10)
tLbl:SetText(WF.L("2. Visual Theme (click to preview live!):", "2. Tema visual (¡haz clic para verlo en vivo!):"))

local themeBtns = {}
for idx, id in ipairs(WF.Theme.ORDER) do
    local col = (idx - 1) % 4
    local row = math.floor((idx - 1) / 4)
    local b = WF.Theme.CreateButton(setupCard, 117, 23, WF.Theme.GetName(id))
    b:SetPoint("TOPLEFT", tLbl, "BOTTOMLEFT", col * 124, -6 - (row * 27))
    b._themeId = id
    b:SetScript("OnClick", function()
        WF.Theme.Select(id)
    end)
    themeBtns[idx] = b
end

-- Footer: Reminder + Primary Start Button
local remLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(remLbl, 11.5)
remLbl:SetPoint("TOP", setupCard, "BOTTOM", 0, -10)
remLbl:SetWidth(506)
remLbl:SetJustifyH("CENTER")
remLbl:SetWordWrap(true)
remLbl:SetText(WF.L(
    "You can change any option anytime by clicking the RP minimap button or typing /rp",
    "Puedes cambiar cualquier opción cuando quieras pulsando el botón RP del minimapa o escribiendo /rp"
))

local btnStart = WF.Theme.CreateButton(frame, 230, 30, WF.L("Start My Adventure", "¡Comenzar mi aventura!"))
btnStart:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
WF.Theme.SetFont(btnStart.label, 12.5)
btnStart:SetScript("OnClick", function()
    MarkShownAndClose()
    if WF.Router then WF.Router.Rebuild() end
    if WF.GuideFrame then WF.GuideFrame.Refresh() end
    if WF.RadarFrame then WF.RadarFrame.Refresh() end
end)

-- Live option handlers
local function ApplyMode(m)
    if not WF.db then return end
    WF.db.mode = m
    WF.Emit("OPTIONS_CHANGED")
    if WF.Router then WF.Router.Rebuild() end
    if WF.RadarFrame then WF.RadarFrame.Refresh() end
    Welcome.Refresh()
end

btnNormal:SetScript("OnClick", function() ApplyMode("normal") end)
btnOrange:SetScript("OnClick", function() ApplyMode("orange") end)
btnAll:SetScript("OnClick",    function() ApplyMode("all")    end)

btnElites:SetScript("OnClick", function()
    if not WF.db then return end
    WF.db.elites = not WF.db.elites
    WF.Emit("OPTIONS_CHANGED")
    if WF.Router then WF.Router.Rebuild() end
    if WF.RadarFrame then WF.RadarFrame.Refresh() end
    Welcome.Refresh()
end)

function Welcome.ApplyTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.84, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(frame, p.bg, p.accent, op)
    WF.Theme.ApplyArt(bgArt, op)
    local surf = p.surface or p.header
    WF.Theme.StyleBox(introCard, surf, p.border, p.isLight and 0.72 or (op * 0.78))
    WF.Theme.StyleBox(setupCard, surf, p.border, p.isLight and 0.72 or (op * 0.78))

    verLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    thankLbl:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    subLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    for _, fs in ipairs(featLabels) do
        fs:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end

    setupHdr:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    qLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    tLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    remLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    for _, fs in ipairs({ verLbl, thankLbl, subLbl, setupHdr, qLbl, tLbl, remLbl }) do
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end

    btnClose:ApplyTheme()
    btnStart:SetActive(true, p.accent)
end

function Welcome.Refresh()
    if not WF.db then return end
    local p = WF.Theme.Get()
    local cfg = WF.db

    btnNormal:SetActive(cfg.mode == "normal", p.accent)
    btnOrange:SetActive(cfg.mode == "orange", p.accent)
    btnAll:SetActive(cfg.mode == "all", p.accent)

    local elitesOn = cfg.elites == true
    btnElites:SetActive(elitesOn, p.accent)
    if elitesOn then
        btnElites.dot:SetColorTexture(p.ok[1], p.ok[2], p.ok[3], 1.0)
    else
        btnElites.dot:SetColorTexture(0.36, 0.38, 0.44, 0.85)
    end

    for _, b in ipairs(themeBtns) do
        b:SetActive(cfg.theme == b._themeId, p.accent)
    end
end

function Welcome.Show()
    Welcome.ApplyTheme()
    Welcome.Refresh()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
end

WF.On("THEME_CHANGED", function()
    Welcome.ApplyTheme()
    Welcome.Refresh()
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
            Welcome.Show()
        end
    end)
end)
