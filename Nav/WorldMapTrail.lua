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

local MAX_PINS = 90
local pins = {}
local lensToggle = nil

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
local TEX_DIAMOND = "Interface\\AddOns\\Runepath\\Media\\trail_diamond.png"
local TEX_DASH    = "Interface\\AddOns\\Runepath\\Media\\trail_dash.png"
local PIN_ACCEPT  = "Interface\\AddOns\\Runepath\\Media\\pin_accept.png"
local PIN_TURNIN  = "Interface\\AddOns\\Runepath\\Media\\pin_turnin.png"
local PIN_CORPSE  = "Interface\\AddOns\\Runepath\\Media\\pin_corpse.png"
local PIN_GEM          = "Interface\\AddOns\\Runepath\\Media\\pin_gem.png"
local PING_RING_TEX    = "Interface\\Minimap\\Ping\\ping2"
local LENS_KILL        = PIN_GEM
local LENS_LOOT        = PIN_GEM
local LENS_OBJECT      = PIN_GEM
local LENS_TALK        = PIN_GEM
local LENS_ZONE_FILL   = "Interface\\AddOns\\Runepath\\Media\\lens_zone_fill.png"
local LENS_ZONE_BORDER = "Interface\\AddOns\\Runepath\\Media\\lens_zone_border.png"

local LENS_ICON_BY_KIND = {
    kill   = LENS_KILL,
    item   = LENS_LOOT,
    object = LENS_OBJECT,
    talk   = LENS_TALK,
}

