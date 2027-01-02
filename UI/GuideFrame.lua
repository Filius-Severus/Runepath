-- =============================================================================
-- Runepath // GuideFrame (Sleek Compact Tactical Mission Strip)
--   * Narrow, refined 292px HUD aligned cleanly under the minimap
--   * 3px glowing left semantic rail + borderless action/distance column + 1px hairline
--   * Crisp modern typography (11-13px) + 2px integrated zone progress bar
--   * Max 3 upcoming steps in collapsible drawer + "While you're here" / Manual pill
-- =============================================================================

local _, WF = ...

local GF = {}
WF.GuideFrame = GF

local frame = CreateFrame("Frame", "RunepathGuideFrame", UIParent, "BackdropTemplate")
frame:SetSize(348, 100)
frame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -36, -210)
frame:SetFrameStrata("MEDIUM")
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")

frame:SetScript("OnDragStart", function(self)
    if WF.db and WF.db.guideLocked then return end
    self:StartMoving()
end)
local function LockAnchorTopRight(saveToDb)
    local uiS = (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
    local fS = (frame.GetEffectiveScale and frame:GetEffectiveScale()) or uiS
    if uiS <= 0 then uiS = 1 end
    if fS <= 0 then fS = uiS end
    local r = frame:GetRight()
    local t = frame:GetTop()
    local ur = UIParent:GetRight()
    local ut = UIParent:GetTop()
    if not (r and t and ur and ut) then return end
    local x = math.floor(((r * fS - ur * uiS) / fS) + 0.5)
    local y = math.floor(((t * fS - ut * uiS) / fS) + 0.5)
    frame:ClearAllPoints()
    frame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", x, y)
    if saveToDb and WF.db then
        WF.db.guidePos = { pt = "TOPRIGHT", relPt = "TOPRIGHT", x = x, y = y }
    end
end

frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    LockAnchorTopRight(true)
end)

frame:SetScript("OnMouseUp", function(_, btn)
    if btn == "RightButton" and IsShiftKeyDown and IsShiftKeyDown() then
        if WF.Auto and WF.Auto.GuideToQuestGiver then
            WF.Auto.GuideToQuestGiver()
        end
    end
end)

frame:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    local tgt = WF.Nav and WF.Nav.target
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    if tgt and tgt.title then
        GameTooltip:AddLine(tgt.title, p.accent[1], p.accent[2], p.accent[3])
        if tgt.detail and tgt.detail ~= "" then
            GameTooltip:AddLine(tgt.detail, 0.92, 0.92, 0.95, true)
        elseif tgt.npcName then
            GameTooltip:AddLine("NPC: " .. tgt.npcName, 0.92, 0.92, 0.95)
        end
        if tgt.questID and WF.Data and WF.Data.GetQuestSummary then
            local summary = WF.Data.GetQuestSummary(tgt.questID)
            if summary then
                GameTooltip:AddLine(summary, 0.78, 0.85, 0.92, true)
            end
        end
        if WF.LocationNotes and WF.LocationNotes.GetForTarget then
            local loc = WF.LocationNotes.GetForTarget(tgt)
            if loc then
                if loc.portalHint then
                    GameTooltip:AddLine("» " .. loc.portalHint, 0.49, 0.78, 1.00, true)
                end
                if loc.npcNote then
                    GameTooltip:AddLine("» " .. loc.npcNote, 1.00, 0.84, 0.36, true)
                end
                if loc.questFull then
                    GameTooltip:AddLine("» " .. loc.questFull, 1.00, 0.84, 0.40, true)
                end
                if loc.spatial then
                    if loc.spatial.elevFull then
                        GameTooltip:AddLine(loc.spatial.elevFull, 0.42, 0.92, 1.00, true)
                    end
                    if loc.spatial.envFull then
                        GameTooltip:AddLine(loc.spatial.envFull, 0.72, 0.86, 0.96, true)
                    end
                end
            end
        end
        GameTooltip:AddLine(" ")
    else
        GameTooltip:AddLine("Runepath HUD", p.accent[1], p.accent[2], p.accent[3])
    end
    if WF.db and WF.db.guideLocked then
        GameTooltip:AddLine(WF.L("HUD is locked. Click 'L' to unlock and move it.", "La caja está bloqueada. Pulsa 'L' para moverla."), 0.72, 0.75, 0.80)
    else
        GameTooltip:AddLine(WF.L("Drag to move  •  Click 'L' to lock  •  Click 'WF' for Radar", "Arrastra para mover  •  'L' bloquea  •  'WF' abre el Radar"), 0.72, 0.75, 0.80)
    end
    if tgt and tgt.questID then
        GameTooltip:AddLine(WF.L("Shift + Right-click: Guide back to Quest Giver NPC", "Shift + Clic der: Volver al NPC de esta misión"), 0.45, 0.92, 0.58)
    end
    GameTooltip:Show()
end)
frame:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Bespoke atmospheric theme artwork layer clipped inside rounded border
local bgArt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
bgArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
bgArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
bgArt:SetTexCoord(0.0, 1.0, 0.25, 0.75)

-- Left 3px luminous semantic rail (inset cleanly inside the rounded corners)
local rail = frame:CreateTexture(nil, "OVERLAY")
rail:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -6)
rail:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 3, 6)
rail:SetWidth(3)
rail:SetColorTexture(0.88, 0.71, 0.31, 1.0)

-- Borderless sleek left Action + Live Distance column with soft luminous wash
local badge = CreateFrame("Frame", nil, frame)
badge:SetSize(50, 62)
badge:SetPoint("LEFT", frame, "LEFT", 7, 0)

local badgeWash = frame:CreateTexture(nil, "ARTWORK", nil, -5)
badgeWash:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -4)
badgeWash:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 6, 4)
badgeWash:SetWidth(54)
badgeWash:SetColorTexture(1, 1, 1, 1)

local function SetBadgeWashColor(col)
    local op = WF.Theme.GetOpacity()
    local a = (WF.Theme.Get().hudMode and op <= 0.08) and 0 or (0.16 * math.max(0.30, op))
    if CreateColor and badgeWash.SetGradient then
        local leftC = CreateColor(col[1], col[2], col[3], a)
        local rightC = CreateColor(col[1], col[2], col[3], 0)
        badgeWash:SetGradient("HORIZONTAL", leftC, rightC)
    else
        badgeWash:SetColorTexture(col[1], col[2], col[3], a * 0.45)
    end
end

local badgeGlyph = badge:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(badgeGlyph, 18, "OUTLINE")
badgeGlyph:SetPoint("TOP", badge, "TOP", 0, -4)
badgeGlyph:Hide()

-- Crisp 40x40 HD semantic icon medallion (crossed swords / ! / ? / corpse / compass)
local badgeBox = CreateFrame("Frame", nil, badge, "BackdropTemplate")
badgeBox:SetSize(40, 40)
badgeBox:SetPoint("TOP", badge, "TOP", 0, -3)
local badgeIcon = badgeBox:CreateTexture(nil, "ARTWORK")
badgeIcon:SetSize(28, 28)
badgeIcon:SetPoint("CENTER", badgeBox, "CENTER", 0, 0)

local KIND_ICON_MAP = {
    corpse    = "Interface\\AddOns\\Runepath\\Media\\pin_corpse.png",
    service   = "Interface\\AddOns\\Runepath\\Media\\icon_compass.png",
    turnin    = "Interface\\AddOns\\Runepath\\Media\\pin_turnin.png",
    accept    = "Interface\\AddOns\\Runepath\\Media\\pin_accept.png",
    objective = "Interface\\AddOns\\Runepath\\Media\\lens_kill.png",
}

local function UpdateBadgeEmblem(kind, col, p)
    local tex = KIND_ICON_MAP[kind]
    if tex then
        badgeIcon:SetTexture(tex)
        local isBigRing = (kind == "accept" or kind == "turnin" or kind == "corpse")
        local sz = isBigRing and 32 or 26
        badgeIcon:SetSize(sz, sz)
        if p and p.isLight then
            WF.Theme.StyleBox(badgeBox, { 0.36, 0.23, 0.11, 0.96 }, { 0.80, 0.60, 0.24, 0.98 }, 0.96)
            badgeIcon:SetVertexColor(
                math.min(1, (col and col[1] or 0.95) * 0.45 + 0.55),
                math.min(1, (col and col[2] or 0.82) * 0.45 + 0.55),
                math.min(1, (col and col[3] or 0.45) * 0.45 + 0.45),
                1.0
            )
        else
            local c = col or (p and p.accent) or { 0.88, 0.71, 0.31, 1.0 }
            WF.Theme.StyleBox(badgeBox, { c[1] * 0.18, c[2] * 0.18, c[3] * 0.18, 0.92 }, c, 0.94)
            badgeIcon:SetVertexColor(c[1], c[2], c[3], 1.0)
        end
        badgeGlyph:Hide()
        badgeBox:Show()
    else
        badgeBox:Hide()
        badgeGlyph:Show()
    end
end

-- Live 3D NPC Portrait well (replaces medallion cleanly when an NPC creature model is available)
local npcPortrait = WF.NpcPortrait and WF.NpcPortrait.Create and WF.NpcPortrait.Create(badge, badgeBox) or nil

local badgeDist = badge:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(badgeDist, 11.5)
badgeDist:SetPoint("BOTTOM", badge, "BOTTOM", 0, -2)

-- Delicate 1px vertical hairline separating badge from mission info (anchored to frame top/bottom so text never drifts down!)
local vDiv = frame:CreateTexture(nil, "ARTWORK")
vDiv:SetPoint("TOPLEFT", frame, "TOPLEFT", 60, -10)
vDiv:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 60, 10)
vDiv:SetWidth(1)
vDiv:SetColorTexture(1, 1, 1, 0.12)

-- Right slim 2x2 HD vector icon controls ([Compass][Skip] / [Steps][Lock])
local ICON_COMPASS = "Interface\\AddOns\\Runepath\\Media\\icon_compass.png"
local ICON_SKIP    = "Interface\\AddOns\\Runepath\\Media\\icon_skip.png"
local ICON_LIST    = "Interface\\AddOns\\Runepath\\Media\\icon_list.png"
local ICON_LOCK    = "Interface\\AddOns\\Runepath\\Media\\icon_lock.png"
local ICON_UNLOCK  = "Interface\\AddOns\\Runepath\\Media\\icon_unlock.png"
local ICON_PARTY   = "Interface\\AddOns\\Runepath\\Media\\lens_talk.png"

local function CreateHudIconBtn(parent, texPath, isDanger)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(20, 20)
    b._active = false
    b._danger = isDanger and true or false

    local ic = b:CreateTexture(nil, "OVERLAY")
    ic:SetSize(13, 13)
    ic:SetPoint("CENTER", 0, 0)
    ic:SetTexture(texPath)
    b.icon = ic

    local x1, x2
    if isDanger then
        ic:Hide()
        x1 = b:CreateLine(nil, "OVERLAY")
        x1:SetThickness(1.6)
        x1:SetStartPoint("CENTER", b, -4, -4)
        x1:SetEndPoint("CENTER", b, 4, 4)
        x2 = b:CreateLine(nil, "OVERLAY")
        x2:SetThickness(1.6)
        x2:SetStartPoint("CENTER", b, -4, 4)
        x2:SetEndPoint("CENTER", b, 4, -4)
    end
    local function SetDangerXColor(cr, cg, cb, ca)
        if x1 and x2 then
            x1:SetColorTexture(cr, cg, cb, ca or 1.0)
            x2:SetColorTexture(cr, cg, cb, ca or 1.0)
        end
    end

    b.ApplyTheme = function(self)
        local p = WF.Theme.Get()
        local op = math.max(0.65, WF.Theme.GetOpacity())
        if self._danger then
            if p.isLight then
                WF.Theme.StyleBox(self, { 0.54, 0.14, 0.12, 0.96 }, { 0.86, 0.38, 0.32, 0.98 }, 0.98)
                SetDangerXColor(1.0, 0.92, 0.88, 1.0)
            else
                WF.Theme.StyleBox(self, { 0.22, 0.06, 0.07, 0.88 }, p.danger, op * 0.90)
                SetDangerXColor(1.0, 0.58, 0.56, 0.96)
            end
        elseif self._active then
            if p.isLight then
                WF.Theme.StyleBox(self, { 0.58, 0.38, 0.11, 0.98 }, { 0.90, 0.72, 0.34, 1.0 }, 0.98)
                self.icon:SetVertexColor(1.0, 0.96, 0.82, 1.0)
            else
                WF.Theme.StyleBox(self, { p.accent[1] * 0.24, p.accent[2] * 0.24, p.accent[3] * 0.24, 0.95 }, p.accent, op)
                self.icon:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
            end
        else
            if p.isLight then
                WF.Theme.StyleBox(self, { 0.36, 0.23, 0.11, 0.96 }, { 0.78, 0.57, 0.22, 0.96 }, 0.96)
                self.icon:SetVertexColor(0.99, 0.91, 0.68, 1.0)
            else
                WF.Theme.StyleBox(self, p.card, p.border, op * 0.90)
                self.icon:SetVertexColor(p.textDim[1], p.textDim[2], p.textDim[3], 0.95)
            end
        end
    end

    b.SetActive = function(self, active)
        self._active = active and true or false
        self:ApplyTheme()
    end

    b:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        if self._danger then
            if p.isLight then
                WF.Theme.StyleBox(self, { 0.68, 0.17, 0.14, 1.0 }, { 0.96, 0.48, 0.40, 1.0 }, 1.0)
                SetDangerXColor(1.0, 0.96, 0.94, 1.0)
            else
                WF.Theme.StyleBox(self, { 0.36, 0.08, 0.09, 0.96 }, p.danger, 0.98)
                SetDangerXColor(1.0, 0.80, 0.78, 1.0)
            end
        else
            WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
            self.icon:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
        end
    end)
    b:SetScript("OnLeave", function(self)
        self:ApplyTheme()
        GameTooltip:Hide()
    end)

    b:ApplyTheme()
    return b
end

local btnSkip = CreateHudIconBtn(frame, ICON_SKIP, true)
btnSkip:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -6)

local btnRadar = CreateHudIconBtn(frame, ICON_COMPASS, false)
btnRadar:SetPoint("RIGHT", btnSkip, "LEFT", -4, 0)

local btnLock = CreateHudIconBtn(frame, ICON_UNLOCK, false)
btnLock:SetPoint("TOP", btnSkip, "BOTTOM", 0, -4)

local btnExpand = CreateHudIconBtn(frame, ICON_LIST, false)
btnExpand:SetPoint("TOP", btnRadar, "BOTTOM", 0, -4)

local btnParty = CreateHudIconBtn(frame, ICON_PARTY, false)
btnParty:SetPoint("TOP", btnLock, "BOTTOM", 0, -4)
btnParty:SetScript("OnClick", function()
    if WF.Auto and WF.Auto.AnnounceStepToParty then
        WF.Auto.AnnounceStepToParty(WF.Nav and WF.Nav.target)
    end
end)
btnParty:HookScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Announce to Party", "Anunciar al grupo"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Sends your current quest and live progress to party chat.",
                             "Envía tu misión actual y progreso en vivo al chat de grupo."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)

-- Sleek 1-Click Wowhead Forever URL Copy Popup (pre-selected for instant Ctrl+C)
local whPopup = CreateFrame("Frame", "RunepathWowheadPopup", UIParent, "BackdropTemplate")
whPopup:SetSize(412, 106)
whPopup:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
whPopup:SetFrameStrata("DIALOG")
whPopup:SetFrameLevel(140)
whPopup:SetClampedToScreen(true)
whPopup:SetMovable(true)
whPopup:EnableMouse(true)
whPopup:RegisterForDrag("LeftButton")
whPopup:SetScript("OnDragStart", whPopup.StartMoving)
whPopup:SetScript("OnDragStop", whPopup.StopMovingOrSizing)
whPopup:Hide()
if type(UISpecialFrames) == "table" then
    table.insert(UISpecialFrames, "RunepathWowheadPopup")
end

local whTitle = whPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(whTitle, 12.5)
whTitle:SetPoint("TOPLEFT", whPopup, "TOPLEFT", 12, -10)
whTitle:SetPoint("RIGHT", whPopup, "RIGHT", -34, 0)
whTitle:SetJustifyH("LEFT")
whTitle:SetWordWrap(false)

local whClose = WF.Theme.CreateCloseButton(whPopup, 20, function() whPopup:Hide() end)
whClose:SetPoint("TOPRIGHT", whPopup, "TOPRIGHT", -8, -8)

local whEdit = CreateFrame("EditBox", nil, whPopup, "BackdropTemplate")
whEdit:SetPoint("TOPLEFT", whPopup, "TOPLEFT", 12, -34)
whEdit:SetPoint("TOPRIGHT", whPopup, "TOPRIGHT", -12, -34)
whEdit:SetHeight(26)
whEdit:SetAutoFocus(true)
whEdit:SetTextInsets(8, 8, 0, 0)
WF.Theme.SetFont(whEdit, 11.5)
whEdit:SetScript("OnEscapePressed", function() whPopup:Hide() end)
whEdit:SetScript("OnEnterPressed", function() whPopup:Hide() end)
whEdit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)

local whHint = whPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(whHint, 10)
whHint:SetPoint("BOTTOMLEFT", whPopup, "BOTTOMLEFT", 12, 10)
whHint:SetPoint("BOTTOMRIGHT", whPopup, "BOTTOMRIGHT", -12, 10)
whHint:SetJustifyH("LEFT")
whHint:SetWordWrap(true)
whHint:SetText(WF.L("Press Ctrl+C to copy and paste in your browser (Esc to close).",
                    "Pulsa Ctrl+C para copiar y pégalo en tu navegador (Esc para cerrar)."))

function WF.ShowWowheadPopup(tgt)
    if not tgt then return end
    local url
    if tgt.questID then
        url = "https://www.wowhead.com/forever/quest=" .. tostring(tgt.questID)
    elseif tgt.npcId then
        url = "https://www.wowhead.com/forever/npc=" .. tostring(tgt.npcId)
    else
        WF.Print(WF.L("No Wowhead Forever link for this step.", "No hay enlace de Wowhead Forever para este paso."))
        return
    end
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(whPopup, p.bg, p.accent, 0.96)
    WF.Theme.ApplyGlassSheen(whPopup, p.accent, 0.22)
    WF.Theme.StyleBox(whEdit, p.card, p.border, 0.95)
    whTitle:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    whTitle:SetText("Wowhead Forever  •  " .. tostring(tgt.title or tgt.npcName or ""))
    whEdit:SetTextColor(p.text[1], p.text[2], p.text[3])
    whHint:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    WF.Theme.ApplyFontShadow(whTitle, p.isLight)
    WF.Theme.ApplyFontShadow(whEdit, p.isLight)
    WF.Theme.ApplyFontShadow(whHint, p.isLight)
    whClose:ApplyTheme()
    whEdit:SetText(url)
    whPopup:Show()
    local hintH = math.max(14, whHint:GetStringHeight() or 14)
    whPopup:SetHeight(math.max(106, 82 + hintH))
    whEdit:SetFocus()
    whEdit:HighlightText()
end

-- 6th symmetrical button in the 2x3 HUD grid: 1-Click Wowhead Forever link
local btnWowhead = CreateFrame("Button", nil, frame, "BackdropTemplate")
btnWowhead:SetSize(20, 20)
btnWowhead:SetPoint("TOP", btnExpand, "BOTTOM", 0, -4)
local whBtnLbl = btnWowhead:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(whBtnLbl, 10)
whBtnLbl:SetAllPoints(btnWowhead)
whBtnLbl:SetJustifyH("CENTER")
whBtnLbl:SetJustifyV("MIDDLE")
whBtnLbl:SetWordWrap(false)
whBtnLbl:SetShadowColor(0, 0, 0, 0)
whBtnLbl:SetShadowOffset(0, 0)
whBtnLbl:SetText("W")
btnWowhead.lbl = whBtnLbl
btnWowhead.ApplyTheme = function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.65, WF.Theme.GetOpacity())
    if p.isLight then
        WF.Theme.StyleBox(self, { 0.36, 0.23, 0.11, 0.96 }, { 0.78, 0.57, 0.22, 0.96 }, 0.96)
        self.lbl:SetTextColor(0.99, 0.91, 0.68)
    else
        WF.Theme.StyleBox(self, p.card, p.border, op * 0.90)
        self.lbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    end
    self.lbl:SetShadowColor(0, 0, 0, 0)
    self.lbl:SetShadowOffset(0, 0)
end
btnWowhead:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
    self.lbl:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Open in Wowhead Forever", "Abrir en Wowhead Forever"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Copies the direct Wowhead Forever link for this quest or NPC.",
                             "Copia el enlace directo de Wowhead Forever para esta misión o NPC."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)
btnWowhead:SetScript("OnLeave", function(self)
    self:ApplyTheme()
    GameTooltip:Hide()
end)
btnWowhead:SetScript("OnClick", function()
    WF.ShowWowheadPopup(WF.Nav and WF.Nav.target)
end)
btnWowhead:ApplyTheme()

-- Sleek Help ("?") micro-button + Pause/Play micro-pill side-by-side under the 2x3 icon grid (20+4+20 = 44x16)
local function FindGeneralChannelID()
    if GetChannelName then
        local id, name = GetChannelName(1)
        if id and id > 0 and type(name) == "string" and name ~= "" then
            return id, name
        end
    end
    if GetChannelList then
        local list = { GetChannelList() }
        for i = 1, #list, 3 do
            local id, name = list[i], list[i + 1]
            if type(id) == "number" and id > 0 and type(name) == "string" then
                local low = name:lower()
                if low:find("general", 1, true) then
                    return id, name
                end
            end
        end
    end
    return nil, nil
end

local HELP_LANGS = {
    { code = "ES", label = "Español",   normal = "¿Alguien para echar una mano con %s? ¡Gracias!", group = "¿Alguien para %s (grupo/élite)? ¡Gracias!" },
    { code = "EN", label = "English",   normal = "Anyone up for helping with %s? Thanks!",          group = "Anyone up for %s (group/elite)? Thanks!" },
    { code = "DE", label = "Deutsch",   normal = "Jemand Lust, bei %s zu helfen? Danke!",           group = "Jemand für %s (Gruppe/Elite)? Danke!" },
    { code = "FR", label = "Français",  normal = "Quelqu'un pour aider sur %s ? Merci !",           group = "Quelqu'un pour %s (groupe/élite) ? Merci !" },
    { code = "PT", label = "Português", normal = "Alguém para ajudar em %s? Obrigado!",             group = "Alguém para %s (grupo/elite)? Obrigado!" },
    { code = "RU", label = "Russian",   normal = "Кто-нибудь поможет с %s? Спасибо!",               group = "Кто-нибудь на %s (группа/элита)? Спасибо!" },
}

local function DetectClientHelpLang()
    local loc = (GetLocale and GetLocale()) or "enUS"
    local prefix = type(loc) == "string" and loc:sub(1, 2):upper() or "EN"
    if prefix == "ES" or prefix == "DE" or prefix == "FR" or prefix == "PT" or prefix == "RU" then
        return prefix
    end
    return "EN"
end

local function SendHelpInGeneral(langDef)
    local cur = (WF.Nav and WF.Nav.target and WF.Nav.target.questID and WF.Nav.target)
        or (WF.Router and WF.Router.steps and WF.Router.steps[1])
    local qId = cur and cur.questID
    if not qId then
        WF.Print(WF.L("No active quest to ask help for right now.", "No hay ninguna misión activa para pedir ayuda ahora."))
        return
    end

    local link = (GetQuestLink and GetQuestLink(qId)) or nil
    if not link or link == "" then
        local title = (cur and cur.title) or (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(qId)) or ("Quest #" .. tostring(qId))
        link = "[" .. tostring(title) .. "]"
    end

    local fmt = (cur and cur.isGroup) and langDef.group or langDef.normal
    local msg = string.format(fmt, link)

    local chId = FindGeneralChannelID()
    local prefix = chId and ("/" .. tostring(chId) .. " ") or "/1 "

    -- In WoW Forever 1.60.1 (modern client engine), SendChatMessage to CHANNEL is protected
    -- (causes ADDON_ACTION_BLOCKED). Open the chat edit box pre-filled so the player just presses Enter!
    local editBox = (ChatEdit_ChooseBoxForSend and ChatEdit_ChooseBoxForSend())
        or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
    if editBox and ChatEdit_ActivateChat then
        ChatEdit_ActivateChat(editBox)
        editBox:SetText(prefix)
        if ChatEdit_ParseText then
            pcall(ChatEdit_ParseText, editBox, 0)
        end
        if editBox.Insert then
            editBox:Insert(msg)
        else
            editBox:SetText(prefix .. msg)
        end
    elseif ChatFrame_OpenChat then
        pcall(ChatFrame_OpenChat, prefix .. msg)
    else
        WF.Print(prefix .. msg)
    end
end

local helpPopup = CreateFrame("Frame", "RunepathHelpLangPopup", UIParent, "BackdropTemplate")
helpPopup:SetSize(296, 106)
helpPopup:SetFrameStrata("DIALOG")
helpPopup:SetFrameLevel(95)
helpPopup:SetClampedToScreen(true)
helpPopup:EnableMouse(true)
helpPopup:Hide()
if UISpecialFrames then
    table.insert(UISpecialFrames, "RunepathHelpLangPopup")
end

local hpTitle = helpPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(hpTitle, 11.5)
hpTitle:SetPoint("TOPLEFT", helpPopup, "TOPLEFT", 10, -8)
hpTitle:SetText(WF.L("Ask for help in /1", "Pedir ayuda en /1"))

local hpSub = helpPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(hpSub, 9.5)
hpSub:SetPoint("TOPLEFT", hpTitle, "BOTTOMLEFT", 0, -2)
hpSub:SetPoint("RIGHT", helpPopup, "RIGHT", -28, 0)
hpSub:SetJustifyH("LEFT")
hpSub:SetWordWrap(false)

