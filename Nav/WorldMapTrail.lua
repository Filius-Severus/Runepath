-- =============================================================================
-- Runepath // WorldMapTrail
-- Interactive World Map (M) visualization (supports Blizzard Map & OpenMap):
--   * Constant screen-space sizing at ANY zoom level (via GetEffectiveScale)
--   * Theme-colored crisp circular badges with vector ! / ? (zero 2004 pixelation)
--   * Translucent high-contrast objective area circles with gentle pulse
--   * Curved Runepath Atlas route trail drawn directly on M (matches your chosen
--     style: Chevrons, Laser Line, Crystals, or Tactical Dashes!)
--   * Interactive hover tooltips + Left-click to guide + Right-click to return
-- =============================================================================

local _, WF = ...

local WMT = {}
WF.WorldMapTrail = WMT

local overlay = nil
local currentParent = nil

local areaShadow, areaFill, areaRing = nil, nil, nil
local targetBtn, targetBg, targetRing, targetGlyph = nil, nil, nil, nil

local MAX_PINS = 140
local pins = {}
local lensToggle = nil
local renderedPinCount = 0

local MAX_ZONES = 84
local zoneBlobs = {}

local MAX_HULL_DOTS = 640
local hullDots = {}

local MAX_TRAIL_MARKS = 96
local trailMarks = {}

local MAX_TRAIL_LINES = 96
local trailLines = {}

local CIRCLE_TEX       = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
local TEX_CHEVRON      = "Interface\\AddOns\\Runepath\\Media\\trail_chevron.png"
local TEX_DIAMOND      = "Interface\\AddOns\\Runepath\\Media\\trail_diamond.png"
local TEX_DASH         = "Interface\\AddOns\\Runepath\\Media\\trail_dash.png"
local PIN_ACCEPT       = "Interface\\AddOns\\Runepath\\Media\\rp_pin_accept.png"
local PIN_TURNIN       = "Interface\\AddOns\\Runepath\\Media\\rp_pin_turnin.png"
local PIN_CORPSE       = "Interface\\AddOns\\Runepath\\Media\\rp_pin_corpse.png"
local PIN_DANGER       = "Interface\\AddOns\\Runepath\\Media\\rp_pin_danger.png"
local HALO_PRIME       = "Interface\\AddOns\\Runepath\\Media\\rp_halo_prime.png"
local LENS_KILL        = "Interface\\AddOns\\Runepath\\Media\\rp_pin_kill.png"
local LENS_LOOT        = "Interface\\AddOns\\Runepath\\Media\\rp_pin_loot.png"
local LENS_OBJECT      = "Interface\\AddOns\\Runepath\\Media\\rp_pin_object.png"
local LENS_TALK        = "Interface\\AddOns\\Runepath\\Media\\rp_pin_talk.png"
local LENS_ZONE_FILL   = "Interface\\AddOns\\Runepath\\Media\\lens_zone_fill.png"
local LENS_ZONE_BORDER = "Interface\\AddOns\\Runepath\\Media\\lens_zone_border.png"

-- Soft distinct territory colors so overlapping active quests are easy to tell apart on M
local QUEST_ZONE_PALETTE = {
    { 0.96, 0.78, 0.24 }, -- warm gold
    { 0.34, 0.80, 0.98 }, -- sky azure
    { 0.76, 0.50, 0.98 }, -- arcane violet
    { 0.36, 0.92, 0.62 }, -- emerald mint
    { 0.98, 0.58, 0.30 }, -- sunset amber
    { 0.96, 0.48, 0.76 }, -- rose quartz
}

local LENS_ICON_BY_KIND = {
    kill   = LENS_KILL,
    item   = LENS_LOOT,
    object = LENS_OBJECT,
    talk   = LENS_TALK,
}