local function ShowPinTooltip(anchor, step)
    if not step then return end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(anchor, "ANCHOR_RIGHT")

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
            WF.Nav.SetManualTarget(target)
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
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
        targetRing = targetBtn:CreateTexture(nil, "ARTWORK")
        targetRing:SetTexture(CIRCLE_TEX)
        targetRing:SetPoint("CENTER")

        targetBg = targetBtn:CreateTexture(nil, "ARTWORK", nil, 1)
        targetBg:SetTexture(CIRCLE_TEX)
        targetBg:SetPoint("CENTER")

        targetGlyph = targetBtn:CreateFontString(nil, "OVERLAY")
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
local function DrawWorldTrail(w, h, invScale, isOpenMap, O, shownMapID, p)
    local N = WF.Nav
    local t = N and N.target
    local pts = N and N.polyline
    if not (t and pts and #pts >= 2) then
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

    -- Project polyline vertices onto canvas
    local cPts = {}
    for i = 1, #pts do
        local cx, cy = ProjectWorldToCanvas(pInst, pts[i].wx, pts[i].wy, t.mapID, w, h, isOpenMap, O, shownMapID)
        if cx and cy then
            cPts[#cPts + 1] = { x = cx, y = cy }
        end
    end
    if #cPts < 2 then
        HideTrail()
        return
    end

    if style == "ribbon" then
        for i = 1, MAX_TRAIL_MARKS do
            trailMarks[i].sh:Hide()
            trailMarks[i].cr:Hide()
        end
        local lIdx = 0
        for i = 1, #cPts - 1 do
            if lIdx < MAX_TRAIL_LINES then
                lIdx = lIdx + 1
                local l = trailLines[lIdx]
                l.bg:SetThickness(math.max(1.5, 4.5 * invScale))
                l.bg:SetStartPoint("TOPLEFT", overlay, cPts[i].x, cPts[i].y)
                l.bg:SetEndPoint("TOPLEFT", overlay, cPts[i + 1].x, cPts[i + 1].y)
                l.bg:Show()

                l.fg:SetThickness(math.max(1.0, 2.4 * invScale))
                l.fg:SetColorTexture(col[1], col[2], col[3], 0.94)
                l.fg:SetStartPoint("TOPLEFT", overlay, cPts[i].x, cPts[i].y)
                l.fg:SetEndPoint("TOPLEFT", overlay, cPts[i + 1].x, cPts[i + 1].y)
                l.fg:Show()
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
        if style == "diamond" then
            tex, sz, shSz, useRot = TEX_DIAMOND, 8 * invScale, 11 * invScale, false
        elseif style == "dash" then
            tex, sz, shSz, useRot = TEX_DASH, 9 * invScale, 12 * invScale, true
        else
            tex, sz, shSz, useRot = TEX_CHEVRON, 10 * invScale, 13 * invScale, true
        end

        local spacing = 14 * invScale
        local totalPx = 0
        for i = 1, #cPts - 1 do
            local dx = cPts[i + 1].x - cPts[i].x
            local dy = cPts[i + 1].y - cPts[i].y
            totalPx = totalPx + math.sqrt(dx * dx + dy * dy)
        end
        -- Auto-expand spacing on long detours so the entire route reaches the destination pin (never cut off mid-air!)
        local maxSlots = MAX_TRAIL_MARKS - 2
        if maxSlots > 0 and (totalPx / spacing) > maxSlots then
            spacing = totalPx / maxSlots
        end
        local mIdx = 0
        local carry = math.min(10 * invScale, spacing * 0.5)

        for i = 1, #cPts - 1 do
            local x1, y1 = cPts[i].x, cPts[i].y
            local x2, y2 = cPts[i + 1].x, cPts[i + 1].y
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
                    m.sh:SetVertexColor(0, 0, 0, 0.78)
                    m.sh:Show()

                    m.cr:SetTexture(tex)
                    m.cr:SetSize(sz, sz)
                    m.cr:SetRotation(rot)
                    m.cr:ClearAllPoints()
                    m.cr:SetPoint("CENTER", overlay, "TOPLEFT", px, py)
                    m.cr:SetVertexColor(col[1], col[2], col[3], 0.96)
                    m.cr:Show()

                    pos = pos + spacing
                end
                carry = pos - segLen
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

local function RenderSecondaryPin(slot, st, cx, cy, invScale, p)
    slot.hit._step = st
    slot.hit:SetScale(invScale)
    slot.hit:ClearAllPoints()
    slot.hit:SetPoint("CENTER", overlay, "TOPLEFT", cx / invScale, cy / invScale)
    slot.glyph:Hide()

    if st.kind == "objective" and st.objKind and LENS_ICON_BY_KIND[st.objKind] then
        local isPrime = (st.isComboSpot == true) or (st.farmTier == "best")
        local c = p.isLight and { 0.88, 0.72, 0.46, 1.00 } or p.accent
        if st.isHighLevel then
            c = p.isLight and { 0.96, 0.40, 0.36, 1.00 } or p.danger
        elseif isPrime or st.isPreFarm then
            c = { 1.00, 0.84, 0.24 }
        elseif st.objKind == "kill" then
            c = p.isLight and { 0.98, 0.76, 0.30, 1.00 } or p.warn
        elseif st.objKind == "talk" then
            c = p.isLight and { 0.36, 0.90, 0.56, 1.00 } or p.ok
        end

        if isPrime then
            slot.hit:SetSize(28, 28)
            slot.ring:SetTexture(PING_RING_TEX)
            slot.ring:SetBlendMode("ADD")
            slot.ring:SetSize(28, 28)
            slot.ring:SetVertexColor(c[1], c[2], c[3], 0.96)
            slot.ring:Show()

            slot.bg:SetTexture(CIRCLE_TEX)
            slot.bg:SetSize(16, 16)
            slot.bg:SetVertexColor(0.04, 0.05, 0.08, 0.94)
            slot.bg:Show()

            slot.icon:SetTexture(PIN_GEM)
            slot.icon:SetSize(11, 11)
            slot.icon:SetVertexColor(1.0, 0.94, 0.72, 1.0)
            slot.icon:Show()
        else
            slot.hit:SetSize(16, 16)
            slot.ring:SetBlendMode("BLEND")
            slot.ring:SetTexture(CIRCLE_TEX)
            slot.ring:SetSize(16, 16)
            slot.ring:SetVertexColor(c[1], c[2], c[3], 0.60)
            slot.ring:Show()

            slot.bg:SetTexture(CIRCLE_TEX)
            slot.bg:SetSize(13, 13)
            slot.bg:SetVertexColor(0.04, 0.05, 0.08, 0.94)
            slot.bg:Show()

            slot.icon:SetTexture(PIN_GEM)
            slot.icon:SetSize(8.5, 8.5)
            slot.icon:SetVertexColor(c[1] * 0.45 + 0.55, c[2] * 0.45 + 0.55, c[3] * 0.45 + 0.55, 1.0)
            slot.icon:Show()
        end
    elseif st.kind == "objective" then
        slot.hit:SetSize(26, 26)
        slot.ring:SetTexture(CIRCLE_TEX)
        slot.ring:SetSize(26, 26)
        slot.ring:SetVertexColor(p.warn[1], p.warn[2], p.warn[3], 0.34)
        slot.ring:Show()

        slot.bg:SetTexture(CIRCLE_TEX)
        slot.bg:SetSize(9, 9)
        slot.bg:SetVertexColor(p.warn[1], p.warn[2], p.warn[3], 0.92)
        slot.bg:Show()

        slot.icon:Hide()
    else
        local c = (st.kind == "turnin") and p.ok or p.accent
        slot.hit:SetSize(20, 20)
        slot.ring:SetBlendMode("BLEND")
        slot.ring:SetTexture((st.kind == "turnin") and PIN_TURNIN or PIN_ACCEPT)
        slot.ring:SetSize(20, 20)
        slot.ring:SetVertexColor(c[1], c[2], c[3], 0.96)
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

    -- 0. Draw curved Runepath Atlas route trail on the big map!
    if showTrail then
        DrawWorldTrail(w, h, invScale, isOpenMap, O, shownMapID, p)
    else
        HideTrail()
    end

    -- 1. Secondary steps + Atlas Lens clustered objective pins
    local pinIdx = 0
    local seenAT = {}
    if showTrail and WF.Router and WF.Router.steps then
        for i = 1, #WF.Router.steps do
            local st = WF.Router.steps[i]
            local isSameAsTarget = (t and st.questID == t.questID and st.kind == t.kind)
            local skipForLens = (showLens and st.kind == "objective")
            if st and st.kind ~= "done" and not isSameAsTarget and not skipForLens and st.mapID and st.x and st.y and pinIdx < MAX_PINS then
                local cx, cy = ProjectStepToCanvas(st, w, h, isOpenMap, O, shownMapID, ProjectToCanvas)
                if cx and cy then
                    pinIdx = pinIdx + 1
                    RenderSecondaryPin(pins[pinIdx], st, cx, cy, invScale, p)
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

            -- Draw sleek translucent territory wash only (no dotted perimeter clutter)
            if cx and cy and m.kind == "objective" and (m.hull or m.radius) then
                local isFocused = (t and t.questID == m.questID)
                local zc = p.accent
                local fa = 0.28
                if m.isHighLevel then
                    zc = p.danger
                    fa = 0.30
                elseif m.isPreFarm then
                    zc = { 1.00, 0.82, 0.28 }
                    fa = 0.22
                elseif isFocused then
                    zc = p.accent
                    fa = 0.36 + 0.08 * pulse
                elseif m.objKind == "talk" then
                    zc = p.ok
                    fa = 0.26
                end

                local fPts = m.fillPts
                if m.hull and fPts and #fPts >= 2 then
                    if isFocused then hasTargetHull = true end
                    local rx = ProjectToCanvas(m.mapID, m.x + 2.25, m.y, w, h, isOpenMap, O, shownMapID)
                    local fRad = rx and math.abs(rx - cx) or (2.25 / 100) * w
                    fRad = math.max(6.0 * invScale, math.min(w * 0.11, fRad))
                    local fDiam = fRad * 2
                    local fAlpha = isFocused and (0.40 + 0.07 * pulse) or math.min(0.44, fa * 1.25)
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
                    -- Single isolated spawn: pure translucent glow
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
                    zb.fill:SetVertexColor(zc[1], zc[2], zc[3], math.min(0.46, fa * 1.30))
                    zb.fill:Show()
                    zb.border:Hide()
                end
            end

            if not dupTarget and not dupRoute and cx and cy then
                pinIdx = pinIdx + 1
                RenderSecondaryPin(pins[pinIdx], m, cx, cy, invScale, p)
            end
        end
    end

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
        targetBtn:Hide()
        return
    end

    targetBtn._step = t
    targetBtn:SetScale(invScale)
    targetBtn:ClearAllPoints()
    targetBtn:SetPoint("CENTER", overlay, "TOPLEFT", tx / invScale, ty / invScale)

    if t.kind == "objective" then
        if hasTargetHull then
            -- Atlas Lens already rendered the real organic territory curve: hide redundant circle!
            areaShadow:Hide()
            areaFill:Hide()
            areaRing:Hide()
            targetBtn:SetSize(28, 28)
        else
            local pulseT = 0.5 + 0.5 * math.sin((GetTime and GetTime() or 0) * 3.0)
            local zoneSize = 48 * invScale

            areaShadow:SetSize(zoneSize + (5 * invScale), zoneSize + (5 * invScale))
            areaShadow:ClearAllPoints()
            areaShadow:SetPoint("CENTER", overlay, "TOPLEFT", tx, ty)
            areaShadow:SetVertexColor(0.02, 0.03, 0.05, 0.35)
            areaShadow:Show()

            areaFill:SetSize(zoneSize, zoneSize)
            areaFill:ClearAllPoints()
            areaFill:SetPoint("CENTER", overlay, "TOPLEFT", tx, ty)
            areaFill:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 0.30 + 0.10 * pulseT)
            areaFill:Show()

            areaRing:Hide()

            targetBtn:SetSize(52, 52)
        end
        targetBtn:SetFrameLevel(math.max((overlay:GetFrameLevel() or 50) + 450, 2650))
        targetRing:SetTexture(CIRCLE_TEX)
        targetRing:SetSize(14, 14)
        targetRing:SetVertexColor(0.02, 0.03, 0.05, 0.85)
        targetRing:Show()

        targetBg:SetTexture(CIRCLE_TEX)
        targetBg:SetSize(9, 9)
        targetBg:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1.0)
        targetBg:Show()
        targetGlyph:Hide()
    else
        areaShadow:Hide()
        areaFill:Hide()
        areaRing:Hide()

        local c = (t.kind == "turnin") and p.ok or ((t.kind == "corpse") and p.danger or p.accent)
        local tex = (t.kind == "turnin") and PIN_TURNIN or ((t.kind == "corpse") and PIN_CORPSE or PIN_ACCEPT)

        targetBtn:SetSize(28, 28)
        targetBtn:SetFrameLevel(math.max((overlay:GetFrameLevel() or 50) + 450, 2650))
        targetRing:SetTexture(tex)
        targetRing:SetSize(26, 26)
        targetRing:SetVertexColor(c[1], c[2], c[3], 1.0)
        targetRing:Show()

        targetBg:Hide()
        targetGlyph:Hide()
    end
    targetBtn:Show()
end

local acc = 0
local hoverForced = false
local watcher = CreateFrame("Frame")
watcher:SetScript("OnUpdate", function(_, dt)
    if not (WorldMapFrame and WorldMapFrame:IsShown()) then
        if hoverForced then
            hoverForced = false
            if GameTooltip and GameTooltip:GetOwner() == targetBtn then GameTooltip:Hide() end
        end
        return
    end
    acc = acc + dt
    if acc >= 0.10 then
        acc = 0
        WMT.Draw()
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
    WF.Print(string.format("PinCheck: shownMap=%s stitched=%s canvas=%.1fx%.1f", tostring(shown), tostring(stitched), cw, ch))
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
C_Timer.After(1.0, HookOpenMapCallbacks)

WF.On("NAV_TARGET_CHANGED", function() WMT.Draw() end)
WF.On("ROUTE_UPDATED", function() WMT.Draw() end)
WF.On("THEME_CHANGED", function() WMT.Draw() end)
WF.On("OPTIONS_CHANGED", function() WMT.Draw() end)
