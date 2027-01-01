-- =============================================================================
-- Runepath // CompanionPopup
-- Single sleek, theme-reactive floating card shared by all Companion helpers:
--   * Dungeon Prep (missing quests checklist + Route / Direct / Ready / Share)
--   * Low-Rank Spell Bar alert
--   * Leftover Quest Items in bags
--   * Nearby Library Book / Treasure discovery
--   * Friendly Buff Thanks (1-click whisper w/ Runepath branding)
--   * Level-Up Class Trainer shortcut
-- Priority guard prevents low-priority popups from clobbering ShowDungeonReady
-- and stranding a paused Wayfinder session. Matches all 13 Runepath themes.
-- =============================================================================

local _, WF = ...

local CP = {}
WF.CompanionPopup = CP

local CARD_W = 420
local BTN_W_TWO = 195
local BTN_W_ONE = 396

-- Priority levels: higher beats lower; lower never clobbers an open higher card
local PRIO_NONE   = 0
local PRIO_SOFT   = 1 -- low-rank, leftover, discovery, buff thanks, level-up
local PRIO_MEDIUM = 2 -- dungeon prep checklist, dungeon entry share prompt
local PRIO_STICKY = 3 -- dungeon ready card (holds paused Wayfinder callback!)

local frame = CreateFrame("Frame", "RunepathCompanionPopup", UIParent, "BackdropTemplate")
frame:SetSize(CARD_W, 128)
frame:SetFrameStrata("MEDIUM")
frame:SetFrameLevel(48)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:Hide()

local function AnchorCard()
    frame:ClearAllPoints()
    local ap = _G.RunepathArmoryPopup
    local dt = _G.RunepathDungeonPrepTracker
    local gf = _G.RunepathGuideFrame
    local sideRef = (dt and dt:IsShown() and dt) or (gf and gf:IsShown() and gf) or nil
    if ap and ap:IsShown() then
        local apBot = ap.GetBottom and ap:GetBottom() or nil
        local fH = frame.GetHeight and frame:GetHeight() or 200
        if apBot and (apBot - 8) < fH then
            frame:SetPoint("BOTTOMRIGHT", ap, "TOPRIGHT", 0, 8)
        else
            frame:SetPoint("TOPRIGHT", ap, "BOTTOMRIGHT", 0, -8)
        end
    elseif sideRef then
        local left = sideRef.GetLeft and sideRef:GetLeft() or nil
        if left and left < (CARD_W + 16) then
            frame:SetPoint("TOPLEFT", sideRef, "TOPRIGHT", 8, 0)
        else
            frame:SetPoint("TOPRIGHT", sideRef, "TOPLEFT", -8, 0)
        end
    else
        frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 210, 155)
    end
end

local closeBtn = WF.Theme.CreateCloseButton(frame, 20)
closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -7)

local hdr = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(hdr, 13.5)
hdr:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -10)
hdr:SetPoint("RIGHT", closeBtn, "LEFT", -8, 0)
hdr:SetJustifyH("LEFT")
hdr:SetWordWrap(false)

local currentOnClose = nil
local currentPriority = PRIO_NONE
local currentAccent = nil
local currentPrepEntry = nil
local currentRawText = nil
local currentStickyKey = nil
local HideChainButtons

local function ClearCardState()
    currentOnClose = nil
    currentPriority = PRIO_NONE
    currentAccent = nil
    currentPrepEntry = nil
    currentRawText = nil
    currentStickyKey = nil
end

closeBtn:SetScript("OnClick", function()
    local fn = currentOnClose
    ClearCardState()
    HideChainButtons()
    frame:Hide()
    if fn then fn() end
end)

local body = frame:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(body, 13)
if body.SetSpacing then body:SetSpacing(3) end
body:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -34)
body:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -34)
body:SetJustifyH("LEFT")
body:SetJustifyV("TOP")
body:SetWordWrap(true)

-- Theme.CreateButton uses a custom FontString (`btn.label`) instead of WoW's built-in SetText/GetFontString!
local function SetBtnText(btn, text)
    if btn.label and btn.label.SetText then
        btn.label:SetText(text or "")
    elseif btn.SetText then
        btn:SetText(text or "")
    end
end

local function SetBtnFontSize(btn, size)
    if btn.label then
        WF.Theme.SetFont(btn.label, size)
    elseif btn.GetFontString then
        local fs = btn:GetFontString()
        if fs then WF.Theme.SetFont(fs, size) end
    end