local hpClose = WF.Theme.CreateCloseButton(helpPopup, 20, function() helpPopup:Hide() end)
hpClose:SetPoint("TOPRIGHT", helpPopup, "TOPRIGHT", -7, -6)

local helpLangBtns = {}
for i, def in ipairs(HELP_LANGS) do
    local col = (i - 1) % 3
    local row = math.floor((i - 1) / 3)
    local b = CreateFrame("Button", nil, helpPopup, "BackdropTemplate")
    b:SetSize(88, 24)
    b:SetPoint("TOPLEFT", helpPopup, "TOPLEFT", 10 + col * 94, -44 - row * 29)
    local lbl = b:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(lbl, 9.5)
    lbl:SetPoint("LEFT", b, "LEFT", 4, 0)
    lbl:SetPoint("RIGHT", b, "RIGHT", -4, 0)
    lbl:SetJustifyH("CENTER")
    lbl:SetWordWrap(false)
    lbl:SetText(def.code .. " · " .. def.label)
    b.lbl = lbl
    b.def = def
    b:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        if p.isLight then
            WF.Theme.StyleBox(self, { 0.43, 0.28, 0.13, 0.96 }, { 0.86, 0.66, 0.28, 1.0 }, 0.98)
            self.lbl:SetTextColor(1.00, 0.95, 0.78)
            WF.Theme.ApplyFontShadow(self.lbl, false)
        else
            WF.Theme.StyleBox(self, p.cardHover, p.ok, 0.96)
            self.lbl:SetTextColor(p.ok[1], p.ok[2], p.ok[3])
        end
    end)
    b:SetScript("OnLeave", function(self)
        local p = WF.Theme.Get()
        local isDef = (self.def.code == DetectClientHelpLang())
        if p.isLight and isDef then
            WF.Theme.StyleBox(self, { 0.43, 0.28, 0.13, 0.96 }, { 0.86, 0.66, 0.28, 1.0 }, 0.98)
            self.lbl:SetTextColor(1.00, 0.95, 0.78)
            WF.Theme.ApplyFontShadow(self.lbl, false)
        else
            WF.Theme.StyleBox(self, p.card, isDef and p.accent or p.border, 0.94)
            self.lbl:SetTextColor(isDef and p.accent[1] or p.text[1], isDef and p.accent[2] or p.text[2], isDef and p.accent[3] or p.text[3])
            WF.Theme.ApplyFontShadow(self.lbl, p.isLight)
        end
    end)
    b:SetScript("OnClick", function(self)
        helpPopup:Hide()
        SendHelpInGeneral(self.def)
    end)
    helpLangBtns[#helpLangBtns + 1] = b
end

local function ApplyHelpPopupTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.88, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(helpPopup, p.bg, p.border, op)
    hpTitle:SetTextColor(p.text[1], p.text[2], p.text[3])
    hpSub:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    WF.Theme.ApplyFontShadow(hpTitle, p.isLight)
    WF.Theme.ApplyFontShadow(hpSub, p.isLight)
    hpClose:ApplyTheme()
    local cliLang = DetectClientHelpLang()
    for _, b in ipairs(helpLangBtns) do
        local isDef = (b.def.code == cliLang)
        if p.isLight and isDef then
            WF.Theme.StyleBox(b, { 0.43, 0.28, 0.13, 0.96 }, { 0.86, 0.66, 0.28, 1.0 }, 0.98)
            b.lbl:SetTextColor(1.00, 0.95, 0.78)
            WF.Theme.ApplyFontShadow(b.lbl, false)
        else
            WF.Theme.StyleBox(b, p.card, isDef and p.accent or p.border, 0.94)
            b.lbl:SetTextColor(isDef and p.accent[1] or p.text[1], isDef and p.accent[2] or p.text[2], isDef and p.accent[3] or p.text[3])
            WF.Theme.ApplyFontShadow(b.lbl, p.isLight)
        end
    end
end

local btnHelp = CreateFrame("Button", "RunepathHelpButton", frame, "BackdropTemplate")
btnHelp:SetSize(20, 16)
btnHelp:SetPoint("TOP", btnWowhead, "BOTTOM", 0, -4)
btnHelp:SetFrameLevel((frame:GetFrameLevel() or 5) + 4)
local helpBtnLbl = btnHelp:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(helpBtnLbl, 11)
helpBtnLbl:SetAllPoints(btnHelp)
helpBtnLbl:SetJustifyH("CENTER")
helpBtnLbl:SetJustifyV("MIDDLE")
helpBtnLbl:SetWordWrap(false)
helpBtnLbl:SetShadowColor(0, 0, 0, 0)
helpBtnLbl:SetShadowOffset(0, 0)
helpBtnLbl:SetText("?")
btnHelp.lbl = helpBtnLbl
btnHelp.ApplyTheme = function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.65, WF.Theme.GetOpacity())
    if p.isLight then
        WF.Theme.StyleBox(self, { 0.36, 0.23, 0.11, 0.96 }, { 0.78, 0.57, 0.22, 0.96 }, 0.96)
        self.lbl:SetTextColor(0.99, 0.91, 0.68)
    else
        WF.Theme.StyleBox(self, p.card, p.border, op * 0.90)
        self.lbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    end
    self.lbl:SetShadowColor(0, 0, 0, 0)
    self.lbl:SetShadowOffset(0, 0)
    if helpPopup:IsShown() then ApplyHelpPopupTheme() end
end
btnHelp:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.cardHover, p.ok, 0.96)
    self.lbl:SetTextColor(p.ok[1], p.ok[2], p.ok[3])
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Ask for Help in /1", "Pedir ayuda en /1"), p.ok[1], p.ok[2], p.ok[3])
    GameTooltip:AddLine(WF.L("Pick a language to prepare a friendly /1 message with the quest link (press Enter to send).",
                             "Elige un idioma para preparar un mensaje amable en /1 con el enlace de la misión (pulsa Enter para enviar)."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)
btnHelp:SetScript("OnLeave", function(self)
    self:ApplyTheme()
    GameTooltip:Hide()
end)
btnHelp:SetScript("OnClick", function(self)
    if helpPopup:IsShown() then
        helpPopup:Hide()
        return
    end
    local cur = (WF.Nav and WF.Nav.target and WF.Nav.target.questID and WF.Nav.target)
        or (WF.Router and WF.Router.steps and WF.Router.steps[1])
    if not (cur and cur.questID) then
        WF.Print(WF.L("No active quest to ask help for right now.", "No hay ninguna misión activa para pedir ayuda ahora."))
        return
    end
    hpSub:SetText(tostring(cur.title or (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(cur.questID)) or ("Quest #" .. tostring(cur.questID))))
    ApplyHelpPopupTheme()
    helpPopup:ClearAllPoints()
    helpPopup:SetPoint("TOPRIGHT", self, "TOPLEFT", -8, 10)
    helpPopup:Show()
end)
btnHelp:ApplyTheme()

local btnPause = CreateFrame("Button", "RunepathPauseButton", frame, "BackdropTemplate")
btnPause:SetSize(20, 16)
btnPause:SetPoint("TOPRIGHT", btnParty, "BOTTOMRIGHT", 0, -4)
btnPause:SetFrameLevel((frame:GetFrameLevel() or 5) + 4)

local pauseBarL = btnPause:CreateTexture(nil, "OVERLAY")
pauseBarL:SetSize(2.5, 8)
pauseBarL:SetPoint("CENTER", btnPause, "CENTER", -3, 0)
pauseBarL:SetColorTexture(1, 1, 1, 0.95)

local pauseBarR = btnPause:CreateTexture(nil, "OVERLAY")
pauseBarR:SetSize(2.5, 8)
pauseBarR:SetPoint("CENTER", btnPause, "CENTER", 3, 0)
pauseBarR:SetColorTexture(1, 1, 1, 0.95)

local playIcon = btnPause:CreateTexture(nil, "OVERLAY")
playIcon:SetSize(8, 8)
playIcon:SetPoint("LEFT", btnPause, "LEFT", 6, 0)
playIcon:SetTexture("Interface\\AddOns\\Runepath\\Media\\trail_chevron.png")
playIcon:SetRotation(-math.pi * 0.5)
playIcon:Hide()

local resumeLbl = btnPause:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(resumeLbl, 9.5)
resumeLbl:SetPoint("CENTER", btnPause, "CENTER", 0, 0)
resumeLbl:Hide()

btnPause.ApplyTheme = function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.65, WF.Theme.GetOpacity())
    local paused = WF.db and WF.db.routePaused == true
    if paused then
        local bg = p.surface or p.header or p.card
        local bdr = p.isLight and (p.accent or { 0.62, 0.44, 0.16, 1.0 }) or (p.accent or p.border)
        local txtCol = p.isLight and p.text or (p.accent or p.text)
        WF.Theme.StyleBox(self, bg, bdr, math.max(0.92, op))
        pauseBarL:Hide()
        pauseBarR:Hide()
        playIcon:Hide()
        resumeLbl:SetText(WF.L("Resume", "Reanudar"))
        resumeLbl:SetTextColor(txtCol[1], txtCol[2], txtCol[3])
        if WF.Theme.ApplyFontShadow then WF.Theme.ApplyFontShadow(resumeLbl, p.isLight == true) end
        resumeLbl:Show()
    else
        resumeLbl:Hide()
        if p.isLight then
            WF.Theme.StyleBox(self, { 0.36, 0.23, 0.11, 0.96 }, { 0.78, 0.57, 0.22, 0.96 }, 0.96)
            playIcon:Hide()
            pauseBarL:SetColorTexture(0.99, 0.91, 0.68, 1.0)
            pauseBarR:SetColorTexture(0.99, 0.91, 0.68, 1.0)
            pauseBarL:Show()
            pauseBarR:Show()
        else
            WF.Theme.StyleBox(self, p.card, p.border, op * 0.90)
            playIcon:Hide()
            pauseBarL:SetColorTexture(p.textDim[1], p.textDim[2], p.textDim[3], 0.95)
            pauseBarR:SetColorTexture(p.textDim[1], p.textDim[2], p.textDim[3], 0.95)
            pauseBarL:Show()
            pauseBarR:Show()
        end
    end
end

btnPause:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    local paused = WF.db and WF.db.routePaused == true
    local col = p.accent or (p.warn or { 0.96, 0.78, 0.30, 1.0 })
    WF.Theme.StyleBox(self, p.cardHover, col, 0.98)
    if paused then
        local hc = p.isLight and p.text or col
        resumeLbl:SetTextColor(hc[1], hc[2], hc[3])
    else
        pauseBarL:SetColorTexture(col[1], col[2], col[3], 1.0)
        pauseBarR:SetColorTexture(col[1], col[2], col[3], 1.0)
    end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(
        paused and WF.L("Resume Route", "Reanudar ruta") or WF.L("Pause Route", "Pausar ruta"),
        col[1], col[2], col[3]
    )
    GameTooltip:AddLine(
        paused
            and WF.L("Route is paused (arrows, trails & flight marker hidden). Click to resume.",
                     "La ruta está pausada (flechas, rastro, marca 3D y aviso de vuelo ocultos). Haz clic para reanudar.")
            or  WF.L("Hides the arrow, minimap trail, Blizzard 3D pin and flight marker while paused (/rp pause).",
                     "Oculta flecha, rastro del minimapa, marca 3D de Blizzard y aviso de vuelo en pausa (/rp pause)."),
        0.90, 0.91, 0.94, true
    )
    GameTooltip:Show()
end)
btnPause:SetScript("OnLeave", function(self)
    self:ApplyTheme()
    GameTooltip:Hide()
end)

-- Hidden Developer "DEV" quick-access tab adhered cleanly to the outer top-right rim of GuideFrame
-- (ONLY shown when WF.db.devMode == true! Never overlaps inner text/buttons in normal, travel, or paused modes.)
local btnDevHud = CreateFrame("Button", "RunepathDevHudButton", frame, "BackdropTemplate")
btnDevHud:SetSize(38, 15)
btnDevHud:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -6, -1)
btnDevHud:SetFrameLevel((frame:GetFrameLevel() or 5) + 4)
local devHudLbl = btnDevHud:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(devHudLbl, 8.5)
devHudLbl:SetPoint("CENTER", 0, 0)
devHudLbl:SetText("DEV")
local nearPill
local function PositionDevHud()
    if not (WF.db and WF.db.devMode) then
        btnDevHud:Hide()
        return
    end
    btnDevHud:ClearAllPoints()
    btnDevHud:SetSize(38, 15)
    local topAnchor = (nearPill and nearPill:IsShown()) and nearPill or frame
    btnDevHud:SetPoint("BOTTOMRIGHT", topAnchor, "TOPRIGHT", -6, -1)
    btnDevHud:ApplyTheme()
    btnDevHud:Show()
end
btnDevHud.ApplyTheme = function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.65, WF.Theme.GetOpacity())
    local watchOn = WF.db and WF.db.navWatch == true
    local acc = watchOn and (p.ok or { 0.35, 0.92, 0.62, 1.0 }) or p.accent
    if p.isLight then
        WF.Theme.StyleBox(self, { 0.36, 0.23, 0.11, 0.96 }, acc, 0.96)
        devHudLbl:SetTextColor(watchOn and 0.55 or 0.99, watchOn and 0.98 or 0.91, watchOn and 0.72 or 0.68)
    else
        WF.Theme.StyleBox(self, p.card, acc, op * 0.92)
        devHudLbl:SetTextColor(acc[1], acc[2], acc[3])
    end
end
btnDevHud:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.98)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Runepath Debug", p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Click to open the Developer Debug panel (Nav Black Box, Dump, NavBug).",
                             "Clic para abrir el panel Debug (Caja Negra Nav, Dump, NavBug)."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)
btnDevHud:SetScript("OnLeave", function(self)
    self:ApplyTheme()
    GameTooltip:Hide()
end)
btnDevHud:SetScript("OnClick", function()
    if WF.RadarFrame and WF.RadarFrame.ToggleDebugPopup then
        WF.RadarFrame.ToggleDebugPopup()
    end
end)
btnDevHud:Hide()
btnPause:SetScript("OnClick", function(self)
    if not WF.db then return end
    WF.db.routePaused = not WF.db.routePaused
    self:ApplyTheme()
    if WF.db.routePaused then
        if WF.Services and WF.Services.HideTaxiBeacon then WF.Services.HideTaxiBeacon() end
        if WF.OrchestratorPopup and WF.OrchestratorPopup.Hide then WF.OrchestratorPopup.Hide() end
    else
        if WF.Places and (WF.Places.tempTravel or WF.Places.allyUnit ~= nil) then
            if WF.Places.ClearState then WF.Places.ClearState() else WF.Places.tempTravel = false end
            if WF.Services then
                WF.Services.journey = nil
                if WF.Services.ResetDismissed then WF.Services.ResetDismissed() end
            end
            if WF.Nav and WF.Nav.ClearManualTarget then
                WF.Nav.ClearManualTarget(true)
            end
        end
        if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
        if WF.Services and WF.Services.AutoRouteIfFar then
            local st = (WF.Services.GetRoutableTargetStep and WF.Services.GetRoutableTargetStep())
                or (WF.Router and WF.Router.steps and WF.Router.steps[1])
            if st then WF.Services.AutoRouteIfFar(st) end
        end
        if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
        if WF.OrchestratorPopup and WF.OrchestratorPopup.ShowIfPending then WF.OrchestratorPopup.ShowIfPending() end
    end
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if GF and GF.Refresh then GF.Refresh() end
    if GF and GF.UpdateXpStrip then GF.UpdateXpStrip() end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then WF.ZoneDungeonPill.Refresh() end
end)
btnPause:ApplyTheme()

btnSkip:SetScript("OnClick", function()
    local nt = WF.Nav and WF.Nav.target
    if nt and nt.isLocalCityTurnIn and nt.mapID and nt.questID and WF.Services and WF.Services.DismissCityTurnIn then
        WF.Services.DismissCityTurnIn(nt.mapID, nt.questID)
        if WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
        if WF.Services.AutoRouteIfFar then
            local st = (WF.Services.GetRoutableTargetStep and WF.Services.GetRoutableTargetStep())
                or (WF.Router and WF.Router.steps and WF.Router.steps[1])
            if st then WF.Services.AutoRouteIfFar(st) end
        end
        if GF and GF.Refresh then GF.Refresh() end
        return
    end
    if WF.Auto and WF.Auto.SkipOrAbandonCurrentStep then
        WF.Auto.SkipOrAbandonCurrentStep()
    end
end)
btnSkip:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    local nt = WF.Nav and WF.Nav.target
    if nt and nt.isLocalCityTurnIn then
        GameTooltip:AddLine(WF.L("Defer City Turn-In", "Posponer entrega en ciudad"), 1.0, 0.80, 0.36)
        GameTooltip:AddLine(WF.L("Leaves this quest in your log and routes straight to your next leveling zone.",
                                 "Deja esta misión en tu registro y te guía directo a tu siguiente zona."), 0.90, 0.91, 0.94, true)
    else
        GameTooltip:AddLine(WF.L("Skip / Abandon Current Step", "Omitir / Abandonar paso actual"), 1.0, 0.55, 0.52)
        GameTooltip:AddLine(WF.L("Skips this quest in the guide. If it is already active in your log, asks confirmation before abandoning it.",
                                 "Omite esta misión de la guía. Si ya la llevas activa, te pide confirmación antes de abandonarla."), 0.90, 0.91, 0.94, true)
    end
    GameTooltip:Show()
end)

btnRadar:SetScript("OnClick", function()
    if WF.RadarFrame then WF.RadarFrame.Toggle() end
end)
btnRadar:HookScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Open Runepath Radar (/rp)", "Abrir Radar Runepath (/rp)"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Switch zones, visual themes, filters, or town services.", "Cambiar de mapa, tema visual, filtros o servicios."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)

btnExpand:SetScript("OnClick", function()
    if not WF.db then return end
    WF.db.guideExpanded = not WF.db.guideExpanded
    GF.Refresh()
end)
btnExpand:HookScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Show / Hide next 3 steps", "Mostrar / Ocultar próximos 3 pasos"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Preview your upcoming steps in this zone.", "Despliega una vista previa de tus próximos pasos."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)

local function SyncLockIcon()
    local locked = WF.db and WF.db.guideLocked == true
    btnLock.icon:SetTexture(locked and ICON_LOCK or ICON_UNLOCK)
    btnLock:SetActive(locked)
end

