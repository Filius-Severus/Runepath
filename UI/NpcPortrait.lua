-- =============================================================================
-- Runepath // NpcPortrait (Zero-BLoat Live 3D NPC Portrait Well)
-- Renders a crisp 3D PlayerModel bust of the active step's NPC inside the
-- Guide HUD's left badge column, with an inset semantic badge (! / ? / sword)
-- and seamless fallback to the classic vector glyph when no creature model is
-- available or cached by the client yet.
-- =============================================================================

local _, WF = ...

local NP = {}
WF.NpcPortrait = NP

local function GetUnitCreatureID(unit)
    if not (UnitGUID and unit) then return nil end
    local ok, guid = pcall(UnitGUID, unit)
    if not ok or type(guid) ~= "string" or WF.IsSecret(guid) then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind ~= "Creature" then return nil end
    return tonumber(id)
end

local function IsModelLoaded(model)
    if not model then return false end
    if type(model.GetModelFileID) ~= "function" then return true end
    local ok, fid = pcall(model.GetModelFileID, model)
    return ok and type(fid) == "number" and fid ~= 0
end

-- Create the 3D portrait well anchored neatly inside `parent` (the HUD badge)
function NP.Create(parent, fallbackGlyph)
    local well = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    well:SetSize(42, 42)
    well:SetPoint("TOP", parent, "TOP", 0, -2)
    well:Hide()

    local bg = well:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", well, "TOPLEFT", 2, -2)
    bg:SetPoint("BOTTOMRIGHT", well, "BOTTOMRIGHT", -2, 2)
    bg:SetColorTexture(0.05, 0.04, 0.06, 0.92)
    well._bg = bg

    local okM, model = pcall(CreateFrame, "PlayerModel", nil, well)
    if okM and model then
        model:SetPoint("TOPLEFT", well, "TOPLEFT", 2, -2)
        model:SetPoint("BOTTOMRIGHT", well, "BOTTOMRIGHT", -2, 2)
        if model.SetPortraitZoom then pcall(model.SetPortraitZoom, model, 0.92) end
        if model.SetCamDistanceScale then pcall(model.SetCamDistanceScale, model, 1.0) end
        if model.SetPosition then pcall(model.SetPosition, model, 0, 0, 0) end
        if model.SetFacing then pcall(model.SetFacing, model, 0.20) end
        model:Hide()
        well._model = model
    end

    -- Small corner semantic pip (! / ? / @ / x) floating over bottom-right of portrait
    local pip = CreateFrame("Frame", nil, well, "BackdropTemplate")
    pip:SetSize(16, 16)
    pip:SetPoint("BOTTOMRIGHT", well, "BOTTOMRIGHT", 3, -3)
    pip:SetFrameLevel((well:GetFrameLevel() or 5) + 4)
    local pipTxt = pip:CreateFontString(nil, "OVERLAY")
    WF.Theme.SetFont(pipTxt, 10, "OUTLINE")
    pipTxt:SetPoint("CENTER", pip, "CENTER", 0, 0)
    well._pip = pip
    well._pipTxt = pipTxt

    well._fallbackGlyph = fallbackGlyph
    well._npcId = nil
    well._loaded = false
    well._retries = 0
    well._lastTry = 0
    well._accent = { 0.88, 0.71, 0.31, 1.0 }

    local function ShowFallback()
        if well._model then well._model:Hide() end
        well:Hide()
        if well._fallbackGlyph then well._fallbackGlyph:Show() end
    end

    local function StyleWell(col)
        local p = WF.Theme and WF.Theme.Get and WF.Theme.Get()
        local rimCol = col or (p and p.accent) or { 0.88, 0.71, 0.31, 1.0 }
        local bgCol = (p and p.isLight) and { 0.22, 0.16, 0.10, 0.96 } or { 0.04, 0.04, 0.06, 0.92 }
        WF.Theme.StyleBox(well, bgCol, { rimCol[1], rimCol[2], rimCol[3], 0.95 }, 0.96)
        well._bg:SetColorTexture(bgCol[1], bgCol[2], bgCol[3], 0.95)
        WF.Theme.StyleBox(pip, { 0.06, 0.05, 0.08, 0.96 }, { rimCol[1], rimCol[2], rimCol[3], 0.95 }, 0.98)
        pipTxt:SetTextColor(rimCol[1], rimCol[2], rimCol[3])
    end

    local function TryApplyUnit(unit)
        if not (well._model and well._npcId and unit) then return false end
        if GetUnitCreatureID(unit) ~= well._npcId then return false end
        if well._model.ClearModel then pcall(well._model.ClearModel, well._model) end
        local ok = pcall(well._model.SetUnit, well._model, unit)
        if ok and IsModelLoaded(well._model) then
            if well._model.SetPortraitZoom then pcall(well._model.SetPortraitZoom, well._model, 0.92) end
            if well._model.SetFacing then pcall(well._model.SetFacing, well._model, 0.20) end
            well._model:Show()
            well:Show()
            if well._fallbackGlyph then well._fallbackGlyph:Hide() end
            well._loaded = true
            return true
        end
        return false
    end

    local function TryLoadCreature(npcId, fromRetry)
        if not (well._model and npcId and npcId > 0) then
            ShowFallback()
            return
        end
        if TryApplyUnit("target") or TryApplyUnit("npc") or TryApplyUnit("mouseover") then
            return
        end
        if not fromRetry then
            well._retries = 0
        end
        if well._model.ClearModel then pcall(well._model.ClearModel, well._model) end
        local ok = pcall(well._model.SetCreature, well._model, npcId)
        if ok and IsModelLoaded(well._model) then
            if well._model.SetPortraitZoom then pcall(well._model.SetPortraitZoom, well._model, 0.92) end
            if well._model.SetFacing then pcall(well._model.SetFacing, well._model, 0.20) end
            well._model:Show()
            well:Show()
            if well._fallbackGlyph then well._fallbackGlyph:Hide() end
            well._loaded = true
            return
        end
        ShowFallback()
        -- Unseen creatures can finish streaming shortly after SetCreature; retry gently twice
        if C_Timer and C_Timer.After and well._retries < 2 then
            well._retries = well._retries + 1
            local expectedId = npcId
            C_Timer.After(2.0, function()
                if well._npcId == expectedId and not well._loaded then
                    TryLoadCreature(expectedId, true)
                end
            end)
        end
    end

    function well:SetTarget(cur, col, glyph)
        self._accent = col or self._accent
        pipTxt:SetText(glyph or "")
        StyleWell(self._accent)

        if WF.db and WF.db.showPortrait == false then
            self._npcId = nil
            self._loaded = false
            ShowFallback()
            return
        end
        -- Only show 3D portrait for real creature NPCs (never objects, corpse runs, or done steps)
        local kind = cur and cur.kind
        local isCreatureKind = (kind == "accept" or kind == "turnin" or kind == "objective" or kind == "service")
        local npcId = (isCreatureKind and cur and type(cur.npcId) == "number" and cur.npcId > 0) and cur.npcId or nil
        if not npcId or not self._model then
            self._npcId = nil
            self._loaded = false
            ShowFallback()
            return
        end
        -- Skip object-backed steps (e.g. Wanted Posters / chests)
        if cur.npcKind == "object" or cur.isObject then
            self._npcId = nil
            self._loaded = false
            ShowFallback()
            return
        end
        if npcId == self._npcId and self._loaded then
            self._model:Show()
            self:Show()
            if self._fallbackGlyph then self._fallbackGlyph:Hide() end
            return
        end
        self._npcId = npcId
        self._loaded = false
        TryLoadCreature(npcId, false)
    end

    function well.ApplyTheme()
        StyleWell(well._accent)
    end

    function well.HidePortrait()
        ShowFallback()
    end

    -- Instant swap when player targets, hovers, or speaks to the active NPC
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("PLAYER_TARGET_CHANGED")
    ev:RegisterEvent("GOSSIP_SHOW")
    ev:RegisterEvent("QUEST_DETAIL")
    ev:RegisterEvent("MERCHANT_SHOW")
    ev:SetScript("OnEvent", function(_, event)
        if not well._npcId or well._loaded then return end
        local u = (event == "PLAYER_TARGET_CHANGED") and "target" or "npc"
        TryApplyUnit(u)
    end)

    NP.well = well
    return well
end
