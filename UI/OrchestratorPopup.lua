-- =============================================================================
-- Runepath // OrchestratorToast (Sleek Non-Blocking Autopilot Notice)
-- Replaces the old modal popup: Orchestrator switches zones automatically
-- and displays a refined gold-accented toast banner with a 1-click "Stay here"
-- undo button. Auto-dismisses after 11s (pauses timer on hover).
-- =============================================================================

local _, WF = ...

local OP = {}
WF.OrchestratorPopup = OP

local GOLD = { 0.96, 0.78, 0.30 }

local toast = CreateFrame("Frame", "RunepathOrchestratorPopup", UIParent, "BackdropTemplate")
toast:SetSize(404, 72)
toast:SetPoint("TOP", UIParent, "TOP", 0, -96)
toast:SetFrameStrata("DIALOG")
toast:SetFrameLevel(96)
toast:SetClampedToScreen(true)
toast:EnableMouse(true)
toast:Hide()

local bgArt = toast:CreateTexture(nil, "BACKGROUND", nil, 1)
bgArt:SetPoint("TOPLEFT", toast, "TOPLEFT", 3, -3)
bgArt:SetPoint("BOTTOMRIGHT", toast, "BOTTOMRIGHT", -3, 3)

local crownLine = toast:CreateTexture(nil, "OVERLAY", nil, 3)
crownLine:SetPoint("TOPLEFT", toast, "TOPLEFT", 3, -2)
crownLine:SetPoint("TOPRIGHT", toast, "TOPRIGHT", -3, -2)
crownLine:SetHeight(2)

local eyebrow = toast:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(eyebrow, 9.5)
eyebrow:SetPoint("TOPLEFT", toast, "TOPLEFT", 14, -9)
eyebrow:SetText("ORCHESTRATOR")

local etaBadge = toast:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(etaBadge, 9.5)
etaBadge:SetPoint("LEFT", eyebrow, "RIGHT", 8, 0)

local btnClose = WF.Theme.CreateButton(toast, 18, 18, "x")
btnClose:SetPoint("TOPRIGHT", toast, "TOPRIGHT", -8, -7)
btnClose:SetScript("OnClick", function() toast:Hide() end)

local titleLbl = toast:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(titleLbl, 13)
titleLbl:SetPoint("TOPLEFT", eyebrow, "BOTTOMLEFT", 0, -4)
titleLbl:SetPoint("RIGHT", toast, "RIGHT", -118, 0)
titleLbl:SetJustifyH("LEFT")
titleLbl:SetWordWrap(false)

local reasonLbl = toast:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(reasonLbl, 10)
reasonLbl:SetPoint("TOPLEFT", titleLbl, "BOTTOMLEFT", 0, -3)
reasonLbl:SetPoint("RIGHT", toast, "RIGHT", -118, 0)
reasonLbl:SetJustifyH("LEFT")
reasonLbl:SetWordWrap(false)

local btnStay = WF.Theme.CreateButton(toast, 102, 24, WF.L("Stay Here", "Quedarme aquí"))
btnStay:SetPoint("RIGHT", toast, "RIGHT", -12, -5)
btnStay:SetScript("OnClick", function()
    toast:Hide()
    if WF.Orchestrator and WF.Orchestrator.UndoLastTransition then
        WF.Orchestrator.UndoLastTransition()
    end
end)

local function BlendGold(col, t)
    if not col then return GOLD end
    local inv = 1 - t
    return { col[1] * inv + GOLD[1] * t, col[2] * inv + GOLD[2] * t, col[3] * inv + GOLD[3] * t, col[4] or 1.0 }
end

local function ApplyTheme()
    local p = WF.Theme.Get()
    local op = math.max(0.86, WF.Theme.GetOpacity())
    local acc = BlendGold(p.accent, 0.58)
    WF.Theme.StyleBox(toast, BlendGold(p.bg, 0.14), BlendGold(p.border, 0.65), op)
    WF.Theme.ApplyArt(bgArt, op)
    WF.Theme.ApplyGlassSheen(toast, acc, 0.30)
    crownLine:SetColorTexture(acc[1], acc[2], acc[3], 0.92)
    eyebrow:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    etaBadge:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    titleLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    reasonLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    btnClose:ApplyTheme()
    btnStay:ApplyTheme()
end

local hideAt = 0
local hovered = false
toast:SetScript("OnEnter", function() hovered = true end)
toast:SetScript("OnLeave", function()
    hovered = false
    hideAt = ((GetTime and GetTime()) or 0) + 4.0
end)
toast:SetScript("OnUpdate", function()
    if not hovered and hideAt > 0 and ((GetTime and GetTime()) or 0) >= hideAt then
        hideAt = 0
        toast:Hide()
    end
end)

function OP.Refresh(tr)
    if not tr or not tr.target then
        toast:Hide()
        return
    end
    if WF.db and WF.db.routePaused then
        toast:Hide()
        return
    end
    if WF.WelcomeFrame and WF.WelcomeFrame.IsShown and WF.WelcomeFrame.IsShown() then
        return
    end

    ApplyTheme()
    local t = tr.target
    etaBadge:SetText("•  " .. tostring(t.travelLabel or ""))
    titleLbl:SetText(string.format("%s  »  |cFFFFE066%s|r", tostring(tr.fromName or "?"), tostring(t.name or "?")))
    reasonLbl:SetText(tr.blockSummary or tr.reason or "")

    hideAt = ((GetTime and GetTime()) or 0) + 11.0
    if WF.Theme and WF.Theme.Anim then
        WF.Theme.Anim.Show(toast, "pop")
    else
        toast:Show()
    end
end

function OP.ShowIfPending()
    -- No blocking pending popup in pure autopilot mode
end

function OP.Hide()
    hideAt = 0
    toast:Hide()
end

WF.On("ORCH_TRANSITION", function(tr)
    OP.Refresh(tr)
end)

WF.On("THEME_CHANGED", function()
    if toast:IsShown() then ApplyTheme() end
end)
