-- =============================================================================
-- Runepath // ZoneDungeonPill (Discreet, Persistent Current-Zone Dungeon Pill)
--   * Docked cleanly right beneath GuideFrame's XP / Mode / Services strip.
--   * Shows dungeon(s) located in the player's CURRENT zone with NO hard level
--     cutoff (player decides!). Displays level range & pending quest/chain info.
--   * Single dungeon: Left-click opens DungeonPrep (or goes to entrance if 0);
--     Right-click hides that dungeon for this character (`/rp dungeonpills` resets).
--   * Multiple dungeons (Tirisfal, Barrens, Feralas, Searing Gorge, EPL): opens
--     a sleek theme-reactive picker right below (or above!) the pill.
--   * Zero OnUpdate CPU: refreshes purely on coalesced events & theme/locale.
-- =============================================================================

local _, WF = ...

local ZP = {}
WF.ZoneDungeonPill = ZP

local PILL_H = 20
local MENU_W = 316
local ROW_H  = 26

-- Compact collapsible dungeon mini-tab docked at bottom-right beneath GuideFrame
local pill = CreateFrame("Button", "RunepathZoneDungeonPill", UIParent, "BackdropTemplate")
pill:SetSize(112, PILL_H)
pill:SetFrameStrata("MEDIUM")
pill:SetFrameLevel(18)
pill:SetClampedToScreen(true)
pill:RegisterForClicks("LeftButtonUp", "RightButtonUp")
pill:Hide()

local accentBar = pill:CreateTexture(nil, "OVERLAY")
accentBar:SetWidth(2.5)
accentBar:SetPoint("TOPLEFT", pill, "TOPLEFT", 1, -1)
accentBar:SetPoint("BOTTOMLEFT", pill, "BOTTOMLEFT", 1, 1)

local pillIcon = pill:CreateTexture(nil, "OVERLAY")
pillIcon:SetSize(13, 13)
pillIcon:SetPoint("LEFT", pill, "LEFT", 7, 0)
if pillIcon.SetAtlas then
    local okA = pcall(pillIcon.SetAtlas, pillIcon, "Dungeon", false)
    if not okA then pillIcon:SetTexture("Interface\\AddOns\\Runepath\\Media\\rp_pin_danger.png") end
else
    pillIcon:SetTexture("Interface\\AddOns\\Runepath\\Media\\rp_pin_danger.png")
end

local pillHint = pill:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(pillHint, 9.5)
pillHint:SetPoint("RIGHT", pill, "RIGHT", -6, 0)
pillHint:SetJustifyH("RIGHT")

local pillLbl = pill:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(pillLbl, 10)
pillLbl:SetPoint("LEFT", pillIcon, "RIGHT", 4, 0)
pillLbl:SetJustifyH("LEFT")
pillLbl:SetWordWrap(false)

-- Multi-dungeon dropdown card (only shown when player clicks a multi-dungeon zone pill)
local menu = CreateFrame("Frame", "RunepathZoneDungeonMenu", UIParent, "BackdropTemplate")
menu:SetSize(MENU_W, 60)
menu:SetFrameStrata("DIALOG")
menu:SetFrameLevel(42)
menu:SetClampedToScreen(true)
menu:EnableMouse(true)
menu:Hide()
if type(UISpecialFrames) == "table" then
    local found = false
    for i = 1, #UISpecialFrames do
        if UISpecialFrames[i] == "RunepathZoneDungeonMenu" then found = true; break end
    end
    if not found then UISpecialFrames[#UISpecialFrames + 1] = "RunepathZoneDungeonMenu" end
end

local menuHdr = menu:CreateFontString(nil, "OVERLAY")
WF.Theme.SetFont(menuHdr, 10)
menuHdr:SetPoint("TOPLEFT", menu, "TOPLEFT", 10, -7)
menuHdr:SetPoint("RIGHT", menu, "RIGHT", -28, 0)
menuHdr:SetJustifyH("LEFT")
menuHdr:SetWordWrap(false)

local menuClose = WF.Theme.CreateCloseButton(menu, 18, function() menu:Hide() end)
menuClose:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -6, -5)

