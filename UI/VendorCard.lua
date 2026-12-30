-- =============================================================================
-- Runepath // VendorCard (1-Click Merchant Shopping List Companion)
-- Docks cleanly beside MerchantFrame ONLY when the open vendor actually sells
-- an item needed by WF.Router.GetShoppingList(). Never buys automatically:
-- every purchase requires an explicit click from the player.
-- =============================================================================

local _, WF = ...

local VC = {}
WF.VendorCard = VC

local MAX_ROWS = 5
local ROW_H = 38
local card = nil
local rows = {}
local artTex = nil
local titleLbl = nil
local subLbl = nil
local footerLbl = nil

local function GetItemIDFromLink(link)
    if type(link) ~= "string" or (WF.IsSecret and WF.IsSecret(link)) then return nil end
    return tonumber(link:match("item:(%d+)"))
end

local function FormatCoins(copper)
    copper = math.floor(tonumber(copper) or 0)
    if GetCoinTextureString then
        local ok, s = pcall(GetCoinTextureString, copper, 11)
        if ok and type(s) == "string" and s ~= "" then return s end
    end
    local g = math.floor(copper / 10000)
    local sv = math.floor((copper % 10000) / 100)
    local c = copper % 100
    if g > 0 then return string.format("%dg %ds %dc", g, sv, c) end
    if sv > 0 then return string.format("%ds %dc", sv, c) end
    return string.format("%dc", c)
end

local function BuildCard()
    if card then return card end
    card = CreateFrame("Frame", "RunepathVendorCard", UIParent, "BackdropTemplate")
    card:SetSize(278, 120)
    card:SetFrameStrata("HIGH")
    card:SetFrameLevel(20)
    card:SetClampedToScreen(true)
    card:Hide()

    artTex = card:CreateTexture(nil, "BACKGROUND", nil, 1)
    artTex:SetPoint("TOPLEFT", card, "TOPLEFT", 3, -3)
    artTex:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -3, 3)

    titleLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(titleLbl, 12)
    titleLbl:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -10)
    titleLbl:SetPoint("TOPRIGHT", card, "TOPRIGHT", -28, -10)
    titleLbl:SetJustifyH("LEFT")

    local closeBtn = WF.Theme.CreateCloseButton(card, 20, function() card:Hide() end)
    closeBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -7)
    card._close = closeBtn

    subLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(subLbl, 10)
    subLbl:SetPoint("TOPLEFT", titleLbl, "BOTTOMLEFT", 0, -2)
    subLbl:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -2)
    subLbl:SetJustifyH("LEFT")

    for i = 1, MAX_ROWS do
        local r = CreateFrame("Frame", nil, card, "BackdropTemplate")
        r:SetSize(258, ROW_H - 4)
        r:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -44 - (i - 1) * ROW_H)

        local ic = r:CreateTexture(nil, "ARTWORK")
        ic:SetSize(26, 26)
        ic:SetPoint("LEFT", r, "LEFT", 5, 0)
        ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.icon = ic

        local nameFs = r:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(nameFs, 10.5)
        nameFs:SetPoint("TOPLEFT", ic, "TOPRIGHT", 6, 0)
        nameFs:SetPoint("RIGHT", r, "RIGHT", -89, 0)
        nameFs:SetJustifyH("LEFT")
        nameFs:SetWordWrap(false)
        r.name = nameFs

        local metaFs = r:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(metaFs, 9.5)
        metaFs:SetPoint("BOTTOMLEFT", ic, "BOTTOMRIGHT", 6, 0)
        metaFs:SetPoint("RIGHT", r, "RIGHT", -89, 0)
        metaFs:SetJustifyH("LEFT")
        metaFs:SetWordWrap(false)
        r.meta = metaFs

        local buyBtn = WF.Theme.CreateButton(r, 80, 22, WF.L("Buy", "Comprar"))
        buyBtn:SetPoint("RIGHT", r, "RIGHT", -5, 0)
        buyBtn:SetScript("OnClick", function(self)
            local d = self._data
            if not d or (InCombatLockdown and InCombatLockdown()) then return end
            if not BuyMerchantItem then return end
            if d.numAvailable == 0 then return end
            local toBuy = math.max(1, d.buyCount or 1)
            local stack = math.max(1, d.stackQty or 1)
            -- Buy one press = enough clicks/stacks up to missing count (capped at available)
            local clicks = math.ceil(toBuy / stack)
            if d.numAvailable and d.numAvailable > 0 then
                clicks = math.min(clicks, d.numAvailable)
            end
            local runClicks = math.min(clicks, 10)
            for _ = 1, runClicks do
                pcall(BuyMerchantItem, d.slot, 1)
            end
            if clicks > 10 and WF.Print then
                WF.Print(string.format(
                    WF.L("Bought %d/%d stacks — click Buy again for the rest.",
                         "Compradas %d/%d pilas — pulsa Comprar otra vez para el resto."),
                    runClicks, clicks
                ))
            end
            if C_Timer and C_Timer.After then
                C_Timer.After(0.25, function() VC.Refresh() end)
            end
        end)
        r.buyBtn = buyBtn
        r:Hide()
        rows[i] = r
    end

    footerLbl = card:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(footerLbl, 9.5)
    footerLbl:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 8)
    footerLbl:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -12, 8)
    footerLbl:SetJustifyH("LEFT")

    VC.ApplyTheme()
    return card
