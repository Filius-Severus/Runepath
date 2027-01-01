-- =============================================================================
-- Runepath // DungeonPrepTracker (Persistent Dungeon Preparation HUD Card)
-- Replaces GuideFrame's ultra-compact paused strip while preparing a dungeon:
--   * Survives /reload and full game restarts via WF.char.activeDungeonPrep
--   * Recomputes live progress directly from the player's quest log & completed
--   * Shows progress bar, current target, next 2-3 pickups, and chain reminder
--   * Stays active until the player explicitly clicks "Stop tracking"
-- Theme-reactive across all 13 Runepath themes (incl. Grimoire, HUD & Ghost).
-- =============================================================================

local _, WF = ...

local DT = {}
WF.DungeonPrepTracker = DT

local CARD_W = 348
local BTN_W  = 158
local GAP_X  = 8

local card = CreateFrame("Frame", "RunepathDungeonPrepTracker", UIParent, "BackdropTemplate")
card:SetSize(CARD_W, 176)
card:SetFrameStrata("MEDIUM")
card:SetFrameLevel(22)
card:SetClampedToScreen(true)
card:EnableMouse(true)
card:Hide()

-- Glowing left semantic rail (matches GuideFrame language)
local rail = card:CreateTexture(nil, "OVERLAY")
rail:SetWidth(3)
rail:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
rail:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)

-- Header row: dungeon eyebrow + live X/Y counter (anchored so they never collide!)
local countLbl = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(countLbl, 10.5)
countLbl:SetPoint("TOPRIGHT", card, "TOPRIGHT", -11, -9)
countLbl:SetJustifyH("RIGHT")

local eyebrow = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(eyebrow, 10)
eyebrow:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
eyebrow:SetPoint("RIGHT", countLbl, "LEFT", -6, 0)
eyebrow:SetJustifyH("LEFT")
eyebrow:SetWordWrap(false)

-- Dungeon title + thin progress bar
local titleLbl = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(titleLbl, 13.5)
titleLbl:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -23)
titleLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
titleLbl:SetJustifyH("LEFT")
titleLbl:SetWordWrap(false)

local progBg = card:CreateTexture(nil, "ARTWORK")
progBg:SetHeight(4)
progBg:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -43)
progBg:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -43)

local progFill = card:CreateTexture(nil, "OVERLAY")
progFill:SetHeight(4)
progFill:SetPoint("LEFT", progBg, "LEFT", 0, 0)
progFill:SetWidth(1)

-- Active target line (live arrow destination + distance)
local curLbl = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(curLbl, 11.5)
curLbl:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -54)
curLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
curLbl:SetJustifyH("LEFT")
curLbl:SetWordWrap(true)
if curLbl.SetSpacing then curLbl:SetSpacing(2) end

-- Subtle separated quest note / hint block (shown cleanly below active target & objectives)
local noteDiv = card:CreateTexture(nil, "ARTWORK")
noteDiv:SetHeight(1)
noteDiv:SetPoint("TOPLEFT", curLbl, "BOTTOMLEFT", 0, -7)
noteDiv:SetPoint("RIGHT", card, "RIGHT", -12, 0)
noteDiv:Hide()

local noteLbl = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(noteLbl, 10)
noteLbl:SetPoint("TOPLEFT", noteDiv, "BOTTOMLEFT", 0, -6)
noteLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
noteLbl:SetJustifyH("LEFT")
noteLbl:SetJustifyV("TOP")
noteLbl:SetWordWrap(true)
if noteLbl.SetSpacing then noteLbl:SetSpacing(2) end
noteLbl:Hide()

-- Upcoming quest lines
local nextLbl = card:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(nextLbl, 10.5)
nextLbl:SetPoint("TOPLEFT", curLbl, "BOTTOMLEFT", 0, -6)
nextLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
nextLbl:SetJustifyH("LEFT")
nextLbl:SetJustifyV("TOP")
nextLbl:SetWordWrap(true)
if nextLbl.SetSpacing then nextLbl:SetSpacing(2) end

-- Clickable chain reminder banner (hidden when prep.chains == 0)
local chainBtn = CreateFrame("Button", nil, card, "BackdropTemplate")
chainBtn:SetSize(CARD_W - 24, 24)
chainBtn:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 42)
local chainTxt = chainBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(chainTxt, 10)
chainTxt:SetPoint("LEFT", chainBtn, "LEFT", 8, 0)
chainTxt:SetPoint("RIGHT", chainBtn, "RIGHT", -8, 0)
chainTxt:SetJustifyH("LEFT")
chainTxt:SetWordWrap(false)
chainBtn:SetScript("OnEnter", function(self) self:SetAlpha(1.0) end)
chainBtn:SetScript("OnLeave", function(self) self:SetAlpha(0.92) end)
chainBtn:SetAlpha(0.92)
chainBtn:SetScript("OnClick", function()
    local prep = WF.DungeonPrep and WF.DungeonPrep.GetLivePrep and WF.DungeonPrep.GetLivePrep()
    if prep and WF.CompanionPopup and WF.CompanionPopup.ShowDungeonPrep then
        WF.CompanionPopup.ShowDungeonPrep(prep)
    end
end)
chainBtn:Hide()

-- Footer buttons: View List / Go to Entrance  |  Stop Tracking
local function SetBtnText(btn, text)
    if btn.label and btn.label.SetText then
        btn.label:SetText(text or "")
    elseif btn.SetText then
        btn:SetText(text or "")
    end
end

local function SetBtnFont(btn, size)
    if btn.label then WF.Theme.SetFont(btn.label, size) end
end

local btnLeft = WF.Theme.CreateButton(card, BTN_W, 26, "")
btnLeft:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 10)
SetBtnFont(btnLeft, 11)