end

local btn1 = WF.Theme.CreateButton(frame, BTN_W_TWO, 30, "OK")
btn1:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, 10)
SetBtnFontSize(btn1, 12.5)

local btn2 = WF.Theme.CreateButton(frame, BTN_W_TWO, 30, "Cancel")
btn2:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 10)
SetBtnFontSize(btn2, 12.5)

-- Optional discreet footer buttons (e.g. "Keep my normal route" or split "Go to Entrance" | "Keep route")
local btn3 = WF.Theme.CreateButton(frame, BTN_W_ONE, 26, "")
btn3:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, 10)
SetBtnFontSize(btn3, 11.5)
btn3:Hide()

local btn4 = WF.Theme.CreateButton(frame, BTN_W_TWO, 26, "")
btn4:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 10)
SetBtnFontSize(btn4, 11.5)
btn4:Hide()

-- Reusable clickable prerequisite-chain rows (shown only inside ShowDungeonPrep)
local chainBtns = {}
for i = 1, 2 do
    local cb = CreateFrame("Button", nil, frame, "BackdropTemplate")
    cb:SetSize(BTN_W_ONE, 26)
    cb:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, 46 + (i - 1) * 30)
    local ct = cb:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(ct, 12)
    ct:SetPoint("LEFT", cb, "LEFT", 10, 0)
    ct:SetPoint("RIGHT", cb, "RIGHT", -10, 0)
    ct:SetJustifyH("LEFT")
    ct:SetWordWrap(false)
    cb._txt = ct
    cb:SetScript("OnEnter", function(self) self:SetAlpha(1.0) end)
    cb:SetScript("OnLeave", function(self) self:SetAlpha(0.92) end)
    cb:SetAlpha(0.92)
    cb:Hide()
    chainBtns[i] = cb
end

HideChainButtons = function()
    for i = 1, #chainBtns do
        chainBtns[i]:Hide()
    end
end

local function ApplyChainBtnTheme(p)
    local isLight = (p.isLight == true)
    local purple = isLight and { 0.42, 0.18, 0.54 } or { 0.85, 0.64, 1.00 }
    local bg = p.surface or p.header or p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.90 }
    end
    for i = 1, #chainBtns do
        local cb = chainBtns[i]
        WF.Theme.StyleBox(cb, bg, purple, 0.92)
        cb._txt:SetTextColor(purple[1], purple[2], purple[3])
        if WF.Theme.ApplyFontShadow then WF.Theme.ApplyFontShadow(cb._txt, isLight) end
    end
end

local function ApplyCardTheme(accentRGB)
    local p = WF.Theme.Get()
    local isLight = (p.isLight == true)
    -- On light parchment themes (Grimoire / codex), bright pastel accents lose contrast: use palette accent
    local acc = (isLight and p.accent) or accentRGB or p.accent
    -- On transparent HUD / Ghost themes, keep card readable with an opaque backdrop
    local bg = p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.92 }
    end
    WF.Theme.StyleBox(frame, bg, acc, math.max(0.92, WF.Theme.GetOpacity()))
    WF.Theme.ApplyGlassSheen(frame, acc, isLight and 0.12 or 0.20)
    closeBtn:ApplyTheme()
    hdr:SetTextColor(acc[1], acc[2], acc[3])
    body:SetTextColor(p.text[1], p.text[2], p.text[3])
    if currentRawText then
        body:SetText((WF.Theme and WF.Theme.TintInline) and WF.Theme.TintInline(currentRawText) or currentRawText)
    end
    if WF.Theme.ApplyFontShadow then
        WF.Theme.ApplyFontShadow(hdr, isLight)
        WF.Theme.ApplyFontShadow(body, isLight)
    end
    btn1:ApplyTheme()
    btn2:ApplyTheme()
    btn3:ApplyTheme()
    btn4:ApplyTheme()
    ApplyChainBtnTheme(p)
end

function CP.IsShown()
    return frame:IsShown() == true
end

function CP.GetPriority()
    return frame:IsShown() and currentPriority or PRIO_NONE
end