local function AppendStepTooltipBlock(step, p)
    local lvlStr = step.level and ("  |cFF9AA0AA[" .. step.level .. "]|r") or ""
    GameTooltip:AddLine((step.title or "") .. lvlStr, p.accent[1], p.accent[2], p.accent[3])

    if step.kind == "turnin" then
        GameTooltip:AddLine(WF.L("Ready to Turn In", "Lista para Entregar"), p.ok[1], p.ok[2], p.ok[3])
        if step.npcName then
            GameTooltip:AddLine("NPC: |cFFFFFFFF" .. step.npcName .. "|r", 0.85, 0.85, 0.88)
        end
    elseif step.kind == "accept" then
        GameTooltip:AddLine(WF.L("Available Quest", "Misión Disponible"), p.accent[1], p.accent[2], p.accent[3])
        if step.npcName then
            GameTooltip:AddLine("NPC: |cFFFFFFFF" .. step.npcName .. "|r", 0.85, 0.85, 0.88)
        end
    elseif step.kind == "corpse" then
        GameTooltip:AddLine(WF.L("Your Corpse", "Tu cadáver"), p.danger[1], p.danger[2], p.danger[3])
    elseif step.kind == "objective" then
        if step.isPreFarm then
            GameTooltip:AddLine(WF.L("Pre-farmable Drop", "Botín Pre-farmeable"), 1.00, 0.82, 0.28)
        else
            GameTooltip:AddLine(WF.L("Active Objective", "Objetivo Activo"), p.warn[1], p.warn[2], p.warn[3])
        end

        if step.objText and step.objText ~= "" then
            GameTooltip:AddLine("  • " .. step.objText, 0.94, 0.94, 0.96)
        elseif type(step.objs) == "table" and #step.objs > 0 then
            for _, o in ipairs(step.objs) do
                if o.text and o.text ~= "" then
                    if o.finished then
                        GameTooltip:AddLine("  • " .. o.text, 0.35, 0.86, 0.52)
                    else
                        GameTooltip:AddLine("  • " .. o.text, 0.92, 0.92, 0.95)
                    end
                end
            end
        elseif step.npcName then
            GameTooltip:AddLine("  • " .. step.npcName, 0.92, 0.92, 0.95)
        end

        if type(step.sources) == "table" and #step.sources > 0 then
            local shown = math.min(#step.sources, 4)
            for si = 1, shown do
                local src = step.sources[si]
                local lvlTag = ""
                if src.minLvl then
                    if src.maxLvl and src.maxLvl > src.minLvl then
                        lvlTag = string.format("  |cFF9AA0AA[%d-%d]|r", src.minLvl, src.maxLvl)
                    else
                        lvlTag = string.format("  |cFF9AA0AA[%d]|r", src.minLvl)
                    end
                end
                local pctTag = src.chance and string.format("  |cFF7EE0A3(%.0f%%)|r", src.chance) or ""
                GameTooltip:AddLine("    " .. (src.name or "?") .. lvlTag .. pctTag, 0.80, 0.84, 0.90)
            end
            if #step.sources > shown then
                GameTooltip:AddLine(string.format("    " .. WF.L("+%d more sources", "+%d fuentes más"), #step.sources - shown), 0.58, 0.62, 0.68)
            end
        end

        if step.isHighLevel then
            local warnTxt = (step.dangerReason == "elite")
                and WF.L("Elite enemies nearby — caution!", "Enemigos élite en esta zona — ¡precaución!")
                or  WF.L("High-level enemies nearby — caution!", "Enemigos de nivel alto — ¡precaución!")
            GameTooltip:AddLine(warnTxt, p.danger[1], p.danger[2], p.danger[3])
        elseif step.hasRareOverLevel then
            GameTooltip:AddLine(
                WF.L("Heads up: a high-level rare patrols here.", "Aviso: patrulla un rare de nivel alto aquí."),
                1.00, 0.78, 0.30
            )
        end
        local starIco = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:12:12:0:0|t "
        if step.isComboSpot then
            GameTooltip:AddLine(starIco .. WF.L("Combo Spot — Multiple objectives here!", "Zona combo — ¡Varios objetivos aquí!"), 1.00, 0.84, 0.28)
        end
        if step.spawnCount and step.spawnCount > 1 then
            if step.farmTier == "best" then
                GameTooltip:AddLine(starIco .. string.format(WF.L("Best Farm Spot (%d spawns)", "Mejor zona de farmeo (%d objetivos)"), step.spawnCount), 0.34, 0.94, 0.56)
            elseif step.farmTier == "good" then
                GameTooltip:AddLine(string.format(WF.L("Good Density (%d spawns)", "Buena densidad (%d objetivos)"), step.spawnCount), 0.45, 0.86, 0.96)
            elseif step.farmTier == "low" then
                GameTooltip:AddLine(string.format(WF.L("Low Density (%d spawns) — try a Best Spot", "Pocos objetivos (%d) — busca una Mejor zona"), step.spawnCount), 0.96, 0.68, 0.32)
            else
                GameTooltip:AddLine(string.format(WF.L("%d spawns in this camp", "%d apariciones en esta zona"), step.spawnCount), 0.58, 0.62, 0.68)
            end
        end
    end
end

local function ShowPinTooltip(anchor, step)
    if not step then return end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(anchor, "ANCHOR_RIGHT")

    -- Combined tooltip: gather nearby distinct quests stacked within ~18 screen-space px
    local entries = { step }
    local seenKey = { [tostring(step.questID) .. ":" .. tostring(step.kind) .. ":" .. tostring(step.objText or "")] = true }
    if anchor and anchor._cx and anchor._cy then
        for i = 1, renderedPinCount do
            local sl = pins[i]
            local other = sl and sl.hit and sl.hit._step
            if other and sl.hit:IsShown() and sl.hit._cx and sl.hit._cy then
                local dx = sl.hit._cx - anchor._cx
                local dy = sl.hit._cy - anchor._cy
                if (dx * dx + dy * dy) <= (18 * 18) then
                    local ok = tostring(other.questID) .. ":" .. tostring(other.kind) .. ":" .. tostring(other.objText or "")
                    if not seenKey[ok] then
                        seenKey[ok] = true
                        entries[#entries + 1] = other
                        if #entries >= 6 then break end
                    end
                end
            end
        end
    end

    for i = 1, #entries do
        if i > 1 then GameTooltip:AddLine(" ") end
        AppendStepTooltipBlock(entries[i], p)
    end

    GameTooltip:AddLine(" ")
    local mt = WF.Nav and WF.Nav.manualTarget
    local sameXY = (not step.x or not (mt and mt.x) or (((step.x - mt.x) ^ 2 + (step.y - mt.y) ^ 2) < 1.0))
    local isManual = mt and mt.questID == step.questID and mt.kind == step.kind and sameXY
    if isManual then
        if mt.isSpotOverride then
            GameTooltip:AddLine(WF.L("Selected camp (same quest)", "Campamento elegido (misma misión)"), 0.45, 0.92, 0.85)
            GameTooltip:AddLine(WF.L("Right-click: Return to default camp", "Clic der: Volver al campamento por defecto"), 0.78, 0.80, 0.85)
        else
            GameTooltip:AddLine(WF.L("Currently focused (Manual)", "Foco manual activo"), 0.45, 0.92, 0.85)
            GameTooltip:AddLine(WF.L("Right-click: Return to automatic route", "Clic der: Volver a la ruta automática"), 0.78, 0.80, 0.85)
        end
    else
        GameTooltip:AddLine(WF.L("Left-click: Guide me here", "Clic izq: Llévame aquí"), 0.45, 0.92, 0.58)
        if WF.Nav and WF.Nav.manualTarget and not WF.Nav.manualTarget.isSpotOverride then
            GameTooltip:AddLine(WF.L("Right-click: Return to automatic route", "Clic der: Volver a la ruta automática"), 0.78, 0.80, 0.85)
        end
    end
    GameTooltip:Show()
end

local function HandlePinClick(step, mouseBtn)
    if not step then return end
    if mouseBtn == "RightButton" then
        if WF.Nav and WF.Nav.manualTarget then
            WF.Nav.ClearManualTarget()
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
        end
    elseif mouseBtn == "LeftButton" then
        if WF.Nav then
            local firstStep = WF.Router and WF.Router.steps and WF.Router.steps[1]
            local isSpot = firstStep and firstStep.questID ~= nil
                and step.questID == firstStep.questID and step.kind == firstStep.kind
            local target = {}
            for k, v in pairs(step) do target[k] = v end
            target.isSpotOverride = isSpot and true or false
            if target.kind == "objective" and (type(target.objs) ~= "table" or #target.objs == 0) then
                if isSpot and firstStep and type(firstStep.objs) == "table" and #firstStep.objs > 0 then
                    target.objs = firstStep.objs
                elseif target.questID and WF.Data and WF.Data.GetLiveObjectives then
                    target.objs = WF.Data.GetLiveObjectives(target.questID)
                end
            end
            if WF.db and WF.db.routePaused and WF.Places and WF.Places.BeginTempTravel then
                WF.Places.BeginTempTravel()
                if WF.Places.SaveTempTravel then WF.Places.SaveTempTravel(target) end
            end
            if WF.Services and WF.Services.GoToPoint then
                WF.Services.GoToPoint(target, false, false)
            else
                WF.Nav.SetManualTarget(target)
            end
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WMT.Draw()
            WF.Print(WF.L("Guiding to: |cFFFFFFFF", "Llevándote a: |cFFFFFFFF") .. tostring(step.title) .. "|r")
        end
    end
end

local function GetOpenMapAPI()
    local O = _G.OpenMapAPI
    if type(O) ~= "table" then return nil, false end
    if type(O.IsStitched) == "function" then
        local ok, stitched = pcall(O.IsStitched)
        if ok and stitched and type(O.WorldFromMap) == "function" and type(O.MapFromWorld) == "function" then
            return O, true
        end
    end
    return O, false
end

local livePoiCache = {}
local livePinCache = {}
local livePoiTime = 0

local function RefreshLivePinCache()
    local now = GetTime and GetTime() or 0
    if (now - livePoiTime) <= 0.25 then return end
    wipe(livePoiCache)
    wipe(livePinCache)
    livePoiTime = now

    if WorldMapFrame and WorldMapFrame.EnumeratePinsByTemplate then
        local ok, iter = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, "QuestPinTemplate")
        if ok and iter then
            for pin in iter do
                if pin and pin:IsShown() then
                    local qid = (pin.GetQuestID and pin:GetQuestID()) or pin.questID
                    if qid and not WF.IsSecret(qid) then
                        local nx, ny = nil, nil
                        if pin.GetPosition then
                            local okP, px, py = pcall(pin.GetPosition, pin)
                            if okP then nx, ny = px, py end
                        end
                        if (not nx or not ny) and pin.normalizedX and pin.normalizedY then
                            nx, ny = pin.normalizedX, pin.normalizedY
                        end
                        if type(nx) == "number" and type(ny) == "number"
                            and not WF.IsSecret(nx) and not WF.IsSecret(ny) then
                            livePinCache[qid] = { nx, ny }
                        end
                    end
                end
            end
        end
    end
end

local function GetLiveMapQuestPOI(mapID, questID)
    if not (mapID and questID) then return nil, nil end
    RefreshLivePinCache()
    if not (C_QuestLog and C_QuestLog.GetQuestsOnMap) then return nil, nil end
    local byQ = livePoiCache[mapID]
    if byQ == nil then
        byQ = {}
        local ok, list = pcall(C_QuestLog.GetQuestsOnMap, mapID)
        if ok and type(list) == "table" then
            for i = 1, #list do
                local q = list[i]
                if q and q.questID and not q.isMapIndicatorQuest
                    and type(q.x) == "number" and type(q.y) == "number"
                    and not WF.IsSecret(q.x) and not WF.IsSecret(q.y) then
                    byQ[q.questID] = { q.x * 100, q.y * 100 }
                end
            end
        end
        livePoiCache[mapID] = byQ
    end
    local pt = byQ[questID]
    if pt then return pt[1], pt[2] end
    return nil, nil
end

local function ProjectStepToCanvas(step, w, h, isOpenMap, O, shownMapID, ProjectFn)
    if not step then return nil, nil end
    if step.kind == "turnin" and step.questID then
        RefreshLivePinCache()
        -- 1. Highest precision: exact canvas normalized position of Blizzard's own QuestPinTemplate pin!
        local bp = livePinCache[step.questID]
        if bp then
            return bp[1] * w, -(bp[2] * h)
        end
        -- 2. Live C_QuestLog.GetQuestsOnMap(mapID) fallback
        if step.mapID then
            local lx, ly = GetLiveMapQuestPOI(step.mapID, step.questID)
            if lx and ly then
                return ProjectFn(step.mapID, lx, ly, w, h, isOpenMap, O, shownMapID)
            end
        end
    end
    return ProjectFn(step.mapID, step.x, step.y, w, h, isOpenMap, O, shownMapID)
end

local function CreateInteractivePin(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:EnableMouse(true)
    f:SetScript("OnEnter", function(self)
        if self._step then ShowPinTooltip(self, self._step) end
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:SetScript("OnMouseUp", function(self, btn)
        if self._step then HandlePinClick(self._step, btn) end
    end)
    f:Hide()
    return f
end

local function EnsureOverlay()
    if not (WorldMapFrame and WorldMapFrame.GetCanvas) then return false, nil, nil end
    local blizzCanvas = WorldMapFrame:GetCanvas()
    if not blizzCanvas then return false, nil, nil end

    local O, isOpenMap = GetOpenMapAPI()
    local targetParent = blizzCanvas
    local inCombat = InCombatLockdown and InCombatLockdown()

    if not overlay then
        if inCombat then return false, nil, nil end
        overlay = CreateFrame("Frame", "RunepathWorldMapOverlay", UIParent)

        -- Custom translucent theme-colored quest area regions (drawn underneath trails & pins)
        for i = 1, MAX_ZONES do
            local fill = overlay:CreateTexture(nil, "BACKGROUND", nil, 0)
            fill:SetTexture(LENS_ZONE_FILL)
            fill:Hide()

            local border = overlay:CreateTexture(nil, "BORDER", nil, 0)
            border:SetTexture(LENS_ZONE_BORDER)
            border:Hide()

            zoneBlobs[i] = { fill = fill, border = border }
        end

        -- Fine dotted organic perimeter pool (crisp micro-shadow + delicate theme-colored dot)
        for i = 1, MAX_HULL_DOTS do
            local sh = overlay:CreateTexture(nil, "BORDER", nil, 0)
            sh:SetTexture(CIRCLE_TEX)
            sh:Hide()
            local cr = overlay:CreateTexture(nil, "BORDER", nil, 1)
            cr:SetTexture(CIRCLE_TEX)
            cr:Hide()
            hullDots[i] = { sh = sh, cr = cr }
        end

        areaShadow = overlay:CreateTexture(nil, "BACKGROUND", nil, 1)
        areaShadow:SetTexture(CIRCLE_TEX)
        areaShadow:SetVertexColor(0.02, 0.03, 0.05, 0.35)
        areaShadow:Hide()

        areaFill = overlay:CreateTexture(nil, "BORDER", nil, 1)
        areaFill:SetTexture(LENS_ZONE_FILL)
        areaFill:Hide()

        areaRing = overlay:CreateTexture(nil, "ARTWORK", nil, 0)
        areaRing:SetTexture(LENS_ZONE_BORDER)
        areaRing:Hide()

        -- Curved route trail pools (markers & ribbon lines)
        for i = 1, MAX_TRAIL_MARKS do
            local sh = overlay:CreateTexture(nil, "ARTWORK")
            sh:Hide()
            local cr = overlay:CreateTexture(nil, "OVERLAY")
            cr:Hide()
            trailMarks[i] = { sh = sh, cr = cr }
        end

        for i = 1, MAX_TRAIL_LINES do
            local bg = overlay:CreateLine(nil, "ARTWORK")
            bg:SetColorTexture(0, 0, 0, 0.72)
            bg:Hide()
            local fg = overlay:CreateLine(nil, "OVERLAY")
            fg:Hide()
            trailLines[i] = { bg = bg, fg = fg }
        end

        -- Secondary interactive pins (theme-colored circular badges + Atlas Lens objective icons)
        for i = 1, MAX_PINS do
            local hit = CreateInteractivePin(overlay)

            local ring = hit:CreateTexture(nil, "ARTWORK")
            ring:SetTexture(CIRCLE_TEX)
            ring:SetPoint("CENTER")

            local bg = hit:CreateTexture(nil, "ARTWORK", nil, 1)
            bg:SetTexture(CIRCLE_TEX)
            bg:SetPoint("CENTER")

            local icon = hit:CreateTexture(nil, "ARTWORK", nil, 2)
            icon:SetPoint("CENTER")
            icon:Hide()

            local glyph = hit:CreateFontString(nil, "OVERLAY")
            WF.Theme.SetFont(glyph, 12, "OUTLINE")
            glyph:SetPoint("CENTER", 0, 0)

            pins[i] = { hit = hit, ring = ring, bg = bg, icon = icon, glyph = glyph }
        end

        -- Primary active target interactive badge
        targetBtn = CreateInteractivePin(overlay)
        targetRing = targetBtn:CreateTexture(nil, "OVERLAY", nil, 1)
        targetRing:SetTexture(CIRCLE_TEX)
        targetRing:SetPoint("CENTER")

        targetBg = targetBtn:CreateTexture(nil, "OVERLAY", nil, 2)
        targetBg:SetTexture(CIRCLE_TEX)
        targetBg:SetPoint("CENTER")

        targetGlyph = targetBtn:CreateFontString(nil, "OVERLAY", nil, 3)
        WF.Theme.SetFont(targetGlyph, 14, "OUTLINE")
        targetGlyph:SetPoint("CENTER", 0, 0)
    end

    if currentParent ~= targetParent then
        if inCombat then
            return (currentParent ~= nil), isOpenMap, (isOpenMap and O or nil)
        end
        currentParent = targetParent
        overlay:SetParent(targetParent)
        overlay:ClearAllPoints()
        overlay:SetAllPoints(targetParent)
    end
    overlay:SetAlpha(1)

    if isOpenMap and O then
        if not inCombat then
            local lvl = math.max((blizzCanvas:GetFrameLevel() or 10) + 200, 2600)
            if type(O.ArtTopLevel) == "function" then
                local ok, top = pcall(O.ArtTopLevel)
                if ok and type(top) == "number" and top + 40 > lvl then
                    lvl = top + 40
                end
            end
            if overlay:GetFrameLevel() ~= lvl then
                overlay:SetFrameLevel(lvl)
            end
            overlay:Show()
        end
        return true, true, O
    else
        if not inCombat then
            local lvl = math.max((blizzCanvas:GetFrameLevel() or 10) + 200, 2600)
            if overlay:GetFrameLevel() ~= lvl then
                overlay:SetFrameLevel(lvl)
            end
            overlay:Show()
        end
        return true, false, nil
    end
end

local function HideTrail()
    for i = 1, MAX_TRAIL_MARKS do
        if trailMarks[i] then
            trailMarks[i].sh:Hide()
            trailMarks[i].cr:Hide()
        end
    end
    for i = 1, MAX_TRAIL_LINES do
        if trailLines[i] then
            trailLines[i].bg:Hide()
            trailLines[i].fg:Hide()
        end
    end
end

local function HideAll()
    HideTrail()
    if areaShadow then areaShadow:Hide() end
    if areaFill then areaFill:Hide() end
    if areaRing then areaRing:Hide() end
    if targetBtn then targetBtn._step = nil; targetBtn:Hide() end
    for i = 1, MAX_ZONES do
        if zoneBlobs[i] then
            zoneBlobs[i].fill:Hide()
            zoneBlobs[i].border:Hide()
        end
    end
    for i = 1, MAX_HULL_DOTS do
        if hullDots[i] then
            hullDots[i].sh:Hide()
            hullDots[i].cr:Hide()
        end
    end
    for i = 1, MAX_PINS do
        if pins[i] then
            pins[i].hit._step = nil
            pins[i].hit:Hide()
        end
    end
end

local sharedProjVec = CreateVector2D and CreateVector2D(0, 0) or nil

local function ProjectToCanvas(mapID, xPct, yPct, w, h, isOpenMap, O, shownMapID)
    if not (mapID and xPct and yPct) then return nil, nil end
    if mapID == shownMapID then
        return (xPct / 100) * w, -((yPct / 100) * h)
    end
    if isOpenMap and O and shownMapID then
        local ok1, u, v = pcall(O.WorldFromMap, mapID, xPct / 100, yPct / 100)
        if ok1 and type(u) == "number" and type(v) == "number" then
            local ok2, hx, hy = pcall(O.MapFromWorld, shownMapID, u, v)
            if ok2 and type(hx) == "number" and type(hy) == "number" then
                return hx * w, -(hy * h)
            end
        end
        return nil, nil
    end
    -- When viewing parent continent/world zoom on default Blizzard map, project world coords onto shownMapID
    if shownMapID and WF.Nav and WF.Nav.MapToWorld and C_Map and C_Map.GetMapPosFromWorldPos then
        local instID, wx, wy = WF.Nav.MapToWorld(mapID, xPct, yPct)
        if instID and wx and wy then
            if not sharedProjVec and CreateVector2D then sharedProjVec = CreateVector2D(0, 0) end
            if sharedProjVec then
                sharedProjVec:SetXY(wx, wy)
                local ok, _, mPos = pcall(C_Map.GetMapPosFromWorldPos, instID, sharedProjVec, shownMapID)
                if ok and mPos then
                    local mx, my = mPos:GetXY()
                    if mx and my and not WF.IsSecret(mx) and not WF.IsSecret(my) and mx >= 0 and mx <= 1 and my >= 0 and my <= 1 then
                        return mx * w, -(my * h)
                    end
                end
            end
        end
    end
    return nil, nil
end

-- Project a world yard point (wx, wy) onto the current map canvas
local sharedWorldVec = CreateVector2D and CreateVector2D(0, 0) or nil
local function ProjectWorldToCanvas(instID, wx, wy, mapIDHint, w, h, isOpenMap, O, shownMapID)
    if not (instID and wx and wy) then return nil, nil end
    if isOpenMap and O and type(O.CanvasFromWorldPos) == "function" then
        local ok, hx, hy = pcall(O.CanvasFromWorldPos, instID, wx, wy)
        if ok and type(hx) == "number" and type(hy) == "number" then
            return hx * w, -(hy * h)
        end
    end
    if not (C_Map and C_Map.GetMapPosFromWorldPos) then return nil, nil end
    if not sharedWorldVec and CreateVector2D then sharedWorldVec = CreateVector2D(0, 0) end
    if not sharedWorldVec then return nil, nil end
    sharedWorldVec:SetXY(wx, wy)
    local targetMap = isOpenMap and (mapIDHint or shownMapID) or shownMapID
    if not targetMap then return nil, nil end
    local ok, mID, mPos = pcall(C_Map.GetMapPosFromWorldPos, instID, sharedWorldVec, targetMap)
    if ok and mPos then
        local mx, my = mPos:GetXY()
        if mx and my and not WF.IsSecret(mx) and not WF.IsSecret(my) then
            return ProjectToCanvas(mID or targetMap, mx * 100, my * 100, w, h, isOpenMap, O, shownMapID)
        end
    end
    return nil, nil
end

-- Draw curved Runepath Atlas route polyline on the big World Map (M)
-- Respects 5-tier routeKind honesty and breaks unprojected/off-canvas gaps into separate runs (ZERO fake shortcuts!).
local function DrawWorldTrail(w, h, invScale, isOpenMap, O, shownMapID, p)
    local N = WF.Nav
    local t = N and N.target
    local pts = N and N.polyline
    local rk = N and N.routeKind
    if (rk == "computing" or rk == "unreachable") or not (t and pts and #pts >= 2) then
        HideTrail()
        return
    end

    local pInst = N.GetPlayerWorldPos()
    if not pInst then
        HideTrail()
        return
    end

    local cAcc = p.isLight and { 0.88, 0.72, 0.46, 1.00 } or p.accent
    local cOk  = p.isLight and { 0.36, 0.90, 0.56, 1.00 } or p.ok
    local col = (t.kind == "turnin") and cOk or cAcc
    local style = (WF.db and WF.db.trailStyle) or "chevron"
    local fbLvl = (N and N.fallbackLevel) or 0
    local isDirectLike = (rk == "direct" or rk == "reentry" or (N.isProvisional and rk ~= "atlas"))
    local isAtlas = (rk == "atlas")
    local isDegraded3D = (rk == "3d") and (fbLvl > 0 or N.complete == false)
    local effStyle = isDirectLike and "diamond" or ((isAtlas and style == "ribbon") and "dash" or style)
    local sizeMul = isDirectLike and 0.85 or (isAtlas and 0.85 or (isDegraded3D and 0.95 or 1.0))
    local spaceMul = isDirectLike and 1.40 or (isAtlas and 1.25 or (isDegraded3D and 1.25 or 1.0))
    local alpha = isDirectLike and 0.65 or (isAtlas and 0.62 or (isDegraded3D and 0.72 or 0.96))

    -- Build contiguous in-canvas runs so unprojected/off-canvas gaps NEVER bridge mountains/oceans!
    local runs, curRun = {}, nil
    local hasAny = false
    for i = 1, #pts do
        local cx, cy = ProjectWorldToCanvas(pInst, pts[i].wx, pts[i].wy, t.mapID, w, h, isOpenMap, O, shownMapID)
        local inBounds = (cx and cy and cx >= -4 and cx <= (w + 4) and cy <= 4 and cy >= -(h + 4))
        if inBounds then
            if not curRun then
                curRun = {}
                runs[#runs + 1] = curRun
            end
            curRun[#curRun + 1] = { x = cx, y = cy }
            hasAny = true
            -- Break run right after a jump departure vertex so teleports/drops never draw straight chords
            if pts[i].jump then
                curRun = nil
            end
        else
            curRun = nil
        end
    end
    if not hasAny then
        HideTrail()
        return
    end

    if effStyle == "ribbon" then
        for i = 1, MAX_TRAIL_MARKS do
            trailMarks[i].sh:Hide()
            trailMarks[i].cr:Hide()
        end
        local lIdx = 0
        for ri = 1, #runs do
            local r = runs[ri]
            for i = 1, #r - 1 do
                if lIdx < MAX_TRAIL_LINES then
                    lIdx = lIdx + 1
                    local l = trailLines[lIdx]
                    l.bg:SetThickness(math.max(1.5, 4.5 * invScale))
                    l.bg:SetStartPoint("TOPLEFT", overlay, r[i].x, r[i].y)
                    l.bg:SetEndPoint("TOPLEFT", overlay, r[i + 1].x, r[i + 1].y)
                    l.bg:Show()

                    l.fg:SetThickness(math.max(1.0, 2.4 * invScale))
                    l.fg:SetColorTexture(col[1], col[2], col[3], math.min(0.94, alpha))
                    l.fg:SetStartPoint("TOPLEFT", overlay, r[i].x, r[i].y)
                    l.fg:SetEndPoint("TOPLEFT", overlay, r[i + 1].x, r[i + 1].y)
                    l.fg:Show()
                end
            end
        end
        for i = lIdx + 1, MAX_TRAIL_LINES do
            trailLines[i].bg:Hide()
            trailLines[i].fg:Hide()
        end
    else
        for i = 1, MAX_TRAIL_LINES do
            trailLines[i].bg:Hide()
            trailLines[i].fg:Hide()
        end
        local tex, sz, shSz, useRot
        if effStyle == "diamond" then
            tex, sz, shSz, useRot = TEX_DIAMOND, 8 * sizeMul * invScale, 11 * sizeMul * invScale, false
        elseif effStyle == "dash" then
            tex, sz, shSz, useRot = TEX_DASH, 9 * sizeMul * invScale, 12 * sizeMul * invScale, true
        else
            tex, sz, shSz, useRot = TEX_CHEVRON, 10 * sizeMul * invScale, 13 * sizeMul * invScale, true
        end

        local spacing = 14 * spaceMul * invScale
        local totalPx = 0
        for ri = 1, #runs do
            local r = runs[ri]
            for i = 1, #r - 1 do
                local dx = r[i + 1].x - r[i].x
                local dy = r[i + 1].y - r[i].y
                totalPx = totalPx + math.sqrt(dx * dx + dy * dy)
            end
        end
        local maxSlots = MAX_TRAIL_MARKS - 2
        if maxSlots > 0 and (totalPx / spacing) > maxSlots then
            spacing = totalPx / maxSlots
        end
        local mIdx = 0

        for ri = 1, #runs do
            local r = runs[ri]
            local carry = math.min(10 * invScale, spacing * 0.5)
            for i = 1, #r - 1 do
                local x1, y1 = r[i].x, r[i].y
                local x2, y2 = r[i + 1].x, r[i + 1].y
                local dx, dy = x2 - x1, y2 - y1
                local segLen = math.sqrt(dx * dx + dy * dy)
                if segLen > 0.5 then
                    local dirX, dirY = dx / segLen, dy / segLen
                    local rot = useRot and math.atan2(-dirX, dirY) or 0
                    local pos = carry
                    while pos <= segLen and mIdx < MAX_TRAIL_MARKS do
                        mIdx = mIdx + 1
                        local m = trailMarks[mIdx]
                        local px = x1 + dirX * pos
                        local py = y1 + dirY * pos

                        m.sh:SetTexture(tex)
                        m.sh:SetSize(shSz, shSz)
                        m.sh:SetRotation(rot)
                        m.sh:ClearAllPoints()
                        m.sh:SetPoint("CENTER", overlay, "TOPLEFT", px, py)
                        m.sh:SetVertexColor(0, 0, 0, 0.78 * alpha)
                        m.sh:Show()

                        m.cr:SetTexture(tex)
                        m.cr:SetSize(sz, sz)
                        m.cr:SetRotation(rot)
                        m.cr:ClearAllPoints()
                        m.cr:SetPoint("CENTER", overlay, "TOPLEFT", px, py)
                        m.cr:SetVertexColor(col[1], col[2], col[3], alpha)
                        m.cr:Show()

                        pos = pos + spacing
                    end
                    carry = pos - segLen
                end
                if mIdx >= MAX_TRAIL_MARKS then break end
            end
            if mIdx >= MAX_TRAIL_MARKS then break end
        end
        for i = mIdx + 1, MAX_TRAIL_MARKS do
            trailMarks[i].sh:Hide()
            trailMarks[i].cr:Hide()
        end
    end
end

local function UpdateLensToggle()
    if not WorldMapFrame then return end
    local inCombat = InCombatLockdown and InCombatLockdown()
    if not lensToggle then
        if inCombat then return end
        local anchor = WorldMapFrame.ScrollContainer or WorldMapFrame
        lensToggle = WF.Theme.CreateButton(WorldMapFrame, 118, 22, WF.L("Atlas Lens", "Atlas Lens"))
        lensToggle:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -12, -10)
        lensToggle:SetScript("OnClick", function()
            if not WF.db then return end
            WF.db.atlasLens = not WF.db.atlasLens
            if WF.AtlasLens then WF.AtlasLens.Invalidate() end
            WF.Emit("OPTIONS_CHANGED")
            if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
            WMT.Draw()
        end)
        lensToggle:HookScript("OnEnter", function(self)
            local p = WF.Theme.Get()
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine(WF.L("Atlas Lens", "Atlas Lens"), p.accent[1], p.accent[2], p.accent[3])
            GameTooltip:AddLine(
                WF.L(
                    "Shows clustered objective spawns, mob drop chances, and level warnings on the World Map. Left-click any pin to reroute there.",
                    "Muestra grupos de objetivos, probabilidades de botín y avisos de nivel en el mapa grande. Clic izquierdo en cualquier marca para ir allí."
                ),
                0.86, 0.88, 0.92, true
            )
            GameTooltip:Show()
        end)
        lensToggle:HookScript("OnLeave", function() GameTooltip:Hide() end)
    end
    if not inCombat then
        local targetLvl = math.max((WorldMapFrame:GetFrameLevel() or 10) + 250, 2750)
        if lensToggle:GetFrameLevel() ~= targetLvl then
            lensToggle:SetFrameLevel(targetLvl)
        end
        lensToggle:Show()
    end
    local p = WF.Theme.Get()
    local on = (WF.db and WF.db.atlasLens) and true or false
    local curTheme = WF.db and WF.db.theme
    if lensToggle._lastOn ~= on or lensToggle._lastTheme ~= curTheme then
        lensToggle._lastOn = on
        lensToggle._lastTheme = curTheme
        lensToggle.label:SetText(WF.L("Atlas Lens", "Atlas Lens") .. (on and "  |cFF45EA85ON|r" or "  |cFF7A808COFF|r"))
        lensToggle:SetActive(on, p.accent)
    end
end

local function RenderSecondaryPin(slot, st, cx, cy, invScale, _, baseLvl, isSpread)
    slot.hit._step = st
    slot.hit._cx = cx
    slot.hit._cy = cy
    slot.hit:SetScale(invScale)
    slot.hit:ClearAllPoints()
    slot.hit:SetPoint("CENTER", overlay, "TOPLEFT", cx / invScale, cy / invScale)
    slot.glyph:Hide()

    local bLvl = baseLvl or math.max((overlay:GetFrameLevel() or 50) + 120, 2320)

    if st.kind == "objective" then
        local isPrime = (not isSpread) and ((st.isComboSpot == true) or (st.farmTier == "best"))
        local isDanger = (st.isHighLevel == true)
        local tex = isDanger and PIN_DANGER or (LENS_ICON_BY_KIND[st.objKind] or LENS_KILL)
        local sz = isSpread and 14 or (isPrime and 18 or (isDanger and 18 or 16))
        local alpha = isSpread and 0.90 or (st.isPreFarm and 0.92 or 1.0)

        if isDanger then
            slot.hit:SetFrameLevel(bLvl + (isSpread and 30 or 85))
        elseif isPrime then
            slot.hit:SetFrameLevel(bLvl + 90)
        elseif isSpread then
            slot.hit:SetFrameLevel(bLvl + 20)
        else
            slot.hit:SetFrameLevel(bLvl + 50)
        end

        if isPrime then
            slot.hit:SetSize(28, 28)
            slot.ring:SetBlendMode("BLEND")
            slot.ring:SetTexture(HALO_PRIME)
            slot.ring:SetSize(28, 28)
            slot.ring:SetVertexColor(1.0, 1.0, 1.0, 0.96)
            slot.ring:Show()
        elseif isDanger and not isSpread then
            slot.hit:SetSize(24, 24)
            slot.ring:SetBlendMode("ADD")
            slot.ring:SetTexture(CIRCLE_TEX)
            slot.ring:SetSize(23, 23)
            slot.ring:SetVertexColor(0.98, 0.24, 0.20, 0.40)
            slot.ring:Show()
        else
            slot.hit:SetSize(sz + 4, sz + 4)
            slot.ring:Hide()
        end

        slot.bg:Hide()
        slot.icon:SetTexture(tex)
        slot.icon:SetSize(sz, sz)
        slot.icon:SetVertexColor(1.0, 1.0, 1.0, alpha)
        slot.icon:Show()
    else
        local isTurnIn = (st.kind == "turnin")
        slot.hit:SetFrameLevel(bLvl + (isTurnIn and 220 or 160))
        local sz = isTurnIn and 21 or 20
        slot.hit:SetSize(sz + 4, sz + 4)
        slot.ring:SetBlendMode("BLEND")
        slot.ring:SetTexture(isTurnIn and PIN_TURNIN or PIN_ACCEPT)
        slot.ring:SetSize(sz, sz)
        slot.ring:SetVertexColor(1.0, 1.0, 1.0, 1.0)
        slot.ring:Show()
        slot.bg:Hide()
        slot.icon:Hide()
    end
    slot.hit:Show()
end

function WMT.Draw()
    if not (WorldMapFrame and WorldMapFrame:IsShown()) then return end
    UpdateLensToggle()
    local okOv, isOpenMap, O = EnsureOverlay()
    if not okOv then return end

    local showTrail = WF.db and WF.db.minimapDots
    local showLens  = WF.db and WF.db.atlasLens
    if not showTrail and not showLens then
        HideAll()
        return
    end

    local shownMapID = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
    local w = overlay:GetWidth() or 0
    local h = overlay:GetHeight() or 0
    if w < 10 or h < 10 then
        HideAll()
        return
    end

    -- TRUE zoom-invariant scale using GetEffectiveScale() relative to UIParent!
    -- Works identically at 1x continent zoom AND 10x close-up OpenMap zoom!
    local uiEff = (UIParent and UIParent:GetEffectiveScale()) or 1
    local ovEff = overlay:GetEffectiveScale() or uiEff
    local relZoom = ovEff / math.max(0.01, uiEff)
    local invScale = math.max(0.05, math.min(2.0, 1 / math.max(0.1, relZoom)))

    local p = WF.Theme.Get()
    local N = WF.Nav
    local t = N and N.target
    local pinBaseLvl = math.max((overlay:GetFrameLevel() or 50) + 100, 2300)

    -- 0. Draw curved Runepath Atlas route trail on the big map! (respects routePaused matching MinimapTrail)
    local isPaused = WF.db and WF.db.routePaused and not (WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive())
    if showTrail and not isPaused then
        DrawWorldTrail(w, h, invScale, isOpenMap, O, shownMapID, p)
    else
        HideTrail()
    end

    -- 1. Secondary steps + Atlas Lens clustered objective pins (with anti-overlap spacing)
    local pinIdx = 0
    local seenAT = {}
    local placedPins = {}
    local function CanPlacePin(cx, cy, questID, isSpread, minSamePx, minOtherPx)
        local rSame = (minSamePx or 16) * invScale
        local rOther = (minOtherPx or 9) * invScale
        local rSameSq = rSame * rSame
        local rOtherSq = rOther * rOther
        for j = 1, #placedPins do
            local pp = placedPins[j]
            local dx = cx - pp.x
            local dy = cy - pp.y
            local dSq = dx * dx + dy * dy
            if pp.qid == questID then
                if dSq < rSameSq then return false end
            elseif isSpread and dSq < rSameSq then
                return false
            elseif dSq < rOtherSq then
                return false
            end
        end
        return true
    end
    local function MarkPlacedPin(cx, cy, questID)
        placedPins[#placedPins + 1] = { x = cx, y = cy, qid = questID }
    end

    if showTrail and WF.Router and WF.Router.steps then
        for i = 1, #WF.Router.steps do
            local st = WF.Router.steps[i]
            local isSameAsTarget = (t and st.questID == t.questID and st.kind == t.kind)
            local skipForLens = (showLens and st.kind == "objective")
            if st and st.kind ~= "done" and not isSameAsTarget and not skipForLens and st.mapID and st.x and st.y and pinIdx < MAX_PINS then
                local cx, cy = ProjectStepToCanvas(st, w, h, isOpenMap, O, shownMapID, ProjectToCanvas)
                if cx and cy then
                    pinIdx = pinIdx + 1
                    RenderSecondaryPin(pins[pinIdx], st, cx, cy, invScale, p, pinBaseLvl, false)
                    MarkPlacedPin(cx, cy, st.questID)
                    if st.questID and st.kind then
                        seenAT[st.questID .. ":" .. st.kind] = true
                    end
                end
            end
        end
    end

    local zIdx = 0
    local eIdx = 0
    local hasTargetHull = false
    local pulse = 0.5 + 0.5 * math.sin((GetTime and GetTime() or 0) * 2.6)
    local spreadQueue = {}

    if showLens and WF.AtlasLens and shownMapID then
        local lens = WF.AtlasLens.GetMarkers(shownMapID)
        for i = 1, #lens do
            if pinIdx >= MAX_PINS then break end
            local m = lens[i]
            local dupTarget = false
            if t and t.questID == m.questID and t.kind == m.kind then
                if m.kind ~= "objective" then
                    dupTarget = true
                elseif t.mapID == m.mapID and t.x and t.y then
                    local dx, dy = t.x - m.x, t.y - m.y
                    if (dx * dx + dy * dy) < 3.24 then
                        dupTarget = true
                    end
                end
            end
            local dupRoute = (m.kind == "accept" or m.kind == "turnin") and seenAT[m.questID .. ":" .. m.kind]
            local cx, cy = nil, nil
            if not dupRoute then
                cx, cy = ProjectStepToCanvas(m, w, h, isOpenMap, O, shownMapID, ProjectToCanvas)
            end

            -- Draw sleek translucent territory wash (per-quest tinted when multiple quests overlap!)
            if cx and cy and m.kind == "objective" and (m.hull or m.radius) then
                local isFocused = (t and t.questID == m.questID)
                local zc = (m.questTint and QUEST_ZONE_PALETTE[m.questTint]) or p.accent
                local fa = 0.24
                if m.isHighLevel then
                    zc = { 0.96, 0.26, 0.24 }
                    fa = 0.28
                elseif m.isPreFarm then
                    zc = { 1.00, 0.82, 0.28 }
                    fa = 0.19
                elseif isFocused then
                    zc = p.isLight and { 0.96, 0.78, 0.24 } or p.accent
                    fa = 0.30 + 0.08 * pulse
                elseif m.objKind == "talk" then
                    zc = { 0.38, 0.86, 0.98 }
                    fa = 0.22
                end

                local fPts = m.fillPts
                if m.hull and fPts and #fPts >= 2 then
                    if isFocused then hasTargetHull = true end
                    local rx = ProjectToCanvas(m.mapID, m.x + 2.25, m.y, w, h, isOpenMap, O, shownMapID)
                    local fRad = rx and math.abs(rx - cx) or (2.25 / 100) * w
                    fRad = math.max(6.0 * invScale, math.min(w * 0.11, fRad))
                    local fDiam = fRad * 2
                    local fAlpha = isFocused and (0.34 + 0.07 * pulse) or math.min(0.36, fa * 1.18)
                    for fp = 1, #fPts - 1, 2 do
                        if zIdx >= MAX_ZONES then break end
                        local fx, fy = ProjectToCanvas(m.mapID, fPts[fp], fPts[fp + 1], w, h, isOpenMap, O, shownMapID)
                        if fx and fy then
                            zIdx = zIdx + 1
                            local zb = zoneBlobs[zIdx]
                            zb.fill:SetSize(fDiam, fDiam)
                            zb.fill:ClearAllPoints()
                            zb.fill:SetPoint("CENTER", overlay, "TOPLEFT", fx, fy)
                            zb.fill:SetVertexColor(zc[1], zc[2], zc[3], fAlpha)
                            zb.fill:Show()
                            zb.border:Hide()
                        end
                    end
                elseif m.radius and zIdx < MAX_ZONES then
                    if isFocused then hasTargetHull = true end
                    local rx = ProjectToCanvas(m.mapID, m.x + 1.8, m.y, w, h, isOpenMap, O, shownMapID)
                    local pxRad = rx and math.abs(rx - cx) or (1.8 / 100) * w
                    pxRad = math.max(11.0 * invScale, math.min(w * 0.095, pxRad))
                    local diam = pxRad * 2

                    zIdx = zIdx + 1
                    local zb = zoneBlobs[zIdx]
                    zb.fill:SetSize(diam, diam)
                    zb.fill:ClearAllPoints()
                    zb.fill:SetPoint("CENTER", overlay, "TOPLEFT", cx, cy)
                    zb.fill:SetVertexColor(zc[1], zc[2], zc[3], math.min(0.38, fa * 1.22))
                    zb.fill:Show()
                    zb.border:Hide()
                end
            end

            if not dupTarget and not dupRoute and cx and cy then
                if m.kind ~= "objective" or CanPlacePin(cx, cy, m.questID, false, 15, 7) then
                    pinIdx = pinIdx + 1
                    RenderSecondaryPin(pins[pinIdx], m, cx, cy, invScale, p, pinBaseLvl, false)
                    MarkPlacedPin(cx, cy, m.questID)
                end
            end

            -- Queue extra spaced spawn pins for broad camps so large zones read clearly like Questie
            if m.kind == "objective" and m.spreadPts then
                for sp = 1, #m.spreadPts - 1, 2 do
                    local sx, sy = ProjectToCanvas(m.mapID, m.spreadPts[sp], m.spreadPts[sp + 1], w, h, isOpenMap, O, shownMapID)
                    if sx and sy then
                        spreadQueue[#spreadQueue + 1] = { m = m, x = sx, y = sy }
                    end
                end
            end
        end

        -- Render spread icons last, only where there is clean breathing room
        for i = 1, #spreadQueue do
            if pinIdx >= MAX_PINS then break end
            local sq = spreadQueue[i]
            if CanPlacePin(sq.x, sq.y, sq.m.questID, true, 18, 16) then
                pinIdx = pinIdx + 1
                RenderSecondaryPin(pins[pinIdx], sq.m, sq.x, sq.y, invScale, p, pinBaseLvl, true)
                MarkPlacedPin(sq.x, sq.y, sq.m.questID)
            end
        end
    end

    renderedPinCount = pinIdx

    for i = zIdx + 1, MAX_ZONES do
        zoneBlobs[i].fill:Hide()
        zoneBlobs[i].border:Hide()
    end
    for i = eIdx + 1, MAX_HULL_DOTS do
        hullDots[i].sh:Hide()
        hullDots[i].cr:Hide()
    end
    for i = pinIdx + 1, MAX_PINS do
        pins[i].hit._step = nil
        pins[i].hit._cx = nil
        pins[i].hit._cy = nil
        pins[i].hit:Hide()
    end

    -- 2. Primary active target visualization
    local tx, ty = nil, nil
    if t and t.mapID and t.x and t.y then
        tx, ty = ProjectStepToCanvas(t, w, h, isOpenMap, O, shownMapID, ProjectToCanvas)
    end

    if not (tx and ty) then
        areaShadow:Hide()
        areaFill:Hide()
        areaRing:Hide()
        targetBtn._step = nil
        targetBtn._cx = nil
        targetBtn._cy = nil
        targetBtn:Hide()
        return
    end

    -- Anchor targetBtn directly to ScrollContainer at scale 1.0 on HIGH strata (clipped cleanly
    -- to viewport bounds) so it is 100% immune to blizzCanvas 15x zoom scaling AND always renders
    -- cleanly above BOTH Blizzard's WaypointLocationPinTemplate AND OpenMap's stitched wpSet diamond!
    local sc = WorldMapFrame and WorldMapFrame.ScrollContainer
    local inCombat = InCombatLockdown and InCombatLockdown()
    if sc and overlay.GetLeft and overlay.GetTop and sc.GetLeft and sc.GetTop then
        local ovLeft, ovTop = overlay:GetLeft(), overlay:GetTop()
        local scLeft, scTop = sc:GetLeft(), sc:GetTop()
        local ovEffNow = overlay:GetEffectiveScale() or 1
        local scEffNow = sc:GetEffectiveScale() or 1
        local scW, scH = sc:GetWidth() or 0, sc:GetHeight() or 0
        if ovLeft and ovTop and scLeft and scTop and scEffNow > 0 then
            local absX = (ovLeft + tx) * ovEffNow
            local absY = (ovTop + ty) * ovEffNow
            local lx = (absX / scEffNow) - scLeft
            local ly = (absY / scEffNow) - scTop
            if lx < -4 or lx > scW + 4 or ly > 4 or ly < -(scH + 4) then
                targetBtn._step = nil
                targetBtn._cx = nil
                targetBtn._cy = nil
                targetBtn:Hide()
                return
            end
            targetBtn._step = t
            targetBtn._cx = tx
            targetBtn._cy = ty
            if not inCombat then
                if targetBtn:GetParent() ~= sc then targetBtn:SetParent(sc) end
                if targetBtn:GetFrameStrata() ~= "HIGH" then targetBtn:SetFrameStrata("HIGH") end
                if targetBtn:GetFrameLevel() ~= 50 then targetBtn:SetFrameLevel(50) end
            end
            targetBtn:SetScale(1.0)
            targetBtn:ClearAllPoints()
            targetBtn:SetPoint("CENTER", sc, "TOPLEFT", lx, ly)
        end
    else
        targetBtn._step = t
        targetBtn._cx = tx
        targetBtn._cy = ty
        if not inCombat then
            if targetBtn:GetParent() ~= overlay then targetBtn:SetParent(overlay) end
            if targetBtn:GetFrameStrata() ~= "HIGH" then targetBtn:SetFrameStrata("HIGH") end
            if targetBtn:GetFrameLevel() ~= 50 then targetBtn:SetFrameLevel(50) end
        end
        targetBtn:SetScale(invScale)
        targetBtn:ClearAllPoints()
        targetBtn:SetPoint("CENTER", overlay, "TOPLEFT", tx / invScale, ty / invScale)
    end

    if t.kind == "objective" then
        local pulseT = 0.5 + 0.5 * math.sin((GetTime and GetTime() or 0) * 3.0)
        if hasTargetHull then
            areaShadow:Hide()
            areaFill:Hide()
            areaRing:Hide()
        else
            local zoneSize = 48 * invScale
            areaShadow:SetSize(zoneSize + (5 * invScale), zoneSize + (5 * invScale))
            areaShadow:ClearAllPoints()
            areaShadow:SetPoint("CENTER", overlay, "TOPLEFT", tx, ty)
            areaShadow:SetVertexColor(0.02, 0.03, 0.05, 0.30)
            areaShadow:Show()

            areaFill:SetSize(zoneSize, zoneSize)
            areaFill:ClearAllPoints()
            areaFill:SetPoint("CENTER", overlay, "TOPLEFT", tx, ty)
            areaFill:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 0.24 + 0.08 * pulseT)
            areaFill:Show()

            areaRing:Hide()
        end

        local mainTex = t.isHighLevel and PIN_DANGER or (LENS_ICON_BY_KIND[t.objKind] or LENS_KILL)
        targetBtn:SetSize(32, 32)

        targetRing:SetBlendMode("BLEND")
        targetRing:SetTexture(HALO_PRIME)
        targetRing:SetSize(28 + 4 * pulseT, 28 + 4 * pulseT)
        targetRing:SetVertexColor(1.0, 1.0, 1.0, 0.85 + 0.15 * pulseT)
        targetRing:Show()

        targetBg:SetTexture(mainTex)
        targetBg:SetSize(20, 20)
        targetBg:SetVertexColor(1.0, 1.0, 1.0, 1.0)
        targetBg:Show()
        targetGlyph:Hide()
    else
        areaShadow:Hide()
        areaFill:Hide()
        areaRing:Hide()

        local tex = (t.kind == "turnin") and PIN_TURNIN or ((t.kind == "corpse") and PIN_CORPSE or PIN_ACCEPT)

        targetBtn:SetSize(28, 28)
        targetRing:SetBlendMode("BLEND")
        targetRing:SetTexture(tex)
        targetRing:SetSize(25, 25)
        targetRing:SetVertexColor(1.0, 1.0, 1.0, 1.0)
        targetRing:Show()

        targetBg:Hide()
        targetGlyph:Hide()
    end
    targetBtn:Show()
end

local acc = 0
local hoverForced = false
local lastTrailDirtyKey = nil
local watcher = CreateFrame("Frame")
watcher:SetScript("OnUpdate", function(_, dt)
    if not (WorldMapFrame and WorldMapFrame:IsShown()) then
        lastTrailDirtyKey = nil
        if hoverForced then
            hoverForced = false
            if GameTooltip and GameTooltip:GetOwner() == targetBtn then GameTooltip:Hide() end
        end
        return
    end
    acc = acc + dt
    if acc >= 0.18 then
        acc = 0
        local N = WF.Nav
        local t = N and N.target
        local mID = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() or 0
        local sc = (overlay and overlay.GetEffectiveScale and overlay:GetEffectiveScale()) or 1
        local ow = (overlay and overlay.GetWidth and overlay:GetWidth()) or 0
        local oh = (overlay and overlay.GetHeight and overlay:GetHeight()) or 0
        local dirtyKey = string.format("%s:%.2f:%.0f:%.0f:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s:%s",
            tostring(mID), sc, ow, oh,
            tostring(N and N.polylineRev or 0),
            tostring(N and N.routeKind or ""),
            tostring(N and N.isProvisional or false),
            tostring(N and N.complete or false),
            tostring(N and N.fallbackLevel or 0),
            tostring(t and t.mapID or ""),
            tostring(t and t.questID or ""),
            tostring(t and t.kind or ""),
            tostring(t and t.x or ""),
            tostring(t and t.y or ""),
            tostring(WF.db and WF.db.trailStyle or ""),
            tostring(WF.db and WF.db.routePaused or false),
            tostring(WF.db and WF.db.atlasLens or false),
            tostring(WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive() or false))
        if dirtyKey ~= lastTrailDirtyKey then
            lastTrailDirtyKey = dirtyKey
            WMT.Draw()
        end
        -- Failsafe: even if Blizzard/OpenMap's 3D UserWaypoint diamond sits on a higher layer
        -- and steals OnEnter, IsMouseOver() still detects the cursor over our active target!
        if targetBtn and targetBtn:IsShown() and targetBtn._step and targetBtn:IsMouseOver() then
            if not GameTooltip:IsShown() or GameTooltip:GetOwner() ~= targetBtn then
                ShowPinTooltip(targetBtn, targetBtn._step)
                hoverForced = true
            end
        elseif hoverForced then
            hoverForced = false
            if GameTooltip and GameTooltip:GetOwner() == targetBtn then
                GameTooltip:Hide()
            end
        end
    end
end)

if WorldMapFrame and WorldMapFrame.HookScript then
    WorldMapFrame:HookScript("OnShow", function()
        currentParent = nil
        lastTrailDirtyKey = nil
        wipe(livePoiCache)
        wipe(livePinCache)
        livePoiTime = 0
        C_Timer.After(0.05, function() WMT.Draw() end)
    end)
end

-- Diagnostic helper (/rp pincheck) to inspect live Blizzard vs Runepath pin coordinates
function WMT.DebugPinCheck()
    local shown = WorldMapFrame and WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
    local O, stitched = GetOpenMapAPI()
    local cw = overlay and overlay:GetWidth() or 0
    local ch = overlay and overlay:GetHeight() or 0
    local sc = WorldMapFrame and WorldMapFrame.ScrollContainer
    local bc = WorldMapFrame and WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas()
    WF.Print(string.format("PinCheck: shownMap=%s stitched=%s canvas=%.1fx%.1f", tostring(shown), tostring(stitched), cw, ch))
    WF.Print(string.format("  sc=%s/%s bc=%s/%s ov=%s/%s(show=%s) artTop=%s",
        tostring(sc and sc:GetFrameStrata()), tostring(sc and sc:GetFrameLevel()),
        tostring(bc and bc:GetFrameStrata()), tostring(bc and bc:GetFrameLevel()),
        tostring(overlay and overlay:GetFrameStrata()), tostring(overlay and overlay:GetFrameLevel()), tostring(overlay and overlay:IsShown()),
        tostring(O and O.ArtTopLevel and O.ArtTopLevel())))
    local t = WF.Nav and WF.Nav.target
    local bl, bt, bw, bh = 0, 0, 0, 0
    if targetBtn and targetBtn.GetLeft then
        bl, bt, bw, bh = targetBtn:GetLeft() or 0, targetBtn:GetTop() or 0, targetBtn:GetWidth() or 0, targetBtn:GetHeight() or 0
    end
    WF.Print(string.format("  target=%s kind=%s (%.1f,%.1f) btn=%s/%s(show=%s vis=%s ea=%.2f cx=%s cy=%s sc=%.3f rect=%.0f,%.0f %.0fx%.0f tex=%s/%s)",
        tostring(t and t.title), tostring(t and t.kind), (t and t.x) or -1, (t and t.y) or -1,
        tostring(targetBtn and targetBtn:GetFrameStrata()), tostring(targetBtn and targetBtn:GetFrameLevel()),
        tostring(targetBtn and targetBtn:IsShown()), tostring(targetBtn and targetBtn:IsVisible()),
        (targetBtn and targetBtn.GetEffectiveAlpha and targetBtn:GetEffectiveAlpha()) or -1,
        tostring(targetBtn and targetBtn._cx and math.floor(targetBtn._cx)), tostring(targetBtn and targetBtn._cy and math.floor(targetBtn._cy)),
        (targetBtn and targetBtn:GetScale()) or -1, bl, bt, bw, bh,
        tostring(targetRing and targetRing:IsShown() and targetRing:GetTexture()),
        tostring(targetBg and targetBg:IsShown() and targetBg:GetTexture())))
    if targetBtn and targetBtn.GetCenter then
        local bwx, bwy = targetBtn:GetCenter()
        local bsc = targetBtn:GetEffectiveScale() or 1
        local swx, swy
        if sc and sc.GetCenter then swx, swy = sc:GetCenter() end
        local ssc = sc and sc:GetEffectiveScale() or 1
        WF.Print(string.format("  btnScreen=(%.0f,%.0f) scScreen=(%.0f,%.0f) ovAlpha=%.2f ovVis=%s",
            (bwx or 0) * bsc, (bwy or 0) * bsc, (swx or 0) * ssc, (swy or 0) * ssc,
            (overlay and overlay.GetEffectiveAlpha and overlay:GetEffectiveAlpha()) or -1,
            tostring(overlay and overlay:IsVisible())))
    end
    if sc and sc.GetChildren then
        for _, kid in ipairs({ sc:GetChildren() }) do
            if kid:IsVisible() and (kid:GetFrameLevel() or 0) >= 2000 then
                WF.Print(string.format("  scChild: %s %s/%d", tostring(kid:GetName() or "anon"), tostring(kid:GetFrameStrata()), kid:GetFrameLevel() or 0))
            end
        end
    end
    if WorldMapFrame and WorldMapFrame.EnumeratePinsByTemplate then
        local okW, iterW = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, "WaypointLocationPinTemplate")
        if okW and iterW then
            for wp in iterW do
                WF.Print(string.format("  WP pin: show=%s strata=%s lvl=%s", tostring(wp:IsShown()), tostring(wp:GetFrameStrata()), tostring(wp:GetFrameLevel())))
            end
        end
    end
    livePoiTime = 0
    RefreshLivePinCache()
    for qid, bp in pairs(livePinCache) do
        WF.Print(string.format("  BlizzPin Q#%d: nx=%.4f ny=%.4f", qid, bp[1] * 100, bp[2] * 100))
    end
    if shown and C_QuestLog and C_QuestLog.GetQuestsOnMap then
        local ok, list = pcall(C_QuestLog.GetQuestsOnMap, shown)
        if ok and type(list) == "table" then
            for i = 1, #list do
                local q = list[i]
                if q and q.questID and q.x and q.y then
                    WF.Print(string.format("  GetQuestsOnMap(%d) Q#%d: x=%.4f y=%.4f", shown, q.questID, q.x * 100, q.y * 100))
                end
            end
        end
    end
    if WF.Router and WF.Router.steps then
        for i = 1, #WF.Router.steps do
            local st = WF.Router.steps[i]
            if st and st.kind == "turnin" then
                WF.Print(string.format("  WF TurnIn Q#%d (map=%s): x=%.4f y=%.4f", st.questID or 0, tostring(st.mapID), st.x or 0, st.y or 0))
            end
        end
    end
    if O then return end
end

-- Hook OpenMap callbacks (when installed) so zoom/pan/stitch switches redraw immediately
local omCallbackOwner = {}
local function HookOpenMapCallbacks()
    local O = _G.OpenMapAPI
    if type(O) == "table" and type(O.RegisterCallback) == "function" then
        pcall(O.RegisterCallback, omCallbackOwner, "OpenMap_StitchedChanged", function() WMT.Draw() end)
        pcall(O.RegisterCallback, omCallbackOwner, "OpenMap_ViewChanged", function() WMT.Draw() end)
    end
end
C_Timer.After(1.0, function()
    HookOpenMapCallbacks()
    -- Pre-create the world map overlay out of combat so opening the map mid-combat always shows the route!
    if not (InCombatLockdown and InCombatLockdown()) then
        EnsureOverlay()
    end
end)

WF.On("NAV_TARGET_CHANGED", function() WMT.Draw() end)
WF.On("ROUTE_UPDATED", function() WMT.Draw() end)
WF.On("THEME_CHANGED", function() WMT.Draw() end)
WF.On("OPTIONS_CHANGED", function() WMT.Draw() end)