end

function VC.ApplyTheme()
    if not card then return end
    local p = WF.Theme.Get()
    local op = math.max(0.86, WF.Theme.GetOpacity())
    WF.Theme.StyleBox(card, p.bg, p.border, op)
    if p.cardArt then
        artTex:SetTexCoord(0.0, 1.0, 0.0, 1.0)
        artTex:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
        artTex:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
    else
        artTex:SetTexCoord(0.0, 1.0, 0.0, 1.0)
        artTex:SetPoint("TOPLEFT", card, "TOPLEFT", 3, -3)
        artTex:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -3, 3)
    end
    WF.Theme.ApplyArt(artTex, op, true)
    WF.Theme.ApplyGlassSheen(card, p.accent, p.isLight and 0.08 or 0.22)
    titleLbl:SetTextColor(p.accent[1], p.accent[2], p.accent[3])
    subLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    footerLbl:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
    WF.Theme.ApplyFontShadow(titleLbl, p.isLight)
    WF.Theme.ApplyFontShadow(subLbl, p.isLight)
    WF.Theme.ApplyFontShadow(footerLbl, p.isLight)
    if card._close then card._close:ApplyTheme() end
    for i = 1, MAX_ROWS do
        WF.Theme.StyleBox(rows[i], p.card, p.border, op)
        rows[i].name:SetTextColor(p.text[1], p.text[2], p.text[3])
        rows[i].meta:SetTextColor(p.textDim[1], p.textDim[2], p.textDim[3])
        rows[i].buyBtn:ApplyTheme()
    end
end