function CP.HideIfSticky(prefix)
    if not frame:IsShown() or currentPriority < PRIO_STICKY then return false end
    if prefix and (type(currentStickyKey) ~= "string" or currentStickyKey:sub(1, #prefix) ~= prefix) then
        return false
    end
    ClearCardState()
    if HideChainButtons then HideChainButtons() end
    frame:Hide()
    return true
end

local function Present(title, text, h, b1Label, b1Fn, b2Label, b2Fn, accentRGB, onCloseFn, priority, chainRows, b3Label, b3Fn, b4Label, b4Fn, opts)
    local prio = priority or PRIO_SOFT
    if frame:IsShown() and prio < currentPriority then
        return false
    end
    local stickyKey = opts and opts.stickyKey or nil
    -- Only fire previous sticky onClose when switching to a DIFFERENT owner/dungeon key!
    if frame:IsShown() and currentOnClose and currentOnClose ~= onCloseFn and prio >= PRIO_STICKY then
        local sameOwner = (stickyKey ~= nil and currentStickyKey == stickyKey)
        if not sameOwner then
            local oldClose = currentOnClose
            currentOnClose = nil
            pcall(oldClose)
        end
    end

    HideChainButtons()
    AnchorCard()
    hdr:SetText(title)
    currentRawText = text
    local rendered = (WF.Theme and WF.Theme.TintInline) and WF.Theme.TintInline(text) or text
    body:SetText(rendered)

    local hasB3 = (b3Label and b3Fn) and true or false
    local hasB4 = (b4Label and b4Fn) and true or false
    local hasFooter = hasB3 or hasB4
    local mainBtnY = hasFooter and 42 or 10
    local extraB3H = hasFooter and 32 or 0

    local extraChainH = 0
    if type(chainRows) == "table" and #chainRows > 0 then
        local n = math.min(#chainBtns, #chainRows)
        extraChainH = n * 30 + 10
        local chainBaseY = mainBtnY + 36
        for i = 1, n do
            local r = chainRows[n - i + 1] -- index 1 is closest to main buttons
            local cb = chainBtns[i]
            cb:ClearAllPoints()
            cb:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, chainBaseY + (i - 1) * 30)
            local steps = r.chain.steps or 1
            local label = string.format(
                WF.L("> %s (%d step%s: %s)", "> %s (%d paso%s: %s)"),
                r.title or "?", steps, (steps == 1) and "" or "s", r.chain.title or "?"
            )
            cb._txt:SetText(label)
            cb:SetScript("OnClick", function()
                local pEntry = currentPrepEntry
                ClearCardState()
                HideChainButtons()
                frame:Hide()
                if WF.DungeonPrep and WF.DungeonPrep.GuideToChainStart then
                    WF.DungeonPrep.GuideToChainStart(r, pEntry)
                end
            end)
            cb:Show()
        end
    end

    -- Compute safe height from actual wrapped string height clamped to screen height (prevents body/button overlap!)
    local minH = (h or 148) + extraChainH + extraB3H
    if body.GetStringHeight then
        local okH, sh = pcall(body.GetStringHeight, body)
        if okH and type(sh) == "number" and sh > 0 then
            minH = math.max(minH, math.ceil(sh) + 96 + extraChainH + extraB3H)
        end
    end
    local maxScreenH = math.max(320, ((UIParent and UIParent.GetHeight and UIParent:GetHeight()) or 768) - 80)
    frame:SetHeight(math.min(maxScreenH, minH))
    if _G.RunepathArmoryPopup and _G.RunepathArmoryPopup:IsShown() then
        AnchorCard()
    end

    currentOnClose = onCloseFn
    currentPriority = prio
    currentAccent = accentRGB
    currentPrepEntry = opts and opts.prepEntry or nil
    currentStickyKey = stickyKey

    local mainFontSz = (opts and opts.mainFontSz) or 12.5
    SetBtnFontSize(btn1, mainFontSz)
    SetBtnFontSize(btn2, mainFontSz)

    if b1Label and b1Fn then
        SetBtnText(btn1, b1Label)
        btn1:SetScript("OnClick", function()
            ClearCardState()
            HideChainButtons()
            frame:Hide()
            b1Fn()
        end)
        btn1:ClearAllPoints()
        btn1:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, mainBtnY)
        btn1:SetWidth((b2Label and b2Fn) and BTN_W_TWO or BTN_W_ONE)
        btn1:Show()
    else
        btn1:Hide()
    end

    if b2Label and b2Fn then
        SetBtnText(btn2, b2Label)
        btn2:SetScript("OnClick", function()
            ClearCardState()
            HideChainButtons()
            frame:Hide()
            b2Fn()
        end)
        btn2:ClearAllPoints()
        btn2:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, mainBtnY)
        btn2:SetWidth(BTN_W_TWO)
        btn2:Show()
    else
        btn2:Hide()
    end

    if hasB3 then
        SetBtnText(btn3, b3Label)
        btn3:SetScript("OnClick", function()
            ClearCardState()
            HideChainButtons()
            frame:Hide()
            b3Fn()
        end)
        btn3:ClearAllPoints()
        btn3:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, 10)
        btn3:SetWidth(hasB4 and BTN_W_TWO or BTN_W_ONE)
        btn3:Show()
    else
        btn3:Hide()
    end

    if hasB4 then
        SetBtnText(btn4, b4Label)
        btn4:SetScript("OnClick", function()
            ClearCardState()
            HideChainButtons()
            frame:Hide()
            b4Fn()
        end)
        btn4:ClearAllPoints()
        btn4:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 10)
        btn4:SetWidth(BTN_W_TWO)
        btn4:Show()
    else
        btn4:Hide()
    end

    ApplyCardTheme(accentRGB)
    if WF.Theme and WF.Theme.Anim then WF.Theme.Anim.Show(frame, "pop") else frame:Show() end
    return true