local menuRows = {}
local currentItems = {} -- { { entry, prep, inRange, missing, chains }, ... }
local lastMapID = nil
local guideHooked = false
local pendingRefresh = false

local function GetCurrentMapID()
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, mid = pcall(C_Map.GetBestMapForUnit, "player")
        if ok and type(mid) == "number" and not (WF.IsSecret and WF.IsSecret(mid)) then
            return mid
        end
    end
    return nil
end

local function IsDungeonInRange(entry, pLvl)
    local minL = entry.minL or 1
    local maxL = tonumber(entry.lvl and entry.lvl:match("%-(%d+)")) or (minL + 8)
    return (pLvl >= (minL - 2)) and (pLvl <= (maxL + 4))
end

local function CollectZoneDungeons(mapID)
    local out = {}
    if not (mapID and WF.Places and type(WF.Places.DUNGEONS) == "table") then return out end
    local hidden = WF.char and WF.char.hiddenDungeonPills
    local pLvl = (UnitLevel and UnitLevel("player")) or 1
    local DP = WF.DungeonPrep

    for i = 1, #WF.Places.DUNGEONS do
        local d = WF.Places.DUNGEONS[i]
        if d.mapID == mapID and not (hidden and hidden[d.key]) then
            local prep = (DP and DP.GetQuestsForDungeon) and DP.GetQuestsForDungeon(d, true) or nil
            local missing = prep and (prep.missing or 0) or 0
            local chains = prep and (prep.chains or 0) or 0
            local inRange = IsDungeonInRange(d, pLvl)
            out[#out + 1] = {
                entry   = d,
                prep    = prep,
                missing = missing,
                chains  = chains,
                inRange = inRange,
            }
        end
    end

    table.sort(out, function(a, b)
        if a.inRange ~= b.inRange then return a.inRange end
        local qa = (a.missing + a.chains) > 0
        local qb = (b.missing + b.chains) > 0
        if qa ~= qb then return qa end
        return (a.entry.minL or 0) < (b.entry.minL or 0)
    end)
    return out
end

local function OpenDungeonItem(item)
    if not item or not item.entry then return end
    menu:Hide()
    -- If user explicitly clicks a dungeon pill while a stale Ready card is open, dismiss the sticky card first
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    if (item.missing > 0 or item.chains > 0) and WF.DungeonPrep and WF.DungeonPrep.OpenOrRoute then
        if WF.DungeonPrep.OpenOrRoute(item.entry) then return end
        -- If blocked by a non-ready sticky popup, do not silently fall through to GoToPlace
        if WF.CompanionPopup and WF.CompanionPopup.GetPriority and WF.CompanionPopup.GetPriority() >= 3 then
            return
        end
    end
    if WF.Places and WF.Places.GoToPlace then
        WF.Places.GoToPlace(item.entry, true)
    end
end

local function HideDungeonForChar(entry)
    if not (entry and entry.key and WF.char) then return end
    WF.char.hiddenDungeonPills = WF.char.hiddenDungeonPills or {}
    WF.char.hiddenDungeonPills[entry.key] = true
    local dName = WF.L(entry.en, entry.es)
    WF.Print(string.format(
        WF.L("Hidden zone pill for |cFFFFFFFF%s|r on this character. Type |cFFFFD166/rp dungeonpills|r to restore.",
             "Píldora oculta para |cFFFFFFFF%s|r en este personaje. Usa |cFFFFD166/rp dungeonpills|r para restaurarla."),
        dName
    ))
    -- Keep multi-dungeon menu open & re-render (5 -> 4 -> 3 -> 2), closing cleanly at 1 or 0!
    ZP.Refresh()
end

local function EnsureGuideHooks()
    local gf = _G.RunepathGuideFrame
    if gf and not guideHooked and gf.HookScript then
        guideHooked = true
        gf:HookScript("OnHide", function()
            pill:Hide()
            menu:Hide()
        end)
        gf:HookScript("OnShow", function()
            ZP.Refresh()
        end)
    end
end

local pillBaseAlpha = 0.94