local btnStop = WF.Theme.CreateButton(card, BTN_W, 26, "")
btnStop:SetPoint("BOTTOMLEFT", btnLeft, "BOTTOMRIGHT", GAP_X, 0)
SetBtnFont(btnStop, 10.5)
SetBtnText(btnStop, WF.L("Stop prep", "Dejar de preparar"))
btnStop:SetScript("OnClick", function()
    if WF.DungeonPrep and WF.DungeonPrep.StopTracking then
        WF.DungeonPrep.StopTracking(false)
    end
end)

local lastDistAt = 0
local lastDistStr = nil
local lastCurBase = nil
local lastTargetRef = nil
local lastTargetSig = nil
local lastPlanPos = nil -- { inst, wx, wy, mapID } to re-optimize only on meaningful move
local hiddenChildren = nil
local guideHideHooked = false

-- =============================================================================
-- 1-Click NPC Finder Button (SecureActionButtonTemplate)
-- Shows below DungeonPrepTracker whenever the active step has an NPC target:
--   * Left-click executes /targetexact <npcName> + native /tm 1 (hardware click,
--     ZERO addon Lua SetRaidTarget calls so Blizzard never blocks it in 16001!).
--   * On PLAYER_TARGET_CHANGED / UPDATE_MOUSEOVER_UNIT, matching exact npcId
--     cleanly highlights the pill green ("Found: <name>").
-- =============================================================================
local targetNpcBtn = CreateFrame("Button", "RunepathTargetNpcButton", UIParent, "SecureActionButtonTemplate,BackdropTemplate")
targetNpcBtn:SetSize(CARD_W, 24)
targetNpcBtn:SetFrameStrata("MEDIUM")
targetNpcBtn:SetFrameLevel(23)
targetNpcBtn:SetClampedToScreen(true)
if targetNpcBtn.RegisterForClicks then targetNpcBtn:RegisterForClicks("AnyUp", "AnyDown") end
targetNpcBtn:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -4)
targetNpcBtn:Hide()

local tnBar = targetNpcBtn:CreateTexture(nil, "OVERLAY")
tnBar:SetWidth(3)
tnBar:SetPoint("TOPLEFT", targetNpcBtn, "TOPLEFT", 1, -1)
tnBar:SetPoint("BOTTOMLEFT", targetNpcBtn, "BOTTOMLEFT", 1, 1)

local tnHint = targetNpcBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(tnHint, 10)
tnHint:SetPoint("RIGHT", targetNpcBtn, "RIGHT", -8, 0)
tnHint:SetJustifyH("RIGHT")

local tnLbl = targetNpcBtn:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(tnLbl, 10.5)
tnLbl:SetPoint("LEFT", targetNpcBtn, "LEFT", 9, 0)
tnLbl:SetPoint("RIGHT", tnHint, "LEFT", -6, 0)
tnLbl:SetJustifyH("LEFT")
tnLbl:SetWordWrap(false)

local activeNpcId = nil
local activeNpcName = nil
local activeNpcState = "idle" -- "idle" | "marked" | "selected"
local pendingNpcUpdate = nil -- deferred safely across InCombatLockdown()
local TryMarkMatchingUnit

local NON_NPC_SERVICES = {
    boat = true, zeppelin = true, ferry = true, elevator = true, portal = true,
}

local function IsValidNpcTarget(mt)
    if not mt or mt.kind == "corpse" or mt.isObject == true then return false end
    if mt.service and NON_NPC_SERVICES[mt.service] then return false end
    if not (type(mt.npcId) == "number" and mt.npcId > 0) then return false end
    local nm = mt.npcName
    if type(nm) ~= "string" or nm == "" then return false end
    if nm:match("^NPC #%d+$") then return false end
    return true
end

local function ResolveLocalizedNpcName(npcId, fallback)
    if npcId and WF.Data and WF.Data.GetLocalizedNPCName then
        local okL, loc = pcall(WF.Data.GetLocalizedNPCName, npcId, fallback)
        if okL and type(loc) == "string" and loc ~= "" then
            return loc
        end
    end
    return fallback
end

local function SanitizeMacroName(nm)
    if type(nm) ~= "string" then return nil end
    local s = nm:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    s = s:gsub("[\r\n%z;%[%]]", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" or #s > 242 then return nil end
    return s
end

local function AnchorTargetNpcBtn()
    targetNpcBtn:ClearAllPoints()
    local b = card.GetBottom and card:GetBottom() or nil
    if b and b < 30 then
        targetNpcBtn:SetPoint("BOTTOMRIGHT", card, "TOPRIGHT", 0, 4)
    else
        targetNpcBtn:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -4)
    end
end

local function GetUnitNpcId(unit)
    if not (UnitGUID and unit) then return nil end
    local ok, guid = pcall(UnitGUID, unit)
    if not ok or type(guid) ~= "string" or (WF.IsSecret and WF.IsSecret(guid)) then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" then
        return tonumber(id)
    end
    return nil
end

local function CanSetRaidMark()
    if IsInRaid and IsInRaid() then
        return (UnitIsGroupLeader and UnitIsGroupLeader("player"))
            or (UnitIsGroupAssistant and UnitIsGroupAssistant("player"))
    end
    return true
end