btnLock:SetScript("OnClick", function()
    if not WF.db then return end
    WF.db.guideLocked = not WF.db.guideLocked
    SyncLockIcon()
end)
btnLock:HookScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    local locked = WF.db and WF.db.guideLocked == true
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(locked and WF.L("Unlock HUD Position", "Desbloquear posición del HUD") or WF.L("Lock HUD Position", "Bloquear posición del HUD"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(locked and WF.L("Currently locked. Click to unlock and drag.", "Bloqueado. Haz clic para poder arrastrarlo.")
                                or WF.L("Currently unlocked. Click to lock in place.", "Desbloqueado. Haz clic para fijarlo en su sitio."), 0.90, 0.91, 0.94, true)
    GameTooltip:Show()
end)

-- Center Mission Content
local zoneMeta = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(zoneMeta, 10.5)
zoneMeta:SetPoint("TOPLEFT", vDiv, "TOPRIGHT", 9, 1)
zoneMeta:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
zoneMeta:SetJustifyH("LEFT")
zoneMeta:SetWordWrap(false)

-- 2px Zone Progress Micro-Bar
local progBg = frame:CreateTexture(nil, "ARTWORK")
progBg:SetPoint("TOPLEFT", zoneMeta, "BOTTOMLEFT", 0, -4)
progBg:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
progBg:SetHeight(2)
progBg:SetColorTexture(0.20, 0.22, 0.28, 0.55)

local progFill = frame:CreateTexture(nil, "OVERLAY")
progFill:SetPoint("TOPLEFT", progBg, "TOPLEFT", 0, 0)
progFill:SetHeight(2)
progFill:SetWidth(2)

-- Sleek interactive "Live / Directo" micro-pill shown only when guiding via Blizzard's live waypoint
local liveBadge = CreateFrame("Frame", nil, frame, "BackdropTemplate")
liveBadge:SetHeight(16)
liveBadge:SetPoint("TOPRIGHT", progBg, "BOTTOMRIGHT", 0, -5)
liveBadge:EnableMouse(true)
WF.Theme.StyleBox(liveBadge, { 0.05, 0.20, 0.23, 0.90 }, { 0.28, 0.86, 0.78, 0.65 }, 0.95)

local liveDot = liveBadge:CreateTexture(nil, "OVERLAY")
liveDot:SetSize(5, 5)
liveDot:SetPoint("LEFT", liveBadge, "LEFT", 5, 0)
liveDot:SetTexture("Interface\\AddOns\\Runepath\\Media\\dot_orb.png")
liveDot:SetVertexColor(0.32, 0.95, 0.86, 1.0)

local liveBadgeLbl = liveBadge:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(liveBadgeLbl, 9.5)
liveBadgeLbl:SetPoint("LEFT", liveDot, "RIGHT", 4, 0)
liveBadgeLbl:SetTextColor(0.68, 0.97, 0.93)
liveBadgeLbl:SetText(WF.L("Live", "Directo"))
liveBadge:SetWidth(math.max(46, math.ceil((liveBadgeLbl:GetStringWidth() or 32) + 18)))

liveBadge:SetScript("OnEnter", function(self)
    WF.Theme.StyleBox(self, { 0.08, 0.28, 0.32, 0.96 }, { 0.42, 0.96, 0.88, 0.95 }, 0.98)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Live Game Guidance", "Guía en directo (Blizzard)"), 0.32, 0.94, 0.85)
    GameTooltip:AddLine(WF.L(
        "This quest is very new or doesn't have every objective in the database yet. Runepath is guiding you with the game's built-in waypoint, which may be more general than our usual step-by-step guide.",
        "Esta misión es muy nueva o aún no tiene todos sus objetivos en la base de datos. Runepath te guía con la marca directa del propio juego, que puede ser más general que nuestra guía habitual."
    ), 0.90, 0.92, 0.95, true)
    GameTooltip:Show()
end)
liveBadge:SetScript("OnLeave", function(self)
    WF.Theme.StyleBox(self, { 0.05, 0.20, 0.23, 0.90 }, { 0.28, 0.86, 0.78, 0.65 }, 0.95)
    GameTooltip:Hide()
end)
liveBadge:Hide()

local missionTitle = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(missionTitle, 14)
missionTitle:SetPoint("TOPLEFT", progBg, "BOTTOMLEFT", 0, -5)
missionTitle:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
missionTitle:SetJustifyH("LEFT")
missionTitle:SetWordWrap(true)

local missionDetail = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(missionDetail, 12)
missionDetail:SetPoint("TOPLEFT", missionTitle, "BOTTOMLEFT", 0, -4)
missionDetail:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
missionDetail:SetJustifyH("LEFT")
missionDetail:SetWordWrap(true)

-- Delicate 1px horizontal divider + breathing room separating objectives from summary/spatial hint
local summaryDiv = frame:CreateTexture(nil, "ARTWORK")
summaryDiv:SetPoint("TOPLEFT", missionDetail, "BOTTOMLEFT", 0, -6)
summaryDiv:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
summaryDiv:SetHeight(1)
summaryDiv:Hide()

local missionSummary = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(missionSummary, 11.5)
missionSummary:SetPoint("TOPLEFT", summaryDiv, "BOTTOMLEFT", 0, -5)
missionSummary:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
missionSummary:SetJustifyH("LEFT")
missionSummary:SetWordWrap(true)
missionSummary:Hide()

-- Dedicated "Also in this area" multi-quest section with elegant 1px gradient dividers
local MAX_COLOCATED = 3
local coHeaderDiv = frame:CreateTexture(nil, "ARTWORK")
coHeaderDiv:SetHeight(1)
coHeaderDiv:Hide()

local coHeaderLbl = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(coHeaderLbl, 10)
coHeaderLbl:SetPoint("TOPLEFT", coHeaderDiv, "BOTTOMLEFT", 0, -5)
coHeaderLbl:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
coHeaderLbl:SetJustifyH("LEFT")
coHeaderLbl:SetWordWrap(false)
coHeaderLbl:Hide()

local coBlocks = {}
for i = 1, MAX_COLOCATED do
    local blk = {}
    if i > 1 then
        local d = frame:CreateTexture(nil, "ARTWORK")
        d:SetHeight(1)
        d:Hide()
        blk.div = d
    end
    local txt = frame:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(txt, 11.5)
    txt:SetJustifyH("LEFT")
    txt:SetWordWrap(true)
    txt:Hide()
    blk.txt = txt
    coBlocks[i] = blk
end

-- Sleek 1-click Quest Item Button anchored cleanly to bottom-left outside the HUD
local qItemBtn = CreateFrame("Button", "RunepathQuestItemButton", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
qItemBtn:SetSize(34, 34)
qItemBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", -6, 0)
qItemBtn:SetFrameStrata("MEDIUM")
qItemBtn:RegisterForClicks("AnyUp", "AnyDown")
qItemBtn:Hide()

local qItemIcon = qItemBtn:CreateTexture(nil, "ARTWORK")
qItemIcon:SetPoint("TOPLEFT", qItemBtn, "TOPLEFT", 3, -3)
qItemIcon:SetPoint("BOTTOMRIGHT", qItemBtn, "BOTTOMRIGHT", -3, 3)
qItemIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local qItemCd = CreateFrame("Cooldown", nil, qItemBtn, "CooldownFrameTemplate")
qItemCd:SetAllPoints(qItemIcon)

qItemBtn:SetScript("OnEnter", function(self)
    if self._link then
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetHyperlink(self._link)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(WF.L("Runepath: Click to use quest item", "Runepath: Clic para usar objeto de misión"), 0.45, 0.92, 0.60)
        GameTooltip:Show()
    end
end)
qItemBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
qItemBtn:SetScript("OnHide", function(self)
    if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end
end)

-- Fallback bag scan for Classic/Forever quests whose usable quest tool isn't flagged in GetQuestLogSpecialItemInfo
-- (In Classic, C_Container.GetContainerItemQuestInfo only sets questID on quest-starter items, NOT provided quest tools
-- like Zorbin's Ultra-Shrinker! So we also match usable quest items in bags against the quest's full log text.)
local function FindUsableQuestBagItem(questID)
    if not (questID and C_Container and C_Container.GetContainerNumSlots) then return nil, nil, nil end
    local GetSpell = (C_Item and C_Item.GetItemSpell) or _G.GetItemSpell
    local GetIcon  = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon
    local GetInfo  = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    local q = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(questID)
    local objItems = nil
    if q and type(q.objectives) == "table" then
        for _, o in ipairs(q.objectives) do
            if o.kind == "item" and o.target then
                objItems = objItems or {}
                objItems[o.target] = true
            end
        end
    end

    local fullText = WF.Data and WF.Data.GetQuestFullText and WF.Data.GetQuestFullText(questID) or nil
    local qTitle = WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(questID) or nil
    if type(qTitle) == "string" and qTitle ~= "" then
        local tl = qTitle:lower()
        fullText = fullText and (tl .. " " .. fullText) or tl
    end

    local textMatchID, textMatchLink, textMatchTex = nil, nil, nil
    local maxBag = _G.NUM_BAG_SLOTS or 4
    local dbgUsable = (WF.db and WF.db.devMode) and {} or nil
    for bag = 0, maxBag do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and info.hyperlink then
                local isCollectibleObj = (objItems and objItems[info.itemID]) and true or false
                if not isCollectibleObj and GetSpell then
                    local spellName = GetSpell(info.hyperlink) or GetSpell(info.itemID)
                    if spellName and spellName ~= "" then
                        local qInfo = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
                        local tex = info.iconFileID or (GetIcon and GetIcon(info.itemID))
                        local iName = info.itemName or info.hyperlink:match("%[(.-)%]")
                        local isQItem = (qInfo and qInfo.isQuestItem) and true or false
                        if not isQItem and GetInfo then
                            local _, _, _, _, _, classID = GetInfo(info.itemID)
                            if classID == 12 then isQItem = true end
                        end
                        if dbgUsable and (isQItem or (qInfo and qInfo.questID)) then
                            dbgUsable[#dbgUsable + 1] = tostring(info.itemID) .. ":" .. tostring(iName)
                                .. "(q=" .. tostring(qInfo and qInfo.questID) .. ",qi=" .. tostring(isQItem) .. ",sp=" .. tostring(spellName) .. ")"
                        end
                        if tex then
                            if qInfo and qInfo.questID == questID then
                                return info.itemID, info.hyperlink, tex
                            end
                            if not textMatchID and fullText and type(iName) == "string" and #iName >= 4 then
                                local nl = iName:lower()
                                local stripped = nl:gsub("^the ", ""):gsub("^a ", ""):gsub("^an ", ""):gsub("^el ", ""):gsub("^la ", "")
                                local exactHit = fullText:find(nl, 1, true)
                                    or (#stripped >= 5 and fullText:find(stripped, 1, true))
                                -- Exact full-name mention in quest description matches regardless of item classID
                                -- (some Classic/Forever quest tools are classID 0/15 instead of 12).
                                -- Partial 7+ char token fallback still requires isQItem to avoid matching random potions/food.
                                local matched = exactHit
                                if (not matched) and isQItem then
                                    for tok in stripped:gmatch("[%a%-']+") do
                                        if #tok >= 7 and fullText:find(tok, 1, true) then
                                            matched = true
                                            break
                                        end
                                    end
                                end
                                if matched then
                                    textMatchID, textMatchLink, textMatchTex = info.itemID, info.hyperlink, tex
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return textMatchID, textMatchLink, textMatchTex
end

local pendingQItemQuest = nil
local pendingQItemAnchor = nil
local lastQItemQuest = nil
local lastQItemAnchor = nil
local function UpdateQuestItemButton(questID, anchorFrame)
    local effAnchor = anchorFrame or frame
    lastQItemQuest = questID
    lastQItemAnchor = effAnchor
    if InCombatLockdown and InCombatLockdown() then
        pendingQItemQuest = questID or false
        pendingQItemAnchor = effAnchor
        return
    end
    pendingQItemQuest = nil
    pendingQItemAnchor = nil

    if not (questID and WF.Engine.IsOnQuest(questID) and effAnchor and effAnchor:IsShown())
        or (WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(questID)) then
        qItemBtn._link = nil
        qItemBtn:Hide()
        return
    end

    local itemID, link, icon = nil, nil, nil
    local logIdx = (GetQuestLogIndexByID and GetQuestLogIndexByID(questID))
        or (C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID))
    if logIdx and GetQuestLogSpecialItemInfo then
        local spLink, spIcon = GetQuestLogSpecialItemInfo(logIdx)
        if spLink and spIcon then
            local id = tonumber(spLink:match("item:(%d+)"))
            if id then
                itemID, link, icon = id, spLink, spIcon
            end
        end
    end

    if not itemID then
        itemID, link, icon = FindUsableQuestBagItem(questID)
    end

    if not (itemID and link and icon) then
        qItemBtn._link = nil
        qItemBtn:Hide()
        if WF.Auto and WF.Auto.CheckMissingQuestTool then
            WF.Auto.CheckMissingQuestTool(questID, false)
        end
        return
    end
    if WF.Auto and WF.Auto.CheckMissingQuestTool then
        WF.Auto.CheckMissingQuestTool(questID, true)
    end

    local p = WF.Theme.Get()
    WF.Theme.StyleBox(qItemBtn, p.header, p.accent, 0.95)
    qItemIcon:SetTexture(icon)
    qItemBtn._link = link
    qItemBtn:ClearAllPoints()
    local flipRight = (effAnchor ~= frame) and effAnchor.GetLeft and (function()
        local left = effAnchor:GetLeft()
        return left and left < 46
    end)()
    if flipRight then
        qItemBtn:SetPoint("BOTTOMLEFT", effAnchor, "BOTTOMRIGHT", 6, 0)
    else
        qItemBtn:SetPoint("BOTTOMRIGHT", effAnchor, "BOTTOMLEFT", -6, 0)
    end
    local baseLvl = (effAnchor.GetFrameLevel and effAnchor:GetFrameLevel()) or 20
    qItemBtn:SetFrameLevel(math.max(23, baseLvl + 3))
    qItemBtn:SetAttribute("type", "item")
    qItemBtn:SetAttribute("item", "item:" .. itemID)
    local cdStart, cdDur, cdEnable = nil, nil, nil
    if logIdx and GetQuestLogSpecialItemCooldown then
        cdStart, cdDur, cdEnable = GetQuestLogSpecialItemCooldown(logIdx)
    elseif C_Container and C_Container.GetItemCooldown then
        cdStart, cdDur, cdEnable = C_Container.GetItemCooldown(itemID)
    end
    if cdStart and cdDur and cdDur > 0 and cdEnable == 1 then
        qItemCd:SetCooldown(cdStart, cdDur)
    elseif qItemCd.Clear then
        qItemCd:Clear()
    end
    qItemBtn:Show()
end
GF.UpdateQuestItemButton = UpdateQuestItemButton

-- Dynamic 1-click Hearthstone Secure Button (ONLY shown when using it genuinely saves time!)
local hsBtn = CreateFrame("Button", "RunepathHearthButton", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
hsBtn:SetSize(34, 34)
hsBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", -6, 0)
hsBtn:SetFrameStrata("MEDIUM")
hsBtn:RegisterForClicks("AnyUp", "AnyDown")
hsBtn:SetAttribute("type", "item")
hsBtn:SetAttribute("item", "item:6948")
hsBtn:Hide()

local hsIcon = hsBtn:CreateTexture(nil, "ARTWORK")
hsIcon:SetPoint("TOPLEFT", hsBtn, "TOPLEFT", 3, -3)
hsIcon:SetPoint("BOTTOMRIGHT", hsBtn, "BOTTOMRIGHT", -3, 3)
hsIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
hsIcon:SetTexture(((C_Item and C_Item.GetItemIconByID) and C_Item.GetItemIconByID(6948)) or 134414)

local hsTagBg = hsBtn:CreateTexture(nil, "OVERLAY", nil, 1)
hsTagBg:SetPoint("BOTTOMLEFT", hsBtn, "BOTTOMLEFT", 2, 2)
hsTagBg:SetPoint("BOTTOMRIGHT", hsBtn, "BOTTOMRIGHT", -2, 2)
hsTagBg:SetHeight(11)
hsTagBg:SetColorTexture(0, 0, 0, 0.72)

local hsTag = hsBtn:CreateFontString(nil, "OVERLAY", nil, 2)
WF.Theme.SetFont(hsTag, 8.5)
hsTag:SetPoint("CENTER", hsTagBg, "CENTER", 0, 0)
hsTag:SetTextColor(0.45, 0.96, 0.66)

hsBtn:SetScript("OnEnter", function(self)
    local info = self._hsInfo
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Hearthstone", "Piedra de Hogar") .. (info and info.bind and (" -> " .. info.bind) or ""), p.ok[1], p.ok[2], p.ok[3])
    if info then
        if info.crossCont then
            GameTooltip:AddLine(WF.L("Skips boat / zeppelin trip!", "¡Te ahorra el barco / zepelín!"), 0.96, 0.85, 0.45)
        elseif info.savedSec and info.savedSec >= 60 then
            GameTooltip:AddLine(string.format(WF.L("Saves ~%dm %ds (%d yd)", "Ahorra ~%dm %ds (%d yd)"),
                math.floor(info.savedSec / 60), info.savedSec % 60, info.savedYd or 0), 0.92, 0.94, 0.98)
        elseif info.savedSec and info.savedSec > 0 then
            GameTooltip:AddLine(string.format(WF.L("Saves ~%ds (%d yd)", "Ahorra ~%ds (%d yd)"),
                info.savedSec, info.savedYd or 0), 0.92, 0.94, 0.98)
        end
    end
    GameTooltip:AddLine(WF.L("Click to cast Hearthstone", "Clic para usar Piedra de Hogar"), 0.45, 0.92, 0.60)
    GameTooltip:Show()
end)
hsBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local pendingHsInfo = nil
local function UpdateHearthButton(info)
    if InCombatLockdown and InCombatLockdown() then
        pendingHsInfo = info or false
        return
    end
    pendingHsInfo = nil
    if not (info and frame:IsShown()) then
        hsBtn._hsInfo = nil
        hsBtn:Hide()
        return
    end
    local p = WF.Theme.Get()
    local glowBdr = p.ok or { 0.35, 0.92, 0.62, 1.0 }
    WF.Theme.StyleBox(hsBtn, p.header, glowBdr, 0.96)
    hsBtn._hsInfo = info
    local mins = math.max(1, math.floor(((info.savedSec or 60) + 30) / 60))
    hsTag:SetText(info.crossCont and WF.L("PORT", "VIAJE") or ("-" .. mins .. "m"))
    hsBtn:ClearAllPoints()
    if qItemBtn:IsShown() then
        hsBtn:SetPoint("BOTTOM", qItemBtn, "TOP", 0, 5)
    else
        hsBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", -6, 0)
    end
    hsBtn:Show()
end
function GF.HideHearthButton()
    UpdateHearthButton(nil)
end

-- Dynamic 1-click Target & Star-Mark Side Button (Option 2: always available across Zones, Manual, Wayfinder, Travel & Services!)
local TARGET_BANG_TEX = "Interface\\AddOns\\Runepath\\Media\\rp_plate_quest.png"
local targetSideBtn = CreateFrame("Button", "RunepathTargetNpcSideBtn", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
targetSideBtn:SetSize(34, 34)
targetSideBtn:SetPoint("TOPRIGHT", frame, "TOPLEFT", -6, 0)
targetSideBtn:SetFrameStrata("MEDIUM")
targetSideBtn:SetFrameLevel(23)
targetSideBtn:SetClampedToScreen(true)
targetSideBtn:RegisterForClicks("AnyUp", "AnyDown")
targetSideBtn:Hide()

local tsIcon = targetSideBtn:CreateTexture(nil, "ARTWORK")
tsIcon:SetSize(20, 20)
tsIcon:SetPoint("CENTER", targetSideBtn, "CENTER", 0, 4)
tsIcon:SetTexture(TARGET_BANG_TEX)

local tsTagBg = targetSideBtn:CreateTexture(nil, "OVERLAY", nil, 1)
tsTagBg:SetPoint("BOTTOMLEFT", targetSideBtn, "BOTTOMLEFT", 2, 2)
tsTagBg:SetPoint("BOTTOMRIGHT", targetSideBtn, "BOTTOMRIGHT", -2, 2)
tsTagBg:SetHeight(11)
tsTagBg:SetColorTexture(0, 0, 0, 0.72)

local tsTag = targetSideBtn:CreateFontString(nil, "OVERLAY", nil, 2)
WF.Theme.SetFont(tsTag, 8.5)
tsTag:SetPoint("CENTER", tsTagBg, "CENTER", 0, 0)
tsTag:SetText("TAR")

local NON_NPC_SIDE_SVC = {
    boat = true, zeppelin = true, ferry = true, elevator = true, portal = true,
    dungeon = true, raid = true, place = true, mailbox = true,
}

local function SanitizeSideMacroName(nm)
    if type(nm) ~= "string" then return nil end
    local s = nm:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    s = s:gsub("[\r\n%z;%[%]]", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" or #s > 180 or s:match("^NPC #%d+$") then return nil end
    return s
end

local function ResolveSideNpcName(npcId, fallback)
    if npcId and WF.Data and WF.Data.GetLocalizedNPCName then
        local okL, loc = pcall(WF.Data.GetLocalizedNPCName, npcId, fallback)
        if okL and type(loc) == "string" and loc ~= "" then
            return SanitizeSideMacroName(loc)
        end
    end
    return SanitizeSideMacroName(fallback)
end

local function CanSideSetRaidMark()
    if IsInRaid and IsInRaid() then
        return (UnitIsGroupLeader and UnitIsGroupLeader("player"))
            or (UnitIsGroupAssistant and UnitIsGroupAssistant("player"))
    end
    return true
end

local function BuildTargetSideSpec(step)
    if not step or step.kind == "corpse" or step.kind == "done" or step.isObject == true then return nil end
    if step.service and NON_NPC_SIDE_SVC[step.service] then return nil end

    -- 1. Objective step (kill/loot): gather ALL unfinished mob names for multi-mob quests (e.g. Warlocks + Shamans + Brutes)
    if step.kind == "objective" and step.questID and WF.Data and WF.Data.GetQuest then
        local q = WF.Data.GetQuest(step.questID)
        local liveObjs = WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(step.questID) or nil
        local names, seen, ids = {}, {}, {}
        local function AddMob(id, rawName)
            local nm = ResolveSideNpcName(id, rawName)
            if nm and not seen[nm] and #names < 4 then
                seen[nm] = true
                names[#names + 1] = nm
                if type(id) == "number" and id > 0 then ids[id] = true end
            end
        end
        if q and type(q.objectives) == "table" then
            for idx, obj in ipairs(q.objectives) do
                local done = liveObjs and liveObjs[idx] and liveObjs[idx].finished
                if not done then
                    if obj.kind == "kill" and obj.target then
                        local npcRec = WF.Data.GetNpc and WF.Data.GetNpc(obj.target)
                        AddMob(obj.target, npcRec and npcRec.name)
                    elseif obj.kind == "item" and obj.target and WF.Data.GetItem then
                        local it = WF.Data.GetItem(obj.target)
                        if it and type(it.sources) == "table" then
                            local added = 0
                            for _, src in ipairs(it.sources) do
                                if src.kind == "npc" and src.id then
                                    local npcRec = WF.Data.GetNpc and WF.Data.GetNpc(src.id)
                                    AddMob(src.id, npcRec and npcRec.name)
                                    added = added + 1
                                    if added >= 2 then break end
                                end
                            end
                        end
                    end
                end
            end
        end
        if #names == 0 and step.npcName then
            AddMob(step.npcId, step.npcName)
        end
        if #names > 0 then
            local lines = { "/cleartarget [dead]" }
            for i = 1, #names do
                local line = (i == 1) and ("/targetexact " .. names[i]) or ("/targetexact [noexists][dead] " .. names[i])
                local candidate = table.concat(lines, "\n") .. "\n" .. line
                if #candidate <= 228 then
                    lines[#lines + 1] = line
                end
            end
            if CanSideSetRaidMark() then
                lines[#lines + 1] = "/tm [exists,harm,nodead] 1"
            end
            return { isHostile = true, names = names, ids = ids, macro = table.concat(lines, "\n") }
        end
        return nil
    end

    -- 2. Friendly NPC step (accept, turnin, talk, flight, trainer, vendor, auction, bank, inn, ally)
    local nm = ResolveSideNpcName(step.npcId, step.npcName)
    if not nm then return nil end
    local macro = "/targetexact " .. nm
    if CanSideSetRaidMark() and #macro <= 232 then
        macro = macro .. "\n/tm [exists,noharm] 1"
    end
    local ids = {}
    if type(step.npcId) == "number" and step.npcId > 0 then ids[step.npcId] = true end
    return { isHostile = false, names = { nm }, ids = ids, macro = macro }
end

local function IsCurrentTargetMatchingSideSpec(spec)
    if not spec then return false end
    local okE, ex = pcall(UnitExists, "target")
    if not okE or not ex or (WF.IsSecret and WF.IsSecret(ex)) then return false end
    local okG, guid = pcall(UnitGUID, "target")
    if okG and type(guid) == "string" and not (WF.IsSecret and WF.IsSecret(guid)) then
        local uType, _, _, _, _, id = strsplit("-", guid)
        local nId = (uType == "Creature" or uType == "Vehicle") and tonumber(id) or nil
        if nId and spec.ids and spec.ids[nId] then return true end
    end
    local okN, tName = pcall(UnitName, "target")
    if okN and type(tName) == "string" and not (WF.IsSecret and WF.IsSecret(tName)) then
        for i = 1, #spec.names do
            if spec.names[i] == tName then return true end
        end
    end
    return false
end

local function StyleTargetSideBtn()
    local spec = targetSideBtn._spec
    if not spec then return end
    local p = WF.Theme.Get()
    local op = WF.Theme.GetOpacity()
    local matched = IsCurrentTargetMatchingSideSpec(spec)
    local okCol = p.ok or { 0.35, 0.92, 0.62, 1.0 }
    local bdr = matched and okCol or p.border
    WF.Theme.StyleBox(targetSideBtn, p.bg, bdr, op)
    if p.isLight then
        tsTagBg:SetColorTexture(0.76, 0.67, 0.50, 0.65)
    else
        local hdr = p.header or { 0.08, 0.09, 0.12, 0.85 }
        tsTagBg:SetColorTexture(hdr[1], hdr[2], hdr[3], 0.82)
    end
    tsTag:SetText(matched and "OK" or "TAR")
    if matched then
        if p.isLight then
            tsTag:SetTextColor(0.14, 0.48, 0.22)
        else
            tsTag:SetTextColor(okCol[1], okCol[2], okCol[3])
        end
    else
        if p.isLight then
            tsTag:SetTextColor(p.text[1], p.text[2], p.text[3])
        else
            tsTag:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
        end
    end
end

targetSideBtn:SetScript("OnEnter", function(self)
    local spec = self._spec
    if not spec then return end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    if spec.isHostile then
        GameTooltip:AddLine(WF.L("Find Quest Target (Star)", "Buscar objetivo de misión (Estrella)"), p.accent[1], p.accent[2], p.accent[3])
    else
        GameTooltip:AddLine(WF.L("Find NPC (Star)", "Buscar NPC (Estrella)"), p.accent[1], p.accent[2], p.accent[3])
    end
    for i = 1, #spec.names do
        GameTooltip:AddLine("  • " .. tostring(spec.names[i]), 0.94, 0.95, 0.98)
    end
    GameTooltip:AddLine(WF.L("Click: /target & mark with Star", "Clic: /tar y marcar con Estrella"), 0.45, 0.92, 0.60)
    GameTooltip:Show()
end)
targetSideBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local pendingSideStep = nil
local lastSideStep = nil
local function UpdateTargetSideButton(step)
    lastSideStep = step
    if InCombatLockdown and InCombatLockdown() then
        pendingSideStep = step or false
        return
    end
    pendingSideStep = nil
    local dpActive = WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep()
    local spec = (not dpActive and frame:IsShown()) and BuildTargetSideSpec(step) or nil
    if not spec then
        targetSideBtn._spec = nil
        targetSideBtn:Hide()
        return
    end
    targetSideBtn._spec = spec
    targetSideBtn:SetAttribute("type", "macro")
    targetSideBtn:SetAttribute("macrotext", spec.macro)
    targetSideBtn:ClearAllPoints()
    local fh = (frame.GetHeight and frame:GetHeight()) or 100
    if fh < 78 and (qItemBtn:IsShown() or hsBtn:IsShown()) then
        local bot = hsBtn:IsShown() and hsBtn or qItemBtn
        targetSideBtn:SetPoint("RIGHT", bot, "LEFT", -4, 0)
    else
        targetSideBtn:SetPoint("TOPRIGHT", frame, "TOPLEFT", -6, 0)
    end
    StyleTargetSideBtn()
    targetSideBtn:Show()
end

frame:HookScript("OnHide", function()
    UpdateTargetSideButton(nil)
end)

local qItemRegen = CreateFrame("Frame")
qItemRegen:RegisterEvent("PLAYER_REGEN_ENABLED")
qItemRegen:RegisterEvent("BAG_UPDATE_DELAYED")
qItemRegen:RegisterEvent("PLAYER_TARGET_CHANGED")
qItemRegen:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if pendingQItemQuest ~= nil then
            UpdateQuestItemButton(pendingQItemQuest or nil, pendingQItemAnchor)
        end
        if pendingHsInfo ~= nil then
            UpdateHearthButton(pendingHsInfo or nil)
        end
        if pendingSideStep ~= nil then
            UpdateTargetSideButton(pendingSideStep or nil)
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        if targetSideBtn:IsShown() then
            StyleTargetSideBtn()
        end
    elseif event == "BAG_UPDATE_DELAYED" and lastQItemQuest then
        if WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep() and lastQItemAnchor == frame then
            return
        end
        UpdateQuestItemButton(lastQItemQuest, lastQItemAnchor)
    end
end)

-- Top floating pill: Manual Focus Return / Flight / Services / Missing Item
nearPill = CreateFrame("Button", nil, frame, "BackdropTemplate")
nearPill:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 4)
nearPill:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 4)
nearPill:HookScript("OnShow", PositionDevHud)
nearPill:HookScript("OnHide", PositionDevHud)
nearPill:SetHeight(23)
nearPill:Hide()

local nearText = nearPill:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(nearText, 11.5)
nearText:SetPoint("LEFT", nearPill, "LEFT", 8, 0)
nearText:SetPoint("RIGHT", nearPill, "RIGHT", -8, 0)
nearText:SetJustifyH("LEFT")
nearText:SetWordWrap(false)

nearPill:RegisterForClicks("LeftButtonUp", "RightButtonUp")
nearPill:SetScript("OnClick", function(self, btn)
    if btn == "RightButton" then
        if WF.Nav and WF.Nav.manualTarget then
            WF.Nav.ClearManualTarget()
            WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
            if GF.HideShoppingPopup then GF.HideShoppingPopup() end
            GF.Refresh()
        elseif GF.HideShoppingPopup then
            GF.HideShoppingPopup()
        end
        return
    end
    if self._actions and #self._actions > 0 and GF.ToggleShoppingPopup then
        GF.ToggleShoppingPopup(self._actions)
    end
end)
nearPill:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Action Needed", "Acción necesaria"), 1.0, 0.84, 0.34)
    local acts = self._actions or {}
    for i = 1, math.min(#acts, 5) do
        GameTooltip:AddLine("• " .. tostring(acts[i].title or ""), 0.92, 0.94, 0.97)
    end
    if #acts > 5 then
        GameTooltip:AddLine(string.format(WF.L("+%d more...", "+%d más..."), #acts - 5), 0.70, 0.74, 0.80)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(WF.L("Left-click: Open pending actions", "Clic izq: Ver acciones pendientes"), 0.85, 0.88, 0.92)
    if WF.Nav and WF.Nav.manualTarget then
        GameTooltip:AddLine(WF.L("Right-click: Return to automatic route", "Clic der: Volver a la ruta automática"), 0.68, 0.72, 0.78)
    end
    GameTooltip:Show()
end)
nearPill:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Collapsible Upcoming Steps Drawer (STRICTLY capped at MAX_QUEUE = 3 steps!)
local drawer = CreateFrame("Frame", nil, frame)
drawer:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -4)
drawer:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -4)
drawer:SetHeight(1)
drawer:Hide()

local MAX_QUEUE = 3
local qRows = {}
for i = 1, MAX_QUEUE do
    local row = CreateFrame("Button", nil, drawer, "BackdropTemplate")
    row:SetHeight(23)
    row:SetPoint("LEFT", drawer, "LEFT", 0, 0)
    row:SetPoint("RIGHT", drawer, "RIGHT", 0, 0)

    local bar = row:CreateTexture(nil, "OVERLAY")
    bar:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    bar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    bar:SetWidth(2)
    row.bar = bar

    local title = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(title, 11)
    title:SetPoint("LEFT", row, "LEFT", 9, 0)
    title:SetPoint("RIGHT", row, "RIGHT", -64, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    row.title = title

    local qParty = CreateFrame("Button", nil, row, "BackdropTemplate")
    qParty:SetSize(17, 17)
    qParty:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    qParty.icon = qParty:CreateTexture(nil, "OVERLAY")
    qParty.icon:SetSize(11, 11)
    qParty.icon:SetPoint("CENTER", 0, 0)
    qParty.icon:SetTexture(ICON_PARTY)
    qParty.ApplyTheme = function(self)
        local p = WF.Theme.Get()
        local op = math.max(0.60, WF.Theme.GetOpacity())
        WF.Theme.StyleBox(self, p.card, p.border, op * 0.90)
        self.icon:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 0.92)
    end
    qParty:SetScript("OnClick", function()
        if row._step and WF.Auto and WF.Auto.AnnounceStepToParty then
            WF.Auto.AnnounceStepToParty(row._step)
        end
    end)
    qParty:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.95)
        self.icon:SetVertexColor(p.text[1], p.text[2], p.text[3], 1.0)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(WF.L("Announce to Party", "Anunciar al grupo"), p.accent[1], p.accent[2], p.accent[3])
        GameTooltip:AddLine(WF.L("Sends this quest and its live progress to party chat.",
                                 "Envía esta misión y su progreso en vivo al chat de grupo."), 0.90, 0.91, 0.94, true)
        GameTooltip:Show()
    end)
    qParty:SetScript("OnLeave", function(self)
        self:ApplyTheme()
        GameTooltip:Hide()
    end)
    qParty:ApplyTheme()
    row.btnParty = qParty

    local coord = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(coord, 10)
    coord:SetPoint("RIGHT", qParty, "LEFT", -4, 0)
    coord:SetWidth(36)
    coord:SetJustifyH("RIGHT")
    row.coord = coord

    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnClick", function(self, btn)
        if not self._step then return end
        if btn == "RightButton" and self._step.questID and self._step.kind == "accept" then
            if WF.Auto and WF.Auto.PromptSkipStep then
                WF.Auto.PromptSkipStep(self._step.questID, self._step.title)
            else
                WF.Router.SkipQuest(self._step.questID)
                WF.Print(WF.L("Skipped: ", "Omitida: ") .. tostring(self._step.title))
            end
        else
            WF.Nav.SetManualTarget(self._step)
            GF.Refresh()
        end
    end)
    row:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, math.max(0.55, WF.Theme.GetOpacity()))
        if self._step then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine(self._step.title or "", p.accent[1], p.accent[2], p.accent[3])
            if self._step.npcName then
                GameTooltip:AddLine("NPC: " .. self._step.npcName, 0.9, 0.9, 0.9)
            end
            GameTooltip:AddLine(WF.L("Left-click: Aim navigation here", "Clic izq: Apuntar navegación aquí"), 0.55, 0.90, 0.65)
            if self._step.kind == "accept" then
                GameTooltip:AddLine(WF.L("Right-click: Skip quest", "Clic der: Omitir misión"), 0.72, 0.72, 0.76)
            end
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.bg, p.border, WF.Theme.GetOpacity())
        GameTooltip:Hide()
    end)

    row:Hide()
    qRows[i] = row
