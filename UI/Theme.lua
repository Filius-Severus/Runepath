-- =============================================================================
-- Runepath // Theme Engine (8 Spectacular Themes + Custom Artwork + Opacity)
--   1. Nebula Void   (Space / Cosmic nebula & stars)
--   2. Toxic Fel     (Radioactive fel-green mist & veins)
--   3. Inferno Core  (Volcanic lava cracks & embers)
--   4. Frostbite     (Glacier ice crystals & frost glow)
--   5. Celestial Sky (Sapphire twilight & golden sunrays)
--   6. Eternal Night (Silver moonlight mist & stars)
--   7. Ghost Clear   (Translucent whisper-glass)
--   8. Pure HUD      (Frameless floating HUD)
-- =============================================================================

local _, WF = ...

local Theme = {}
WF.Theme = Theme

local ART_DIR = "Interface\\AddOns\\Runepath\\Media\\Themes\\"

Theme.ORDER = {
    "nebula",
    "toxic",
    "inferno",
    "frost",
    "celestial",
    "moonlight",
    "crimson",
    "emerald",
    "royal",
    "sakura",
    "ghost",
    "hud",
}

Theme.PALETTES = {
    nebula = {
        name       = "Nebula Void",
        nameES     = "Nebulosa",
        art        = ART_DIR .. "nebula.png",
        artAlpha   = 0.62,
        bg         = { 0.045, 0.038, 0.095, 0.94 },
        header     = { 0.032, 0.026, 0.072, 0.88 },
        card       = { 0.085, 0.070, 0.160, 0.78 },
        cardHover  = { 0.135, 0.112, 0.240, 0.90 },
        border     = { 0.440, 0.340, 0.720, 0.85 },
        accent     = { 0.760, 0.560, 1.000, 1.00 }, -- cosmic violet-star
        accentDim  = { 0.500, 0.360, 0.740, 0.85 },
        text       = { 0.960, 0.955, 1.000, 1.00 },
        textDim    = { 0.700, 0.680, 0.840, 1.00 },
        ok         = { 0.360, 0.920, 0.660, 1.00 },
        warn       = { 1.000, 0.720, 0.320, 1.00 },
        danger     = { 0.980, 0.360, 0.460, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    toxic = {
        name       = "Toxic Fel",
        nameES     = "Tóxico Vil",
        art        = ART_DIR .. "toxic.png",
        artAlpha   = 0.38,
        bg         = { 0.042, 0.052, 0.046, 0.95 },
        header     = { 0.030, 0.038, 0.034, 0.90 },
        card       = { 0.072, 0.088, 0.078, 0.80 },
        cardHover  = { 0.108, 0.132, 0.116, 0.90 },
        border     = { 0.340, 0.520, 0.400, 0.72 },
        accent     = { 0.540, 0.840, 0.620, 1.00 }, -- calm sage-jade fel
        accentDim  = { 0.340, 0.560, 0.400, 0.82 },
        text       = { 0.945, 0.965, 0.950, 1.00 },
        textDim    = { 0.680, 0.750, 0.705, 1.00 },
        ok         = { 0.440, 0.880, 0.600, 1.00 },
        warn       = { 0.940, 0.780, 0.420, 1.00 },
        danger     = { 0.920, 0.440, 0.460, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    inferno = {
        name       = "Inferno Core",
        nameES     = "Infierno",
        art        = ART_DIR .. "inferno.png",
        artAlpha   = 0.38,
        bg         = { 0.058, 0.044, 0.042, 0.95 },
        header     = { 0.042, 0.032, 0.030, 0.90 },
        card       = { 0.098, 0.074, 0.068, 0.80 },
        cardHover  = { 0.145, 0.108, 0.096, 0.90 },
        border     = { 0.560, 0.380, 0.300, 0.74 },
        accent     = { 0.920, 0.640, 0.440, 1.00 }, -- warm muted copper-ember
        accentDim  = { 0.620, 0.420, 0.300, 0.82 },
        text       = { 0.965, 0.950, 0.935, 1.00 },
        textDim    = { 0.760, 0.695, 0.655, 1.00 },
        ok         = { 0.440, 0.860, 0.580, 1.00 },
        warn       = { 0.950, 0.780, 0.400, 1.00 },
        danger     = { 0.920, 0.440, 0.420, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    frost = {
        name       = "Frostbite",
        nameES     = "Glaciar",
        art        = ART_DIR .. "frost.png",
        artAlpha   = 0.40,
        bg         = { 0.044, 0.058, 0.080, 0.95 },
        header     = { 0.032, 0.044, 0.062, 0.90 },
        card       = { 0.076, 0.102, 0.136, 0.80 },
        cardHover  = { 0.112, 0.148, 0.194, 0.90 },
        border     = { 0.420, 0.580, 0.720, 0.74 },
        accent     = { 0.620, 0.840, 0.940, 1.00 }, -- soft Nordic glacier blue
        accentDim  = { 0.400, 0.580, 0.700, 0.82 },
        text       = { 0.945, 0.965, 0.985, 1.00 },
        textDim    = { 0.690, 0.765, 0.835, 1.00 },
        ok         = { 0.420, 0.880, 0.680, 1.00 },
        warn       = { 0.950, 0.780, 0.440, 1.00 },
        danger     = { 0.920, 0.460, 0.500, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    celestial = {
        name       = "Celestial Sky",
        nameES     = "Cielo Celeste",
        art        = ART_DIR .. "celestial.png",
        artAlpha   = 0.42,
        bg         = { 0.048, 0.058, 0.092, 0.95 },
        header     = { 0.035, 0.044, 0.070, 0.90 },
        card       = { 0.084, 0.102, 0.152, 0.80 },
        cardHover  = { 0.124, 0.148, 0.214, 0.90 },
        border     = { 0.620, 0.560, 0.380, 0.74 },
        accent     = { 0.930, 0.820, 0.540, 1.00 }, -- soft champagne sun-gold
        accentDim  = { 0.620, 0.540, 0.340, 0.82 },
        text       = { 0.960, 0.962, 0.985, 1.00 },
        textDim    = { 0.720, 0.755, 0.840, 1.00 },
        ok         = { 0.440, 0.880, 0.640, 1.00 },
        warn       = { 0.950, 0.760, 0.400, 1.00 },
        danger     = { 0.920, 0.460, 0.480, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    moonlight = {
        name       = "Eternal Night",
        nameES     = "Luz de Luna",
        art        = ART_DIR .. "moonlight.png",
        artAlpha   = 0.56,
        bg         = { 0.038, 0.046, 0.078, 0.95 },
        header     = { 0.026, 0.034, 0.058, 0.88 },
        card       = { 0.072, 0.086, 0.138, 0.78 },
        cardHover  = { 0.115, 0.138, 0.210, 0.90 },
        border     = { 0.580, 0.660, 0.860, 0.82 },
        accent     = { 0.820, 0.880, 1.000, 1.00 }, -- silver moonlight
        accentDim  = { 0.520, 0.580, 0.740, 0.85 },
        text       = { 0.955, 0.970, 1.000, 1.00 },
        textDim    = { 0.680, 0.730, 0.860, 1.00 },
        ok         = { 0.380, 0.920, 0.680, 1.00 },
        warn       = { 0.980, 0.720, 0.340, 1.00 },
        danger     = { 0.960, 0.400, 0.460, 1.00 },
        hudMode    = false,
        defaultOp  = 0.95,
    },
    crimson = {
        name       = "Crimson Blood",
        nameES     = "Sangre Carmesí",
        art        = ART_DIR .. "crimson.png",
        artAlpha   = 0.38,
        bg         = { 0.056, 0.038, 0.044, 0.95 },
        header     = { 0.042, 0.028, 0.032, 0.90 },
        card       = { 0.096, 0.066, 0.074, 0.80 },
        cardHover  = { 0.142, 0.098, 0.108, 0.90 },
        border     = { 0.560, 0.320, 0.370, 0.74 },
        accent     = { 0.900, 0.520, 0.580, 1.00 }, -- refined velvet ruby-rose
        accentDim  = { 0.600, 0.340, 0.380, 0.82 },
        text       = { 0.965, 0.945, 0.950, 1.00 },
        textDim    = { 0.760, 0.685, 0.705, 1.00 },
        ok         = { 0.440, 0.860, 0.620, 1.00 },
        warn       = { 0.940, 0.760, 0.420, 1.00 },
        danger     = { 0.940, 0.460, 0.480, 1.00 },
        hudMode    = false,
        defaultOp  = 0.95,
    },
    emerald = {
        name       = "Emerald Dream",
        nameES     = "Sueño Esmeralda",
        art        = ART_DIR .. "emerald.png",
        artAlpha   = 0.40,
        bg         = { 0.038, 0.056, 0.058, 0.95 },
        header     = { 0.028, 0.042, 0.044, 0.90 },
        card       = { 0.068, 0.098, 0.100, 0.80 },
        cardHover  = { 0.102, 0.144, 0.146, 0.90 },
        border     = { 0.340, 0.580, 0.540, 0.74 },
        accent     = { 0.520, 0.860, 0.780, 1.00 }, -- soft serene seafoam-emerald
        accentDim  = { 0.320, 0.580, 0.520, 0.82 },
        text       = { 0.945, 0.970, 0.965, 1.00 },
        textDim    = { 0.680, 0.775, 0.760, 1.00 },
        ok         = { 0.440, 0.880, 0.660, 1.00 },
        warn       = { 0.940, 0.780, 0.440, 1.00 },
        danger     = { 0.920, 0.460, 0.480, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    royal = {
        name       = "Royal Gold",
        nameES     = "Oro Real",
        art        = ART_DIR .. "royal.png",
        artAlpha   = 0.40,
        bg         = { 0.048, 0.048, 0.056, 0.95 },
        header     = { 0.036, 0.036, 0.042, 0.90 },
        card       = { 0.086, 0.084, 0.096, 0.82 },
        cardHover  = { 0.128, 0.124, 0.140, 0.92 },
        border     = { 0.600, 0.520, 0.340, 0.76 },
        accent     = { 0.900, 0.780, 0.480, 1.00 }, -- brushed satin antique gold
        accentDim  = { 0.600, 0.500, 0.300, 0.82 },
        text       = { 0.965, 0.955, 0.935, 1.00 },
        textDim    = { 0.755, 0.730, 0.675, 1.00 },
        ok         = { 0.440, 0.880, 0.620, 1.00 },
        warn       = { 0.940, 0.760, 0.400, 1.00 },
        danger     = { 0.920, 0.460, 0.460, 1.00 },
        hudMode    = false,
        defaultOp  = 0.95,
    },
    sakura = {
        name       = "Sakura Blossom",
        nameES     = "Flor de Cerezo",
        art        = ART_DIR .. "sakura.png",
        artAlpha   = 0.40,
        bg         = { 0.054, 0.044, 0.062, 0.95 },
        header     = { 0.040, 0.032, 0.048, 0.90 },
        card       = { 0.094, 0.078, 0.106, 0.80 },
        cardHover  = { 0.138, 0.114, 0.154, 0.90 },
        border     = { 0.580, 0.440, 0.540, 0.74 },
        accent     = { 0.920, 0.720, 0.810, 1.00 }, -- soft Catppuccin dusk-rose
        accentDim  = { 0.620, 0.460, 0.540, 0.82 },
        text       = { 0.965, 0.950, 0.960, 1.00 },
        textDim    = { 0.765, 0.705, 0.750, 1.00 },
        ok         = { 0.460, 0.880, 0.680, 1.00 },
        warn       = { 0.950, 0.780, 0.460, 1.00 },
        danger     = { 0.920, 0.460, 0.520, 1.00 },
        hudMode    = false,
        defaultOp  = 0.94,
    },
    ghost = {
        name       = "Ghost Clear",
        nameES     = "Fantasma",
        art        = nil,
        artAlpha   = 0,
        bg         = { 0.035, 0.040, 0.055, 0.32 },
        header     = { 0.035, 0.040, 0.055, 0.44 },
        card       = { 0.065, 0.075, 0.100, 0.36 },
        cardHover  = { 0.120, 0.138, 0.184, 0.58 },
        border     = { 0.700, 0.750, 0.860, 0.34 },
        accent     = { 0.880, 0.820, 0.620, 1.00 }, -- soft ivory-champagne
        accentDim  = { 0.620, 0.560, 0.420, 0.75 },
        text       = { 0.975, 0.980, 0.995, 1.00 },
        textDim    = { 0.790, 0.825, 0.885, 1.00 },
        ok         = { 0.420, 0.900, 0.640, 1.00 },
        warn       = { 0.950, 0.740, 0.400, 1.00 },
        danger     = { 0.940, 0.460, 0.480, 1.00 },
        hudMode    = false,
        defaultOp  = 0.32,
    },
    hud = {
        name       = "Pure HUD",
        nameES     = "HUD Puro",
        art        = nil,
        artAlpha   = 0,
        bg         = { 0.025, 0.030, 0.040, 0.00 },
        header     = { 0.025, 0.030, 0.040, 0.20 },
        card       = { 0.035, 0.042, 0.058, 0.18 },
        cardHover  = { 0.100, 0.120, 0.160, 0.45 },
        border     = { 0.800, 0.760, 0.620, 0.18 },
        accent     = { 0.920, 0.840, 0.580, 1.00 },
        accentDim  = { 0.660, 0.580, 0.380, 0.70 },
        text       = { 0.985, 0.985, 0.995, 1.00 },
        textDim    = { 0.820, 0.850, 0.900, 1.00 },
        ok         = { 0.420, 0.920, 0.640, 1.00 },
        warn       = { 0.960, 0.760, 0.400, 1.00 },
        danger     = { 0.940, 0.460, 0.480, 1.00 },
        hudMode    = true,
        defaultOp  = 0.05,
    },
}

Theme.BACKDROP_ROUND = {
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\AddOns\\Runepath\\Media\\round_border.png",
    edgeSize = 10,
    insets   = { left = 3, right = 3, top = 3, bottom = 3 },
}

Theme.BACKDROP_ROUND_SM = {
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\AddOns\\Runepath\\Media\\round_border_sm.png",
    edgeSize = 6,
    insets   = { left = 2, right = 2, top = 2, bottom = 2 },
}

Theme.BACKDROP = Theme.BACKDROP_ROUND

function Theme.SetFont(fs, size, flags)
    if not (fs and fs.SetFont) then return end
    local face = _G.STANDARD_TEXT_FONT or "Fonts\\ARIALN.TTF"
    local ok = pcall(fs.SetFont, fs, face, size or 12, flags or "")
    if not ok then
        pcall(fs.SetFont, fs, "Fonts\\ARIALN.TTF", size or 12, flags or "")
    end
    fs:SetShadowColor(0, 0, 0, 0.92)
    fs:SetShadowOffset(1, -1)
end

function Theme.Get()
    local id = (WF.db and WF.db.theme) or "nebula"
    return Theme.PALETTES[id] or Theme.PALETTES.nebula
end

function Theme.GetName(id)
    local p = Theme.PALETTES[id]
    if not p then return tostring(id) end
    return WF.L(p.name, p.nameES)
end

function Theme.GetOpacity()
    local v = WF.db and tonumber(WF.db.bgOpacity)
    if v == nil then return 0.94 end
    return math.max(0, math.min(1, v))
end

function Theme.RgbToHex(c)
    local r = math.floor(math.max(0, math.min(1, (c and c[1]) or 1)) * 255 + 0.5)
    local g = math.floor(math.max(0, math.min(1, (c and c[2]) or 1)) * 255 + 0.5)
    local b = math.floor(math.max(0, math.min(1, (c and c[3]) or 1)) * 255 + 0.5)
    return string.format("%02X%02X%02X", r, g, b)
end

-- Apply bespoke background artwork texture cleanly inside a rounded window
function Theme.ApplyArt(tex, alphaScale)
    if not tex then return end
    local p = Theme.Get()
    local op = alphaScale ~= nil and alphaScale or Theme.GetOpacity()
    if p.art and op > 0.05 then
        tex:SetTexture(p.art)
        tex:SetAlpha((p.artAlpha or 0.55) * op)
        tex:Show()
    else
        tex:Hide()
    end
end

function Theme.StyleBox(frame, bgCol, borderCol, alphaOverride)
    if not frame.SetBackdrop then
        Mixin(frame, BackdropTemplateMixin)
    end
    local h = frame.GetHeight and frame:GetHeight() or 0
    local bd = (h > 0 and h < 42) and Theme.BACKDROP_ROUND_SM or Theme.BACKDROP_ROUND
    if frame._wfBackdrop ~= bd then
        frame._wfBackdrop = bd
        frame:SetBackdrop(bd)
    end
    local op = alphaOverride ~= nil and alphaOverride or Theme.GetOpacity()
    local ba = (bgCol[4] or 1) * op
    local ea = (borderCol[4] or 1) * math.max(0.22, op)
    if Theme.Get().hudMode and op <= 0.08 then
        ba, ea = 0, 0
    end
    frame:SetBackdropColor(bgCol[1], bgCol[2], bgCol[3], ba)
    frame:SetBackdropBorderColor(borderCol[1], borderCol[2], borderCol[3], ea)
end

-- Subtle glassmorphic top highlight + soft vertical sheen (combat/version safe)
function Theme.ApplyGlassSheen(frame, col, alpha)
    if not frame then return end
    local p = Theme.Get()
    local c = col or p.accent
    local op = Theme.GetOpacity()
    local a = (alpha or 0.24) * math.max(0.25, op)
    if p.hudMode and op <= 0.08 then a = 0 end

    if not frame._wfSheenTop then
        local top = frame:CreateTexture(nil, "OVERLAY", nil, 2)
        top:SetHeight(1)
        top:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -1)
        top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -1)
        frame._wfSheenTop = top
    end
    frame._wfSheenTop:SetColorTexture(
        math.min(1, c[1] * 0.65 + 0.35),
        math.min(1, c[2] * 0.65 + 0.35),
        math.min(1, c[3] * 0.65 + 0.35),
        math.min(0.65, a * 1.45)
    )

    if not frame._wfSheenGrad then
        local grad = frame:CreateTexture(nil, "ARTWORK", nil, -6)
        grad:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
        grad:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
        grad:SetColorTexture(1, 1, 1, 1)
        frame._wfSheenGrad = grad
    end
    if CreateColor and frame._wfSheenGrad.SetGradient then
        local topC = CreateColor(c[1], c[2], c[3], a * 0.34)
        local botC = CreateColor(0, 0, 0, a * 0.42)
        frame._wfSheenGrad:SetGradient("VERTICAL", botC, topC)
    else
        frame._wfSheenGrad:SetColorTexture(c[1], c[2], c[3], a * 0.08)
    end
end

function Theme.CreateButton(parent, w, h, label)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)
    btn._active = false

    local sheen = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    sheen:SetHeight(1)
    sheen:SetPoint("TOPLEFT", btn, "TOPLEFT", 4, -1)
    sheen:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -4, -1)
    btn._sheen = sheen

    local txt = btn:CreateFontString(nil, "OVERLAY")
    Theme.SetFont(txt, 11)
    txt:SetPoint("LEFT", btn, "LEFT", 6, 0)
    txt:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    txt:SetJustifyH("CENTER")
    txt:SetWordWrap(false)
    txt:SetText(label or "")
    btn.label = txt

    btn.ApplyTheme = function(self)
        local p = Theme.Get()
        local acc = self._accent or p.accent
        if self._active then
            Theme.StyleBox(self, { acc[1] * 0.24, acc[2] * 0.24, acc[3] * 0.24, 0.94 }, acc, math.max(0.62, Theme.GetOpacity()))
            self.label:SetTextColor(math.min(1, acc[1] * 0.65 + 0.35), math.min(1, acc[2] * 0.65 + 0.35), math.min(1, acc[3] * 0.65 + 0.35))
            self._sheen:SetColorTexture(math.min(1, acc[1] + 0.25), math.min(1, acc[2] + 0.25), math.min(1, acc[3] + 0.25), 0.48)
        else
            Theme.StyleBox(self, p.card, p.border, math.max(0.50, Theme.GetOpacity()))
            self.label:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            self._sheen:SetColorTexture(1, 1, 1, 0.10)
        end
    end

    btn.SetActive = function(self, active, accent)
        self._active = active and true or false
        self._accent = accent
        self:ApplyTheme()
    end

    btn:SetScript("OnEnter", function(self)
        local p = Theme.Get()
        if not self._active then
            Theme.StyleBox(self, p.cardHover, p.accentDim, math.max(0.68, Theme.GetOpacity()))
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            self._sheen:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.30)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self:ApplyTheme()
    end)

    btn:ApplyTheme()
    return btn
end

-- Modern rounded pill toggle switch (label left, sliding pill track + glowing knob right)
function Theme.CreatePillSwitch(parent, w, h, label)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)
    btn._active = false
    btn._warn = false

    local sheen = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    sheen:SetHeight(1)
    sheen:SetPoint("TOPLEFT", btn, "TOPLEFT", 5, -1)
    sheen:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -5, -1)
    btn._sheen = sheen

    local txt = btn:CreateFontString(nil, "OVERLAY")
    Theme.SetFont(txt, 11)
    txt:SetPoint("LEFT", btn, "LEFT", 10, 0)
    txt:SetPoint("RIGHT", btn, "RIGHT", -44, 0)
    txt:SetJustifyH("LEFT")
    txt:SetWordWrap(false)
    txt:SetText(label or "")
    btn.label = txt

    local track = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    track:SetSize(28, 14)
    track:SetPoint("RIGHT", btn, "RIGHT", -9, 0)
    track:EnableMouse(false)
    btn.track = track

    local knob = track:CreateTexture(nil, "OVERLAY", nil, 2)
    knob:SetSize(10, 10)
    knob:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
    btn.knob = knob
    btn.dot = knob -- backwards compatibility alias

    btn.ApplyTheme = function(self)
        local p = Theme.Get()
        local acc = self._accent or p.accent
        local op = math.max(0.72, Theme.GetOpacity())
        if self._warn then
            Theme.StyleBox(self, p.card, { 1.0, 0.76, 0.22, 0.85 }, op)
            Theme.StyleBox(self.track, { 0.26, 0.20, 0.06, 0.95 }, { 1.0, 0.76, 0.22, 0.90 }, 0.96)
            self.knob:ClearAllPoints()
            self.knob:SetPoint("LEFT", self.track, "LEFT", 2, 0)
            self.knob:SetVertexColor(1.0, 0.78, 0.24, 1.0)
            self.label:SetTextColor(1.0, 0.86, 0.45)
            self._sheen:SetColorTexture(1.0, 0.78, 0.24, 0.30)
        elseif self._active then
            Theme.StyleBox(self, { acc[1] * 0.17, acc[2] * 0.17, acc[3] * 0.17, 0.94 }, acc, op)
            Theme.StyleBox(self.track, { acc[1] * 0.50, acc[2] * 0.50, acc[3] * 0.50, 0.96 }, acc, 0.98)
            self.knob:ClearAllPoints()
            self.knob:SetPoint("RIGHT", self.track, "RIGHT", -2, 0)
            self.knob:SetVertexColor(1, 1, 1, 1)
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            self._sheen:SetColorTexture(math.min(1, acc[1] + 0.25), math.min(1, acc[2] + 0.25), math.min(1, acc[3] + 0.25), 0.42)
        else
            Theme.StyleBox(self, p.card, p.border, op)
            Theme.StyleBox(self.track, { 0.06, 0.07, 0.10, 0.90 }, p.border, 0.92)
            self.knob:ClearAllPoints()
            self.knob:SetPoint("LEFT", self.track, "LEFT", 2, 0)
            self.knob:SetVertexColor(p.textDim[1], p.textDim[2], p.textDim[3], 0.85)
            self.label:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            self._sheen:SetColorTexture(1, 1, 1, 0.09)
        end
    end

    btn.SetActive = function(self, active, accent)
        self._active = active and true or false
        self._accent = accent
        self._warn = false
        self:ApplyTheme()
    end

    btn.SetWarning = function(self, isWarn)
        self._warn = isWarn and true or false
        if isWarn then self._active = false end
        self:ApplyTheme()
    end

    btn:SetScript("OnEnter", function(self)
        local p = Theme.Get()
        if not self._active and not self._warn then
            Theme.StyleBox(self, p.cardHover, p.accentDim, 0.95)
            self.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            self._sheen:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.28)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self:ApplyTheme()
    end)

    btn:ApplyTheme()
    return btn
end

function Theme.Select(id)
    if not Theme.PALETTES[id] then return end
    if WF.db then
        WF.db.theme = id
        WF.db.bgOpacity = Theme.PALETTES[id].defaultOp or 0.94
    end
    WF.Emit("THEME_CHANGED")
end

function Theme.SetOpacity(val)
    val = math.max(0, math.min(1, tonumber(val) or 0.94))
    if WF.db then WF.db.bgOpacity = val end
    WF.Emit("THEME_CHANGED")
end

function Theme.Cycle()
    local cur = (WF.db and WF.db.theme) or "nebula"
    local nextIdx = 1
    for i, id in ipairs(Theme.ORDER) do
        if id == cur then
            nextIdx = (i % #Theme.ORDER) + 1
            break
        end
    end
    Theme.Select(Theme.ORDER[nextIdx])
end

-- =============================================================================
-- Runepath Motion Engine (Zero-Idle-CPU Smooth Transitions & Shimmer Effects)
-- Combat-safe, 100% toggleable via WF.db.animations (/rp -> Settings)
-- =============================================================================
function Theme.AnimationsEnabled()
    return (WF.db == nil) or (WF.db.animations ~= false)
end

local Anim = {}
Theme.Anim = Anim

local activeAnims = {}
local animDriver = CreateFrame("Frame")
local driverRunning = false

local function EaseOutCubic(t)
    local u = 1 - t
    return 1 - u * u * u
end

local function StepAnims(_, elapsed)
    local dt = math.min(0.05, elapsed or 0.016)
    local anyLeft = false
    for key, a in pairs(activeAnims) do
        a.t = a.t + dt
        local p = (a.dur > 0) and math.min(1, a.t / a.dur) or 1
        local e = EaseOutCubic(p)
        local ok = pcall(a.fn, e, p)
        if not ok or p >= 1 then
            activeAnims[key] = nil
        else
            anyLeft = true
        end
    end
    if not anyLeft then
        animDriver:SetScript("OnUpdate", nil)
        driverRunning = false
    end
end

local function StartAnim(key, dur, fn)
    activeAnims[key] = { t = 0, dur = dur, fn = fn }
    if not driverRunning then
        driverRunning = true
        animDriver:SetScript("OnUpdate", StepAnims)
    end
end

local function EaseOutBack(t)
    local c1 = 1.45
    local c3 = c1 + 1
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

-- Smooth fade-in (+ lively elastic scale pop) when revealing a frame/popup
function Anim.Show(frame, style)
    if not frame then return end
    frame:Show()
    if not Theme.AnimationsEnabled() then
        frame:SetAlpha(1)
        if style == "pop" and not (InCombatLockdown and InCombatLockdown()) then
            frame:SetScale(1)
        end
        return
    end
    local doPop = (style == "pop") and not (InCombatLockdown and InCombatLockdown())
    local dur = (style == "fast") and 0.24 or 0.28
    frame:SetAlpha(0.0)
    if doPop then frame:SetScale(0.88) end
    StartAnim(frame, dur, function(e, p)
        if not frame:IsShown() then return end
        frame:SetAlpha(p >= 1 and 1 or e)
        if doPop and not (InCombatLockdown and InCombatLockdown()) then
            local s = (p >= 1) and 1 or (0.88 + 0.12 * EaseOutBack(p))
            frame:SetScale(s)
        end
    end)
end

-- Silky text transition fade when step title/detail updates
function Anim.FadeText(fs, dur)
    if not fs then return end
    if not Theme.AnimationsEnabled() then
        fs:SetAlpha(1)
        return
    end
    fs:SetAlpha(0.05)
    StartAnim(fs, dur or 0.34, function(e, p)
        fs:SetAlpha(p >= 1 and 1 or (0.05 + 0.95 * e))
    end)
end

-- Radiant luminous light-sweep shimmer across a card (step change / quest complete!)
function Anim.FlashSweep(frame, col, dur)
    if not frame or not Theme.AnimationsEnabled() or not frame:IsShown() then return end
    local pal = Theme.Get()
    local c = col or pal.accent
    if not frame._rpSweep then
        local clip = CreateFrame("Frame", nil, frame)
        clip:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
        clip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
        clip:SetClipsChildren(true)
        clip:SetFrameLevel((frame:GetFrameLevel() or 10) + 8)

        local beam = clip:CreateTexture(nil, "OVERLAY", nil, 7)
        beam:SetWidth(96)
        beam:SetPoint("TOP", clip, "TOP", 0, 0)
        beam:SetPoint("BOTTOM", clip, "BOTTOM", 0, 0)
        beam:SetBlendMode("ADD")
        beam:SetTexture("Interface\\Buttons\\WHITE8X8")
        if CreateColor and beam.SetGradient then
            beam:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.85))
        end

        local flash = clip:CreateTexture(nil, "OVERLAY", nil, 6)
        flash:SetAllPoints(clip)
        flash:SetBlendMode("ADD")
        flash:SetColorTexture(1, 1, 1, 0)

        frame._rpSweep = { clip = clip, beam = beam, flash = flash }
    end

    local sw = frame._rpSweep
    local w = frame:GetWidth() or 260
    sw.clip:Show()
    sw.beam:SetVertexColor(c[1], c[2], c[3], 0.85)
    sw.flash:SetColorTexture(c[1], c[2], c[3], 0.30)

    StartAnim(sw.clip, dur or 0.62, function(e, p)
        if p >= 1 or not frame:IsShown() then
            sw.clip:Hide()
            return
        end
        local xOff = -96 + (w + 192) * e
        sw.beam:ClearAllPoints()
        sw.beam:SetPoint("TOPLEFT", sw.clip, "TOPLEFT", xOff, 0)
        sw.beam:SetPoint("BOTTOMLEFT", sw.clip, "BOTTOMLEFT", xOff, 0)
        local fade = math.sin(p * math.pi)
        sw.beam:SetAlpha(fade * 0.85)
        sw.flash:SetColorTexture(c[1], c[2], c[3], fade * 0.28)
    end)
end

-- Smooth fade-in on GameTooltip when animations are enabled
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnShow", function(self)
        if not Theme.AnimationsEnabled() then return end
        self:SetAlpha(0.05)
        StartAnim("RP_TOOLTIP", 0.16, function(e, p)
            if not self:IsShown() then return end
            self:SetAlpha(p >= 1 and 1 or (0.05 + 0.95 * e))
        end)
    end)
end