local function AnchorPill()
    local gf = _G.RunepathGuideFrame
    local svc = _G.RunepathServicesDockButton
    local paused = (WF.db and WF.db.routePaused == true)
    pill:ClearAllPoints()
    if (not paused) and svc and svc.IsShown and svc:IsShown() and (not svc.GetNumPoints or (svc:GetNumPoints() or 0) > 0) then
        pill:SetPoint("TOPRIGHT", svc, "BOTTOMRIGHT", 0, -3)
    elseif gf then
        pill:SetPoint("TOPRIGHT", gf, "BOTTOMRIGHT", 0, paused and -3 or -25)
    end
end

local function UpdateMiniTabToggleVisual()
    local open = menu:IsShown()
    pillHint:SetText(open and "^" or "v")
    pill:SetAlpha(open and 1.0 or pillBaseAlpha)
end

menu:SetScript("OnHide", function()
    UpdateMiniTabToggleVisual()
end)

local function ApplyPillTheme(highlighted)
    local p = WF.Theme.Get()
    local isLight = (p.isLight == true)
    local gold = isLight and p.accent or { 0.96, 0.78, 0.28 }
    local acc = highlighted and gold or p.border
    local bg = p.surface or p.header or p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.90 }
    end
    WF.Theme.StyleBox(pill, bg, acc, math.max(0.86, WF.Theme.GetOpacity() * 0.94))
    accentBar:SetColorTexture(acc[1], acc[2], acc[3], highlighted and 0.95 or 0.45)
    local txtCol = highlighted and p.text or p.textDim
    pillLbl:SetTextColor(txtCol[1], txtCol[2], txtCol[3])
    pillHint:SetTextColor(acc[1], acc[2], acc[3])
    pillBaseAlpha = highlighted and 0.94 or 0.62
    UpdateMiniTabToggleVisual()
    if WF.Theme.ApplyFontShadow then
        WF.Theme.ApplyFontShadow(pillLbl, isLight)
        WF.Theme.ApplyFontShadow(pillHint, isLight)
    end
end

local function EnsureMenuRow(idx)
    if menuRows[idx] then return menuRows[idx] end
    local row = CreateFrame("Button", nil, menu, "BackdropTemplate")
    row:SetSize(MENU_W - 16, ROW_H)
    row:SetPoint("TOPLEFT", menu, "TOPLEFT", 8, -26 - (idx - 1) * (ROW_H + 3))
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local nameTxt = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(nameTxt, 11)
    nameTxt:SetPoint("LEFT", row, "LEFT", 8, 0)
    nameTxt:SetJustifyH("LEFT")
    nameTxt:SetWordWrap(false)

    local badgeTxt = row:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(badgeTxt, 10)
    badgeTxt:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    badgeTxt:SetJustifyH("RIGHT")

    nameTxt:SetPoint("RIGHT", badgeTxt, "LEFT", -6, 0)

    row._name = nameTxt
    row._badge = badgeTxt
    row:SetScript("OnEnter", function(self) self:SetAlpha(1.0) end)
    row:SetScript("OnLeave", function(self) self:SetAlpha(0.92) end)
    row:SetAlpha(0.92)
    menuRows[idx] = row
    return row
end