end

-- Discreet bottom pill: appears ONLY when player carries quests outside the active guide
local offGuideBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
offGuideBtn:SetHeight(19)
offGuideBtn:Hide()

local offGuideTxt = offGuideBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(offGuideTxt, 10)
offGuideTxt:SetPoint("LEFT", offGuideBtn, "LEFT", 8, 0)
offGuideTxt:SetPoint("RIGHT", offGuideBtn, "RIGHT", -8, 0)
offGuideTxt:SetJustifyH("CENTER")
offGuideTxt:SetWordWrap(false)

offGuideBtn:SetScript("OnClick", function(self)
    if self._restoreAll and WF.Router and WF.Router.ClearSkipped then
        local n = WF.Router.ClearSkipped() or 0
        WF.Print(string.format(
            WF.L("Restored %d skipped %s across all zones and restarted the guide.",
                 "Se restauraron %d %s omitidas en todas las zonas y se reinició la guía."),
            n, n == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
        ))
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
    elseif self._restoreMapID and WF.Router and WF.Router.ClearSkippedInMap then
        local n = WF.Router.ClearSkippedInMap(self._restoreMapID) or 0
        WF.Print(string.format(
            WF.L("Restored %d skipped %s in this zone and restarted the guide.",
                 "Se restauraron %d %s omitidas en esta zona y se reinició la guía."),
            n, n == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
        ))
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
    elseif WF.Auto and WF.Auto.PromptAbandonOutsideGuide then
        WF.Auto.PromptAbandonOutsideGuide()
    end
end)
offGuideBtn:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    if self._restoreAll or self._restoreMapID then
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(WF.L("Restore Skipped Quests", "Restaurar misiones omitidas"), p.accent[1], p.accent[2], p.accent[3])
        if self._restoreAll then
            GameTooltip:AddLine(WF.L("Click to recover all skipped quests in every zone and restart the guide.",
                                     "Haz clic para recuperar todas las misiones omitidas de todas las zonas y volver a empezar la guía."), 0.90, 0.91, 0.94, true)
        else
            GameTooltip:AddLine(WF.L("Click to unskip all skipped quests in this zone and restart the guide.",
                                     "Haz clic para recuperar las misiones omitidas de esta zona y volver a empezar la guía."), 0.90, 0.91, 0.94, true)
        end
        GameTooltip:Show()
        return
    end
    WF.Theme.StyleBox(self, { 0.28, 0.08, 0.09, 0.96 }, p.danger, 0.96)
    local list, keptReady = {}, {}
    if WF.Auto and WF.Auto.GetOutsideGuideQuests then
        list, keptReady = WF.Auto.GetOutsideGuideQuests(false)
    end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Off-Guide Quests in Your Log", "Misiones fuera de esta guía"), 1.0, 0.55, 0.52)
    GameTooltip:AddLine(WF.L("Click to abandon ONLY these incomplete quests (completed ones are kept):",
                             "Haz clic para abandonar SOLO estas misiones incompletas (las listas se conservan):"), 0.90, 0.91, 0.94, true)
    GameTooltip:AddLine(" ")
    for i = 1, math.min(#list, 8) do
        GameTooltip:AddLine("• " .. tostring(list[i].title), 0.85, 0.85, 0.88)
    end
    if #list > 8 then
        GameTooltip:AddLine(string.format(WF.L("... and %d more", "... y %d más"), #list - 8), 0.65, 0.68, 0.74)
    end
    if keptReady and #keptReady > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(WF.L("Kept (ready to turn in):", "Se conservan (listas para entregar):"), 0.30, 0.94, 0.56)
        for i = 1, math.min(#keptReady, 4) do
            GameTooltip:AddLine("• " .. tostring(keptReady[i].title), 0.70, 0.95, 0.78)
        end
        if #keptReady > 4 then
            GameTooltip:AddLine(string.format(WF.L("... and %d more", "... y %d más"), #keptReady - 4), 0.55, 0.80, 0.62)
        end
    end
    GameTooltip:Show()
end)
offGuideBtn:SetScript("OnLeave", function(self)
    local p = WF.Theme.Get()
    local op = math.max(0.55, WF.Theme.GetOpacity())
    if self._restoreMapID then
        WF.Theme.StyleBox(self, { p.bg[1] * 0.65 + p.accent[1] * 0.16, p.bg[2] * 0.65 + p.accent[2] * 0.16, p.bg[3] * 0.65 + p.accent[3] * 0.16, 0.94 }, p.accent, op)
    else
        WF.Theme.StyleBox(self, { p.bg[1] * 0.65 + 0.16, p.bg[2] * 0.65 + 0.03, p.bg[3] * 0.65 + 0.04, 0.92 }, p.danger, op)
    end
    GameTooltip:Hide()
end)

local function GetKindVisual(kind, p)
    if kind == "corpse" then
        return p.danger, "+"
    elseif kind == "service" then
        return { 0.35, 0.88, 0.96, 1.0 }, "@"
    elseif kind == "turnin" then
        return p.ok, "?"
    elseif kind == "accept" then
        return p.accent, "!"
    elseif kind == "objective" then
        return p.warn, "*"
    else
        return p.ok, "OK"
    end
end

-- Live yard distance ticker (10 Hz)
local lastDistBadgeStr = nil
local lastGfIndoors = nil
local distAcc = 0
frame:SetScript("OnUpdate", function(_, dt)
    distAcc = distAcc + dt
    if distAcc < 0.16 then return end
    distAcc = 0
    local N = WF.Nav
    local nt = N and N.target
    if nt and nt.mapID == 1453 and IsIndoors then
        local ind = IsIndoors() and true or false
        if lastGfIndoors ~= nil and lastGfIndoors ~= ind then
            lastGfIndoors = ind
            if GF and GF.Refresh then GF.Refresh() end
        else
            lastGfIndoors = ind
        end
    else
        lastGfIndoors = nil
    end
    local txt
    if N and N.distance then
        local dz = N.targetDeltaZ
        if N.arrived then
            txt = WF.L("HERE", "AQUÍ")
        elseif dz and math.abs(dz) >= 6 and N.distance <= 28 then
            local dir = (dz > 0) and WF.L("UP", "SUBE") or WF.L("DN", "BAJA")
            txt = WF.Theme.TintInline(string.format("|cFFFFD666%s %dy|r", dir, math.floor(math.abs(dz) + 0.5)))
        else
            txt = string.format("%dy", math.floor(N.distance + 0.5))
        end
    else
        local t = N and N.target
        if t and t.x and t.y then
            txt = string.format("%.0f,%.0f", t.x, t.y)
        else
            txt = "--"
        end
    end
    if txt ~= lastDistBadgeStr then
        lastDistBadgeStr = txt
        badgeDist:SetText(txt)
    end
end)

-- Orchestrator gilded-edition signature accents (fuses chosen theme smoothly with champagne gold)
local ORCH_GOLD = { 0.96, 0.78, 0.30 }
local ORCH_DOT  = "|TInterface\\CHARACTERFRAME\\TempPortraitAlphaMask:7:7:0:0:64:64:0:64:0:64:255:210:86|t "
local lastOrchVisualOn = nil

local function IsOrchVisualActive()
    return (WF.db and WF.db.orchestrator ~= false) and true or false
end

local function BlendGold(col, amount)
    if not col then return ORCH_GOLD end
    local t = amount or 0.5
    local inv = 1 - t
    return {
        col[1] * inv + ORCH_GOLD[1] * t,
        col[2] * inv + ORCH_GOLD[2] * t,
        col[3] * inv + ORCH_GOLD[3] * t,
        col[4] or 1.0,
    }
end

local orchCrownLine = frame:CreateTexture(nil, "OVERLAY", nil, 3)
orchCrownLine:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -2)
orchCrownLine:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -2)
orchCrownLine:SetHeight(2)
orchCrownLine:Hide()

local orchFootLine = frame:CreateTexture(nil, "OVERLAY", nil, 3)
orchFootLine:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 4, 2)
orchFootLine:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 2)
orchFootLine:SetHeight(1)
orchFootLine:Hide()

function GF.ApplyTheme()
    local p = WF.Theme.Get()
    local op = WF.Theme.GetOpacity()
    local orchOn = IsOrchVisualActive()
    lastOrchVisualOn = orchOn

    local boxBg     = orchOn and BlendGold(p.bg, 0.14)     or p.bg
    local boxBorder = orchOn and BlendGold(p.border, 0.62) or p.border
    local boxAccent = orchOn and BlendGold(p.accent, 0.55) or p.accent

    local padX = p.isLight and 8 or 6
    local padY = p.isLight and 8 or 6
    local divX = p.isLight and 62 or 60
    local divY = p.isLight and 10 or 10

    badge:ClearAllPoints()
    badge:SetPoint("LEFT", frame, "LEFT", p.isLight and 9 or 7, 0)
    vDiv:ClearAllPoints()
    vDiv:SetPoint("TOPLEFT", frame, "TOPLEFT", divX, -divY)
    vDiv:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", divX, divY)
    btnSkip:ClearAllPoints()
    btnSkip:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -padX, -padY)
    if not (WF.db and WF.db.routePaused) then
        frame:SetWidth(p.isLight and 352 or 348)
    end

    -- Use crisp fixed walnut-leather border + un-stretched parchment (codex.png) so tall HUDs never distort!
    local useBorder = p.isLight and { 0.36, 0.22, 0.10, 0.98 } or boxBorder
    WF.Theme.StyleBox(frame, boxBg, useBorder, op)
    if p.isLight then
        bgArt:SetTexCoord(0.0, 1.0, 0.0, 1.0)
        bgArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
        bgArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
        WF.Theme.ApplyArt(bgArt, op, false)
        rail:Hide()
        badgeWash:Hide()
        if not frame._rpBrassTrim then
            local t = {}
            for k = 1, 4 do
                local l = frame:CreateTexture(nil, "OVERLAY", nil, 3)
                l:SetColorTexture(0.76, 0.56, 0.22, 0.85)
                t[k] = l
            end
            t[1]:SetHeight(1); t[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4); t[1]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
            t[2]:SetHeight(1); t[2]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 4, 4); t[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
            t[3]:SetWidth(1);  t[3]:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4); t[3]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 4, 4)
            t[4]:SetWidth(1);  t[4]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4); t[4]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
            frame._rpBrassTrim = t
        end
        for k = 1, 4 do frame._rpBrassTrim[k]:Show() end
    else
        bgArt:SetTexCoord(0.0, 1.0, 0.25, 0.75)
        bgArt:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
        bgArt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
        WF.Theme.ApplyArt(bgArt, op, false)
        if frame._rpBrassTrim then
            for k = 1, 4 do frame._rpBrassTrim[k]:Hide() end
        end
        if not (WF.db and WF.db.routePaused) then
            rail:Show()
            badgeWash:Show()
        end
    end
    WF.Theme.ApplyGlassSheen(frame, boxAccent, p.isLight and 0.06 or (orchOn and 0.30 or 0.22))
    if npcPortrait and npcPortrait.ApplyTheme then npcPortrait:ApplyTheme() end
    WF.Theme.ApplyFontShadow(zoneMeta, p.isLight)
    WF.Theme.ApplyFontShadow(missionTitle, p.isLight)
    WF.Theme.ApplyFontShadow(missionDetail, p.isLight)
    WF.Theme.ApplyFontShadow(missionSummary, p.isLight)
    WF.Theme.ApplyFontShadow(badgeDist, p.isLight)
    WF.Theme.ApplyFontShadow(coHeaderLbl, p.isLight)
    WF.Theme.ApplyFontShadow(badgeGlyph, p.isLight)

    if orchOn and not p.cardArt then
        if CreateColor and orchCrownLine.SetGradient then
            local edgeC = CreateColor(boxAccent[1], boxAccent[2], boxAccent[3], 0.90)
            local midC  = CreateColor(ORCH_GOLD[1], ORCH_GOLD[2], ORCH_GOLD[3], 0.42)
            orchCrownLine:SetColorTexture(1, 1, 1, 1)
            orchCrownLine:SetGradient("HORIZONTAL", edgeC, midC)
            orchFootLine:SetColorTexture(1, 1, 1, 1)
            orchFootLine:SetGradient("HORIZONTAL", CreateColor(ORCH_GOLD[1], ORCH_GOLD[2], ORCH_GOLD[3], 0.45), CreateColor(boxAccent[1], boxAccent[2], boxAccent[3], 0.10))
        else
            orchCrownLine:SetColorTexture(boxAccent[1], boxAccent[2], boxAccent[3], 0.85)
            orchFootLine:SetColorTexture(boxBorder[1], boxBorder[2], boxBorder[3], 0.45)
        end
        orchCrownLine:Show()
        orchFootLine:Show()
    else
        orchCrownLine:Hide()
        orchFootLine:Hide()
    end

    vDiv:SetColorTexture(boxBorder[1], boxBorder[2], boxBorder[3], math.max(0.25, op * 0.58))
    local function StyleHairline(tex, strong)
        if CreateColor and tex.SetGradient then
            local a = strong and math.max(0.24, op * 0.50) or math.max(0.16, op * 0.32)
            local leftC = CreateColor(boxAccent[1], boxAccent[2], boxAccent[3], a)
            local rightC = CreateColor(boxBorder[1], boxBorder[2], boxBorder[3], 0.05)
            tex:SetColorTexture(1, 1, 1, 1)
            tex:SetGradient("HORIZONTAL", leftC, rightC)
        else
            tex:SetColorTexture(boxBorder[1], boxBorder[2], boxBorder[3], strong and math.max(0.22, op * 0.44) or math.max(0.14, op * 0.30))
        end
    end
    StyleHairline(summaryDiv, true)
    StyleHairline(coHeaderDiv, true)
    coHeaderLbl:SetTextColor(boxAccent[1], boxAccent[2], boxAccent[3])
    for i = 1, MAX_COLOCATED do
        if coBlocks[i].div then StyleHairline(coBlocks[i].div, false) end
    end
    zoneMeta:SetTextColor(
        p.isLight and p.textDim[1] or (orchOn and 0.96 or p.textDim[1]),
        p.isLight and p.textDim[2] or (orchOn and 0.87 or p.textDim[2]),
        p.isLight and p.textDim[3] or (orchOn and 0.66 or p.textDim[3])
    )
    missionTitle:SetTextColor(p.text[1], p.text[2], p.text[3])
    missionDetail:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    missionSummary:SetTextColor(p.isLight and 0.38 or 0.68, p.isLight and 0.25 or 0.74, p.isLight and 0.13 or 0.82)
    progFill:SetColorTexture(boxAccent[1], boxAccent[2], boxAccent[3], 0.95)

    btnRadar:ApplyTheme()
    btnExpand:SetActive(WF.db and WF.db.guideExpanded)
    SyncLockIcon()
    btnSkip:ApplyTheme()
    btnParty:ApplyTheme()
    btnWowhead:ApplyTheme()
    btnHelp:ApplyTheme()
    btnPause:ApplyTheme()
    PositionDevHud()

    for i = 1, MAX_QUEUE do
        WF.Theme.StyleBox(qRows[i], orchOn and BlendGold(p.bg, 0.12) or p.bg, orchOn and BlendGold(p.border, 0.50) or p.border, op)
        WF.Theme.ApplyGlassSheen(qRows[i], boxAccent, orchOn and 0.22 or 0.14)
        qRows[i].title:SetTextColor(p.text[1], p.text[2], p.text[3])
        qRows[i].coord:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        if qRows[i].btnParty then qRows[i].btnParty:ApplyTheme() end
    end
end