local function StyleTargetNpcBtn()
    local p = WF.Theme.Get()
    local isLight = (p.isLight == true)
    local readyCol = isLight and { 0.14, 0.52, 0.28 } or { 0.43, 0.90, 0.72 }
    local goldCol  = isLight and p.accent or { 0.96, 0.78, 0.28 }
    local acc = (activeNpcState == "marked" or activeNpcState == "selected") and readyCol or goldCol
    local bg = p.surface or p.header or p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.92 }
    end
    WF.Theme.StyleBox(targetNpcBtn, bg, acc, math.max(0.90, WF.Theme.GetOpacity() * 0.95))
    tnBar:SetColorTexture(acc[1], acc[2], acc[3], 0.95)
    if activeNpcState == "marked" then
        tnLbl:SetText(string.format(WF.L("Found & marked: %s", "Encontrado y marcado: %s"), activeNpcName or "?"))
        tnLbl:SetTextColor(readyCol[1], readyCol[2], readyCol[3])
        tnHint:SetText(WF.L("Star", "Estrella"))
        tnHint:SetTextColor(readyCol[1], readyCol[2], readyCol[3])
    elseif activeNpcState == "selected" then
        tnLbl:SetText(string.format(WF.L("Found: %s", "Encontrado: %s"), activeNpcName or "?"))
        tnLbl:SetTextColor(readyCol[1], readyCol[2], readyCol[3])
        tnHint:SetText(WF.L("Target", "Target"))
        tnHint:SetTextColor(readyCol[1], readyCol[2], readyCol[3])
    else
        tnLbl:SetText(string.format(WF.L("Find NPC: %s", "Buscar NPC: %s"), activeNpcName or "?"))
        tnLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
        tnHint:SetText(WF.L("Click: /tar", "Clic: /tar"))
        tnHint:SetTextColor(acc[1], acc[2], acc[3])
    end
    if WF.Theme.ApplyFontShadow then
        WF.Theme.ApplyFontShadow(tnLbl, isLight)
        WF.Theme.ApplyFontShadow(tnHint, isLight)
    end
end

local function ApplyTargetNpcState(npcId, npcName, show)
    local localized = show and ResolveLocalizedNpcName(npcId, npcName) or nil
    local clean = localized and SanitizeMacroName(localized) or nil
    if not (show and clean) then
        if InCombatLockdown and InCombatLockdown() then
            pendingNpcUpdate = { show = false }
            return
        end
        activeNpcId = nil
        activeNpcName = nil
        activeNpcState = "idle"
        pendingNpcUpdate = nil
        targetNpcBtn:Hide()
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        pendingNpcUpdate = { show = true, npcId = npcId, npcName = clean }
        return
    end
    if activeNpcId ~= npcId or activeNpcName ~= clean then
        activeNpcState = "idle"
    end
    activeNpcId = npcId
    activeNpcName = clean
    pendingNpcUpdate = nil
    if targetNpcBtn.SetAttribute then
        local macro = "/targetexact " .. clean
        -- Use Blizzard's native /tm slash command on hardware click (never Lua SetRaidTarget!)
        if CanSetRaidMark() and #macro <= 240 then
            macro = macro .. "\n/tm [exists,noharm] 1"
        end
        targetNpcBtn:SetAttribute("type", "macro")
        targetNpcBtn:SetAttribute("macrotext", macro)
    end
    AnchorTargetNpcBtn()
    StyleTargetNpcBtn()
    targetNpcBtn:Show()
    -- Immediately check if the NPC is already targeted or hovered!
    TryMarkMatchingUnit("target")
    TryMarkMatchingUnit("mouseover")
end

TryMarkMatchingUnit = function(unit)
    if not (activeNpcId or activeNpcName) or not targetNpcBtn:IsShown() then return end
    if InCombatLockdown and InCombatLockdown() then return end
    if UnitExists then
        local okE, ex = pcall(UnitExists, unit)
        if not okE or (WF.IsSecret and WF.IsSecret(ex)) or not ex then return end
    end
    if UnitIsPlayer then
        local okP, isP = pcall(UnitIsPlayer, unit)
        if not okP or (WF.IsSecret and WF.IsSecret(isP)) or isP then return end
    end
    local matched = false
    local uid = GetUnitNpcId(unit)
    if activeNpcId and uid and uid == activeNpcId then
        matched = true
    elseif not activeNpcId and activeNpcName and UnitName then
        local okN, un = pcall(UnitName, unit)
        if okN and type(un) == "string" and not (WF.IsSecret and WF.IsSecret(un)) and un == activeNpcName then
            matched = true
        end
    end
    if not matched then return end
    local marked = false
    if GetRaidTargetIndex then
        local okM, m = pcall(GetRaidTargetIndex, unit)
        if okM and not (WF.IsSecret and WF.IsSecret(m)) and m == 1 then
            marked = true
        end
    end
    local newState = marked and "marked" or "selected"
    if activeNpcState ~= newState then
        activeNpcState = newState
        StyleTargetNpcBtn()
    end
end

if card.HookScript then
    card:HookScript("OnHide", function()
        ApplyTargetNpcState(nil, nil, false)
    end)
end

local npcEv = CreateFrame("Frame")
npcEv:RegisterEvent("PLAYER_TARGET_CHANGED")
npcEv:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
npcEv:RegisterEvent("PLAYER_REGEN_ENABLED")
npcEv:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_TARGET_CHANGED" then
        TryMarkMatchingUnit("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        TryMarkMatchingUnit("mouseover")
    elseif event == "PLAYER_REGEN_ENABLED" and pendingNpcUpdate then
        local p = pendingNpcUpdate
        pendingNpcUpdate = nil
        if p.show and not card:IsShown() then
            ApplyTargetNpcState(nil, nil, false)
        else
            ApplyTargetNpcState(p.npcId, p.npcName, p.show)
        end
    end
end)

targetNpcBtn:SetScript("OnEnter", function(self)
    self:SetAlpha(1.0)
    if GameTooltip then
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(activeNpcName or "NPC", 1, 0.84, 0.30)
        GameTooltip:AddLine(WF.L("Click to target this NPC and mark it with a Star.",
                                 "Clic para seleccionar a este NPC y marcarlo con una Estrella."), 0.9, 0.9, 0.9)
        GameTooltip:AddLine(WF.L("Also auto-marks when you hover over them.",
                                 "También se marca solo al pasar el ratón por encima."), 0.65, 0.90, 0.72)
        GameTooltip:Show()
    end
end)
targetNpcBtn:SetScript("OnLeave", function(self)
    self:SetAlpha(0.94)
    if GameTooltip then GameTooltip:Hide() end
end)
targetNpcBtn:SetScript("OnHide", function(self)
    if GameTooltip and (not GameTooltip.IsOwned or GameTooltip:IsOwned(self)) then
        GameTooltip:Hide()
    end
end)
targetNpcBtn:SetAlpha(0.94)