local function RenderMenu()
    local p = WF.Theme.Get()
    local isLight = (p.isLight == true)
    local acc = isLight and p.accent or { 0.96, 0.78, 0.28 }
    local bg = p.bg
    if p.hudMode or (bg[4] or 1) < 0.7 then
        bg = { bg[1], bg[2], bg[3], 0.94 }
    end
    WF.Theme.StyleBox(menu, bg, acc, math.max(0.92, WF.Theme.GetOpacity()))
    menuClose:ApplyTheme()
    menuHdr:SetTextColor(acc[1], acc[2], acc[3])
    local zName = (lastMapID and WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(lastMapID)) or WF.L("This zone", "Esta zona")
    menuHdr:SetText(string.format(WF.L("DUNGEONS IN %s", "MAZMORRAS EN %s"), zName))
    if WF.Theme.ApplyFontShadow then
        WF.Theme.ApplyFontShadow(menuHdr, isLight)
    end

    for i = 1, #menuRows do menuRows[i]:Hide() end
    for i = 1, #currentItems do
        local it = currentItems[i]
        local row = EnsureMenuRow(i)
        local d = it.entry
        local rowAcc = it.inRange and acc or p.border
        local rbg = p.surface or p.header or bg
        if p.hudMode or (rbg[4] or 1) < 0.7 then
            rbg = { rbg[1], rbg[2], rbg[3], 0.90 }
        end
        WF.Theme.StyleBox(row, rbg, rowAcc, 0.92)
        row:SetAlpha(0.92)
        local dName = WF.L(d.en, d.es)
        local lvlStr = d.lvl and (" (" .. d.lvl .. ")") or ""
        row._name:SetText(dName .. lvlStr)
        local nc = it.inRange and p.text or p.textDim
        row._name:SetTextColor(nc[1], nc[2], nc[3])

        local bStr, bc
        if it.missing > 0 and it.chains > 0 then
            bStr = string.format("%d +%dc", it.missing, it.chains)
            bc = acc
        elseif it.missing > 0 then
            bStr = string.format(WF.L("%d q", "%d mis."), it.missing)
            bc = acc
        elseif it.chains > 0 then
            bStr = string.format("+%dc", it.chains)
            bc = isLight and { 0.42, 0.18, 0.54 } or { 0.85, 0.64, 1.00 }
        else
            bStr = WF.L("Entrance", "Entrada")
            bc = p.textDim
        end
        row._badge:SetText(bStr)
        row._badge:SetTextColor(bc[1], bc[2], bc[3])
        if WF.Theme.ApplyFontShadow then
            WF.Theme.ApplyFontShadow(row._name, isLight)
            WF.Theme.ApplyFontShadow(row._badge, isLight)
        end
        row:SetScript("OnClick", function(_, btn)
            if btn == "RightButton" then
                HideDungeonForChar(d)
            else
                OpenDungeonItem(it)
            end
        end)
        row:Show()
    end

    local mh = 32 + #currentItems * (ROW_H + 3) + 6
    menu:SetHeight(mh)
    menu:ClearAllPoints()
    local b = pill.GetBottom and pill:GetBottom() or nil
    if b and (b - mh - 4) < 0 then
        menu:SetPoint("BOTTOMRIGHT", pill, "TOPRIGHT", 0, 4)
    else
        menu:SetPoint("TOPRIGHT", pill, "BOTTOMRIGHT", 0, -4)
    end
    menu:Show()
    UpdateMiniTabToggleVisual()
end

pill:SetScript("OnClick", function(_, btn)
    if #currentItems == 0 then return end
    if btn == "RightButton" and #currentItems == 1 then
        HideDungeonForChar(currentItems[1].entry)
        return
    end
    if menu:IsShown() then
        menu:Hide()
    else
        RenderMenu()
    end
end)