function GF.Refresh()
    local p = WF.Theme.Get()
    local R = WF.Router
    local N = WF.Nav

    local function ApplyCompactPausedLayout()
        local amber = p.warn or { 0.96, 0.78, 0.30, 1.0 }
        rail:SetColorTexture(amber[1], amber[2], amber[3], 0.92)
        orchCrownLine:Hide()
        orchFootLine:Hide()
        badge:Hide()
        if npcPortrait and npcPortrait.HidePortrait then npcPortrait:HidePortrait() end
        badgeWash:Hide()
        vDiv:Hide()
        progBg:Hide()
        progFill:Hide()
        liveBadge:Hide()
        missionTitle:Hide()
        missionDetail:Hide()
        summaryDiv:Hide()
        missionSummary:Hide()
        coHeaderDiv:Hide()
        coHeaderLbl:Hide()
        for i = 1, MAX_COLOCATED do
            if coBlocks[i].div then coBlocks[i].div:Hide() end
            coBlocks[i].txt:Hide()
        end
        btnSkip:Hide()
        btnRadar:Hide()
        btnLock:Hide()
        btnExpand:Hide()
        btnParty:Hide()
        btnWowhead:Hide()
        btnHelp:Hide()
        helpPopup:Hide()
        nearPill:Hide()
        PositionDevHud()
        if GF.HideShoppingPopup then GF.HideShoppingPopup() end
        drawer:Hide()
        offGuideBtn:Hide()
        UpdateQuestItemButton(nil)
        UpdateHearthButton(nil)
        UpdateTargetSideButton(nil)

        local tempActive = WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive()
        if tempActive then
            -- Full-clarity Travel Card (never crush Services/Places travel into a 26px strip!)
            frame._rpWasTempCard = true
            local cyan = p.info or { 0.35, 0.78, 0.98, 1.0 }
            rail:SetColorTexture(cyan[1], cyan[2], cyan[3], 1.0)
            SetBadgeWashColor(cyan)
            badge:Show()
            badgeWash:Show()
            vDiv:Show()
            UpdateBadgeEmblem("service", cyan, p)
            if N and N.distance and N.distance > 0 then
                badgeDist:SetText(string.format("%dy", math.floor(N.distance + 0.5)))
            else
                badgeDist:SetText("--")
            end
            badgeDist:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

            local cardW = p.isLight and 352 or 348
            frame:SetWidth(cardW)

            btnPause:ClearAllPoints()
            btnPause:SetSize(64, 18)
            btnPause:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -8)
            btnPause:ApplyTheme()

            zoneMeta:ClearAllPoints()
            zoneMeta:SetPoint("TOPLEFT", vDiv, "TOPRIGHT", 9, 1)
            if GF.HideBottomStrips then GF.HideBottomStrips() end
            if GF.AttachPausedPlacesDock then
                GF.AttachPausedPlacesDock(btnPause, zoneMeta, true)
            end

            local destName, destMap
            if WF.Places.GetTempDestination then
                destName, destMap = WF.Places.GetTempDestination()
            elseif WF.Places.GetTempTitle then
                destName = WF.Places.GetTempTitle()
            end
            if not destName or destName == "" then
                destName = WF.L("Destination", "Destino")
            end

            -- Keep top header short so it NEVER clips beside the Places / X / Resume buttons
            zoneMeta:SetText(WF.Theme.TintInline("|cFF66D8FF" .. WF.L("TRAVELING", "VIAJANDO") .. "|r"))

            -- Full-width main title: always shows the complete destination with zero truncation
            local destZone = destMap and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(destMap)
            local zSuffix = (destZone and destZone ~= "" and destZone ~= destName) and (" (" .. destZone .. ")") or ""
            missionTitle:ClearAllPoints()
            missionTitle:SetPoint("TOPLEFT", vDiv, "TOPRIGHT", 9, -20)
            missionTitle:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
            if missionTitle.SetWordWrap then missionTitle:SetWordWrap(true) end
            missionTitle:SetText(WF.Theme.TintInline(WF.L("Heading to: ", "Dirigiendo a: ") .. "|cFFFFFFFF" .. destName .. "|r"))
            missionTitle:SetTextColor(p.text[1], p.text[2], p.text[3])
            missionTitle:Show()

            local t = N and (N.target or N.manualTarget)
            local stepTitle = (t and t.title and t.title ~= "") and t.title or nil
            local actionLine = nil
            if t and t.npcName and t.npcName ~= "" then
                local locNpc = (WF.Data and WF.Data.GetLocalizedNPCName) and WF.Data.GetLocalizedNPCName(t.npcId, t.npcName) or t.npcName
                local verb
                if t.service == "boat" then verb = WF.L("Board boat: ", "Subir al barco: ")
                elseif t.service == "zeppelin" then verb = WF.L("Board zeppelin: ", "Subir al zepelín: ")
                elseif t.service == "elevator" then verb = WF.L("Take elevator: ", "Subir al ascensor: ")
                elseif t.service == "portal" then verb = WF.L("Enter portal: ", "Entrar al portal: ")
                elseif t.service == "place" or t.service == "dungeon" or t.service == "raid" then verb = WF.L("Head to ", "Ir a ")
                else verb = WF.L("Talk to ", "Hablar con ") end
                actionLine = verb .. "|cFFFFFFFF" .. locNpc .. "|r"
            end

            local detailLines = {}
            if stepTitle and stepTitle ~= destName then
                detailLines[#detailLines + 1] = "|cFFE8CA78" .. stepTitle .. "|r"
            end
            if actionLine then
                detailLines[#detailLines + 1] = actionLine
            elseif #detailLines == 0 then
                detailLines[#detailLines + 1] = WF.L("Follow the active route to your destination", "Sigue la ruta activa hasta tu destino")
            end

            missionDetail:ClearAllPoints()
            missionDetail:SetPoint("TOPLEFT", missionTitle, "BOTTOMLEFT", 0, -4)
            missionDetail:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
            if missionDetail.SetWordWrap then missionDetail:SetWordWrap(true) end
            missionDetail:SetText(WF.Theme.TintInline(table.concat(detailLines, "\n")))
            missionDetail:Show()

            local sumH = 0
            if zSuffix ~= "" then
                summaryDiv:Show()
                missionSummary:SetText(WF.Theme.TintInline("|cFFAAB8CC" .. WF.L("Zone: ", "Zona: ") .. destZone .. "|r"))
                missionSummary:Show()
                sumH = math.max(14, missionSummary:GetStringHeight() or 14) + 10
            else
                summaryDiv:Hide()
                missionSummary:SetText("")
                missionSummary:Hide()
            end

            local titleH = math.max(16, missionTitle:GetStringHeight() or 16)
            local detH = math.max(14, missionDetail:GetStringHeight() or 14)
            frame:SetHeight(math.max(96, math.ceil((p.isLight and 54 or 50) + titleH + detH + sumH)))
            UpdateTargetSideButton(t)
            return
        end

        frame._rpWasTempCard = true
        local pauseW = p.isLight and 292 or 286
        frame:SetWidth(pauseW)

        btnPause:ClearAllPoints()
        btnPause:SetSize(66, 18)
        btnPause:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -8)
        btnPause:ApplyTheme()

        zoneMeta:ClearAllPoints()
        zoneMeta:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -10)
        zoneMeta:SetPoint("RIGHT", btnPause, "LEFT", -6, 0)
        if GF.HideBottomStrips then GF.HideBottomStrips() end
        if GF.HidePausedPlacesDock then GF.HidePausedPlacesDock() end

        local zId = R and R.activeMapID
        local zLbl = zId and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(zId) or nil
        local pauseHex = WF.Theme.RgbToHex(p.isLight and (p.accent or { 0.55, 0.36, 0.08 }) or (p.warn or { 0.96, 0.78, 0.30 }))
        local hdr = "|cFF" .. pauseHex .. WF.L("PAUSED", "PAUSADA") .. "|r"
        if zLbl and zLbl ~= "" then
            hdr = hdr .. "  •  " .. zLbl
        end
        zoneMeta:SetText(hdr)
        zoneMeta:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])

        local nextSt = R and R.steps and R.steps[1]
        local titleTxt
        if nextSt and nextSt.kind ~= "done" and nextSt.title and nextSt.title ~= "" then
            titleTxt = WF.L("On hold: ", "En espera: ") .. tostring(nextSt.title)
        else
            titleTxt = WF.L("Route guide is paused", "La guía de ruta está en pausa")
        end
        missionTitle:ClearAllPoints()
        missionTitle:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -29)
        missionTitle:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
        if missionTitle.SetWordWrap then missionTitle:SetWordWrap(true) end
        missionTitle:SetText(titleTxt)
        missionTitle:SetTextColor(p.text[1], p.text[2], p.text[3])
        missionTitle:Show()

        local ev = R and R.zoneEval
        local subTxt
        if ev and (ev.total or 0) > 0 then
            subTxt = string.format(
                WF.L("%d/%d done  •  Click Resume to continue", "%d/%d completadas  •  Pulsa Reanudar para seguir"),
                ev.done or 0, ev.total or 0
            )
        else
            subTxt = WF.L("Click Resume to continue your route", "Pulsa Reanudar para continuar tu ruta")
        end
        missionDetail:ClearAllPoints()
        missionDetail:SetPoint("TOPLEFT", missionTitle, "BOTTOMLEFT", 0, -4)
        missionDetail:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
        if missionDetail.SetWordWrap then missionDetail:SetWordWrap(true) end
        missionDetail:SetText(subTxt)
        missionDetail:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        missionDetail:Show()

        local titleH = math.max(15, missionTitle:GetStringHeight() or 15)
        local detH = math.max(13, missionDetail:GetStringHeight() or 13)
        frame:SetHeight(math.max(68, math.ceil((p.isLight and 44 or 40) + titleH + detH)))
    end

    if not WF.ZoneIndex.ready then
        if WF.db and WF.db.routePaused then
            ApplyCompactPausedLayout()
            return
        end
        rail:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 1.0)
        SetBadgeWashColor(p.accent)
        badgeGlyph:SetText("»")
        badgeGlyph:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
        UpdateBadgeEmblem("service", p.accent, p)
        badgeDist:SetText("...")
        badgeDist:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        zoneMeta:SetText("RUNEPATH  •  " .. WF.L("STARTING", "INICIANDO"))
        missionTitle:SetText(WF.L("Loading guide...", "Cargando guía..."))
        missionDetail:SetText(WF.L("Preparing routes", "Preparando rutas"))
        summaryDiv:Hide()
        missionSummary:SetText("")
        missionSummary:Hide()
        coHeaderDiv:Hide()
        coHeaderLbl:Hide()
        for i = 1, MAX_COLOCATED do
            if coBlocks[i].div then coBlocks[i].div:Hide() end
            coBlocks[i].txt:Hide()
        end
        local barW = progBg:GetWidth() or 180
        progFill:SetWidth(math.max(12, math.floor(barW * 0.35)))
        nearPill:Hide()
        drawer:Hide()
        offGuideBtn:Hide()
        local titleH = math.max(15, missionTitle:GetStringHeight() or 15)
        local detH = math.max(13, missionDetail:GetStringHeight() or 13)
        frame:SetHeight(math.max(100, math.ceil((p.isLight and 50 or 46) + titleH + detH)))
        return
    end

    local mapID = R.activeMapID
    local zName = mapID and WF.Data.GetMapName(mapID) or WF.L("NO ZONE SELECTED", "SIN ZONA ACTIVA")
    local isPaused = WF.db and WF.db.routePaused == true
    if isPaused then
        if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update and WF.DungeonPrepTracker.Update(frame) then
            UpdateHearthButton(nil)
            UpdateTargetSideButton(nil)
            return
        end
        ApplyCompactPausedLayout()
        return
    end
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update and WF.DungeonPrepTracker.Update(frame) then
        UpdateHearthButton(nil)
        UpdateTargetSideButton(nil)
        return
    end
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Hide then
        WF.DungeonPrepTracker.Hide(frame)
    end

    -- Ensure full HUD layout is cleanly restored when unpaused (or exiting Services Travel Card)
    if (not badge:IsShown()) or frame._rpWasTempCard then
        frame._rpWasTempCard = false
        if IsOrchVisualActive() then
            orchCrownLine:Show()
            orchFootLine:Show()
        end
        badge:Show()
        badgeWash:Show()
        vDiv:Show()
        progBg:Show()
        progFill:Show()
        missionTitle:Show()
        missionDetail:Show()
        btnSkip:Show()
        btnRadar:Show()
        btnLock:Show()
        btnExpand:Show()
        btnParty:Show()
        btnWowhead:Show()
        btnHelp:Show()
        btnHelp:ApplyTheme()
        if WF.db and WF.db.devMode then
            btnDevHud:ClearAllPoints()
            btnDevHud:SetSize(44, 15)
            btnDevHud:SetPoint("TOPLEFT", btnHelp, "BOTTOMLEFT", 0, -4)
            btnDevHud:ApplyTheme()
            btnDevHud:Show()
        else
            btnDevHud:Hide()
        end
        if GF.HidePausedPlacesDock then GF.HidePausedPlacesDock() end
        btnPause:ClearAllPoints()
        btnPause:SetSize(20, 16)
        btnPause:SetPoint("TOPRIGHT", btnParty, "BOTTOMRIGHT", 0, -4)
        btnPause:ApplyTheme()
        frame:SetWidth(p.isLight and 352 or 348)
        zoneMeta:ClearAllPoints()
        zoneMeta:SetPoint("TOPLEFT", vDiv, "TOPRIGHT", 9, 1)
        zoneMeta:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
        missionTitle:ClearAllPoints()
        missionTitle:SetPoint("TOPLEFT", progBg, "BOTTOMLEFT", 0, -5)
        missionTitle:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
        missionDetail:ClearAllPoints()
        missionDetail:SetPoint("TOPLEFT", missionTitle, "BOTTOMLEFT", 0, -2)
        missionDetail:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
        if C_Timer and C_Timer.After then
            C_Timer.After(0.05, function()
                if GF.Refresh and not (WF.db and WF.db.routePaused) then GF.Refresh() end
            end)
        end
    end

    local ev = R.zoneEval
    local pct = 0
    local orchPrefix = IsOrchVisualActive() and ORCH_DOT or ""
    if ev and ev.total > 0 then
        pct = math.floor((ev.done / ev.total) * 100 + 0.5)
        local remCount, remLbl
        if (ev.avail or 0) > 0 then
            remCount = ev.avail
            remLbl = WF.L("left", "disp.")
        elseif (ev.active or 0) > 0 then
            remCount = ev.active
            remLbl = WF.L("act", "act.")
        else
            remCount = 0
            remLbl = WF.L("left", "disp.")
        end
        zoneMeta:SetText(string.format("%s%s  •  %d/%d (%d%%)  •  %d %s",
            orchPrefix, zName:upper(), ev.done, ev.total, pct, remCount, remLbl))
    else
        zoneMeta:SetText(orchPrefix .. zName:upper())
    end

    local barMaxW = math.max(10, (progBg:GetWidth() or 180))
    progFill:SetWidth(math.max(2, math.floor(barMaxW * (pct / 100))))

    local cur = (N and N.target) or R.steps[1]
    if cur then
        local col, glyph = GetKindVisual(cur.kind, p)
        local railCol = isPaused and (p.warn or { 0.96, 0.78, 0.30, 1.0 })
            or (IsOrchVisualActive() and BlendGold(col, 0.46) or col)
        rail:SetColorTexture(railCol[1], railCol[2], railCol[3], isPaused and 0.80 or 1.0)
        SetBadgeWashColor(railCol)
        badgeGlyph:SetText(glyph)
        badgeGlyph:SetTextColor(col[1], col[2], col[3])
        UpdateBadgeEmblem(cur.kind, col, p)
        if npcPortrait and npcPortrait.SetTarget then
            npcPortrait:SetTarget(cur, col, glyph)
        end
        badgeDist:SetTextColor(p.text[1], p.text[2], p.text[3])

        local lvlColor = p.isLight and "|cFF6B4A28" or "|cFF8E96A4"
        local lvlTag = cur.level and (" " .. lvlColor .. "[" .. cur.level .. "]|r") or ""
        local newStepKey = tostring(cur.kind or "") .. ":" .. tostring(cur.questID or 0) .. ":" .. tostring(cur.title or "")
        missionTitle:ClearAllPoints()
        missionTitle:SetPoint("TOPLEFT", progBg, "BOTTOMLEFT", 0, -5)
        if cur.isLive then
            local badgeTxt = WF.L("Live", "Directo")
            liveBadgeLbl:SetText(badgeTxt)
            liveBadge:SetWidth(math.max(46, math.ceil((liveBadgeLbl:GetStringWidth() or 32) + 18)))
            liveBadge:Show()
            missionTitle:SetPoint("RIGHT", liveBadge, "LEFT", -6, 0)
        else
            liveBadge:Hide()
            missionTitle:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
        end
        missionTitle:SetText((cur.title or "") .. lvlTag)
        if frame._rpLastStepKey and frame._rpLastStepKey ~= newStepKey and WF.Theme and WF.Theme.Anim then
            WF.Theme.Anim.FlashSweep(frame, col, 0.38)
            WF.Theme.Anim.FadeText(missionTitle, 0.22)
        end
        frame._rpLastStepKey = newStepKey

        local lines = {}
        local subLines = {}
        local curObjs = cur.objs
        if cur.kind == "objective" and (type(curObjs) ~= "table" or #curObjs == 0)
            and cur.questID and WF.Data and WF.Data.GetLiveObjectives then
            curObjs = WF.Data.GetLiveObjectives(cur.questID)
        end
        if cur.kind == "done" then
            lines[1] = cur.note or ""
        elseif cur.kind == "objective" and type(curObjs) == "table" and #curObjs > 0 then
            for _, o in ipairs(curObjs) do
                if o.text and o.text ~= "" then
                    local cHex = o.finished and "55D882" or "E4E8F2"
                    lines[#lines + 1] = "|cFF" .. cHex .. "• " .. o.text .. "|r"
                end
            end
            local qNote = cur.questID and WF.RunepathFixes and WF.RunepathFixes.questNotes and WF.RunepathFixes.questNotes[cur.questID]
            if qNote then
                local tipTxt = (WF.IsSpanish and qNote.es) or qNote.en or qNote.es
                if tipTxt and tipTxt ~= "" then
                    subLines[#subLines + 1] = "|cFFE8CA78" .. tipTxt .. "|r"
                end
            elseif cur.questID and WF.Data and WF.Data.GetQuestSummary then
                local summary = WF.Data.GetQuestSummary(cur.questID)
                if summary and summary ~= "" then
                    if #summary > 165 then
                        summary = summary:sub(1, 162):gsub("%s+%S*$", "") .. "..."
                    end
                    subLines[#subLines + 1] = "|cFFAAB8CC" .. summary .. "|r"
                end
            end
        elseif cur.kind == "corpse" then
            lines[1] = WF.L("Follow the trail back to your body", "Sigue el rastro de vuelta a tu cuerpo")
        elseif cur.kind == "service" then
            if cur.npcName then
                local locNpc = (WF.Data and WF.Data.GetLocalizedNPCName) and WF.Data.GetLocalizedNPCName(cur.npcId, cur.npcName) or cur.npcName
                local svcVerb
                if cur.service == "boat" then
                    svcVerb = WF.L("Board boat: ", "Subir al barco: ")
                elseif cur.service == "zeppelin" then
                    svcVerb = WF.L("Board zeppelin: ", "Subir al zepelín: ")
                elseif cur.service == "elevator" then
                    svcVerb = WF.L("Take elevator: ", "Subir al ascensor: ")
                elseif cur.service == "portal" then
                    svcVerb = WF.L("Enter portal: ", "Entrar al portal: ")
                elseif cur.service == "place" or cur.service == "dungeon" or cur.service == "raid" then
                    svcVerb = WF.L("Head to ", "Ir a ")
                else
                    svcVerb = WF.L("Talk to ", "Hablar con ")
                end
                lines[1] = svcVerb .. "|cFFFFFFFF" .. locNpc .. "|r"
            end
            local jSvc = WF.Services and WF.Services.journey
            if jSvc and jSvc.finalStep and jSvc.finalStep.title and jSvc.finalStep.title ~= "" and jSvc.finalStep.title ~= cur.title then
                local fZone = jSvc.finalStep.mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(jSvc.finalStep.mapID)
                local zSuf = (fZone and fZone ~= "" and fZone ~= jSvc.finalStep.title) and (" (" .. fZone .. ")") or ""
                subLines[#subLines + 1] = "|cFF66D8FF" .. WF.L("Heading to: ", "Dirigiendo a: ") .. jSvc.finalStep.title .. zSuf .. "|r"
            end
        elseif cur.npcName then
            local locNpc = (WF.Data and WF.Data.GetLocalizedNPCName) and WF.Data.GetLocalizedNPCName(cur.npcId, cur.npcName) or cur.npcName
            local verb = (cur.kind == "turnin") and WF.L("Return to ", "Entregar a ")
                or (cur.kind == "objective") and WF.L("Target: ", "Objetivo: ")
                or WF.L("Talk to ", "Hablar con ")
            lines[1] = verb .. "|cFFFFFFFF" .. locNpc .. "|r"
        end
        if cur.crossMapTurnIn and cur.turnInMapID then
            local tZone = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(cur.turnInMapID)) or ("#" .. tostring(cur.turnInMapID))
            subLines[#subLines + 1] = "|cFFE8B85C" .. string.format(WF.L("Turn-in outside zone: %s", "Entrega fuera del mapa: %s"), tZone) .. "|r"
        end
        if cur.objOtherMapID and cur.objOtherMapID ~= cur.mapID then
            local oZone = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(cur.objOtherMapID)) or ("#" .. tostring(cur.objOtherMapID))
            subLines[#subLines + 1] = "|cFFE8B85C" .. string.format(WF.L("Objective in another zone: %s", "Objetivo en otra zona: %s"), oZone) .. "|r"
        end
        if cur.kind ~= "done" and WF.LocationNotes and WF.LocationNotes.GetForTarget then
            local loc = WF.LocationNotes.GetForTarget(cur)
            if loc and loc.hudLine then
                if loc.portalHint then
                    subLines[#subLines + 1] = "|cFF7EC8FF»|r " .. loc.hudLine
                else
                    subLines[#subLines + 1] = "|cFFFFD666» " .. loc.hudLine .. "|r"
                end
            end
        end
        if #lines == 0 then
            lines[1] = WF.L("Follow active waypoint", "Sigue el marcador activo")
        end
        missionDetail:SetText(WF.Theme.TintInline(table.concat(lines, "\n")))
        if #subLines > 0 then
            missionSummary:SetText(WF.Theme.TintInline(table.concat(subLines, "\n")))
            summaryDiv:Show()
            missionSummary:Show()
        else
            missionSummary:SetText("")
            summaryDiv:Hide()
            missionSummary:Hide()
        end

        -- Multi-quest area section with elegant 1px gradient divider & spacing per quest
        local coExtraH = 0
        if (not (N and N.manualTarget)) and R.coLocated and #R.coLocated > 0 and cur.kind ~= "done" then
            local anchorTo = missionSummary:IsShown() and missionSummary or missionDetail
            coHeaderDiv:ClearAllPoints()
            coHeaderDiv:SetPoint("TOPLEFT", anchorTo, "BOTTOMLEFT", 0, -7)
            coHeaderDiv:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
            coHeaderDiv:Show()

            coHeaderLbl:SetText(WF.L("ALSO IN THIS AREA", "TAMBIÉN EN ESTA ZONA"))
            coHeaderLbl:Show()
            coExtraH = coExtraH + 7 + 1 + 5 + math.max(12, coHeaderLbl:GetStringHeight() or 12)

            local prevAnchor = coHeaderLbl
            local nCo = math.min(#R.coLocated, MAX_COLOCATED)
            for i = 1, MAX_COLOCATED do
                local blk = coBlocks[i]
                if i <= nCo then
                    local co = R.coLocated[i]
                    local progTxt = ""
                    if type(co.objs) == "table" and #co.objs > 0 then
                        local oparts = {}
                        for j = 1, math.min(#co.objs, 2) do
                            local o = co.objs[j]
                            if o and o.text and o.text ~= "" then
                                oparts[#oparts + 1] = o.text
                            end
                        end
                        if #oparts > 0 then
                            progTxt = "\n|cFFAAB8CC• " .. table.concat(oparts, "\n• ") .. "|r"
                        end
                    end
                    if blk.div then
                        blk.div:ClearAllPoints()
                        blk.div:SetPoint("TOPLEFT", prevAnchor, "BOTTOMLEFT", 0, -6)
                        blk.div:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
                        blk.div:Show()
                        blk.txt:ClearAllPoints()
                        blk.txt:SetPoint("TOPLEFT", blk.div, "BOTTOMLEFT", 0, -5)
                        blk.txt:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
                        coExtraH = coExtraH + 12
                    else
                        blk.txt:ClearAllPoints()
                        blk.txt:SetPoint("TOPLEFT", prevAnchor, "BOTTOMLEFT", 0, -4)
                        blk.txt:SetPoint("RIGHT", btnRadar, "LEFT", -8, 0)
                        coExtraH = coExtraH + 4
                    end
                    local titleHex = p.isLight and "|cFF261408" or "|cFFE6ECF5"
                    blk.txt:SetText(WF.Theme.TintInline(titleHex .. (co.title or "") .. "|r" .. progTxt))
                    WF.Theme.ApplyFontShadow(blk.txt, p.isLight)
                    blk.txt:Show()
                    coExtraH = coExtraH + math.max(14, blk.txt:GetStringHeight() or 14)
                    prevAnchor = blk.txt
                else
                    if blk.div then blk.div:Hide() end
                    blk.txt:Hide()
                end
            end
        else
            coHeaderDiv:Hide()
            coHeaderLbl:Hide()
            for i = 1, MAX_COLOCATED do
                if coBlocks[i].div then coBlocks[i].div:Hide() end
                coBlocks[i].txt:Hide()
            end
        end
        frame._coExtraH = coExtraH
    else
        rail:SetColorTexture(p.accent[1], p.accent[2], p.accent[3], 0.8)
        SetBadgeWashColor(p.accent)
        badgeGlyph:SetText("WF")
        badgeGlyph:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
        UpdateBadgeEmblem("service", p.accent, p)
        missionTitle:SetText(WF.L("Pick a zone in Radar (/rp)", "Elige una zona en el Radar (/rp)"))
        missionDetail:SetText(WF.L("Click 'WF' on the right to start.", "Pulsa 'WF' a la derecha para empezar."))
        missionSummary:SetText("")
        summaryDiv:Hide()
        missionSummary:Hide()
        coHeaderDiv:Hide()
        coHeaderLbl:Hide()
        for i = 1, MAX_COLOCATED do
            if coBlocks[i].div then coBlocks[i].div:Hide() end
            coBlocks[i].txt:Hide()
        end
        frame._coExtraH = 0
    end

    UpdateQuestItemButton(cur and cur.questID or nil)

    local tH = math.max(16, missionTitle:GetStringHeight() or 16)
    local dH = math.max(14, missionDetail:GetStringHeight() or 14)
    local sH = missionSummary:IsShown() and (math.max(13, missionSummary:GetStringHeight() or 13) + 12) or 0
    local cH = frame._coExtraH or 0
    frame:SetHeight(math.max(100, math.ceil((p.isLight and 50 or 46) + tH + dH + sH + cH)))

    -- Top floating pill: Manual Focus > Cross-Continent/Long Travel > Repair/Bags Alert > "While you're here"
    nearPill._alert = nil
    nearPill._travelFlight = nil
    local pMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local pCont = WF.Data.GetContinentKey(pMap)
    local tCont = WF.Data.GetContinentKey(mapID)
    local diffCont = (pCont and tCont and pCont ~= tCont)
    local flightSavedSec = nil
    local onTaxi = (UnitOnTaxi and UnitOnTaxi("player")) and true or false
    if (not diffCont) and (not onTaxi) and N and N.distance and N.distance >= 900 and cur and cur.mapID and cur.x and cur.y
        and WF.Services and WF.Services.EvaluateFlightSavings then
        flightSavedSec = WF.Services.EvaluateFlightSavings(N.distance, cur.mapID, cur.x, cur.y)
    end
    local farSameCont = (not diffCont) and (not onTaxi) and (flightSavedSec ~= nil)
    local alert = WF.Services and WF.Services.GetAlert and WF.Services.GetAlert() or nil
    local isDead = UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")

    local pillOp = math.max(0.45, WF.Theme.GetOpacity())
    -- Unified Fixed Golden "Action Needed" Pill (aggregates pending notices into one clean dropdown!)
    -- In Manual mode: stay spotless — only show Manual Focus return OR actions directly for the current quest!
    local pillManual = (WF.db and WF.db.guideMode == "manual")
    local curQId = cur and cur.questID
    local missAlert = WF.Auto and WF.Auto.missingItemAlert
    if missAlert and missAlert.questID and WF.Engine then
        local resolved = (WF.Engine.IsCompleted and WF.Engine.IsCompleted(missAlert.questID))
            or (WF.Engine.IsOnQuest and not WF.Engine.IsOnQuest(missAlert.questID))
            or (WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(missAlert.questID))
        if resolved then
            WF.Auto.missingItemAlert = nil
            missAlert = nil
        end
    end
    local shopList = (WF.Router and WF.Router.GetShoppingList) and WF.Router.GetShoppingList() or nil
    local actions = {}

    local j = WF.Services and WF.Services.journey
    local isAutoTravel = (j and (j.isAuto or j.resumeGuide) and cur and cur.kind == "service") and true or false
    local isCurService = (cur and cur.kind == "service") and true or false

    if N and N.manualTarget and not N.manualTarget.isSpotOverride and not isAutoTravel then
        actions[#actions + 1] = {
            kind   = "manual",
            title  = WF.L("Manual Focus Active", "Foco manual activo"),
            sub    = WF.L("Return to your automatic quest route", "Volver a tu ruta automática de misiones"),
            btnLbl = WF.L("Return", "Volver"),
            accent = p.ok,
        }
    end
    if missAlert and not isDead and (not pillManual or (curQId and missAlert.questID == curQId)) then
        actions[#actions + 1] = {
            kind   = "missing",
            title  = string.format("%s: %s", WF.L("Missing Item", "Falta objeto"), missAlert.itemName or ""),
            sub    = (missAlert.npcName or "NPC") .. (missAlert.questTitle and (" · " .. missAlert.questTitle) or ""),
            btnLbl = WF.L("Go NPC", "Ir NPC"),
            accent = p.warn,
            data   = missAlert,
        }
    end
    local isOrchActive = WF.Orchestrator and WF.Orchestrator.IsEnabled and WF.Orchestrator.IsEnabled()
    if (not isOrchActive) and pillManual then
        if diffCont and not isDead and not onTaxi and not isCurService and not (N and N.manualTarget) then
            local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
            local portHint
            if fac == "Horde" then
                portHint = (tCont == "KAL")
                    and WF.L("Zeppelin -> Kalimdor", "Zepelín -> Kalimdor")
                    or  WF.L("Zeppelin -> Eastern Kingdoms", "Zepelín -> Reinos del Este")
            else
                portHint = (tCont == "KAL")
                    and WF.L("Boat -> Kalimdor", "Barco -> Kalimdor")
                    or  WF.L("Boat -> Eastern Kingdoms", "Barco -> Reinos del Este")
            end
            actions[#actions + 1] = {
                kind   = "travel",
                title  = WF.L("Cross-Continent Travel", "Viaje entre continentes"),
                sub    = portHint,
                btnLbl = WF.L("Travel", "Viajar"),
                accent = p.accent,
                data   = cur,
            }
        elseif farSameCont and not isDead and not onTaxi and not isCurService and not (N and N.manualTarget) then
            local saveTag = ""
            if flightSavedSec and flightSavedSec >= 60 then
                saveTag = string.format(" (-%dm %ds)", math.floor(flightSavedSec / 60), flightSavedSec % 60)
            elseif flightSavedSec and flightSavedSec > 0 then
                saveTag = string.format(" (-%ds)", flightSavedSec)
            end
            actions[#actions + 1] = {
                kind   = "travel",
                title  = string.format("%s (%d yd)", WF.L("Far Zone — Take Flight", "Zona lejana — Tomar vuelo"), math.floor(N.distance + 0.5)),
                sub    = WF.L("Route to nearest Flight Master", "Guiar al Maestro de Vuelo más cercano") .. saveTag,
                btnLbl = WF.L("Flight", "Vuelo"),
                accent = p.accent,
                data   = cur,
            }
        end
        if alert and not isDead then
            actions[#actions + 1] = {
                kind   = "alert",
                title  = alert.text or WF.L("Service Reminder", "Aviso de servicio"),
                sub    = alert.sub or WF.L("Guide to nearest service NPC", "Guiar al NPC de servicio más cercano"),
                btnLbl = alert.btnLbl or WF.L("Go", "Ir"),
                accent = (alert.kind == "flight_discover") and p.ok or p.warn,
                data   = alert,
            }
        end
    end
    if shopList and #shopList > 0 and not isDead then
        for i = 1, #shopList do
            local it = shopList[i]
            if not pillManual or (curQId and it.questID == curQId) then
                local isVendor = (it.sourceKind == "vendor" and it.vendor)
                local upTag = it.upcoming and (" |cFFA6B0C2(" .. WF.L("Later", "Más adelante") .. ")|r") or ""
                local subTxt
                if isVendor then
                    local vLoc = (it.vendor.mapName and it.vendor.mapName ~= "") and (" (" .. it.vendor.mapName .. ")") or ""
                    subTxt = "|cFF45E6C8" .. WF.L("Vendor", "Vendedor") .. ":|r " .. (it.vendor.npcName or "") .. vLoc .. upTag
                else
                    subTxt = "|cFFFFD050" .. WF.L("Auction House / Craft", "Subasta / Profesión") .. "|r" .. upTag .. " · " .. (it.questTitle or "")
                end
                actions[#actions + 1] = {
                    kind   = "shop",
                    title  = string.format("%d/%d %s", it.have or 0, it.need or 1, it.itemName or ""),
                    sub    = subTxt,
                    btnLbl = isVendor and WF.L("Vendor", "Vendedor") or WF.L("AH", "Subasta"),
                    accent = isVendor and p.ok or { 0.96, 0.78, 0.30, 1.0 },
                    data   = it,
                }
            end
        end
    end

    local hsAdvice = nil
    if cur and cur.mapID and cur.x and cur.y and not isDead and not onTaxi and not isCurService
        and WF.Services and WF.Services.EvaluateHearthstoneSavings then
        hsAdvice = WF.Services.EvaluateHearthstoneSavings(cur.mapID, cur.x, cur.y, N and N.distance or 0, flightSavedSec)
    end
    UpdateHearthButton(hsAdvice)
    UpdateTargetSideButton(cur)

    if hsAdvice and not (N and N.manualTarget) then
        local saveLabel = hsAdvice.crossCont
            and WF.L("Skips boat / zeppelin", "Evita barco / zepelín")
            or string.format(WF.L("Saves ~%dm (%d yd)", "Ahorra ~%dm (%d yd)"),
                math.max(1, math.floor(((hsAdvice.savedSec or 60) + 30) / 60)), hsAdvice.savedYd or 0)
        actions[#actions + 1] = {
            kind   = "hearth",
            title  = WF.L("Hearthstone saves time!", "¡Piedra de Hogar recomendada!"),
            sub    = string.format("%s: %s · %s", WF.L("Home", "Hogar"), hsAdvice.bind or "?", saveLabel),
            btnLbl = WF.L("Show", "Ver"),
            accent = p.ok,
            data   = hsAdvice,
        }
    end

    if isOrchActive and not pillManual and not isDead and WF.Orchestrator and WF.Orchestrator.GetWindingDown then
        local wd = WF.Orchestrator.GetWindingDown()
        if wd and wd.target and wd.target.mapID then
            actions[#actions + 1] = {
                kind   = "winddown",
                title  = wd.title or WF.L("Heads up: finishing zone", "Aviso: acabando zona"),
                sub    = wd.sub or (wd.target.name or ""),
                btnLbl = WF.L("Go Early", "Ir antes"),
                accent = { 0.96, 0.78, 0.30, 1.0 },
                data   = wd,
            }
        end
    end

    nearPill._actions = actions
    if GF.UpdateShoppingPopupIfShown then GF.UpdateShoppingPopupIfShown(actions) end

    if #actions > 0 then
        local gold = p.isLight and p.accent or { 0.96, 0.78, 0.30, 1.0 }
        local goldBg = p.isLight
            and { 0.86, 0.74, 0.50, 0.96 }
            or {
                p.bg[1] * 0.70 + gold[1] * 0.16,
                p.bg[2] * 0.70 + gold[2] * 0.16,
                p.bg[3] * 0.70 + gold[3] * 0.16,
                0.95,
            }
        WF.Theme.StyleBox(nearPill, goldBg, gold, pillOp)
        nearText:SetTextColor(p.isLight and p.text[1] or 1.0, p.isLight and p.text[2] or 0.87, p.isLight and p.text[3] or 0.44)
        WF.Theme.ApplyFontShadow(nearText, p.isLight)
        if #actions == 1 and actions[1].kind == "winddown" and actions[1].data and actions[1].data.target then
            nearText:SetText(WF.Theme.TintInline(string.format(
                "|cFFFFDF6B%s|r -> |cFFFFFFFF%s|r",
                WF.L("Next zone", "Siguiente zona"),
                actions[1].data.target.name or ""
            )))
        else
            nearText:SetText(WF.Theme.TintInline(string.format(
                "|cFFFFDF6B%s|r  •  |cFFFFFFFF%d|r",
                WF.L("Action Needed", "Acción necesaria"),
                #actions
            )))
        end
        local wasHidden = not nearPill:IsShown()
        if wasHidden and WF.Theme and WF.Theme.Anim then
            WF.Theme.Anim.Show(nearPill, "fast")
        else
            nearPill:Show()
        end
    else
        nearPill:Hide()
        if GF.HideShoppingPopup then GF.HideShoppingPopup() end
    end

    -- Upcoming queue (capped at MAX_QUEUE = 3 steps!)
    local moreCount = math.max(0, #R.steps - 1)
    local expanded = WF.db and WF.db.guideExpanded == true
    btnExpand:SetActive(expanded)

    if expanded and moreCount > 0 then
        local yOff = 0
        for i = 1, MAX_QUEUE do
            local st = R.steps[i + 1]
            local row = qRows[i]
            if st and st.kind ~= "done" then
                row._step = st
                local col = GetKindVisual(st.kind, p)
                row.bar:SetColorTexture(col[1], col[2], col[3], 0.95)
                row.title:SetText(st.title or "")
                row.coord:SetText((st.x and st.y) and string.format("%.0f,%.0f", st.x, st.y) or "")
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", drawer, "TOPLEFT", 0, -yOff)
                row:SetPoint("TOPRIGHT", drawer, "TOPRIGHT", 0, -yOff)
                row:Show()
                yOff = yOff + 25
            else
                row._step = nil
                row:Hide()
            end
        end
        drawer:SetHeight(math.max(1, yOff))
        drawer:Show()
    else
        drawer:Hide()
    end

    -- Discreet bottom pill: Restore Skipped Quests (always visible when any quest is skipped here, or across zones when no off-guide warning) OR Drop Off-Guide Quests
    local skippedHere = (mapID and R.CountSkippedInMap) and R.CountSkippedInMap(mapID) or 0
    local skippedAll  = (R.CountAllSkipped and R.CountAllSkipped()) or 0
    local isManualMode = (WF.db and WF.db.guideMode == "manual")
    local outside = (not isManualMode) and WF.Auto and WF.Auto.GetOutsideGuideQuests and WF.Auto.GetOutsideGuideQuests() or nil
    offGuideBtn._restoreMapID = nil
    offGuideBtn._restoreAll = nil

    if skippedHere > 0 then
        local op = math.max(0.55, WF.Theme.GetOpacity())
        offGuideBtn._restoreMapID = mapID
        WF.Theme.StyleBox(offGuideBtn, { p.bg[1] * 0.65 + p.accent[1] * 0.16, p.bg[2] * 0.65 + p.accent[2] * 0.16, p.bg[3] * 0.65 + p.accent[3] * 0.16, 0.94 }, p.accent, op)
        offGuideTxt:SetTextColor(p.text[1], p.text[2], p.text[3])
        WF.Theme.ApplyFontShadow(offGuideTxt, p.isLight)
        offGuideTxt:SetText(string.format(
            WF.L("Restore %d skipped %s", "Restaurar %d %s omitidas"),
            skippedHere,
            skippedHere == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
        ))
        offGuideBtn:ClearAllPoints()
        if drawer:IsShown() then
            offGuideBtn:SetPoint("TOPLEFT", drawer, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", drawer, "BOTTOMRIGHT", 0, -4)
        else
            offGuideBtn:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -4)
        end
        offGuideBtn:Show()
    elseif outside and #outside > 0 then
        local op = math.max(0.55, WF.Theme.GetOpacity())
        local offBg = p.isLight and { 0.90, 0.78, 0.74, 0.95 } or { p.bg[1] * 0.65 + 0.16, p.bg[2] * 0.65 + 0.03, p.bg[3] * 0.65 + 0.04, 0.92 }
        WF.Theme.StyleBox(offGuideBtn, offBg, p.danger, op)
        offGuideTxt:SetTextColor(p.isLight and p.danger[1] or 1.0, p.isLight and p.danger[2] or 0.70, p.isLight and p.danger[3] or 0.68)
        WF.Theme.ApplyFontShadow(offGuideTxt, p.isLight)
        offGuideTxt:SetText(string.format(
            WF.L("Drop %d off-guide %s", "Limpiar %d %s fuera de guía"),
            #outside,
            #outside == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
        ))
        offGuideBtn:ClearAllPoints()
        if drawer:IsShown() then
            offGuideBtn:SetPoint("TOPLEFT", drawer, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", drawer, "BOTTOMRIGHT", 0, -4)
        else
            offGuideBtn:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -4)
        end
        offGuideBtn:Show()
    elseif skippedAll > 0 then
        local op = math.max(0.55, WF.Theme.GetOpacity())
        offGuideBtn._restoreAll = true
        WF.Theme.StyleBox(offGuideBtn, { p.bg[1] * 0.65 + p.accent[1] * 0.16, p.bg[2] * 0.65 + p.accent[2] * 0.16, p.bg[3] * 0.65 + p.accent[3] * 0.16, 0.94 }, p.accent, op)
        offGuideTxt:SetTextColor(p.text[1], p.text[2], p.text[3])
        WF.Theme.ApplyFontShadow(offGuideTxt, p.isLight)
        offGuideTxt:SetText(string.format(
            WF.L("Restore %d skipped %s", "Restaurar %d %s omitidas"),
            skippedAll,
            skippedAll == 1 and WF.L("quest", "misión") or WF.L("quests", "misiones")
        ))
        offGuideBtn:ClearAllPoints()
        if drawer:IsShown() then
            offGuideBtn:SetPoint("TOPLEFT", drawer, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", drawer, "BOTTOMRIGHT", 0, -4)
        else
            offGuideBtn:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -4)
            offGuideBtn:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -4)
        end
        offGuideBtn:Show()
    else
        offGuideBtn:Hide()
    end
    if GF.UpdateXpStrip then GF.UpdateXpStrip() end
end

function GF.Toggle()
    if frame:IsShown() then
        frame:Hide()
        if WF.db then WF.db.guideShown = false end
    else
        frame:Show()
        if WF.db then WF.db.guideShown = true end
        GF.Refresh()
    end
end

function GF.ResetPosition()
    frame:ClearAllPoints()
    frame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -36, -210)
    if WF.db then WF.db.guidePos = nil end
end

-- =============================================================================
-- Discreet XP/h & Time-to-Level Micro-Strip docked cleanly under Guide HUD
-- =============================================================================
local xpStartTime = nil
local xpLastCur = 0
local xpLastMax = 0
local xpGained = 0

local xpPill = CreateFrame("Button", nil, frame, "BackdropTemplate")
xpPill:SetHeight(19)
xpPill:RegisterForClicks("RightButtonUp")
xpPill:Hide()

local xpTxt = xpPill:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(xpTxt, 10.5)
xpTxt:SetPoint("LEFT", xpPill, "LEFT", 6, 0)
xpTxt:SetPoint("RIGHT", xpPill, "RIGHT", -6, 0)
xpTxt:SetJustifyH("CENTER")
xpTxt:SetWordWrap(false)

local function FormatCompactNum(n)
    if n >= 1000000 then return string.format("%.1fM", n / 1000000)
    elseif n >= 1000 then return string.format("%.1fk", n / 1000)
    else return tostring(math.floor(n + 0.5)) end
end

local function ResetXpSession()
    xpStartTime = GetTime and GetTime() or 0
    xpLastCur = UnitXP and UnitXP("player") or 0
    xpLastMax = UnitXPMax and UnitXPMax("player") or 1
    xpGained = 0
end

-- Sleek Services Dock Button anchored right beside the XP/h strip (always 1 click away!)
local svcDockBtn = CreateFrame("Button", "RunepathServicesDockButton", frame, "BackdropTemplate")
svcDockBtn:SetSize(64, 19)
svcDockBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
svcDockBtn:Hide()

local svcDockTxt = svcDockBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(svcDockTxt, 9.5)
svcDockTxt:SetPoint("CENTER", 0, 0)
svcDockTxt:SetText(WF.L("Services", "Servicios"))

-- Sleek 3-Mode Segmented Pill (Manual | Zones | Wayfinder) docked directly beside Services!
local modePill = CreateFrame("Frame", "RunepathModePill", frame, "BackdropTemplate")
modePill:SetSize(154, 19)

local modeBtnManual = CreateFrame("Button", nil, modePill, "BackdropTemplate")
modeBtnManual:SetSize(42, 15)
modeBtnManual:SetPoint("LEFT", modePill, "LEFT", 2, 0)
local modeTxtManual = modeBtnManual:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(modeTxtManual, 9.0)
modeTxtManual:SetPoint("CENTER", 0, 0)
modeTxtManual:SetText(WF.L("Man", "Manual"))

local modeBtnAuto = CreateFrame("Button", nil, modePill, "BackdropTemplate")
modeBtnAuto:SetSize(42, 15)
modeBtnAuto:SetPoint("LEFT", modeBtnManual, "RIGHT", 1, 0)
local modeTxtAuto = modeBtnAuto:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(modeTxtAuto, 9.0)
modeTxtAuto:SetPoint("CENTER", 0, 0)
modeTxtAuto:SetText(WF.L("Zones", "Zonas"))

local modeBtnOrch = CreateFrame("Button", nil, modePill, "BackdropTemplate")
modeBtnOrch:SetSize(64, 15)
modeBtnOrch:SetPoint("RIGHT", modePill, "RIGHT", -2, 0)
local modeTxtOrch = modeBtnOrch:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(modeTxtOrch, 8.8)
modeTxtOrch:SetPoint("CENTER", 0, 0)
modeTxtOrch:SetText("Wayfinder")

local function GetActiveModeId()
    if WF.GetGuideMode then return WF.GetGuideMode() end
    if WF.db and WF.db.orchestrator ~= false then return "orch" end
    if WF.db and WF.db.guideMode == "manual" then return "manual" end
    return "zones"
end

local function StyleModePill()
    local p = WF.Theme.Get()
    local op = math.max(p.isLight and 0.90 or 0.55, WF.Theme.GetOpacity() * 0.92)
    local cur = GetActiveModeId()
    local orchOn = (cur == "orch")
    local surf = p.surface or p.header
    local pillBg = p.isLight and { 0.89, 0.82, 0.67, 0.94 } or (orchOn and BlendGold(surf, 0.16) or surf)
    local pillBdr = orchOn and (p.isLight and { 0.56, 0.36, 0.10, 0.95 } or BlendGold(p.border, 0.55)) or p.border
    WF.Theme.StyleBox(modePill, pillBg, pillBdr, op)

    local idleBg  = { p.bg[1], p.bg[2], p.bg[3], 0.0 }
    local idleBdr = { 0, 0, 0, 0 }
    local actBg   = p.isLight and { 0.43, 0.28, 0.13, 0.96 } or { p.accent[1] * 0.28, p.accent[2] * 0.28, p.accent[3] * 0.28, 0.96 }
    local actBdr  = p.isLight and { 0.86, 0.66, 0.28, 1.00 } or p.accent
    local goldBg  = p.isLight and { 0.46, 0.30, 0.13, 0.96 } or { ORCH_GOLD[1] * 0.28, ORCH_GOLD[2] * 0.28, ORCH_GOLD[3] * 0.28, 0.96 }
    local goldBdr = p.isLight and { 0.88, 0.68, 0.28, 1.00 } or ORCH_GOLD
    local idleR, idleG, idleB = p.isLight and 0.26 or p.textDim[1], p.isLight and 0.16 or p.textDim[2], p.isLight and 0.07 or p.textDim[3]

    for _, fs in ipairs({ modeTxtManual, modeTxtAuto, modeTxtOrch }) do
        WF.Theme.ApplyFontShadow(fs, p.isLight)
    end

    if cur == "manual" then
        WF.Theme.StyleBox(modeBtnManual, actBg, actBdr, 0.96)
        modeTxtManual:SetTextColor(p.isLight and 0.99 or p.text[1], p.isLight and 0.90 or p.text[2], p.isLight and 0.66 or p.text[3])
        WF.Theme.ApplyFontShadow(modeTxtManual, false)
    else
        WF.Theme.StyleBox(modeBtnManual, idleBg, idleBdr, 0)
        modeTxtManual:SetTextColor(idleR, idleG, idleB)
    end

    if cur == "zones" then
        WF.Theme.StyleBox(modeBtnAuto, actBg, actBdr, 0.96)
        modeTxtAuto:SetTextColor(p.isLight and 0.99 or p.text[1], p.isLight and 0.90 or p.text[2], p.isLight and 0.66 or p.text[3])
        WF.Theme.ApplyFontShadow(modeTxtAuto, false)
    else
        WF.Theme.StyleBox(modeBtnAuto, idleBg, idleBdr, 0)
        modeTxtAuto:SetTextColor(idleR, idleG, idleB)
    end

    if cur == "orch" then
        WF.Theme.StyleBox(modeBtnOrch, goldBg, goldBdr, 0.96)
        modeTxtOrch:SetTextColor(1.0, 0.92, 0.66)
        WF.Theme.ApplyFontShadow(modeTxtOrch, false)
    else
        WF.Theme.StyleBox(modeBtnOrch, idleBg, idleBdr, 0)
        modeTxtOrch:SetTextColor(idleR, idleG, idleB)
    end
end

local function SetGuideMode(newMode)
    if not WF.db then return end
    if WF.SetGuideMode then
        WF.SetGuideMode(newMode)
    end
    StyleModePill()
end

modeBtnManual:SetScript("OnClick", function() SetGuideMode("manual") end)
modeBtnAuto:SetScript("OnClick",   function() SetGuideMode("zones") end)
modeBtnOrch:SetScript("OnClick",   function() SetGuideMode("orch") end)

local function ShowModeTooltip(anchor)
    local p = WF.Theme.Get()
    local cur = GetActiveModeId()
    GameTooltip:SetOwner(anchor, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Runepath Mode", "Modo de Runepath"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(
        (cur == "manual" and "|cFF44FF88> " or "|cFF8892A0  ")
        .. WF.L("Manual:|r You pick every quest; Runepath optimizes your active log.",
                "Manual:|r Tú eliges las misiones; Runepath optimiza solo tu registro."),
        0.92, 0.93, 0.96, true
    )
    GameTooltip:AddLine(
        (cur == "zones" and "|cFF44FF88> " or "|cFF8892A0  ")
        .. WF.L("Zones:|r You pick the zone; Runepath guides everything inside it.",
                "Zonas:|r Tú eliges el mapa; Runepath hace la ruta completa dentro."),
        0.92, 0.93, 0.96, true
    )
    GameTooltip:AddLine(
        (cur == "orch" and "|cFFFFD86B> " or "|cFF8892A0  ")
        .. WF.L("Wayfinder:|r Full autopilot (always AUTO). Picks zones, jumps when done, uses your continent filter.",
                "Wayfinder:|r Autopiloto total (siempre AUTO). Elige zonas, salta al acabar y respeta tus continentes."),
        0.92, 0.93, 0.96, true
    )
    GameTooltip:Show()
end
modeBtnAuto:SetScript("OnEnter", ShowModeTooltip)
modeBtnManual:SetScript("OnEnter", ShowModeTooltip)
modeBtnOrch:SetScript("OnEnter", ShowModeTooltip)
modeBtnAuto:SetScript("OnLeave", function() StyleModePill(); GameTooltip:Hide() end)
modeBtnManual:SetScript("OnLeave", function() StyleModePill(); GameTooltip:Hide() end)
modeBtnOrch:SetScript("OnLeave", function() StyleModePill(); GameTooltip:Hide() end)

-- Sleek compact Quick-Services & Places Popover Menu (Option A: tabs Services | Places)
local svcMenu = CreateFrame("Frame", "RunepathQuickServicesMenu", frame, "BackdropTemplate")
svcMenu:SetSize(348, 144)
svcMenu:SetFrameStrata("DIALOG")
svcMenu:SetFrameLevel(90)
svcMenu:Hide()

local plUI = { tab = "services", subRows = {}, subCat = nil }

plUI.tabSvc = WF.Theme.CreateButton(svcMenu, 164, 20, WF.L("Services", "Servicios"))
plUI.tabSvc:SetPoint("TOPLEFT", svcMenu, "TOPLEFT", 8, -7)
plUI.tabPlaces = WF.Theme.CreateButton(svcMenu, 164, 20, WF.L("Places", "Lugares"))
plUI.tabPlaces:SetPoint("TOPRIGHT", svcMenu, "TOPRIGHT", -8, -7)

-- Paused compact-bar helper buttons (created once, zero per-frame allocations)
plUI.pausedPlacesBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
plUI.pausedPlacesBtn:SetSize(56, 18)
plUI.pausedPlacesTxt = plUI.pausedPlacesBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(plUI.pausedPlacesTxt, 8.8)
plUI.pausedPlacesTxt:SetPoint("CENTER", 0, 0)
plUI.pausedPlacesTxt:SetText(WF.L("Places", "Lugares"))
plUI.pausedPlacesBtn:Hide()

plUI.pausedCancelBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
plUI.pausedCancelBtn:SetSize(16, 16)
plUI.pausedCancelX1 = plUI.pausedCancelBtn:CreateLine(nil, "OVERLAY")
plUI.pausedCancelX1:SetThickness(1.4)
plUI.pausedCancelX1:SetStartPoint("CENTER", plUI.pausedCancelBtn, -3.5, -3.5)
plUI.pausedCancelX1:SetEndPoint("CENTER", plUI.pausedCancelBtn, 3.5, 3.5)
plUI.pausedCancelX2 = plUI.pausedCancelBtn:CreateLine(nil, "OVERLAY")
plUI.pausedCancelX2:SetThickness(1.4)
plUI.pausedCancelX2:SetStartPoint("CENTER", plUI.pausedCancelBtn, -3.5, 3.5)
plUI.pausedCancelX2:SetEndPoint("CENTER", plUI.pausedCancelBtn, 3.5, -3.5)
plUI.pausedCancelBtn:Hide()
plUI.pausedCancelBtn:SetScript("OnClick", function()
    if WF.Places and WF.Places.CancelTempTravel then
        WF.Places.CancelTempTravel()
    end
end)
plUI.pausedCancelBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Cancel service / destination", "Cancelar servicio / destino"), 1.0, 0.58, 0.52)
    if WF.Places and WF.Places.autoPaused then
        GameTooltip:AddLine(WF.L("Cancels and resumes your guide.", "Cancela y vuelve a tu guía."), 0.85, 0.88, 0.94, true)
    else
        GameTooltip:AddLine(WF.L("Cancels and keeps the guide paused.", "Cancela y mantiene la guía en pausa."), 0.85, 0.88, 0.94, true)
    end
    GameTooltip:Show()
end)
plUI.pausedCancelBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local QUICK_SERVICES = {
    { id = "repair",  en = "Repair",        es = "Reparar" },
    { id = "vendor",  en = "Vendor",        es = "Vendedor" },
    { id = "inn",     en = "Innkeeper",     es = "Posadero" },
    { id = "bank",    en = "Bank",          es = "Banco" },
    { id = "auction", en = "Auction House", es = "Subasta" },
    { id = "flight",  en = "Flight Master", es = "Maestro Vuelo" },
    { id = "class",   en = "Class Trainer", es = "Maestro Clase" },
    { id = "_all",    en = "All Professions...", es = "Profesiones (/rp)" },
}

local quickSvcBtns = {}
for idx, item in ipairs(QUICK_SERVICES) do
    local col = (idx - 1) % 2
    local row = math.floor((idx - 1) / 2)
    local b = WF.Theme.CreateButton(svcMenu, 164, 22, WF.L(item.en, item.es))
    b:SetPoint("TOPLEFT", svcMenu, "TOPLEFT", 8 + col * 168, -32 - row * 26)
    b._svc = item
    b:SetScript("OnClick", function()
        svcMenu:Hide()
        if plUI.subMenu then plUI.subMenu:Hide() end
        if item.id == "_all" then
            if WF.RadarFrame and WF.RadarFrame.OpenTab then
                WF.RadarFrame.OpenTab("services")
            end
        elseif WF.Services then
            WF.Services.Go(item.id, WF.L(item.en, item.es))
        end
    end)
    quickSvcBtns[idx] = b
end

-- Places tab category buttons (2 columns x 3 rows)
local QUICK_PLACES = {
    { id = "dungeons",  en = "Dungeons",   es = "Mazmorras" },
    { id = "raids",     en = "Raids",      es = "Bandas" },
    { id = "capitals",  en = "Capitals",   es = "Capitales" },
    { id = "transport", en = "Transport",  es = "Transporte" },
    { id = "ally",      en = "Go to Ally", es = "Seguir aliado" },
    { id = "recent",    en = "Recent",     es = "Recientes" },
}

plUI.placeBtns = {}
-- Scrollable submenu popover for Dungeons / Raids / Capitals / Transport / Go to Ally / Recent
plUI.subMenu = CreateFrame("Frame", "RunepathPlacesSubMenu", frame, "BackdropTemplate")
plUI.subMenu:SetSize(348, 286)
plUI.subMenu:SetFrameStrata("DIALOG")
plUI.subMenu:SetFrameLevel(94)
plUI.subMenu:Hide()

plUI.subBack = WF.Theme.CreateButton(plUI.subMenu, 48, 18, "<")
plUI.subBack:SetPoint("TOPLEFT", plUI.subMenu, "TOPLEFT", 8, -7)
plUI.subBack:SetScript("OnClick", function()
    plUI.subMenu:Hide()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(svcMenu, "pop") else svcMenu:Show() end
end)

plUI.subTitle = plUI.subMenu:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(plUI.subTitle, 11)
plUI.subTitle:SetPoint("LEFT", plUI.subBack, "RIGHT", 8, 0)
plUI.subTitle:SetJustifyH("LEFT")

plUI.subClose = WF.Theme.CreateCloseButton(plUI.subMenu, 20, function()
    plUI.subMenu:Hide()
    svcMenu:Hide()
end)
plUI.subClose:SetPoint("TOPRIGHT", plUI.subMenu, "TOPRIGHT", -8, -7)

plUI.subEmpty = plUI.subMenu:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(plUI.subEmpty, 10.5)
plUI.subEmpty:SetPoint("CENTER", plUI.subMenu, "CENTER", 0, -10)
plUI.subEmpty:SetWidth(300)
plUI.subEmpty:SetJustifyH("CENTER")
plUI.subEmpty:Hide()

plUI.scroll = CreateFrame("ScrollFrame", "RunepathPlacesScroll", plUI.subMenu)
plUI.scroll:SetPoint("TOPLEFT", plUI.subMenu, "TOPLEFT", 8, -32)
plUI.scroll:SetPoint("BOTTOMRIGHT", plUI.subMenu, "BOTTOMRIGHT", -8, 8)
plUI.scroll:EnableMouseWheel(true)

plUI.content = CreateFrame("Frame", nil, plUI.scroll)
plUI.content:SetSize(330, 10)
plUI.scroll:SetScrollChild(plUI.content)

plUI.scroll:SetScript("OnMouseWheel", function(self, delta)
    local cur = self:GetVerticalScroll() or 0
    local maxS = math.max(0, (plUI.content:GetHeight() or 0) - (self:GetHeight() or 0))
    local nxt = math.max(0, math.min(maxS, cur - delta * 44))
    self:SetVerticalScroll(nxt)
end)

local function GetOrCreateSubRow(i)
    local row = plUI.subRows[i]
    if row then return row end
    row = CreateFrame("Button", nil, plUI.content, "BackdropTemplate")
    row:SetSize(330, 24)
    row:SetPoint("TOPLEFT", plUI.content, "TOPLEFT", 0, -((i - 1) * 26))
    row.left = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(row.left, 10.5)
    row.left:SetPoint("LEFT", row, "LEFT", 8, 0)
    row.left:SetPoint("RIGHT", row, "RIGHT", -86, 0)
    row.left:SetJustifyH("LEFT")
    row.left:SetWordWrap(false)
    row.right = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(row.right, 9.5)
    row.right:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.right:SetJustifyH("RIGHT")
    row.right:SetWordWrap(false)
    row:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
    end)
    row:SetScript("OnLeave", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.surface or p.header, p.border, 0.88)
    end)
    row:SetScript("OnClick", function(self)
        if not self._item then return end
        local it = self._item
        if it.isAlly then
            if it.status then
                WF.Print(it.status == "offline"
                    and WF.L("That ally is offline.", "Ese aliado está desconectado.")
                    or  WF.L("That ally is inside an instance or unavailable.", "Ese aliado está en una mazmorra o no disponible."))
                return
            end
            plUI.subMenu:Hide()
            svcMenu:Hide()
            if WF.Places and WF.Places.FollowAlly then
                WF.Places.FollowAlly(it.unit, it.name)
            end
        elseif WF.Places and WF.Places.GoToPlace then
            plUI.subMenu:Hide()
            svcMenu:Hide()
            WF.Places.GoToPlace(it)
        end
    end)
    plUI.subRows[i] = row
    return row
end

local function OpenPlacesSubMenu(catId, catTitle)
    local P = WF.Places
    if not P then return end
    plUI.subCat = catId
    local p = WF.Theme.Get()
    local orchOn = IsOrchVisualActive()
    local dAccent = orchOn and (p.isLight and { 0.52, 0.30, 0.06, 1.0 } or BlendGold(p.accent, 0.52)) or p.accent
    WF.Theme.StyleBox(plUI.subMenu, orchOn and BlendGold(p.bg, 0.14) or p.bg, dAccent, math.max(0.88, WF.Theme.GetOpacity()))
    WF.Theme.ApplyGlassSheen(plUI.subMenu, dAccent, 0.22)
    plUI.subBack:ApplyTheme()
    plUI.subClose:ApplyTheme()
    plUI.subTitle:SetText(catTitle)
    plUI.subTitle:SetTextColor(dAccent[1], dAccent[2], dAccent[3])

    local items = {}
    if catId == "dungeons" then
        items = P.DUNGEONS
    elseif catId == "raids" then
        items = P.RAIDS
    elseif catId == "capitals" then
        items = P.GetFilteredList(P.CAPITALS)
    elseif catId == "transport" then
        items = P.GetFilteredList(P.TRANSPORTS)
    elseif catId == "recent" then
        items = P.GetRecent()
    elseif catId == "ally" then
        local members = P.GetGroupMembers()
        for i = 1, #members do
            local m = members[i]
            m.isAlly = true
            items[i] = m
        end
    end

    for i = 1, #plUI.subRows do
        plUI.subRows[i]._item = nil
        plUI.subRows[i]:Hide()
    end

    if #items == 0 then
        if catId == "ally" then
            plUI.subEmpty:SetText(WF.L("You are not in a party or raid.", "No estás en grupo ni banda."))
        elseif catId == "recent" then
            plUI.subEmpty:SetText(WF.L("No recent destinations yet.", "Aún no tienes destinos recientes."))
        else
            plUI.subEmpty:SetText(WF.L("No entries available.", "No hay entradas disponibles."))
        end
        plUI.subEmpty:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        plUI.subEmpty:Show()
        plUI.content:SetHeight(10)
        plUI.subMenu:SetHeight(108)
    else
        plUI.subEmpty:Hide()
        for i = 1, #items do
            local it = items[i]
            local row = GetOrCreateSubRow(i)
            row._item = it
            WF.Theme.StyleBox(row, p.surface or p.header, p.border, 0.88)
            if it.isAlly then
                local cHex = "E8ECF5"
                local cc = it.classFile and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[it.classFile]
                if cc and cc.colorStr then cHex = cc.colorStr:sub(3) end
                if it.status then
                    row.left:SetText("|cFF808896" .. (it.name or "?") .. "|r")
                    row.right:SetText(it.status == "offline"
                        and ("|cFF7A8290" .. WF.L("Offline", "Desconectado") .. "|r")
                        or  ("|cFF7A8290" .. WF.L("Instance", "Mazmorra") .. "|r"))
                else
                    row.left:SetText("|cFF" .. cHex .. (it.name or "?") .. "|r")
                    local meta = it.zoneName or ""
                    if it.distYd then
                        meta = (meta ~= "" and (meta .. " · ") or "") .. it.distYd .. "y"
                    end
                    row.right:SetText("|cFFA8B2C2" .. meta .. "|r")
                end
            else
                local name = WF.L(it.en or it.title or "?", it.es or it.title or "?")
                local tag = it.isNew and (" |cFFFFD166" .. WF.L("[New]", "[Nueva]") .. "|r") or ""
                local lvl = it.lvl and ("|cFF8E96A4[" .. it.lvl .. "]|r ") or ""
                row.left:SetText(WF.Theme.TintInline(lvl .. "|cFFFFFFFF" .. name .. "|r" .. tag))
                row.right:SetText(WF.Theme.TintInline("|cFF8E96A4" .. tostring(it.cont or "") .. "|r"))
            end
            row:Show()
        end
        local contentH = #items * 26
        plUI.content:SetHeight(contentH)
        plUI.subMenu:SetHeight(math.min(318, 42 + contentH))
    end

    plUI.scroll:SetVerticalScroll(0)
    plUI.subMenu:ClearAllPoints()
    plUI.subMenu:SetPoint("TOPLEFT", svcMenu, "TOPLEFT", 0, 0)
    svcMenu:Hide()
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(plUI.subMenu, "pop") else plUI.subMenu:Show() end
end

for idx, item in ipairs(QUICK_PLACES) do
    local col = (idx - 1) % 2
    local row = math.floor((idx - 1) / 2)
    local b = WF.Theme.CreateButton(svcMenu, 164, 24, WF.L(item.en, item.es))
    b:SetPoint("TOPLEFT", svcMenu, "TOPLEFT", 8 + col * 168, -34 - row * 30)
    b._placeCat = item
    b:SetScript("OnClick", function()
        OpenPlacesSubMenu(item.id, WF.L(item.en, item.es))
    end)
    b:Hide()
    plUI.placeBtns[idx] = b
end

local function ApplySvcMenuTab()
    local isPlaces = (plUI.tab == "places")
    for _, b in ipairs(quickSvcBtns) do
        if isPlaces then b:Hide() else b:Show() end
    end
    for _, b in ipairs(plUI.placeBtns) do
        if isPlaces then b:Show() else b:Hide() end
    end
    svcMenu:SetHeight(isPlaces and 126 or 144)
end

local function StyleSvcMenuTabBtn(btn, isHover)
    local p = WF.Theme.Get()
    local op = math.max(p.isLight and 0.92 or 0.60, WF.Theme.GetOpacity() * 0.94)
    local orchOn = IsOrchVisualActive()
    local surf = p.surface or p.header
    local dHeader = p.isLight and { 0.89, 0.82, 0.67, 0.94 } or (orchOn and BlendGold(surf, 0.16) or surf)
    local dBorder = orchOn and (p.isLight and { 0.56, 0.36, 0.10, 0.95 } or BlendGold(p.border, 0.55)) or p.border
    local dAccent = orchOn and (p.isLight and { 0.52, 0.30, 0.06, 1.0 } or BlendGold(p.accent, 0.52)) or p.accent
    if btn._active then
        -- Selected top tab: deep dark brown + bright cream-gold (light) / strong inverted accent (dark)
        if p.isLight then
            WF.Theme.StyleBox(btn, { 0.22, 0.13, 0.06, 0.98 }, { 0.88, 0.68, 0.28, 1.00 }, 0.98)
            btn.label:SetTextColor(1.00, 0.94, 0.72)
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(1.00, 0.88, 0.56, 0.58) end
        else
            WF.Theme.StyleBox(btn, { dAccent[1] * 0.30, dAccent[2] * 0.30, dAccent[3] * 0.30, 0.96 }, dAccent, math.max(0.84, op))
            btn.label:SetTextColor(1.00, 0.96, 0.84)
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(math.min(1, dAccent[1] + 0.25), math.min(1, dAccent[2] + 0.25), math.min(1, dAccent[3] + 0.25), 0.54) end
        end
    elseif isHover then
        if p.isLight then
            WF.Theme.StyleBox(btn, { 0.32, 0.20, 0.10, 0.96 }, { 0.80, 0.60, 0.24, 0.96 }, 0.96)
            btn.label:SetTextColor(0.98, 0.90, 0.68)
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(1.00, 0.86, 0.52, 0.36) end
        else
            WF.Theme.StyleBox(btn, { dAccent[1] * 0.20, dAccent[2] * 0.20, dAccent[3] * 0.20, 0.92 }, dAccent, math.max(0.76, op))
            btn.label:SetTextColor(p.text[1], p.text[2], p.text[3])
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(dAccent[1], dAccent[2], dAccent[3], 0.32) end
        end
    else
        -- Unselected top tab: BOTH Services & Places stay dark brown + cream on light themes (clearly separated from grid!)
        if p.isLight then
            WF.Theme.StyleBox(btn, { 0.37, 0.24, 0.13, 0.94 }, { 0.62, 0.44, 0.21, 0.92 }, 0.94)
            btn.label:SetTextColor(0.92, 0.82, 0.62)
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(0.98, 0.86, 0.58, 0.22) end
        else
            WF.Theme.StyleBox(btn, { dHeader[1] * 0.55 + dAccent[1] * 0.14, dHeader[2] * 0.55 + dAccent[2] * 0.14, dHeader[3] * 0.55 + dAccent[3] * 0.14, 0.92 }, dBorder, math.max(0.72, op))
            btn.label:SetTextColor(0.92, 0.86, 0.72)
            WF.Theme.ApplyFontShadow(btn.label, false)
            if btn._sheen then btn._sheen:SetColorTexture(dAccent[1], dAccent[2], dAccent[3], 0.20) end
        end
    end
end

for _, tb in ipairs({ plUI.tabSvc, plUI.tabPlaces }) do
    tb.ApplyTheme = function(self) StyleSvcMenuTabBtn(self, false) end
    tb:SetScript("OnEnter", function(self)
        if not self._active then StyleSvcMenuTabBtn(self, true) end
    end)
    tb:SetScript("OnLeave", function(self)
        StyleSvcMenuTabBtn(self, false)
    end)
end

local function StyleServicesDock()
    local p = WF.Theme.Get()
    local op = math.max(p.isLight and 0.90 or 0.55, WF.Theme.GetOpacity() * 0.92)
    local orchOn = IsOrchVisualActive()
    local surf = p.surface or p.header
    local dHeader = p.isLight and { 0.89, 0.82, 0.67, 0.94 } or (orchOn and BlendGold(surf, 0.16) or surf)
    local dBorder = orchOn and (p.isLight and { 0.56, 0.36, 0.10, 0.95 } or BlendGold(p.border, 0.55)) or p.border
    local dAccent = orchOn and (p.isLight and { 0.52, 0.30, 0.06, 1.0 } or BlendGold(p.accent, 0.52)) or p.accent
    local open = svcMenu:IsShown() or plUI.subMenu:IsShown()
    if open then
        if p.isLight then
            WF.Theme.StyleBox(svcDockBtn, { 0.27, 0.17, 0.08, 0.96 }, { 0.74, 0.53, 0.19, 0.98 }, 0.96)
            svcDockTxt:SetTextColor(0.99, 0.90, 0.66)
            WF.Theme.ApplyFontShadow(svcDockTxt, false)
        else
            WF.Theme.StyleBox(svcDockBtn, { dAccent[1] * 0.24, dAccent[2] * 0.24, dAccent[3] * 0.24, 0.95 }, dAccent, math.max(0.70, op))
            svcDockTxt:SetTextColor(p.text[1], p.text[2], p.text[3])
        end
        svcDockTxt:SetText(WF.L("Services", "Servicios"))
    else
        WF.Theme.StyleBox(svcDockBtn, dHeader, dBorder, op)
        svcDockTxt:SetTextColor(dAccent[1], dAccent[2], dAccent[3])
        WF.Theme.ApplyFontShadow(svcDockTxt, p.isLight)
        svcDockTxt:SetText(WF.L("Services", "Servicios"))
    end
    WF.Theme.StyleBox(svcMenu, orchOn and BlendGold(p.bg, 0.14) or p.bg, dAccent, math.max(0.84, WF.Theme.GetOpacity()))
    WF.Theme.ApplyGlassSheen(svcMenu, dAccent, orchOn and 0.28 or 0.22)
    plUI.tabSvc:SetActive(plUI.tab == "services", dAccent)
    plUI.tabPlaces:SetActive(plUI.tab == "places", dAccent)
    for _, b in ipairs(quickSvcBtns) do
        local isAll = b._svc and b._svc.id == "_all"
        b:SetActive(isAll, dAccent)
    end
    for _, b in ipairs(plUI.placeBtns) do
        local isAlly = b._placeCat and b._placeCat.id == "ally"
        b:SetActive(isAlly, dAccent)
    end
    if plUI.subMenu and plUI.subMenu:IsShown() then
        WF.Theme.StyleBox(plUI.subMenu, orchOn and BlendGold(p.bg, 0.14) or p.bg, dAccent, math.max(0.88, WF.Theme.GetOpacity()))
        WF.Theme.ApplyGlassSheen(plUI.subMenu, dAccent, 0.22)
        if plUI.subBack and plUI.subBack.ApplyTheme then plUI.subBack:ApplyTheme() end
        if plUI.subClose and plUI.subClose.ApplyTheme then plUI.subClose:ApplyTheme() end
        if plUI.subTitle then plUI.subTitle:SetTextColor(dAccent[1], dAccent[2], dAccent[3]) end
        if plUI.subEmpty then plUI.subEmpty:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3]) end
        for i = 1, #plUI.subRows do
            local r = plUI.subRows[i]
            if r and r:IsShown() then
                WF.Theme.StyleBox(r, p.surface or p.header, p.border, 0.88)
            end
        end
    end
    ApplySvcMenuTab()
end

plUI.tabSvc:SetScript("OnClick", function()
    plUI.tab = "services"
    StyleServicesDock()
end)
plUI.tabPlaces:SetScript("OnClick", function()
    plUI.tab = "places"
    StyleServicesDock()
end)

plUI.pausedPlacesBtn:SetScript("OnClick", function(self)
    if plUI.subMenu:IsShown() then
        plUI.subMenu:Hide()
        svcMenu:Hide()
    elseif svcMenu:IsShown() then
        svcMenu:Hide()
    else
        plUI.tab = "places"
        svcMenu:ClearAllPoints()
        svcMenu:SetPoint("TOPRIGHT", self, "BOTTOMRIGHT", 0, -4)
        StyleServicesDock()
        if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(svcMenu, "pop") else svcMenu:Show() end
    end
end)
plUI.pausedPlacesBtn:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
    plUI.pausedPlacesTxt:SetTextColor(p.text[1], p.text[2], p.text[3])
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Services & Places", "Servicios y Lugares"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Works even while the guide is paused (Dungeons, Raids, Capitals, Transport, Go to Ally).",
                             "Funciona incluso en pausa (Mazmorras, Bandas, Capitales, Transporte, Seguir aliado)."), 0.90, 0.92, 0.96, true)
    GameTooltip:Show()
end)
plUI.pausedPlacesBtn:SetScript("OnLeave", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.header, p.border, 0.90)
    plUI.pausedPlacesTxt:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:Hide()
end)