end

-- 1. Dungeon Prep checklist with dual travel-optimized auto modes (without vs including chains)
function CP.ShowDungeonPrep(prep)
    local d = prep.entry
    local dName = WF.L(d.en, d.es)
    local DP = WF.DungeonPrep
    local planDirect = (DP and DP.ComputeOptimalOrder) and DP.ComputeOptimalOrder(prep, false) or nil
    local planAll    = (DP and DP.ComputeOptimalOrder) and DP.ComputeOptimalOrder(prep, true) or nil
    local nDirect = planDirect and planDirect.questCount or (prep.missing or 0)
    local nAll    = planAll and planAll.questCount or nDirect
    local minDirect = (nDirect > 0 and planDirect and planDirect.estMinutes and planDirect.estMinutes > 0) and planDirect.estMinutes or 1
    local minAll    = (nAll > 0 and planAll and planAll.estMinutes and planAll.estMinutes > 0) and planAll.estMinutes or 1
    local nChainAdd = math.max(0, nAll - nDirect)
    local nChainsInLog = (prep.chainsInLog or 0)
    local hasDualAuto = (nDirect > 0 and nChainAdd > 0)
    local hasChainsOnly = (nDirect == 0 and nAll > 0)
    local hasInLogChainsOnly = (nDirect == 0 and nAll == 0 and nChainsInLog > 0)

    local lines = {}
    if hasDualAuto then
        lines[#lines + 1] = string.format(
            WF.L("Optimal route for |cFFFFFFFF%s|r — %d direct (~%dm) | %d w/ chains (~%dm):",
                 "Ruta óptima para |cFFFFFFFF%s|r — %d sin cad. (~%dm) | %d con cad. (~%dm):"),
            dName, nDirect, minDirect, nAll, minAll
        )
    elseif hasChainsOnly then
        lines[#lines + 1] = string.format(
            WF.L("Only chain starters left for |cFFFFFFFF%s|r (%d · ~%dm):",
                 "Solo quedan inicios de cadena para |cFFFFFFFF%s|r (%d · ~%dm):"),
            dName, nAll, minAll
        )
    elseif hasInLogChainsOnly then
        lines[#lines + 1] = string.format(
            WF.L("%d chain quest(s) left in your log to complete |cFFFFFFFF%s|r:",
                 "Te faltan %d cadena(s) en tu diario para completar |cFFFFFFFF%s|r:"),
            nChainsInLog, dName
        )
    elseif nDirect > 0 then
        lines[#lines + 1] = string.format(
            WF.L("Optimal order for |cFFFFFFFF%s|r (|cFFFFD166%d|r · ~%dm):",
                 "Orden óptimo para |cFFFFFFFF%s|r (|cFFFFD166%d|r · ~%dm):"),
            dName, nDirect, minDirect
        )
    else
        lines[#lines + 1] = string.format(
            WF.L("No unaccepted pickups left for |cFFFFFFFF%s|r.",
                 "No quedan misiones por recoger para |cFFFFFFFF%s|r."),
            dName
        )
    end

    -- Show first 5 pickups in exact calculated travel order (skipping duplicate chainBtns)
    local shownOrder = 0
    local previewItems = (nDirect > 0 and planDirect and planDirect.items)
        or (hasChainsOnly and planAll and planAll.items) or {}
    for i = 1, #previewItems do
        if shownOrder < 5 then
            shownOrder = shownOrder + 1
            local it = previewItems[i]
            local zone = (it.pickup and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(it.pickup.mapID)) or ""
            local zTxt = (zone ~= "") and (" |cFF9AA0AA(" .. zone .. ")|r") or ""
            local col = it.isChain and "|cFFD8A4FF" or "|cFFFFD166"
            lines[#lines + 1] = string.format("%s%d.|r %s%s", col, shownOrder, it.title, zTxt)
        end
    end
    local extra = math.max(0, #previewItems - shownOrder)
    if extra > 0 then
        lines[#lines + 1] = string.format(WF.L("|cFF9AA0AA... and %d more|r", "|cFF9AA0AA... y %d más|r"), extra)
    end

    local chainLogSet = {}
    if prep.chainInLogList then
        for i = 1, #prep.chainInLogList do
            local cid = prep.chainInLogList[i].questID
            if cid then chainLogSet[cid] = true end
        end
    end
    local shownOther = 0
    for i = 1, #prep.list do
        local r = prep.list[i]
        if shownOther < 2 and not (r.questID and chainLogSet[r.questID]) then
            if r.status == "ready" then
                shownOther = shownOther + 1
                lines[#lines + 1] = string.format("|cFF6EE7B7[?]|r %s |cFF9AA0AA(%s)|r", r.title, WF.L("Ready", "Lista"))
            elseif r.status == "active" then
                shownOther = shownOther + 1
                lines[#lines + 1] = string.format("|cFF7EC8FF[•]|r %s |cFF9AA0AA(%s)|r", r.title, WF.L("In log", "En diario"))
            end
        end
    end

    local directStarterSet = {}
    if planDirect and planDirect.items then
        for i = 1, #planDirect.items do
            local qid = planDirect.items[i].questID
            if qid then directStarterSet[qid] = true end
        end
    end
    local chainRows = {}
    local shownChainTxt = 0
    local unstartedChains = 0
    for i = 1, #prep.list do
        local r = prep.list[i]
        if r.status == "chain" and r.chain then
            local cq = r.chain.questID
            if r.chain.pickup and (not r.chain.inLog) and (not (cq and directStarterSet[cq])) then
                unstartedChains = unstartedChains + 1
                if #chainRows < 2 then chainRows[#chainRows + 1] = r end
            elseif r.chain.inLog and shownChainTxt < 2 then
                shownChainTxt = shownChainTxt + 1
                lines[#lines + 1] = string.format("|cFFD8A4FF[%s]|r %s |cFF9AA0AA(%s)|r", WF.L("Chain", "Cadena"), r.title, WF.L("chain in log", "cadena en diario"))
            end
        end
    end
    if #chainRows > 0 then
        lines[#lines + 1] = string.format(
            WF.L("|cFFD8A4FFOr jump to a single chain (%d):|r",
                 "|cFFD8A4FFO ir a una cadena suelta (%d):|r"),
            unstartedChains
        )
    end
    local extraChains = math.max(0, unstartedChains - #chainRows)
    if extraChains > 0 then
        lines[#lines + 1] = string.format(
            WF.L("|cFF9AA0AA... +%d more chain quest(s)|r", "|cFF9AA0AA... +%d misión(es) por cadena|r"),
            extraChains
        )
    end

    local h = 104 + (#lines * 19)

    local function GoDirect()
        if DP and DP.StartOptimizedPrep then
            DP.StartOptimizedPrep(prep, false)
        elseif DP and DP.GuideToNextMissing then
            DP.GuideToNextMissing(prep, false)
        end
    end
    local function GoAll()
        if DP and DP.StartOptimizedPrep then
            DP.StartOptimizedPrep(prep, true)
        elseif DP and DP.GuideToNextMissing then
            DP.GuideToNextMissing(prep, true)
        end
    end
    local function GoEntrance()
        if DP and DP.BeginEntranceTravel then
            DP.BeginEntranceTravel(d)
        elseif WF.Places and WF.Places.GoToPlace then
            WF.Places.GoToPlace(d, true)
        end
    end

    if hasDualAuto then
        local noChainLbl = string.format(WF.L("No chain (%d · ~%dm)", "Sin cad. (%d · ~%dm)"), nDirect, minDirect)
        local wChainLbl  = string.format(WF.L("W/ chain (%d · ~%dm)", "Con cad. (%d · ~%dm)"), nAll, minAll)
        return Present(
            WF.L("DUNGEON PREP", "PREP. MAZMORRA"),
            table.concat(lines, "\n"),
            math.min(360, math.max(168, h)),
            noChainLbl,
            GoDirect,
            wChainLbl,
            GoAll,
            { 0.96, 0.78, 0.28 },
            nil,
            PRIO_MEDIUM,
            chainRows,
            WF.L("Go to Entrance", "Ir a la entrada"),
            GoEntrance,
            WF.L("Keep my route", "Seguir con mi ruta"),
            function() end,
            { prepEntry = d, mainFontSz = 11.5 }
        )
    end

    if hasChainsOnly or hasInLogChainsOnly then
        local wChainLbl = hasInLogChainsOnly
            and string.format(WF.L("Finish chains (%d)", "Completar cadenas (%d)"), nChainsInLog)
            or string.format(WF.L("Start chains (%d · ~%dm)", "Con cadenas (%d · ~%dm)"), nAll, minAll)
        return Present(
            WF.L("DUNGEON PREP", "PREP. MAZMORRA"),
            table.concat(lines, "\n"),
            math.min(360, math.max(168, h)),
            wChainLbl,
            GoAll,
            WF.L("Go to Entrance", "Ir a la entrada"),
            GoEntrance,
            { 0.96, 0.78, 0.28 },
            nil,
            PRIO_MEDIUM,
            chainRows,
            WF.L("Keep my normal route", "Seguir con mi ruta normal"),
            function() end,
            nil, nil,
            { prepEntry = d, mainFontSz = 11.5 }
        )
    end

    if nDirect == 0 then
        return Present(
            WF.L("DUNGEON PREP", "PREP. MAZMORRA"),
            table.concat(lines, "\n"),
            math.min(340, math.max(152, h)),
            WF.L("Go to Entrance", "Ir a la entrada"),
            GoEntrance,
            WF.L("Keep my route", "Seguir con mi ruta"),
            function() end,
            { 0.43, 0.90, 0.72 },
            nil,
            PRIO_MEDIUM,
            chainRows,
            nil, nil, nil, nil,
            { prepEntry = d }
        )
    end

    local pickLabel = (nDirect == 1)
        and WF.L("Get 1 Quest", "Coger la misión")
        or string.format(WF.L("Auto: %d (~%dm)", "Auto: %d (~%dm)"), nDirect, minDirect)
    return Present(
        WF.L("DUNGEON PREP", "PREP. MAZMORRA"),
        table.concat(lines, "\n"),
        math.min(340, math.max(162, h)),
        pickLabel,
        (unstartedChains == 0) and GoAll or GoDirect,
        WF.L("Go to Entrance", "Ir a la entrada"),
        GoEntrance,
        { 0.96, 0.78, 0.28 },
        nil,
        PRIO_MEDIUM,
        chainRows,
        WF.L("Keep my normal route", "Seguir con mi ruta normal"),
        function() end,
        nil, nil,
        { prepEntry = d }
    )
end

-- 1b. All Dungeon Prep pickups collected: celebrate cleanly, OR warn honestly when outdoor chains remain incomplete!
function CP.ShowDungeonReady(entry, chainRemaining, pendingChains)
    if not entry then return false end
    local dName = WF.L(entry.en, entry.es)
    local function ResumeGuide()
        if WF.DungeonPrep and WF.DungeonPrep.StopTracking then
            WF.DungeonPrep.StopTracking(false)
        elseif WF.Places and WF.Places.CancelTempTravel then
            WF.Places.CancelTempTravel(false)
        end
    end
    local hasPending = (type(pendingChains) == "table" and #pendingChains > 0)
    local title, msg, h, btnGo, acc
    if hasPending then
        title = WF.L("CHAINS LEFT: ", "CADENAS PENDIENTES: ") .. dName
        local lines = {}
        for i = 1, math.min(4, #pendingChains) do
            lines[#lines + 1] = "• |cFFD8A4FF" .. tostring(pendingChains[i].title or "?") .. "|r"
        end
        msg = string.format(
            WF.L("All pickups for |cFFFFFFFF%s|r are done, but %d chain quest(s) are still incomplete in your log:\n%s",
                 "Ya recogiste las misiones directas de |cFFFFFFFF%s|r, pero te faltan %d cadena(s) por completar fuera:\n%s"),
            dName, #pendingChains, table.concat(lines, "\n")
        )
        h = 156 + math.min(4, #pendingChains) * 14
        btnGo = WF.L("Go anyway", "Ir igualmente")
        acc = { 0.85, 0.64, 1.00 }
    else
        title = WF.L("READY: ", "¡LISTO: ") .. dName .. "!"
        msg = string.format(
            WF.L("Congratulations! You now have all available quests for |cFFFFFFFF%s|r.\nHead there now or return to your guide?",
                 "¡Enhorabuena! Ya tienes todas las misiones disponibles para |cFFFFFFFF%s|r.\n¿Ir ahora o seguir con tu guía?"),
            dName
        )
        if chainRemaining and chainRemaining > 0 then
            msg = msg .. "\n" .. string.format(
                WF.L("|cFFD8A4FFNote:|r %d more quest(s) require an earlier chain.",
                     "|cFFD8A4FFNota:|r faltan %d misión(es) bloqueadas por cadena previa."),
                chainRemaining
            )
        end
        h = (chainRemaining and chainRemaining > 0) and 164 or 146
        btnGo = WF.L("Go to Dungeon", "Ir a la mazmorra")
        acc = { 0.43, 0.90, 0.72 }
    end
    return Present(
        title,
        msg,
        h,
        btnGo,
        function()
            if WF.DungeonPrep and WF.DungeonPrep.BeginEntranceTravel then
                WF.DungeonPrep.BeginEntranceTravel(entry)
            elseif WF.Places and WF.Places.GoToPlace then
                WF.Places.GoToPlace(entry, true)
            end
        end,
        WF.L("Continue Guide", "Seguir con mi guía"),
        ResumeGuide,
        acc,
        ResumeGuide,
        PRIO_STICKY,
        nil, nil, nil, nil, nil,
        { stickyKey = "ready:" .. tostring(entry.key) }
    )
end

-- 2. Group Quest Share prompt on dungeon entry
function CP.ShowShareQuests(instName)
    local txt = string.format(
        WF.L("Entered |cFFFFFFFF%s|r with a group.\nShare your quest-log quests with your party?",
             "Has entrado en |cFFFFFFFF%s|r en grupo.\n¿Compartir tus misiones con el grupo?"),
        instName
    )
    return Present(
        WF.L("RUNEPATH COMPANION", "RUNEPATH COMPANION"),
        txt,
        136,
        WF.L("Share Quests", "Compartir"),
        function()
            if WF.DungeonPrep and WF.DungeonPrep.ShareGroupQuests then
                WF.DungeonPrep.ShareGroupQuests()
            end
        end,
        WF.L("Not Now", "Ahora no"),
        function() end,
        { 0.35, 0.85, 1.00 },
        nil,
        PRIO_MEDIUM
    )
end

-- 3. Low-Rank Spell Bar alert
function CP.ShowLowRanks(list)
    local lines = {
        string.format(
            WF.L("You have |cFFFFD166%d|r spell(s) on your bars below max rank:",
                 "Tienes |cFFFFD166%d|r hechizo(s) en tus barras con rango antiguo:"),
            #list
        ),
    }
    for i = 1, math.min(5, #list) do
        local e = list[i]
        lines[#lines + 1] = string.format("|cFFFFFFFF%s|r  |cFF9AA0AAR%d ->|r |cFF6EE7B7R%d|r", e.name, e.oldRank, e.newRank)
    end
    if #list > 5 then
        lines[#lines + 1] = string.format(WF.L("|cFF9AA0AA... and %d more|r", "|cFF9AA0AA... y %d más|r"), #list - 5)
    end
    local h = 104 + (#lines * 19)
    return Present(
        WF.L("LOW-RANK SPELLS", "RANGOS ANTIGUOS"),
        table.concat(lines, "\n"),
        math.min(290, math.max(146, h)),
        WF.L("Got It", "Entendido"),
        function() end,
        WF.L("Ignore Today", "Ignorar hoy"),
        function()
            if WF.db then
                local today = (date and date("%Y-%m-%d")) or "1"
                WF.db.ignoredLowRank = WF.db.ignoredLowRank or {}
                for i = 1, #list do WF.db.ignoredLowRank[list[i].name] = today end
            end
        end,
        { 1.00, 0.62, 0.22 },
        nil,
        PRIO_SOFT
    )
end

-- 4. Leftover Quest Items in bags
function CP.ShowLeftover(list)
    local lines = {
        string.format(
            WF.L("Found |cFF6EE7B7%d|r leftover quest item(s) from finished quests:",
                 "Tienes |cFF6EE7B7%d|r objeto(s) sobrantes de misiones ya hechas:"),
            #list
        ),
    }
    for i = 1, math.min(5, #list) do
        local it = list[i]
        lines[#lines + 1] = "• " .. (it.link or it.name)
    end
    if #list > 5 then
        lines[#lines + 1] = string.format(WF.L("|cFF9AA0AA... and %d more|r", "|cFF9AA0AA... y %d más|r"), #list - 5)
    end
    local h = 104 + (#lines * 19)
    return Present(
        WF.L("BAG CLEANUP", "LIMPIEZA DE BOLSAS"),
        table.concat(lines, "\n"),
        math.min(290, math.max(146, h)),
        WF.L("Safe to Toss", "Entendido"),
        function() end,
        nil, nil,
        { 0.43, 0.90, 0.72 },
        nil,
        PRIO_SOFT
    )
end

-- 5. Nearby Library Book / Treasure alert
function CP.ShowDiscovery(entry, dist)
    local isBook = (entry.kind == "book")
    local title = isBook and WF.L("LIBRARY BOOK NEARBY", "LIBRO CERCA") or WF.L("TREASURE NEARBY", "TESORO CERCA")
    local txt = string.format(
        WF.L("|cFFFFFFFF%s|r (~%d yd away).\nWant Runepath to guide you there?",
             "|cFFFFFFFF%s|r (~%d yd).\n¿Quieres que Runepath te guíe?"),
        entry.name, dist or 0
    )
    return Present(
        title, txt, 138,
        WF.L("Guide Me", "Llévame"),
        function()
            if WF.Places and WF.Places.GoToPlace then
                WF.Places.GoToPlace({
                    key      = "disc_" .. tostring(entry.oid),
                    en       = entry.name,
                    es       = entry.name,
                    mapID    = entry.mapID,
                    x        = entry.x,
                    y        = entry.y,
                    noRecent = true,
                }, true)
            end
        end,
        WF.L("Dismiss", "Cerrar"),
        function() end,
        isBook and { 0.82, 0.48, 1.00 } or { 1.00, 0.84, 0.30 },
        nil,
        PRIO_SOFT
    )
end

-- 6. Friendly Buff Thanks (1-click whisper w/ Runepath branding)
function CP.ShowBuffThanks(srcName, spellName)
    local txt = string.format(
        WF.L("|cFFFFFFFF%s|r buffed you with |cFF7EC8FF%s|r.\nSend a friendly thank-you whisper?",
             "|cFFFFFFFF%s|r te puso |cFF7EC8FF%s|r.\n¿Enviar las gracias por susurro?"),
        srcName, spellName
    )
    return Present(
        WF.L("NICE BUFF!", "¡BUEN BUFF!"),
        txt, 138,
        WF.L("Say Thanks", "Dar gracias"),
        function()
            if WF.Companion and WF.Companion.SendBuffThanks then
                WF.Companion.SendBuffThanks(srcName, spellName)
            end
        end,
        WF.L("Dismiss", "Cerrar"),
        function() end,
        { 0.35, 0.85, 1.00 },
        nil,
        PRIO_SOFT
    )
end

-- 7. Level-Up Trainer Helper
function CP.ShowLevelUp(newLevel)
    local txt = string.format(
        WF.L("Congratulations on |cFFFFD166Level %d|r!\nVisit your Class Trainer for new spells or ranks?",
             "¡Enhorabuena por el |cFFFFD166Nivel %d|r!\n¿Quieres ir a tu instructor para aprender rangos nuevos?"),
        newLevel or 0
    )
    return Present(
        WF.L("LEVEL UP!", "¡SUBIDA DE NIVEL!"),
        txt, 138,
        WF.L("Go to Trainer", "Ir al instructor"),
        function()
            if WF.Companion and WF.Companion.RouteToClassTrainer then
                WF.Companion.RouteToClassTrainer()
            end
        end,
        WF.L("Later", "Luego"),
        function() end,
        { 1.00, 0.84, 0.30 },
        nil,
        PRIO_SOFT
    )
end

WF.On("THEME_CHANGED", function()
    if frame:IsShown() then ApplyCardTheme(currentAccent) end
end)
