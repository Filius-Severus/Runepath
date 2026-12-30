-- =============================================================================
-- Runepath // ArmoryPopup
-- Compact, theme-reactive floating card for newly discovered gear upgrades.
-- =============================================================================

local _, WF = ...

local Popup = {}
WF.ArmoryPopup = Popup

local currentEntry = nil

local frame = CreateFrame("Frame", "RunepathArmoryPopup", UIParent, "BackdropTemplate")
frame:SetSize(282, 108)
frame:SetFrameStrata("MEDIUM")
frame:SetFrameLevel(45)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:Hide()

local function AnchorToGuide()
    frame:ClearAllPoints()
    local gf = _G.RunepathGuideFrame
    if gf and gf:IsShown() then
        frame:SetPoint("TOPRIGHT", gf, "TOPLEFT", -8, 0)
    else
        frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 210, 155)
    end
end

local bgArt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
bgArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
bgArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)

local SKIP_ICON = "Interface\\AddOns\\Runepath\\Media\\icon_skip.png"

-- Top header row
local hdrLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(hdrLbl, 9.5)
hdrLbl:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -8)
hdrLbl:SetText(WF.L("ARMORY LENS", "ARMORY LENS"))

-- Clickable role pill (shows active spec profile & cycles Auto -> DPS -> Tank -> Heal)
local roleBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
roleBtn:SetSize(112, 16)
roleBtn:SetPoint("LEFT", hdrLbl, "RIGHT", 6, 0)
local roleTxt = roleBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(roleTxt, 8.5)
roleTxt:SetPoint("CENTER", 0, 0)
roleBtn:SetScript("OnClick", function()
    if WF.ArmoryLens and WF.ArmoryLens.CycleRoleOverride then
        WF.ArmoryLens.CycleRoleOverride()
        if currentEntry and WF.ArmoryLens.GetProfileLabel then
            roleTxt:SetText(WF.ArmoryLens.GetProfileLabel())
        end
    end
end)
roleBtn:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(WF.L("Evaluation Profile", "Perfil de evaluación"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Click to cycle: Auto / DPS / Tank / Heal", "Clic para cambiar: Auto / DPS / Tanque / Healer"), 0.88, 0.90, 0.94)
    GameTooltip:Show()
end)
roleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local pctLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(pctLbl, 10.5)
pctLbl:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -7)

-- Item icon button (hover shows full WoW item + comparison tooltip)
local iconBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
iconBtn:SetSize(38, 38)
iconBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -26)
local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
iconTex:SetPoint("TOPLEFT", 2, -2)
iconTex:SetPoint("BOTTOMRIGHT", -2, 2)
iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)

iconBtn:SetScript("OnEnter", function(self)
    if not currentEntry then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local liveBag, liveSlot = currentEntry.bag, currentEntry.slot
    if currentEntry.itemID and WF.ArmoryLens and WF.ArmoryLens.FindItemInBags then
        local b, s = WF.ArmoryLens.FindItemInBags(currentEntry.itemID)
        if b and s then liveBag, liveSlot = b, s end
    end
    if liveBag and liveSlot and GameTooltip.SetBagItem then
        GameTooltip:SetBagItem(liveBag, liveSlot)
    elseif currentEntry.link and GameTooltip.SetHyperlink then
        GameTooltip:SetHyperlink(currentEntry.link)
    end
    GameTooltip:Show()
end)
iconBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local nameLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(nameLbl, 11.5)
nameLbl:SetPoint("TOPLEFT", iconBtn, "TOPRIGHT", 9, -2)
nameLbl:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
nameLbl:SetJustifyH("LEFT")
nameLbl:SetWordWrap(false)

local subLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(subLbl, 9.5)
subLbl:SetPoint("TOPLEFT", nameLbl, "BOTTOMLEFT", 0, -4)
subLbl:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
subLbl:SetJustifyH("LEFT")
subLbl:SetWordWrap(false)

-- Action buttons: Equip (primary) & Red X Dismiss (matches GuideFrame red X style)
local btnEquip = WF.Theme.CreateButton(frame, 228, 24, WF.L("Equip", "Equipar"))
btnEquip:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 10, 9)
btnEquip:SetScript("OnClick", function()
    if WF.ArmoryLens then WF.ArmoryLens.EquipCurrent() end
end)

local btnDismiss = CreateFrame("Button", nil, frame, "BackdropTemplate")
btnDismiss:SetSize(28, 24)
btnDismiss:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 9)
btnDismiss.icon = btnDismiss:CreateTexture(nil, "OVERLAY")
btnDismiss.icon:SetSize(13, 13)
btnDismiss.icon:SetPoint("CENTER", 0, 0)
btnDismiss.icon:SetTexture(SKIP_ICON)
btnDismiss.ApplyTheme = function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.65, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(self, { 0.22, 0.06, 0.07, 0.88 }, p.danger, op * 0.90)
    self.icon:SetVertexColor(1.0, 0.56, 0.54, 0.95)