function GF.AttachPausedPlacesDock(pauseBtn, zMeta, tempActive)
    local p = WF.Theme.Get()
    plUI.pausedPlacesBtn:ClearAllPoints()
    if tempActive then
        plUI.pausedCancelBtn:ClearAllPoints()
        plUI.pausedCancelBtn:SetSize(18, 18)
        plUI.pausedCancelBtn:SetPoint("RIGHT", pauseBtn, "LEFT", -4, 0)
        WF.Theme.StyleBox(plUI.pausedCancelBtn, p.surface or p.header or p.card, p.border, 0.92)
        local xCol = p.isLight and (p.danger or { 0.65, 0.20, 0.18 }) or (p.textDim or { 0.85, 0.85, 0.88 })
        plUI.pausedCancelX1:SetColorTexture(xCol[1], xCol[2], xCol[3], 0.95)
        plUI.pausedCancelX2:SetColorTexture(xCol[1], xCol[2], xCol[3], 0.95)
        plUI.pausedCancelBtn:Show()
        plUI.pausedPlacesBtn:SetPoint("RIGHT", plUI.pausedCancelBtn, "LEFT", -4, 0)
    else
        plUI.pausedCancelBtn:Hide()
        plUI.pausedPlacesBtn:SetPoint("RIGHT", pauseBtn, "LEFT", -4, 0)
    end
    WF.Theme.StyleBox(plUI.pausedPlacesBtn, p.surface or p.header, p.border, 0.90)
    plUI.pausedPlacesTxt:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    plUI.pausedPlacesBtn:Show()
    zMeta:SetPoint("RIGHT", plUI.pausedPlacesBtn, "LEFT", -6, 0)