local function GatherVendorMatches()
    if not (WF.Router and WF.Router.GetShoppingList and GetMerchantNumItems and GetMerchantItemInfo and GetMerchantItemLink) then
        return {}
    end
    local shop = WF.Router.GetShoppingList()
    if type(shop) ~= "table" or #shop == 0 then return {} end

    local wanted = {}
    for i = 1, #shop do
        local s = shop[i]
        if s and s.itemID and (s.need or 0) > (s.have or 0) then
            wanted[s.itemID] = s
        end
    end
    if not next(wanted) then return {} end

    local matches = {}
    local nMerch = GetMerchantNumItems() or 0
    for slot = 1, nMerch do
        local link = GetMerchantItemLink(slot)
        local itemID = GetItemIDFromLink(link)
        local needInfo = itemID and wanted[itemID]
        if needInfo then
            local name, tex, price, qty, numAvail, isUsable = GetMerchantItemInfo(slot)
            local missing = math.max(1, (needInfo.need or 1) - (needInfo.have or 0))
            local stack = math.max(1, tonumber(qty) or 1)
            local clicks = math.ceil(missing / stack)
            matches[#matches + 1] = {
                slot         = slot,
                itemID       = itemID,
                name         = name or needInfo.itemName or ("Item #" .. tostring(itemID)),
                icon         = tex,
                price        = tonumber(price) or 0,
                totalPrice   = (tonumber(price) or 0) * clicks,
                stackQty     = stack,
                numAvailable = tonumber(numAvail) or -1,
                isUsable     = (isUsable ~= false),
                have         = tonumber(needInfo.have) or 0,
                need         = tonumber(needInfo.need) or 1,
                buyCount     = missing,
                upcoming     = needInfo.upcoming and true or false,
                questTitle   = needInfo.questTitle or "",
            }
            if #matches >= MAX_ROWS then break end
        end
    end
    return matches
end

function VC.Refresh()
    local mf = _G.MerchantFrame
    if not (mf and mf:IsShown()) then
        if card then card:Hide() end
        return
    end
    local matches = GatherVendorMatches()
    if #matches == 0 then
        if card then card:Hide() end
        return
    end

    BuildCard()
    VC.ApplyTheme()
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", mf, "TOPRIGHT", 8, -2)

    titleLbl:SetText(WF.L("Runepath · Quest Supplies", "Runepath · Lista de Compra"))
    subLbl:SetText(WF.L("Sold by this vendor (click to buy)", "Este vendedor tiene lo que necesitas"))

    local money = (GetMoney and GetMoney()) or 0
    local totalCost = 0
    for i = 1, MAX_ROWS do
        local r = rows[i]
        local d = matches[i]
        if d then
            totalCost = totalCost + d.totalPrice
            r.icon:SetTexture(d.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            local upTag = d.upcoming and (" |cFF8E96A4(" .. WF.L("later", "próx.") .. ")|r") or ""
            r.name:SetText(d.name .. upTag)
            local soldOut = (d.numAvailable == 0)
            local cantAfford = (money < d.totalPrice)
            r.meta:SetText(string.format("%d/%d  ·  %s", d.have, d.need, FormatCoins(d.totalPrice)))
            r.buyBtn._data = d
            if soldOut then
                r.buyBtn.label:SetText(WF.L("Sold", "Agot."))
                r.buyBtn:SetActive(false)
                r.buyBtn:Disable()
            elseif cantAfford then
                r.buyBtn.label:SetText(WF.L("Gold", "Oro"))
                r.buyBtn:SetActive(false)
                r.buyBtn:Disable()
            else
                r.buyBtn.label:SetText(WF.L("Buy", "Comprar") .. " x" .. tostring(d.buyCount))
                r.buyBtn:SetActive(true)
                r.buyBtn:Enable()
            end
            r:Show()
        else
            r:Hide()
        end
    end

    footerLbl:SetText(string.format(WF.L("Total: %s", "Total: %s"), FormatCoins(totalCost)))
    card:SetHeight(68 + #matches * ROW_H)
    card:Show()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("MERCHANT_SHOW")
ev:RegisterEvent("MERCHANT_UPDATE")
ev:RegisterEvent("MERCHANT_CLOSED")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:SetScript("OnEvent", function(_, event)
    if event == "MERCHANT_CLOSED" then
        if card then card:Hide() end
    elseif event == "MERCHANT_SHOW" or event == "MERCHANT_UPDATE" then
        if C_Timer and C_Timer.After then
            C_Timer.After(0.12, function() VC.Refresh() end)
        else
            VC.Refresh()
        end
    elseif event == "BAG_UPDATE_DELAYED" and card and card:IsShown() then
        VC.Refresh()
    end
end)