local function ApplyCardTheme(isReady)
    local p = WF.Theme.Get()
    local isLight = (p.isLight == true)
    local readyCol = isLight and { 0.14, 0.52, 0.28 } or { 0.43, 0.90, 0.72 }
    local prepCol  = isLight and p.accent or { 0.96, 0.78, 0.28 }
    local acc = isReady and readyCol or prepCol

    local bg = p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.92 }
    end
    WF.Theme.StyleBox(card, bg, acc, math.max(0.92, WF.Theme.GetOpacity()))
    WF.Theme.ApplyGlassSheen(card, acc, isLight and 0.10 or 0.18)
    rail:SetColorTexture(acc[1], acc[2], acc[3], 0.95)
    eyebrow:SetTextColor(acc[1], acc[2], acc[3])
    countLbl:SetTextColor(acc[1], acc[2], acc[3])
    titleLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    curLbl:SetTextColor(p.text[1], p.text[2], p.text[3])
    noteDiv:SetColorTexture(isLight and 0.35 or 1, isLight and 0.25 or 1, isLight and 0.14 or 1, isLight and 0.22 or 0.14)
    noteLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    nextLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    progBg:SetColorTexture(isLight and 0.35 or 1, isLight and 0.25 or 1, isLight and 0.14 or 1, isLight and 0.18 or 0.14)
    progFill:SetColorTexture(acc[1], acc[2], acc[3], 0.95)

    local purple = isLight and { 0.42, 0.18, 0.54 } or { 0.85, 0.64, 1.00 }
    local cbg = p.surface or p.header or bg
    if p.hudMode or (cbg[4] or 1) < 0.7 then
        cbg = { cbg[1], cbg[2], cbg[3], 0.90 }
    end
    WF.Theme.StyleBox(chainBtn, cbg, purple, 0.92)
    chainTxt:SetTextColor(purple[1], purple[2], purple[3])

    if WF.Theme.ApplyFontShadow then
        WF.Theme.ApplyFontShadow(eyebrow, isLight)
        WF.Theme.ApplyFontShadow(countLbl, isLight)
        WF.Theme.ApplyFontShadow(titleLbl, isLight)
        WF.Theme.ApplyFontShadow(curLbl, isLight)
        WF.Theme.ApplyFontShadow(noteLbl, isLight)
        WF.Theme.ApplyFontShadow(nextLbl, isLight)
        WF.Theme.ApplyFontShadow(chainTxt, isLight)
    end
    btnLeft:ApplyTheme()
    btnStop:ApplyTheme()
    SetBtnText(btnStop, WF.L("Stop prep", "Dejar de preparar"))
    if targetNpcBtn:IsShown() then StyleTargetNpcBtn() end
end

function DT.AnchorToGuideFrame(gf)
    if not gf then return end
    card:ClearAllPoints()
    card:SetPoint("TOPRIGHT", gf, "TOPRIGHT", 0, 0)
end