end

function GF.HidePausedPlacesDock()
    plUI.pausedPlacesBtn:Hide()
    plUI.pausedCancelBtn:Hide()
    if plUI.subMenu then plUI.subMenu:Hide() end
end

svcDockBtn:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
        svcMenu:Hide()
        if plUI.subMenu then plUI.subMenu:Hide() end
        if WF.RadarFrame and WF.RadarFrame.OpenTab then
            WF.RadarFrame.OpenTab("services")
        end
    else
        if svcMenu:IsShown() or (plUI.subMenu and plUI.subMenu:IsShown()) then
            svcMenu:Hide()
            if plUI.subMenu then plUI.subMenu:Hide() end
        else
            svcMenu:ClearAllPoints()
            svcMenu:SetPoint("TOPRIGHT", svcDockBtn, "BOTTOMRIGHT", 0, -4)
            if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(svcMenu, "pop") else svcMenu:Show() end
        end
    end
    StyleServicesDock()
end)
svcDockBtn:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.95)
    svcDockTxt:SetTextColor(p.text[1], p.text[2], p.text[3])
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Services & Places", "Servicios y Lugares"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(WF.L("Left-click: Quick Services & Places (Dungeons, Raids, Capitals, Transport, Go to Ally)",
                             "Clic izq: Servicios y Lugares (Mazmorras, Bandas, Capitales, Transporte, Seguir aliado)"), 0.90, 0.92, 0.96, true)
    GameTooltip:AddLine(WF.L("Right-click: Open full Services tab in /rp",
                             "Clic der: Abrir pestaña completa de Servicios en /rp"), 0.68, 0.72, 0.78, true)
    GameTooltip:Show()
end)
svcDockBtn:SetScript("OnLeave", function()
    StyleServicesDock()
    GameTooltip:Hide()
end)

function GF.HideBottomStrips()
    xpPill:Hide()
    modePill:Hide()
    svcDockBtn:Hide()
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then WF.ZoneDungeonPill.Refresh() end
end

function GF.UpdateXpStrip()
    if (WF.db and WF.db.routePaused) or (WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep()) then
        GF.HideBottomStrips()
        return
    end
    local anchor = offGuideBtn:IsShown() and offGuideBtn or (drawer:IsShown() and drawer or frame)
    svcDockBtn:ClearAllPoints()
    svcDockBtn:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -3)
    svcDockBtn:Show()
    StyleServicesDock()

    modePill:ClearAllPoints()
    modePill:SetPoint("RIGHT", svcDockBtn, "LEFT", -4, 0)
    modePill:Show()
    StyleModePill()

    local lvl = UnitLevel and UnitLevel("player") or 1
    local maxLvl = (GetMaxPlayerLevel and GetMaxPlayerLevel()) or 60
    local cur = UnitXP and UnitXP("player") or 0
    local maxXP = UnitXPMax and UnitXPMax("player") or 0
    if lvl >= maxLvl or maxXP <= 0 then
        xpPill:Hide()
        if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then WF.ZoneDungeonPill.Refresh() end
        return
    end

    local p = WF.Theme.Get()
    local op = math.max(p.isLight and 0.90 or 0.45, WF.Theme.GetOpacity() * 0.90)
    local orchOn = IsOrchVisualActive()
    local surf = p.surface or p.header
    local xpBg = p.isLight and { 0.89, 0.82, 0.67, 0.94 } or (orchOn and BlendGold(surf, 0.16) or surf)
    local xpBdr = orchOn and (p.isLight and { 0.56, 0.36, 0.10, 0.95 } or BlendGold(p.border, 0.55)) or p.border
    WF.Theme.StyleBox(xpPill, xpBg, xpBdr, op)
    xpTxt:SetTextColor(
        p.isLight and 0.22 or (orchOn and 0.94 or p.textDim[1]),
        p.isLight and 0.13 or (orchOn and 0.85 or p.textDim[2]),
        p.isLight and 0.06 or (orchOn and 0.64 or p.textDim[3])
    )
    WF.Theme.ApplyFontShadow(xpTxt, p.isLight)

    local pct = math.floor((cur / maxXP) * 100 + 0.5)
    local now = GetTime and GetTime() or 0
    local elapsed = xpStartTime and (now - xpStartTime) or 0
    if xpGained > 0 and elapsed >= 5 then
        local xph = (xpGained / elapsed) * 3600
        local rem = math.max(0, maxXP - cur)
        local mins = xph > 0 and math.max(1, math.floor((rem / xph) * 60 + 0.5)) or 0
        local etaStr = (mins >= 60)
            and string.format("~%dh%dm", math.floor(mins / 60), mins % 60)
            or  string.format("~%dm", mins)
        xpTxt:SetText(string.format("XP %d%% • %s/h • %s", pct, FormatCompactNum(xph), etaStr))
    else
        xpTxt:SetText(string.format("XP %d%% • %s/%s • Lv%d", pct, FormatCompactNum(cur), FormatCompactNum(maxXP), lvl))
    end

    xpPill:ClearAllPoints()
    xpPill:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -3)
    xpPill:SetPoint("RIGHT", modePill, "LEFT", -4, 0)
    xpPill:Show()
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then WF.ZoneDungeonPill.Refresh() end
end

xpPill:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
        ResetXpSession()
        GF.UpdateXpStrip()
        WF.Print(WF.L("XP/h session timer reset.", "Contador de XP/h reiniciado."))
    end
end)
xpPill:SetScript("OnEnter", function(self)
    local p = WF.Theme.Get()
    local cur = UnitXP and UnitXP("player") or 0
    local maxXP = UnitXPMax and UnitXPMax("player") or 1
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(WF.L("Runepath XP/h Tracker", "Rastreador de XP/h de Runepath"), p.accent[1], p.accent[2], p.accent[3])
    GameTooltip:AddLine(string.format(WF.L("Remaining XP: %d", "XP restante: %d"), math.max(0, maxXP - cur)), 0.90, 0.92, 0.96)
    GameTooltip:AddLine(WF.L("Right-click: Reset XP session", "Clic der: Reiniciar sesión de XP"), 0.68, 0.72, 0.78)
    GameTooltip:Show()
end)
xpPill:SetScript("OnLeave", function() GameTooltip:Hide() end)

local xpWatcher = CreateFrame("Frame")
xpWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
xpWatcher:RegisterEvent("PLAYER_XP_UPDATE")
xpWatcher:RegisterEvent("PLAYER_LEVEL_UP")
xpWatcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        if not xpStartTime then ResetXpSession() end
        C_Timer.After(0.4, GF.UpdateXpStrip)
    elseif event == "PLAYER_XP_UPDATE" or event == "PLAYER_LEVEL_UP" then
        local cur = UnitXP and UnitXP("player") or 0
        local maxXP = UnitXPMax and UnitXPMax("player") or 1
        if not xpStartTime then
            ResetXpSession()
        else
            local diff = cur - xpLastCur
            if diff < 0 and xpLastMax > 0 then
                diff = (xpLastMax - xpLastCur) + cur
            end
            if diff > 0 then
                xpGained = xpGained + diff
            end
            xpLastCur = cur
            xpLastMax = maxXP
        end
        GF.UpdateXpStrip()
    end
end)

WF.On("OPTIONS_CHANGED", function() GF.UpdateXpStrip() end)
WF.On("THEME_CHANGED",   function() GF.UpdateXpStrip() end)

WF.On("DB_READY", function()
    if WF.db and WF.db.guidePos then
        local gp = WF.db.guidePos
        frame:ClearAllPoints()
        frame:SetPoint(gp.pt or "TOPRIGHT", UIParent, gp.relPt or "TOPRIGHT", gp.x or -36, gp.y or -210)
        if gp.pt ~= "TOPRIGHT" or gp.relPt ~= "TOPRIGHT" then
            LockAnchorTopRight(true)
        end
    end
    if WF.db and WF.db.guideShown == false then
        frame:Hide()
    else
        frame:Show()
    end
    GF.ApplyTheme()
    GF.Refresh()
end)