pill:SetScript("OnEnter", function(self)
    self:SetAlpha(1.0)
    if not GameTooltip or #currentItems == 0 then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    if #currentItems == 1 then
        local it = currentItems[1]
        local d = it.entry
        GameTooltip:SetText(WF.L(d.en, d.es) .. (d.lvl and (" (" .. d.lvl .. ")") or ""), 1, 0.84, 0.30)
        if it.missing > 0 or it.chains > 0 then
            GameTooltip:AddLine(string.format(
                WF.L("Available: %d | Chains: %d", "Disponibles: %d | Cadenas: %d"),
                it.missing, it.chains
            ), 0.9, 0.9, 0.9)
        else
            GameTooltip:AddLine(WF.L("No pending quests right now.", "Sin misiones pendientes ahora mismo."), 0.75, 0.75, 0.75)
        end
        GameTooltip:AddLine(WF.L("Left-click: Show / Hide dungeon", "Clic izq.: Desplegar / Ocultar mazmorra"), 0.55, 0.90, 0.72)
        GameTooltip:AddLine(WF.L("Right-click: Hide for this character", "Clic der.: Ocultar en este personaje"), 0.7, 0.7, 0.7)
    else
        GameTooltip:SetText(string.format(WF.L("%d dungeons in this zone", "%d mazmorras en esta zona"), #currentItems), 1, 0.84, 0.30)
        GameTooltip:AddLine(WF.L("Left-click: Show / Hide list", "Clic izq.: Desplegar / Ocultar lista"), 0.55, 0.90, 0.72)
    end
    GameTooltip:Show()
end)
pill:SetScript("OnLeave", function()
    UpdateMiniTabToggleVisual()
    if GameTooltip then GameTooltip:Hide() end
end)
pill:SetScript("OnHide", function(self)
    if GameTooltip and (not GameTooltip.IsOwned or GameTooltip:IsOwned(self)) then
        GameTooltip:Hide()
    end
end)

function ZP.Hide()
    pill:Hide()
    menu:Hide()
end

function ZP.ResetHidden()
    if WF.char then WF.char.hiddenDungeonPills = {} end
    ZP.Refresh()
    WF.Print(WF.L("Zone dungeon pills restored for this character.", "Píldoras de mazmorra restauradas en este personaje."))
end

function ZP.Refresh()
    EnsureGuideHooks()
    if WF.db and WF.db.companionEnabled == false then
        ZP.Hide()
        return false
    end
    -- Don't stack on top of the active DungeonPrepTracker card
    if WF.DungeonPrep and WF.DungeonPrep.HasActivePrep and WF.DungeonPrep.HasActivePrep() then
        ZP.Hide()
        return false
    end
    local gf = _G.RunepathGuideFrame
    if gf and gf.IsShown and not gf:IsShown() then
        ZP.Hide()
        return false
    end
    local mapID = GetCurrentMapID()
    if not mapID then
        ZP.Hide()
        return false
    end
    if lastMapID ~= nil and lastMapID ~= mapID and menu:IsShown() then
        menu:Hide()
    end
    lastMapID = mapID
    currentItems = CollectZoneDungeons(mapID)
    if #currentItems == 0 then
        ZP.Hide()
        return false
    end

    AnchorPill()
    local totalM, totalC, anyInRange = 0, 0, false
    for i = 1, #currentItems do
        totalM = totalM + currentItems[i].missing
        totalC = totalC + currentItems[i].chains
        if currentItems[i].inRange then anyInRange = true end
    end
    local highlighted = anyInRange or (totalM > 0)

    local baseTxt = (#currentItems == 1)
        and WF.L("Dungeon", "Mazmorra")
        or string.format(WF.L("Dungeons (%d)", "Mazmorras (%d)"), #currentItems)
    local qSuffix = ""
    if totalM > 0 and totalC > 0 then
        qSuffix = string.format(" · %d+%dc", totalM, totalC)
    elseif totalM > 0 then
        qSuffix = string.format(" · %d", totalM)
    elseif totalC > 0 then
        qSuffix = string.format(" · +%dc", totalC)
    end
    pillLbl:SetText(baseTxt .. qSuffix)
    local lblW = math.ceil(pillLbl:GetStringWidth() or 64)
    pill:SetWidth(math.max(96, math.min(182, lblW + 38)))

    if menu:IsShown() then RenderMenu() end
    ApplyPillTheme(highlighted)
    pill:Show()
    return true
end

local function ScheduleRefresh(delay)
    if not (C_Timer and C_Timer.After) then
        ZP.Refresh()
        return
    end
    if pendingRefresh then return end
    pendingRefresh = true
    C_Timer.After(delay or 0.45, function()
        pendingRefresh = false
        ZP.Refresh()
    end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("QUEST_ACCEPTED")
ev:RegisterEvent("QUEST_TURNED_IN")
ev:SetScript("OnEvent", function()
    ScheduleRefresh(0.35)
end)

WF.On("THEME_CHANGED", function()
    if pill:IsShown() or menu:IsShown() then ZP.Refresh() end
end)
WF.On("LOCALE_CHANGED", function()
    if pill:IsShown() or menu:IsShown() then ZP.Refresh() end
end)
WF.On("STATE_CHANGED", function()
    ScheduleRefresh(0.45)
end)