local function SetGuideMouseSuppressed(gf, suppress)
    if not (gf and gf.GetChildren) then return end
    if suppress then
        if hiddenChildren then return end
        local list = {}
        local function Walk(parent, depth)
            if depth > 4 then return end
            local okC, kids = pcall(function() return { parent:GetChildren() } end)
            if not (okC and type(kids) == "table") then return end
            for i = 1, #kids do
                local ch = kids[i]
                if ch and not (ch.IsProtected and ch:IsProtected()) then
                    if ch.IsMouseEnabled and ch.EnableMouse and ch:IsMouseEnabled() then
                        ch:EnableMouse(false)
                        list[#list + 1] = ch
                    end
                    if ch.GetChildren then Walk(ch, depth + 1) end
                end
            end
        end
        Walk(gf, 0)
        hiddenChildren = list
    else
        if hiddenChildren then
            for i = 1, #hiddenChildren do
                local ch = hiddenChildren[i]
                if ch and ch.EnableMouse then ch:EnableMouse(true) end
            end
            hiddenChildren = nil
        end
    end
end

local guideSuppressed = false

local function RestoreGuideFrame(gf)
    if gf then
        gf:SetAlpha(1)
        if gf.EnableMouse then gf:EnableMouse(true) end
        SetGuideMouseSuppressed(gf, false)
    end
    guideSuppressed = false
end

function DT.Hide(gf)
    card:Hide()
    ApplyTargetNpcState(nil, nil, false)
    if WF.GuideFrame and WF.GuideFrame.UpdateQuestItemButton then
        WF.GuideFrame.UpdateQuestItemButton(nil, card)
    end
    lastCurBase = nil
    lastDistStr = nil
    lastTargetRef = nil
    lastTargetSig = nil
    RestoreGuideFrame(gf or _G.RunepathGuideFrame)
end

local function GetTransitLabel(svc)
    if svc == "flight" then return WF.L("Fly", "Vuelo") end
    if svc == "boat" then return WF.L("Boat", "Barco") end
    if svc == "zeppelin" then return WF.L("Zeppelin", "Zepelín") end
    if svc == "ferry" then return WF.L("Ferry", "Ferry") end
    if svc == "elevator" then return WF.L("Elevator", "Ascensor") end
    if svc == "portal" then return WF.L("Portal", "Portal") end
    return WF.L("Pickup", "Coger")
end

local function GetActiveTargetQuestID(mt)
    if mt and mt.questID then return mt.questID end
    local j = WF.Services and WF.Services.journey
    local fs = j and j.finalStep
    if fs and fs.isDungeonPrep and fs.questID then return fs.questID end
    return nil
end

function DT.Update(gf)
    local guideF = gf or _G.RunepathGuideFrame
    local DP = WF.DungeonPrep
    local function HideAll()
        if card:IsShown() or targetNpcBtn:IsShown() or pendingNpcUpdate or guideSuppressed then DT.Hide(guideF) end
    end
    if WF.db and WF.db.companionEnabled == false then
        HideAll()
        return false
    end
    if not (DP and DP.HasActivePrep and DP.HasActivePrep()) then
        HideAll()
        return false
    end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then
        WF.ZoneDungeonPill.Hide()
    end
    if guideF and guideF.IsShown and not guideF:IsShown() then
        if card:IsShown() then card:Hide() end
        ApplyTargetNpcState(nil, nil, false)
        if WF.GuideFrame and WF.GuideFrame.UpdateQuestItemButton then
            WF.GuideFrame.UpdateQuestItemButton(nil, card)
        end
        return false
    end
    if guideF and not guideHideHooked and guideF.HookScript then
        guideHideHooked = true
        guideF:HookScript("OnHide", function()
            if card:IsShown() then card:Hide() end
            ApplyTargetNpcState(nil, nil, false)
            if WF.GuideFrame and WF.GuideFrame.UpdateQuestItemButton then
                WF.GuideFrame.UpdateQuestItemButton(nil, card)
            end
        end)
    end
    local prep = DP.GetLivePrep and DP.GetLivePrep()
    local cfg = DP.GetActivePrepConfig and DP.GetActivePrepConfig()
    if not (prep and prep.entry and cfg) then
        HideAll()
        return false
    end

    -- Hide GuideFrame visually & disable clicks on its non-secure children while preserving anchor/dock
    if guideF then
        DT.AnchorToGuideFrame(guideF)
        guideF:SetAlpha(0)
        if guideF.EnableMouse then guideF:EnableMouse(false) end
        SetGuideMouseSuppressed(guideF, true)
        guideSuppressed = true
    end

    local dName = WF.L(prep.entry.en, prep.entry.es)
    local isAll = (cfg.mode == "all")
    local isChainMode = (cfg.mode == "chain")
    local isEntranceMode = (cfg.headingToEntrance == true)
    local plan = (DP.ComputeOptimalOrder and DP.ComputeOptimalOrder(prep, isAll)) or nil
    local planCount = plan and plan.questCount or (prep.missing or 0)
    -- Count ONLY real inside-dungeon quests (finalHave / finalTotal), never outdoor breadcrumbs or
    -- incomplete chain starters; those remain 100% routed in `plan` until they unlock the dungeon quest!
    local haveCount, totalGoal
    if (prep.finalTotal or 0) > 0 then
        haveCount = prep.finalHave or 0
        totalGoal = prep.finalTotal
    else
        haveCount = (prep.active or 0) + (prep.done or 0)
        totalGoal = isAll and (haveCount + planCount) or ((prep.missing or 0) + haveCount)
    end
    local isReady     = (not isChainMode) and (not isEntranceMode) and (planCount == 0)
    local chainsInLog = (prep.chainsInLog or 0)
    local activeMt    = WF.Nav and WF.Nav.manualTarget
    local prepMt      = (activeMt and activeMt.isDungeonPrep and activeMt)
        or (WF.Services and WF.Services.journey and WF.Services.journey.finalStep)
    local doingChainObj = isAll and prepMt and prepMt.isDungeonPrep and prepMt.isChainStep and (prepMt.kind == "objective" or prepMt.kind == "turnin")
    if doingChainObj then
        isReady = false
    end
    local pendingChainsReady = isReady and isAll and (chainsInLog > 0)

    local eyeBase
    if isEntranceMode then
        eyeBase = WF.L("GOING TO DUNGEON", "YENDO A LA MAZMORRA")
    elseif pendingChainsReady then
        eyeBase = WF.L("CHAINS PENDING", "CADENAS PENDIENTES")
    elseif isReady then
        eyeBase = WF.L("DUNGEON READY", "¡MAZMORRA LISTA!")
    elseif isAll then
        eyeBase = WF.L("PREP AUTO · +CHAINS", "PREP. AUTO · +CADENAS")
    elseif isChainMode then
        eyeBase = WF.L("PREP · CHAIN", "PREP. · CADENA")
    else
        eyeBase = WF.L("PREP · AUTO", "PREP. AUTO")
    end
    if (not isReady) and (not isEntranceMode) and (not isChainMode) and plan and plan.estMinutes and plan.estMinutes > 0 then
        eyeBase = string.format("%s · ~%dm", eyeBase, plan.estMinutes)
    end
    eyebrow:SetText(eyeBase)
    titleLbl:SetText(dName)
    if totalGoal > 0 then
        countLbl:SetText(string.format(WF.L("%d of %d", "%d de %d"), haveCount, totalGoal))
    else
        countLbl:SetText(WF.L("Ready", "Lista"))
    end

    local barW = (CARD_W - 24)
    local pct = (totalGoal > 0) and math.max(0.02, math.min(1, haveCount / totalGoal)) or 1
    progFill:SetWidth(math.max(2, math.floor(barW * pct + 0.5)))

    -- Current target description (live arrow distance & stage; transit-aware!)
    -- Never leak an unrelated normal-guide quest (e.g. Feralas) inside the Dungeon Prep card!
    local N = WF.Nav
    local rawTarget = N and N.target
    local targetIsPrep = (rawTarget and (rawTarget.isDungeonPrep or rawTarget.service)) and true or false
    local mt = (isEntranceMode or isReady or targetIsPrep or (not activeMt and isChainMode)) and rawTarget or nil
    local dStr = ""
    if N and N.distance and N.distance > 0 then
        dStr = string.format(" · %dy", math.floor(N.distance + 0.5))
    end
    lastDistStr = dStr
    if N and N.GetPlayerWorldPos then
        local pi, pwx, pwy, pm = N.GetPlayerWorldPos()
        lastPlanPos = { inst = pi, wx = pwx, wy = pwy, mapID = pm }
    end

    local curBase = nil
    local displayedZone = ""
    local hintLine = ""
    local noteText = nil
    if (not isReady) and (not isEntranceMode) then
        if mt and WF.LocationNotes and WF.LocationNotes.GetForTarget then
            local note = WF.LocationNotes.GetForTarget(mt)
            if note and note.portalHint then
                hintLine = hintLine .. "\n|cFF7EC8FF» " .. note.portalHint .. "|r"
            end
        end
        -- Show live quest objectives inline under the title; put prose hints in their own clean separated block!
        local objQid = GetActiveTargetQuestID(prepMt) or GetActiveTargetQuestID(mt)
        if objQid and prepMt and prepMt.isDungeonPrep and prepMt.kind == "objective" and WF.Data and WF.Data.GetLiveObjectives then
            local liveObjs = WF.Data.GetLiveObjectives(objQid)
            if type(liveObjs) == "table" and #liveObjs > 0 then
                for i = 1, math.min(4, #liveObjs) do
                    local o = liveObjs[i]
                    if o and o.text and o.text ~= "" then
                        if o.finished then
                            hintLine = hintLine .. "\n|cFF55D882• " .. o.text .. "|r"
                        else
                            hintLine = hintLine .. "\n• " .. o.text
                        end
                    end
                end
            end
        end
        if objQid and WF.RunepathFixes and WF.RunepathFixes.questNotes then
            local qn = WF.RunepathFixes.questNotes[objQid]
            if qn and (qn.en or qn.es) then
                local qnTxt = WF.L(qn.en or qn.es, qn.es or qn.en)
                if qnTxt and qnTxt ~= "" and not (prepMt and prepMt.kind == "turnin") then
                    noteText = qnTxt
                end
            end
        end
    end
    if noteText and noteText ~= "" then
        noteLbl:SetText(noteText)
        noteDiv:Show()
        noteLbl:Show()
        nextLbl:ClearAllPoints()
        nextLbl:SetPoint("TOPLEFT", noteLbl, "BOTTOMLEFT", 0, -7)
        nextLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    else
        noteLbl:SetText("")
        noteDiv:Hide()
        noteLbl:Hide()
        nextLbl:ClearAllPoints()
        nextLbl:SetPoint("TOPLEFT", curLbl, "BOTTOMLEFT", 0, -6)
        nextLbl:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    end
    local starterCount = prep.starterInLog or 0
    local readyMsg
    if isReady then
        if pendingChainsReady and prep.chainInLogList then
            local names = {}
            for i = 1, math.min(3, #prep.chainInLogList) do
                names[#names + 1] = "• |cFFD8A4FF" .. tostring(prep.chainInLogList[i].title or "?") .. "|r"
            end
            readyMsg = string.format(
                WF.L("Pickups done. Complete outside first:\n%s",
                     "Recogida lista. Completa fuera antes:\n%s"),
                table.concat(names, "\n")
            )
        elseif starterCount > 0 then
            readyMsg = string.format(
                WF.L("|cFF6EE7B7All pickups collected!|r Turn in |cFFFFD166%d pre-quest(s)|r before entering.",
                     "|cFF6EE7B7¡Todas recogidas!|r Entrega |cFFFFD166%d previa(s)|r antes de entrar."),
                starterCount
            )
        elseif isAll then
            readyMsg = WF.L("|cFF6EE7B7All quests & chain starts ready!|r Head inside whenever you want.",
                            "|cFF6EE7B7¡Directas y cadenas listas!|r Entra cuando quieras.")
        else
            readyMsg = WF.L("|cFF6EE7B7All available quests collected!|r Head inside whenever ready.",
                            "|cFF6EE7B7¡Ya tienes todas las disponibles!|r Entra cuando quieras.")
        end
    end
    if isEntranceMode then
        local z = (prep.entry.mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(prep.entry.mapID)) or ""
        displayedZone = z
        curBase = string.format("|cFF6EE7B7%s:|r %s", WF.L("Entrance", "Entrada"), dName)
        curLbl:SetText(WF.Theme.TintInline(
            (z ~= "" or dStr ~= "") and string.format("%s|cFF9AA0AA (%s%s)|r", curBase, z, dStr) or curBase
        ))
    elseif isReady then
        curLbl:SetText(WF.Theme.TintInline(readyMsg))
    elseif (isChainMode or (mt and mt.isChainStep)) and mt then
        local z = (mt.mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(mt.mapID)) or ""
        displayedZone = z
        local locNpc = IsValidNpcTarget(mt) and ResolveLocalizedNpcName(mt.npcId, mt.npcName) or nil
        local npcTag = (locNpc and locNpc ~= mt.title) and (" — NPC: " .. locNpc) or ""
        local headTxt = (mt.kind == "turnin") and WF.L("Turn in", "Entregar")
            or (mt.kind == "objective") and WF.L("Complete", "Completar")
            or WF.L("Chain", "Cadena")
        local headCol = (mt.kind == "turnin") and "|cFF6EE7B7" or "|cFFD8A4FF"
        curBase = string.format("%s%s:|r %s%s", headCol, headTxt, mt.title or (cfg.chainTitle or "?"), npcTag)
        curLbl:SetText(WF.Theme.TintInline(
            ((z ~= "" or dStr ~= "") and string.format("%s|cFF9AA0AA (%s%s)|r", curBase, z, dStr) or curBase) .. hintLine
        ))
    elseif mt then
        local z = (mt.mapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(mt.mapID)) or ""
        displayedZone = z
        local head = (mt.kind == "turnin" and not mt.service) and WF.L("Turn in", "Entregar") or GetTransitLabel(mt.service)
        local isTurnInLbl = (mt.kind == "turnin" and (not mt.service or mt.service == "place"))
        if isTurnInLbl then head = WF.L("Turn in", "Entregar") end
        local cleanTitle = mt.title or "?"
        if mt.service and type(cleanTitle) == "string" then
            -- Services.lua formats transit titles as "Flight -> Zone" / "Vuelo -> Zona"; avoid "Vuelo: Vuelo -> ...".
            local stripped = cleanTitle:gsub("^" .. head:gsub("([^%w])", "%%%1") .. "%s*%->%s*", "")
            if mt.service == "flight" and stripped == cleanTitle then
                stripped = cleanTitle:gsub("^Flight%s*%->%s*", "")
            end
            if stripped ~= "" then cleanTitle = stripped end
        end
        local locNpc = IsValidNpcTarget(mt) and ResolveLocalizedNpcName(mt.npcId, mt.npcName) or nil
        local npcTag = (locNpc and locNpc ~= cleanTitle) and (" — NPC: " .. locNpc) or ""
        curBase = string.format("|cFFFFD166%s:|r %s%s", head, cleanTitle, npcTag)
        curLbl:SetText(WF.Theme.TintInline(
            ((z ~= "" or dStr ~= "") and string.format("%s|cFF9AA0AA (%s%s)|r", curBase, z, dStr) or curBase) .. hintLine
        ))
    else
        curLbl:SetText(WF.L("Finding next quest...", "Buscando siguiente misión..."))
    end
    local showNpcFinder = (not isReady) and (not isEntranceMode) and IsValidNpcTarget(mt)
    ApplyTargetNpcState(showNpcFinder and mt.npcId or nil, showNpcFinder and mt.npcName or nil, showNpcFinder and true or false)
    if WF.GuideFrame and WF.GuideFrame.UpdateQuestItemButton then
        local itemQid = ((not isReady) and (not isEntranceMode) and prepMt and prepMt.isDungeonPrep and prepMt.kind == "objective")
            and GetActiveTargetQuestID(prepMt) or nil
        WF.GuideFrame.UpdateQuestItemButton(itemQid, card)
    end
    local nowIndoors = (IsIndoors and IsIndoors()) and true or false
    lastCurBase = curBase and { text = curBase, zone = displayedZone, hint = hintLine, indoors = nowIndoors } or nil
    lastTargetRef = mt
    lastTargetSig = mt and (tostring(mt.service or "") .. "|" .. tostring(mt.questID or "") .. "|" .. tostring(mt.title or "") .. "|" .. tostring(mt.mapID or "")) or nil

    -- Next upcoming pickups / remaining outdoor chain steps in order
    local nextLines = {}
    local seenNextQ = {}
    local skippedCur = false
    local curQ = GetActiveTargetQuestID(mt)
    if (not isReady) and (not isEntranceMode) and plan and plan.items then
        for i = 1, #plan.items do
            local it = plan.items[i]
            if curQ and it.questID == curQ then
                skippedCur = true
            elseif #nextLines < 3 then
                if it.questID then seenNextQ[it.questID] = true end
                local z = (it.pickup and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(it.pickup.mapID)) or ""
                local zTxt = (z ~= "") and (" (" .. z .. ")") or ""
                local tag = it.isTurnIn and WF.L("[Turn in] ", "[Entregar] ") or (it.isChain and WF.L("[Ch] ", "[Cad] ") or "")
                nextLines[#nextLines + 1] = string.format("• %s%s%s", tag, it.title, zTxt)
            end
        end
    end
    if (not isReady) and (not isEntranceMode) and isAll and prep.chainInLogList then
        for i = 1, #prep.chainInLogList do
            local ch = prep.chainInLogList[i]
            if (not curQ or ch.questID ~= curQ) and (not (ch.questID and seenNextQ[ch.questID])) and #nextLines < 3 then
                if ch.questID then seenNextQ[ch.questID] = true end
                nextLines[#nextLines + 1] = string.format("• |cFFD8A4FF%s|r %s", WF.L("[Chain]", "[Cadena]"), ch.title or "?")
            end
        end
    end
    local extraMore = math.max(0, planCount - #nextLines - (skippedCur and 1 or 0))
    if #nextLines > 0 then
        local hdrNext = WF.L("Next (optimal order):", "Siguientes (orden óptimo):")
        local txt = hdrNext .. "\n" .. table.concat(nextLines, "\n")
        if extraMore > 0 then
            txt = txt .. string.format(WF.L("\n... and %d more", "\n... y %d más"), extraMore)
        end
        nextLbl:SetText(txt)
        nextLbl:Show()
    else
        nextLbl:SetText("")
        nextLbl:Hide()
    end

    -- Tight, accurate height calculation (calibrated to 248 px content width — zero wasted bottom space!)
    local function EstimateWrappedHeight(txt, charsPerLine, lineH)
        if type(txt) ~= "string" or txt == "" then return 0 end
        local plain = txt:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
        local lines = 0
        for part in (plain .. "\n"):gmatch("([^\n]*)\n") do
            if part == "" then
                lines = lines + 1
            else
                lines = lines + math.max(1, math.ceil(#part / charsPerLine))
            end
        end
        return math.max(1, lines) * lineH
    end
    local curTxt = curLbl.GetText and curLbl:GetText() or ""
    local curH = math.max(18, EstimateWrappedHeight(curTxt, 42, 14))
    if curLbl.GetStringHeight then
        local okH, sh = pcall(curLbl.GetStringHeight, curLbl)
        if okH and type(sh) == "number" and sh > 0 then curH = math.max(curH, math.ceil(sh)) end
    end
    local noteH = 0
    if noteLbl:IsShown() then
        noteH = 14 + EstimateWrappedHeight(noteText, 46, 13)
        if noteLbl.GetStringHeight then
            local okNH, nsh = pcall(noteLbl.GetStringHeight, noteLbl)
            if okNH and type(nsh) == "number" and nsh > 0 then noteH = math.max(noteH, 14 + math.ceil(nsh)) end
        end
    end
    local nextH = 0
    if nextLbl:IsShown() then
        local nextTxt = nextLbl.GetText and nextLbl:GetText() or ""
        nextH = 7 + EstimateWrappedHeight(nextTxt, 42, 14)
        if nextLbl.GetStringHeight then
            local okN, nh = pcall(nextLbl.GetStringHeight, nextLbl)
            if okN and type(nh) == "number" and nh > 0 then nextH = math.max(nextH, 7 + math.ceil(nh)) end
        end
    end

    -- Chain reminder banner (only when truly unstarted, non-duplicate chains remain outside "all" mode)
    local nChains = 0
    if (not isAll) and (not isEntranceMode) and type(prep.list) == "table" then
        local directSet = {}
        for i = 1, #prep.list do
            local r = prep.list[i]
            if r.status == "available" and r.questID then directSet[r.questID] = true end
        end
        for i = 1, #prep.list do
            local r = prep.list[i]
            if r.status == "chain" and r.chain and r.chain.pickup and (not r.chain.inLog) then
                local cq = r.chain.questID
                if not (cq and directSet[cq]) then
                    nChains = nChains + 1
                end
            end
        end
    end
    local chainH = 0
    if nChains > 0 then
        chainH = 30
        chainTxt:SetText(string.format(
            WF.L("%d optional chain(s) left (click to view)",
                 "Faltan %d cadena(s) opcional(es) (clic)"),
            nChains
        ))
        chainBtn:Show()
    else
        chainBtn:Hide()
    end

    -- Footer left action: View List (while collecting) or Go to Entrance (when ready!)
    if isReady or isEntranceMode then
        SetBtnText(btnLeft, WF.L("Go to Entrance", "Ir a la entrada"))
        btnLeft:SetScript("OnClick", function()
            if DP and DP.BeginEntranceTravel then
                DP.BeginEntranceTravel(prep.entry)
            elseif WF.Places and WF.Places.GoToPlace then
                WF.Places.GoToPlace(prep.entry, true)
            end
        end)
    else
        SetBtnText(btnLeft, WF.L("View list", "Ver lista"))
        btnLeft:SetScript("OnClick", function()
            if WF.CompanionPopup and WF.CompanionPopup.ShowDungeonPrep then
                WF.CompanionPopup.ShowDungeonPrep(prep)
            end
        end)
    end

    local maxCardH = math.max(380, ((UIParent and UIParent.GetHeight and UIParent:GetHeight()) or 768) - 120)
    local totalH = math.max(118, 54 + curH + noteH + nextH + 46 + chainH)
    card:SetHeight(math.min(maxCardH, totalH))
    ApplyCardTheme((isReady and not pendingChainsReady) or isEntranceMode)
    card:Show()
    if targetNpcBtn:IsShown() and not (InCombatLockdown and InCombatLockdown()) then
        AnchorTargetNpcBtn()
    end
    return true
end

-- Lightweight 2 Hz distance refresh (zero quest scan, zero TSP solve, zero theme repaint!)
local acc = 0
card:SetScript("OnUpdate", function(_, dt)
    if not card:IsShown() then return end
    acc = acc + dt
    if acc < 0.5 then return end
    acc = 0
    local now = GetTime and GetTime() or 0
    if (now - lastDistAt) < 0.45 then return end
    lastDistAt = now
    local N = WF.Nav
    local mt = N and N.target
    local curSig = mt and (tostring(mt.service or "") .. "|" .. tostring(mt.questID or "") .. "|" .. tostring(mt.title or "") .. "|" .. tostring(mt.mapID or "")) or nil
    -- Trigger full refresh if target switched (e.g. flight landed -> next stage) or player moved > 60 yd / changed zone
    if mt ~= lastTargetRef or curSig ~= lastTargetSig then
        DT.Update(_G.RunepathGuideFrame)
        return
    end
    if lastPlanPos and N and N.GetPlayerWorldPos then
        local pi, pwx, pwy, pm = N.GetPlayerWorldPos()
        if pm ~= lastPlanPos.mapID or pi ~= lastPlanPos.inst then
            DT.Update(_G.RunepathGuideFrame)
            return
        elseif pwx and pwy and lastPlanPos.wx and lastPlanPos.wy then
            local dx, dy = pwx - lastPlanPos.wx, pwy - lastPlanPos.wy
            if (dx * dx + dy * dy) > (60 * 60) then
                DT.Update(_G.RunepathGuideFrame)
                return
            end
        end
    end
    if lastCurBase then
        local curInd = (IsIndoors and IsIndoors()) and true or false
        if lastCurBase.indoors ~= nil and lastCurBase.indoors ~= curInd then
            DT.Update(_G.RunepathGuideFrame)
            return
        end
        local dStr = (N and N.distance and N.distance > 0) and string.format(" · %dy", math.floor(N.distance + 0.5)) or ""
        if dStr ~= lastDistStr then
            lastDistStr = dStr
            local z = lastCurBase.zone or ""
            local txt = ((z ~= "" or dStr ~= "")
                and string.format("%s|cFF9AA0AA (%s%s)|r", lastCurBase.text, z, dStr)
                or lastCurBase.text) .. (lastCurBase.hint or "")
            curLbl:SetText(WF.Theme.TintInline(txt))
        end
    end
end)

WF.On("THEME_CHANGED", function()
    if card:IsShown() then
        DT.Update(_G.RunepathGuideFrame)
    end
end)
WF.On("STATE_CHANGED", function()
    if card:IsShown() or (WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep()) then
        DT.Update(_G.RunepathGuideFrame)
    end
end)
WF.On("QUEST_PROGRESS_TICK", function()
    if card:IsShown() then
        DT.Update(_G.RunepathGuideFrame)
    end
end)