function GF.HideModePopups()
    if zoneSuggestFrame and zoneSuggestFrame:IsShown() then zoneSuggestFrame:Hide() end
    if celebFrame and celebFrame:IsShown() then celebFrame:Hide() end
end

WF.On("THEME_CHANGED", function()
    GF.ApplyTheme()
    GF.Refresh()
end)

-- =============================================================================
-- Epic Zone Completion Celebration Banner
-- =============================================================================
local celebFrame = CreateFrame("Frame", "RunepathCelebrationBanner", UIParent, "BackdropTemplate")
celebFrame:SetSize(392, 118)
celebFrame:SetPoint("TOP", UIParent, "TOP", 0, -140)
celebFrame:SetFrameStrata("DIALOG")
celebFrame:Hide()

local celebArt = celebFrame:CreateTexture(nil, "BACKGROUND", nil, 1)
celebArt:SetPoint("TOPLEFT", celebFrame, "TOPLEFT", 3, -3)
celebArt:SetPoint("BOTTOMRIGHT", celebFrame, "BOTTOMRIGHT", -3, 3)
celebArt:SetTexCoord(0, 1, 0.2, 0.8)

local celebTop = celebFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(celebTop, 11)
celebTop:SetPoint("TOP", celebFrame, "TOP", 0, -12)
celebTop:SetText(WF.L("ZONE MASTERED", "¡MAPA COMPLETADO!"))

local celebTitle = celebFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(celebTitle, 17)
celebTitle:SetPoint("TOP", celebTop, "BOTTOM", 0, -4)

local celebSub = celebFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(celebSub, 11)
celebSub:SetPoint("TOP", celebTitle, "BOTTOM", 0, -5)
celebSub:SetWidth(340)
celebSub:SetJustifyH("CENTER")

local celebNotes = celebFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(celebNotes, 10)
celebNotes:SetPoint("TOP", celebSub, "BOTTOM", 0, -6)
celebNotes:SetWidth(344)
celebNotes:SetJustifyH("CENTER")
celebNotes:SetWordWrap(true)

local btnNextZone = WF.Theme.CreateButton(celebFrame, 216, 24, WF.L("Pick Next Zone (/rp)", "Elegir Siguiente Mapa (/rp)"))
btnNextZone:SetPoint("BOTTOM", celebFrame, "BOTTOM", -48, 12)
btnNextZone:SetScript("OnClick", function()
    celebFrame:Hide()
    if WF.RadarFrame then WF.RadarFrame.Toggle() end
end)

local btnDismissCeleb = WF.Theme.CreateButton(celebFrame, 86, 24, WF.L("Close", "Cerrar"))
btnDismissCeleb:SetPoint("LEFT", btnNextZone, "RIGHT", 8, 0)
btnDismissCeleb:SetScript("OnClick", function() celebFrame:Hide() end)

local hadWorkOnMap = {}
local celebratedMap = {}

local function CheckZoneCelebration()
    if WF.db and WF.db.guideMode == "manual" then return end
    local R = WF.Router
    local mapID = R and R.activeMapID
    local ev = R and R.zoneEval
    if not (mapID and ev) then return end

    local remaining = (ev.avail or 0) + (ev.active or 0)
    local skippedHere = (R.CountSkippedInMap and R.CountSkippedInMap(mapID)) or 0
    if remaining > 0 then
        hadWorkOnMap[mapID] = true
        celebratedMap[mapID] = nil
    elseif hadWorkOnMap[mapID] and not celebratedMap[mapID] and (ev.done or 0) > 0 and skippedHere == 0 then
        celebratedMap[mapID] = true
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(celebFrame, p.bg, p.accent, 0.96)
        WF.Theme.ApplyArt(celebArt, 0.92)
        celebTop:SetTextColor(p.ok[1], p.ok[2], p.ok[3])
        celebTitle:SetText(WF.Data.GetMapName(mapID))
        celebTitle:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
        celebSub:SetText(string.format(
            WF.L("All available quests completed (%d/%d). Ready for your next adventure!",
                 "¡Todas las misiones completadas (%d/%d)! Listo para tu siguiente zona."),
            ev.done or 0, ev.total or 0
        ))
        celebSub:SetTextColor(p.text[1], p.text[2], p.text[3])

        -- Smart End-of-Zone Summary: ready turn-ins & pre-farmed items to keep
        local notes = {}
        if WF.Auto and WF.Auto.GetZoneCompletionSummary then
            local readyQ, pfItems = WF.Auto.GetZoneCompletionSummary(mapID)
            if #readyQ > 0 then
                local qList = table.concat(readyQ, ", ", 1, math.min(#readyQ, 2))
                if #readyQ > 2 then qList = qList .. " (+" .. (#readyQ - 2) .. ")" end
                notes[#notes + 1] = "|cFF44FF66" .. WF.L("Ready to turn in: ", "Listas para entregar: ") .. qList .. "|r"
            end
            if #pfItems > 0 then
                local parts = {}
                for k = 1, math.min(#pfItems, 3) do
                    parts[#parts + 1] = string.format("%dx %s", pfItems[k].have, pfItems[k].name)
                end
                if #pfItems > 3 then parts[#parts + 1] = "(+" .. (#pfItems - 3) .. ")" end
                notes[#notes + 1] = "|cFFFFD040" .. WF.L("Keep pre-farmed items: ", "Guarda ítems pre-farmeados: ") .. table.concat(parts, ", ") .. "|r"
            end
        end
        if #notes > 0 then
            celebNotes:SetText(WF.Theme.TintInline(table.concat(notes, "\n")))
            celebNotes:Show()
            celebFrame:SetHeight(124 + (#notes * 20))
        else
            celebNotes:SetText("")
            celebNotes:Hide()
            celebFrame:SetHeight(118)
        end

        btnNextZone:SetActive(true, p.accent)
        btnDismissCeleb:ApplyTheme()
        celebFrame:Show()
        if PlaySound and SOUNDKIT and SOUNDKIT.UI_EPICLOOT_TOAST then
            pcall(PlaySound, SOUNDKIT.UI_EPICLOOT_TOAST)
        elseif PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE then
            pcall(PlaySound, SOUNDKIT.IG_QUEST_LIST_COMPLETE)
        end
    end
end

-- =============================================================================
-- Themed Capital / Empty-Zone Recommender Popup (once per session, zero spam)
-- =============================================================================
local zoneSuggestFrame = CreateFrame("Frame", "RunepathZoneSuggestPopup", UIParent, "BackdropTemplate")
zoneSuggestFrame:SetSize(356, 224)
zoneSuggestFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 70)
zoneSuggestFrame:SetFrameStrata("DIALOG")
zoneSuggestFrame:SetFrameLevel(95)
zoneSuggestFrame:SetMovable(true)
zoneSuggestFrame:EnableMouse(true)
zoneSuggestFrame:RegisterForDrag("LeftButton")
zoneSuggestFrame:SetScript("OnDragStart", zoneSuggestFrame.StartMoving)
zoneSuggestFrame:SetScript("OnDragStop", zoneSuggestFrame.StopMovingOrSizing)
zoneSuggestFrame:Hide()

local zsArt = zoneSuggestFrame:CreateTexture(nil, "BACKGROUND", nil, 1)
zsArt:SetPoint("TOPLEFT", zoneSuggestFrame, "TOPLEFT", 3, -3)
zsArt:SetPoint("BOTTOMRIGHT", zoneSuggestFrame, "BOTTOMRIGHT", -3, 3)
zsArt:SetTexCoord(0, 1, 0.15, 0.85)

local zsTop = zoneSuggestFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(zsTop, 10)
zsTop:SetPoint("TOP", zoneSuggestFrame, "TOP", 0, -12)

local zsTitle = zoneSuggestFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(zsTitle, 15)
zsTitle:SetPoint("TOP", zsTop, "BOTTOM", 0, -3)
zsTitle:SetText(WF.L("Where to next?", "¿A qué zona vamos?"))

local zsSub = zoneSuggestFrame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(zsSub, 10.5)
zsSub:SetPoint("TOP", zsTitle, "BOTTOM", 0, -4)
zsSub:SetWidth(328)
zsSub:SetJustifyH("CENTER")
zsSub:SetWordWrap(true)

local zsRows = {}
for i = 1, 3 do
    local b = CreateFrame("Button", nil, zoneSuggestFrame, "BackdropTemplate")
    b:SetSize(328, 30)
    b:SetPoint("TOP", zoneSuggestFrame, "TOP", 0, -68 - (i - 1) * 35)
    local nameLbl = b:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(nameLbl, 11.5)
    nameLbl:SetPoint("LEFT", b, "LEFT", 10, 0)
    nameLbl:SetJustifyH("LEFT")
    local metaLbl = b:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(metaLbl, 10)
    metaLbl:SetPoint("RIGHT", b, "RIGHT", -10, 0)
    metaLbl:SetJustifyH("RIGHT")
    b.nameLbl = nameLbl
    b.metaLbl = metaLbl
    b:SetScript("OnClick", function(self)
        zoneSuggestFrame:Hide()
        if self._mapID and WF.Router and WF.Router.SetActiveZone then
            WF.Router.SetActiveZone(self._mapID)
        end
    end)
    b:SetScript("OnEnter", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.cardHover, p.accent, 0.96)
    end)
    b:SetScript("OnLeave", function(self)
        local p = WF.Theme.Get()
        WF.Theme.StyleBox(self, p.surface or p.header, p.border, 0.90)
    end)
    b:Hide()
    zsRows[i] = b
end

local zsBtnManual = WF.Theme.CreateButton(zoneSuggestFrame, 158, 24, WF.L("Switch to Manual", "Cambiar a Manual"))
zsBtnManual:SetPoint("BOTTOMLEFT", zoneSuggestFrame, "BOTTOMLEFT", 14, 12)
zsBtnManual:SetScript("OnClick", function()
    zoneSuggestFrame:Hide()
    SetGuideMode("manual")
end)

local zsBtnLater = WF.Theme.CreateButton(zoneSuggestFrame, 158, 24, WF.L("Not Now", "Ahora no"))
zsBtnLater:SetPoint("BOTTOMRIGHT", zoneSuggestFrame, "BOTTOMRIGHT", -14, 12)
zsBtnLater:SetScript("OnClick", function()
    zoneSuggestFrame:Hide()
end)

local zoneSuggestShownThisSession = false
local function StyleZoneSuggestPopup()
    if not zoneSuggestFrame:IsShown() then return end
    local p = WF.Theme.Get()
    local op = math.max(0.86, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(zoneSuggestFrame, p.bg, p.accent, op)
    WF.Theme.ApplyArt(zsArt, op * 0.95)
    WF.Theme.ApplyGlassSheen(zoneSuggestFrame, p.accent, 0.22)
    zsTop:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    zsTitle:SetTextColor(p.text[1], p.text[2], p.text[3])
    zsSub:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    for i = 1, 3 do
        local b = zsRows[i]
        WF.Theme.StyleBox(b, p.surface or p.header, p.border, 0.90)
        b.nameLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    end
    zsBtnManual:ApplyTheme()
    zsBtnLater:ApplyTheme()
end

local function MaybeShowCapitalSuggest()
    if zoneSuggestShownThisSession then return end
    if not (WF.ZoneIndex and WF.ZoneIndex.ready) then return end
    if InCombatLockdown and InCombatLockdown() then return end
    if WF.db and WF.db.guideMode == "manual" then return end
    if WF.WelcomeFrame and WF.WelcomeFrame.IsShown and WF.WelcomeFrame.IsShown() then return end
    local R = WF.Router
    local s1 = R and R.steps and R.steps[1]
    if not (s1 and s1.kind == "done" and s1.isCapitalEmpty) then return end
    if not (WF.Engine and WF.Engine.GetRecommendedZones) then return end

    local recs, totalActive = WF.Engine.GetRecommendedZones(3)
    if not recs or #recs == 0 then return end

    zoneSuggestShownThisSession = true
    local curName = WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(s1.mapID) or WF.L("Capital City", "Capital")
    zsTop:SetText(string.upper(tostring(curName)))
    if (s1.otherActive or totalActive or 0) > 0 then
        zsSub:SetText(string.format(
            WF.L("No active quests here, but you have %d quests in other zones. Pick a zone to guide:",
                 "No tienes misiones aquí, pero llevas %d en otras zonas. Elige zona para guiar:"),
            s1.otherActive or totalActive
        ))
    else
        zsSub:SetText(WF.L("No active quests here. Pick a recommended zone for your level:",
                           "No tienes misiones aquí. Elige una zona recomendada para tu nivel:"))
    end

    local p = WF.Theme.Get()
    local shown = 0
    for i = 1, 3 do
        local rec = recs[i]
        local b = zsRows[i]
        if rec then
            shown = shown + 1
            b._mapID = rec.mapID
            local lvlTag = (rec.minLvl and rec.maxLvl) and string.format(" [%d-%d]", rec.minLvl, rec.maxLvl) or ""
            b.nameLbl:SetText((rec.name or "?") .. "|cFF8A94A6" .. lvlTag .. "|r")
            local metaParts = {}
            if rec.active and rec.active > 0 then
                metaParts[#metaParts + 1] = string.format("|cFF44EE88%d %s|r", rec.active, WF.L("act", "act"))
            end
            if rec.avail and rec.avail > 0 then
                metaParts[#metaParts + 1] = string.format("|cFFE0B450%d %s|r", rec.avail, WF.L("left", "disp."))
            end
            b.metaLbl:SetText(WF.Theme.TintInline(table.concat(metaParts, " · ")))
            b:Show()
        else
            b._mapID = nil
            b:Hide()
        end
    end

    zoneSuggestFrame:SetHeight(114 + shown * 35)
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(zoneSuggestFrame, "pop") else zoneSuggestFrame:Show() end
    StyleZoneSuggestPopup()
    if p then return end
end

-- =============================================================================
-- Themed Quest Shopping List Card (Vendor / Auction House with 1-click Go!)
-- =============================================================================
local shopPopup = CreateFrame("Frame", "RunepathShoppingPopup", frame, "BackdropTemplate")
shopPopup:SetSize(368, 120)
shopPopup:SetFrameStrata("DIALOG")
shopPopup:SetFrameLevel(92)
shopPopup:SetMovable(true)
shopPopup:EnableMouse(true)
shopPopup:RegisterForDrag("LeftButton")
shopPopup:SetScript("OnDragStart", shopPopup.StartMoving)
shopPopup:SetScript("OnDragStop", shopPopup.StopMovingOrSizing)
shopPopup:Hide()

local shopArt = shopPopup:CreateTexture(nil, "BACKGROUND", nil, 1)
shopArt:SetPoint("TOPLEFT", shopPopup, "TOPLEFT", 3, -3)
shopArt:SetPoint("BOTTOMRIGHT", shopPopup, "BOTTOMRIGHT", -3, 3)
shopArt:SetTexCoord(0, 1, 0.15, 0.85)

local shopHeader = shopPopup:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(shopHeader, 12)
shopHeader:SetPoint("TOPLEFT", shopPopup, "TOPLEFT", 12, -10)
shopHeader:SetText(WF.L("Action Needed", "Acción necesaria"))

local shopClose = WF.Theme.CreateCloseButton(shopPopup, 20, function() shopPopup:Hide() end)
shopClose:SetPoint("TOPRIGHT", shopPopup, "TOPRIGHT", -8, -7)

local MAX_SHOP_ROWS = 7
local shopRows = {}
for i = 1, MAX_SHOP_ROWS do
    local row = CreateFrame("Frame", nil, shopPopup, "BackdropTemplate")
    row:SetSize(346, 36)
    row:SetPoint("TOPLEFT", shopPopup, "TOPLEFT", 11, -32 - (i - 1) * 40)

    local lbl = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(lbl, 11)
    lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -4)
    lbl:SetPoint("RIGHT", row, "RIGHT", -102, 0)
    lbl:SetJustifyH("LEFT")
    lbl:SetWordWrap(false)

    local sub = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(sub, 9.5)
    sub:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 8, 4)
    sub:SetPoint("RIGHT", row, "RIGHT", -102, 0)
    sub:SetJustifyH("LEFT")
    sub:SetWordWrap(false)

    local goBtn = WF.Theme.CreateButton(row, 92, 22, WF.L("Go", "Ir"))
    goBtn:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    goBtn:SetScript("OnClick", function()
        local act = row._action
        if not act then return end
        shopPopup:Hide()
        if act.kind == "manual" then
            if WF.Nav and WF.Nav.ClearManualTarget then WF.Nav.ClearManualTarget() end
            WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
            GF.Refresh()
        elseif act.kind == "missing" and act.data then
            if WF.Auto and WF.Auto.GuideToQuestGiver then
                WF.Auto.GuideToQuestGiver(act.data.questID)
            end
        elseif act.kind == "travel" and WF.Services then
            if act.data and WF.Services.GoToPoint then
                -- resumeGuideOnFinish = true: clear the Flight pill cleanly as soon as the flight takes off!
                WF.Services.GoToPoint(act.data, false, true)
            else
                WF.Services.Go("flight", WF.L("Flight Master", "Maestro Vuelo"))
            end
        elseif act.kind == "alert" and act.data and WF.Services then
            if act.data.target and WF.Services.GoToPoint then
                WF.Services.GoToPoint(act.data.target)
            else
                WF.Services.Go(act.data.service, act.data.label)
            end
        elseif act.kind == "hearth" then
            if hsBtn:IsShown() and WF.Theme and WF.Theme.Anim then
                WF.Theme.Anim.FlashSweep(hsBtn, { 0.35, 0.96, 0.62 }, 0.65)
            end
            WF.Print(WF.L("Click the glowing Hearthstone button on the left of your guide!",
                          "¡Pulsa el botón iluminado de la Piedra de Hogar a la izquierda de la guía!"))
        elseif act.kind == "winddown" and act.data and act.data.target and act.data.target.mapID then
            local wd = act.data
            local targetName = wd.target.name or "?"
            local fromMapID = wd.fromMap
            local fromName = wd.fromName or (fromMapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(fromMapID)) or WF.L("this zone", "esta zona")
            local rem = tonumber(wd.rem) or 0
            local inc, kept = {}, {}
            if fromMapID and WF.Auto and WF.Auto.GetIncompleteLocalQuestsForMap then
                inc, kept = WF.Auto.GetIncompleteLocalQuestsForMap(fromMapID)
            end
            local msg
            if #inc > 0 then
                local names = {}
                for qi = 1, math.min(4, #inc) do
                    names[#names + 1] = "• " .. tostring(inc[qi].title)
                end
                if #inc > 4 then
                    names[#names + 1] = string.format(WF.L("... and %d more", "... y %d más"), #inc - 4)
                end
                local keptNote = (#kept > 0)
                    and string.format(WF.L("\n|cFF44FF66(Keeping %d completed quest(s) ready to turn in)|r",
                                           "\n|cFF44FF66(Se conservarán %d lista(s) para entregar)|r"), #kept)
                    or ""
                msg = string.format(
                    WF.L("Switch to |cFFE0B450%s|r now?\n\nThis will abandon %d unfinished quest(s) from %s:\n%s%s",
                         "¿Ir ya a |cFFE0B450%s|r?\n\nSe abandonarán %d misión(es) sin terminar de %s:\n%s%s"),
                    targetName, #inc, fromName, table.concat(names, "\n"), keptNote
                )
            elseif rem == 1 then
                msg = string.format(
                    WF.L("Leave early and switch to |cFFE0B450%s|r?\n\nYou still have 1 quest left in %s.",
                         "¿Salir antes de tiempo e ir a |cFFE0B450%s|r?\n\nAún te queda 1 misión en %s."),
                    targetName, fromName
                )
            else
                msg = string.format(
                    WF.L("Leave early and switch to |cFFE0B450%s|r?\n\nYou still have %d quests left in %s.",
                         "¿Salir antes de tiempo e ir a |cFFE0B450%s|r?\n\nAún te quedan %d misiones en %s."),
                    targetName, rem, fromName
                )
            end
            local dlg = StaticPopup_Show("RUNEPATH_WINDDOWN_CONFIRM", msg)
            if dlg then dlg.data = { mapID = wd.target.mapID, fromMapID = fromMapID } end
        elseif act.kind == "shop" and act.data then
            local it = act.data
            if it.sourceKind == "vendor" and it.vendor then
                local v = it.vendor
                local vStep = {
                    kind    = "service",
                    service = "vendor",
                    title   = WF.L("Buy", "Comprar") .. ": " .. (it.itemName or ""),
                    npcName = v.npcName,
                    mapID   = v.mapID,
                    x       = v.x,
                    y       = v.y,
                    note    = (v.mapName and v.mapName ~= "") and (v.npcName .. " (" .. v.mapName .. ")") or v.npcName,
                }
                if WF.Services and WF.Services.GoToPoint then
                    WF.Services.GoToPoint(vStep)
                elseif WF.Nav and WF.Nav.SetManualTarget then
                    WF.Nav.SetManualTarget(vStep)
                end
                WF.Print(string.format(
                    WF.L("Guiding to vendor |cFFFFFFFF%s|r for |cFFFFD100%s|r.",
                         "Guiando al vendedor |cFFFFFFFF%s|r para |cFFFFD100%s|r."),
                    v.npcName or "Vendor", it.itemName or ""
                ))
            elseif WF.Services and WF.Services.Go then
                WF.Services.Go("auction", WF.L("Auction House", "Subasta"))
            end
        end
    end)

    row.lbl = lbl
    row.sub = sub
    row.goBtn = goBtn
    row:Hide()
    shopRows[i] = row
end

StaticPopupDialogs["RUNEPATH_WINDDOWN_CONFIRM"] = {
    text = "%s",
    button1 = WF.L("Switch & clean", "Ir y limpiar"),
    button2 = WF.L("Stay & finish", "Quedarme"),
    OnAccept = function(_, data)
        if data and data.mapID and WF.Orchestrator and WF.Orchestrator.JumpToZone then
            WF.Orchestrator.JumpToZone(data.mapID, data.fromMapID)
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local function PopulateShoppingPopup(list)
    if not list or #list == 0 then
        shopPopup:Hide()
        return
    end
    local p = WF.Theme.Get()
    local op = math.max(0.86, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(shopPopup, p.bg, p.isLight and p.accent or { 0.96, 0.78, 0.30, 1.0 }, op)
    WF.Theme.ApplyArt(shopArt, op * 0.92)
    WF.Theme.ApplyGlassSheen(shopPopup, p.accent, 0.20)
    shopHeader:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    WF.Theme.ApplyFontShadow(shopHeader, p.isLight)
    if #list == 1 and list[1].kind == "winddown" then
        shopHeader:SetText(WF.L("Next Zone Preview", "Próxima zona"))
    else
        shopHeader:SetText(string.format("%s (%d)", WF.L("Action Needed", "Acción necesaria"), #list))
    end
    shopClose:ApplyTheme()

    local shown = math.min(#list, MAX_SHOP_ROWS)
    for i = 1, MAX_SHOP_ROWS do
        local row = shopRows[i]
        local act = list[i]
        if act then
            row._action = act
            WF.Theme.StyleBox(row, p.surface or p.header, p.border, 0.92)
            row.lbl:SetText(tostring(act.title or ""))
            row.lbl:SetTextColor(p.text[1], p.text[2], p.text[3])
            row.sub:SetText(WF.Theme.TintInline(tostring(act.sub or "")))
            row.sub:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
            WF.Theme.ApplyFontShadow(row.lbl, p.isLight)
            WF.Theme.ApplyFontShadow(row.sub, p.isLight)
            row.goBtn.label:SetText(act.btnLbl or WF.L("Go", "Ir"))
            row.goBtn:SetActive(true, act.accent or p.accent)
            row:Show()
        else
            row._action = nil
            row:Hide()
        end
    end
    shopPopup:SetHeight(40 + shown * 40)
end

function GF.HideShoppingPopup()
    shopPopup:Hide()
end

function GF.UpdateShoppingPopupIfShown(list)
    if shopPopup:IsShown() then
        PopulateShoppingPopup(list)
    end
end

function GF.ToggleShoppingPopup(list)
    if shopPopup:IsShown() then
        shopPopup:Hide()
        return
    end
    if not list or #list == 0 then return end
    shopPopup:ClearAllPoints()
    shopPopup:SetPoint("TOPRIGHT", frame, "TOPLEFT", -8, 0)
    PopulateShoppingPopup(list)
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(shopPopup, "pop") else shopPopup:Show() end
end

function GF.HideModePopups()
    if zoneSuggestFrame and zoneSuggestFrame:IsShown() then zoneSuggestFrame:Hide() end
    if celebFrame and celebFrame:IsShown() then celebFrame:Hide() end
end

WF.On("THEME_CHANGED", function()
    StyleZoneSuggestPopup()
    if svcMenu:IsShown() or plUI.subMenu:IsShown() then StyleServicesDock() end
    if shopPopup:IsShown() and nearPill._actions then
        PopulateShoppingPopup(nearPill._actions)
    end
end)

WF.On("ROUTE_UPDATED", function()
    GF.Refresh()
    CheckZoneCelebration()
    MaybeShowCapitalSuggest()
end)

WF.On("NAV_TARGET_CHANGED", function()
    GF.Refresh()
end)

WF.On("QUEST_PROGRESS_TICK", function()
    GF.Refresh()
    if lastSideStep then UpdateTargetSideButton(lastSideStep) end
end)

WF.On("ORCH_UPDATED", function()
    if lastOrchVisualOn ~= IsOrchVisualActive() then
        GF.ApplyTheme()
        GF.Refresh()
        GF.UpdateXpStrip()
        if svcMenu:IsShown() or plUI.subMenu:IsShown() then StyleServicesDock() end
    end
end)

-- Radiant golden-emerald celebration shimmer whenever the player turns in a quest!
local questAnimEv = CreateFrame("Frame")
questAnimEv:RegisterEvent("QUEST_TURNED_IN")
questAnimEv:SetScript("OnEvent", function()
    if frame:IsShown() and WF.Theme and WF.Theme.Anim then
        WF.Theme.Anim.FlashSweep(frame, { 0.35, 0.96, 0.62 }, 0.55)
    end
end)