end
btnDismiss:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, { 0.36, 0.08, 0.09, 0.96 }, p.danger, 0.98)
    self.icon:SetVertexColor(1.0, 0.78, 0.76, 1.0)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(WF.L("Dismiss", "Descartar"), p.danger[1], p.danger[2], p.danger[3])
    GameTooltip:Show()
end)
btnDismiss:SetScript("OnLeave", function(self)
    self:ApplyTheme()
    GameTooltip:Hide()
end)
btnDismiss:SetScript("OnClick", function()
    if currentEntry and WF.ArmoryLens then
        WF.ArmoryLens.DismissItem(currentEntry.itemID)
    else
        frame:Hide()
    end
end)

local function ApplyNameColor(p, entry)
    if not entry then return end
    local r, g, b = 1, 1, 1
    if GetItemQualityColor and entry.quality then
        r, g, b = GetItemQualityColor(entry.quality)
    end
    local q = entry.quality
    if p and p.isLight then
        if not q or q == 1 then
            r, g, b = 0.34, 0.32, 0.30 -- readable dark grey on parchment
        elseif q == 0 then
            r, g, b = 0.44, 0.42, 0.40
        elseif q == 2 then
            r, g, b = 0.08, 0.50, 0.08
        elseif q == 3 then
            r, g, b = 0.00, 0.34, 0.68
        else
            r, g, b = r * 0.65, g * 0.65, b * 0.65
        end
    elseif (not q or q == 1) then
        r, g, b = 0.80, 0.80, 0.80 -- clean soft grey instead of harsh pure white
    end
    nameLbl:SetTextColor(r, g, b)
    WF.Theme.ApplyFontShadow(nameLbl, p and p.isLight)
end

function Popup.ApplyTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.84, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(frame, p.bg, p.accent, op)
    WF.Theme.ApplyArt(bgArt, op)
    hdrLbl:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    pctLbl:SetTextColor(p.ok[1], p.ok[2], p.ok[3])
    subLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    btnEquip:SetActive(true, p.ok)
    btnDismiss:ApplyTheme()
    WF.Theme.StyleBox(roleBtn, p.surface or p.header, p.border, 0.92)
    roleTxt:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    if WF.ArmoryLens and WF.ArmoryLens.GetProfileLabel then
        roleTxt:SetText(WF.ArmoryLens.GetProfileLabel())
    end
    if currentEntry then ApplyNameColor(p, currentEntry) end
end

function Popup.ShowEntry(entry, queueCount)
    if not entry then frame:Hide(); return end
    currentEntry = entry
    AnchorToGuide()
    Popup.ApplyTheme()

    iconTex:SetTexture(entry.icon or 134400)
    local r, g, b = 1, 1, 1
    if GetItemQualityColor and entry.quality then
        r, g, b = GetItemQualityColor(entry.quality)
    end
    WF.Theme.StyleBox(iconBtn, { 0.04, 0.05, 0.07, 0.95 }, { r, g, b, 0.95 }, 0.98)

    local p = WF.Theme.Get()
    nameLbl:SetText(WF.Theme.TintInline(entry.name or ""))
    ApplyNameColor(p, entry)
    WF.Theme.ApplyFontShadow(hdrLbl, p and p.isLight)
    WF.Theme.ApplyFontShadow(pctLbl, p and p.isLight)
    WF.Theme.ApplyFontShadow(subLbl, p and p.isLight)

    local slotTxt = (entry.equipLoc and _G[entry.equipLoc]) or ""
    local boeTxt = entry.isBoE and ("  •  |cFFFFB844" .. WF.L("Binds on Equip", "Se liga al equipar") .. "|r") or ""
    local qTxt = (queueCount and queueCount > 1) and string.format("  (1/%d)", queueCount) or ""
    subLbl:SetText(WF.Theme.TintInline(slotTxt .. boeTxt .. qTxt))

    btnEquip.label:SetText(entry.isBoE and WF.L("Bind & Equip", "Ligar y equipar") or WF.L("Equip", "Equipar"))
    pctLbl:SetText(entry.pct and entry.pct >= 100 and WF.L("NEW", "NUEVO") or string.format("+%d%%", entry.pct or 0))
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
end

function Popup.Hide()
    currentEntry = nil
    frame:Hide()
end

WF.On("THEME_CHANGED", function()
    Popup.ApplyTheme()
end)
