-- =============================================================================
-- Runepath // MinimapTrail + Minimap Atlas Lens
--   * 4 Signature Minimap Route Styles (Chevrons, Laser Ribbon, Diamonds, Dashes)
--   * Minimap Atlas Lens: compact theme-colored quest pins (!, ?, kill, loot,
--     object, talk) with interactive hover tooltips + Left-click reroute
--   * Real Spawn Micro-Pings: subtle dots at actual mob/object spawn spots when
--     you enter a quest area (disappear automatically as you complete it)
--   * Animated Radar Arrival Pulse + Edge Directional Pointer when out of range
-- =============================================================================

local _, WF = ...

local Trail = {}
WF.MinimapTrail = Trail

local TEX_CHEVRON = "Interface\\AddOns\\Runepath\\Media\\trail_chevron.png"
local TEX_DIAMOND = "Interface\\AddOns\\Runepath\\Media\\trail_diamond.png"
local TEX_DASH    = "Interface\\AddOns\\Runepath\\Media\\trail_dash.png"
local TEX_ORB     = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
local TEX_RING    = "Interface\\AddOns\\Runepath\\Media\\lens_zone_border.png"
local PIN_ACCEPT  = "Interface\\AddOns\\Runepath\\Media\\rp_pin_accept.png"
local PIN_TURNIN  = "Interface\\AddOns\\Runepath\\Media\\rp_pin_turnin.png"
local PIN_CORPSE  = "Interface\\AddOns\\Runepath\\Media\\rp_pin_corpse.png"
local PIN_DANGER  = "Interface\\AddOns\\Runepath\\Media\\rp_pin_danger.png"
local HALO_PRIME  = "Interface\\AddOns\\Runepath\\Media\\rp_halo_prime.png"
local LENS_KILL   = "Interface\\AddOns\\Runepath\\Media\\rp_pin_kill.png"
local LENS_LOOT   = "Interface\\AddOns\\Runepath\\Media\\rp_pin_loot.png"
local LENS_OBJECT = "Interface\\AddOns\\Runepath\\Media\\rp_pin_object.png"
local LENS_TALK   = "Interface\\AddOns\\Runepath\\Media\\rp_pin_talk.png"
local MM_KILL     = LENS_KILL

local LENS_ICON_BY_KIND = {
    kill   = LENS_KILL,
    item   = LENS_LOOT,
    object = LENS_OBJECT,
    talk   = LENS_TALK,
}

local SPAWN_ICON_BY_KIND = {
    kill   = MM_KILL,
    item   = LENS_LOOT,
    object = LENS_OBJECT,
    talk   = LENS_TALK,
}

local OUTDOOR_RADII = { [0] = 233.33, [1] = 200.0, [2] = 166.67, [3] = 133.33, [4] = 100.0, [5] = 66.67 }
local INDOOR_RADII  = { [0] = 150.0,  [1] = 120.0, [2] = 90.0,   [3] = 60.0,   [4] = 40.0,  [5] = 25.0  }

local function GetMinimapRadiusYards()
    -- Prefer Blizzard's exact live view radius (matches the 3D UserWaypoint diamond pixel-for-pixel!)
    if C_Minimap and C_Minimap.GetViewRadius then
        local ok, r = pcall(C_Minimap.GetViewRadius)
        if ok and type(r) == "number" and not WF.IsSecret(r) and r > 5 then
            return r
        end
    end
    if Minimap and Minimap.GetViewRadius then
        local ok, r = pcall(Minimap.GetViewRadius, Minimap)
        if ok and type(r) == "number" and not WF.IsSecret(r) and r > 5 then
            return r
        end
    end
    local zoom = Minimap:GetZoom() or 0
    local isIndoor = IsIndoors and IsIndoors()
    if WF.IsSecret(isIndoor) then isIndoor = false end
    local tbl = isIndoor and INDOOR_RADII or OUTDOOR_RADII
    return tbl[zoom] or 133.33
end

local function IsSquareMinimap()
    if _G.GetMinimapShape then
        local shape = _G.GetMinimapShape()
        if shape == "SQUARE" then return true end
    end
    return false
end

local overlay = CreateFrame("Frame", "RunepathMinimapTrailOverlay", Minimap)
overlay:SetAllPoints(Minimap)
overlay:SetFrameLevel(Minimap:GetFrameLevel() + 4)

-- Marker pool (shared by chevron, diamond, dash)
local MAX_MARKERS = 28
local markers = {}
for i = 1, MAX_MARKERS do
    local shadow = overlay:CreateTexture(nil, "ARTWORK")
    shadow:Hide()
    local core = overlay:CreateTexture(nil, "OVERLAY")
    core:Hide()
    markers[i] = { shadow = shadow, core = core }
end

-- Ribbon vector line pool (for "ribbon" Laser Ribbon style)
local MAX_SEGS = 24
local lines = {}
for i = 1, MAX_SEGS do
    local bgLine = overlay:CreateLine(nil, "ARTWORK")
    bgLine:SetThickness(4.2)
    bgLine:SetColorTexture(0, 0, 0, 0.72)
    bgLine:Hide()

    local fgLine = overlay:CreateLine(nil, "OVERLAY")
    fgLine:SetThickness(2.2)
    fgLine:Hide()

    lines[i] = { bg = bgLine, fg = fgLine }
end

-- Traveling bright pulse spark for Laser Ribbon
local pulseHalo = overlay:CreateTexture(nil, "OVERLAY", nil, 1)
pulseHalo:SetSize(13, 13)
pulseHalo:SetTexture(TEX_ORB)
pulseHalo:Hide()

local pulseCore = overlay:CreateTexture(nil, "OVERLAY", nil, 2)
pulseCore:SetSize(6, 6)
pulseCore:SetTexture(TEX_ORB)
pulseCore:SetVertexColor(1, 1, 1, 0.98)
pulseCore:Hide()

-- Tooltip + click handler for Minimap Atlas Lens & primary target pins (with combined nearby quests)
local function AppendMinimapTooltipBlock(step, p)
    local lvlStr = step.level and ("  |cFF9AA0AA[" .. step.level .. "]|r") or ""
    GameTooltip:AddLine((step.title or WF.L("Quest", "Misión")) .. lvlStr, 1, 1, 1)

    if step.kind == "turnin" then
        GameTooltip:AddLine(WF.L("Ready to Turn In", "Lista para entregar"), p.ok[1], p.ok[2], p.ok[3])
        if step.npcName then
            GameTooltip:AddLine("  " .. step.npcName, 0.90, 0.90, 0.94)
        end
    elseif step.kind == "accept" then
        GameTooltip:AddLine(WF.L("Available Quest", "Misión disponible"), p.accent[1], p.accent[2], p.accent[3])
        if step.npcName then
            GameTooltip:AddLine("  " .. step.npcName, 0.90, 0.90, 0.94)
        end
    elseif step.kind == "corpse" then
        GameTooltip:AddLine(WF.L("Your Corpse", "Tu cadáver"), p.danger[1], p.danger[2], p.danger[3])
    else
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
            local shown = math.min(#step.sources, 3)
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
        end
        if step.isHighLevel then
            local warnTxt = (step.dangerReason == "elite")
                and WF.L("Elite enemies nearby — caution!", "Enemigos élite en esta zona — ¡precaución!")
                or  WF.L("High-level enemies nearby — caution!", "Enemigos de nivel alto — ¡precaución!")
            GameTooltip:AddLine(warnTxt, p.danger[1], p.danger[2], p.danger[3])
        end
    end
end

local mmPins -- forward ref for combined hover tooltip

local function ShowMinimapPinTooltip(anchor, step)
    if not step then return end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(anchor, "ANCHOR_LEFT")

    local entries = { step }
    local seenKey = { [tostring(step.questID) .. ":" .. tostring(step.kind) .. ":" .. tostring(step.objText or "")] = true }
    if mmPins and anchor and anchor._mx and anchor._my then
        for i = 1, #mmPins do
            local sl = mmPins[i]
            local other = sl and sl.btn and sl.btn._step
            if other and sl.btn:IsShown() and sl.btn._mx and sl.btn._my then
                local dx = sl.btn._mx - anchor._mx
                local dy = sl.btn._my - anchor._my
                if (dx * dx + dy * dy) <= (14 * 14) then
                    local ok = tostring(other.questID) .. ":" .. tostring(other.kind) .. ":" .. tostring(other.objText or "")
                    if not seenKey[ok] then
                        seenKey[ok] = true
                        entries[#entries + 1] = other
                        if #entries >= 5 then break end
                    end
                end
            end
        end
    end

    for i = 1, #entries do
        if i > 1 then GameTooltip:AddLine(" ") end
        AppendMinimapTooltipBlock(entries[i], p)
    end
    GameTooltip:AddLine(WF.L("Left-click: Guide me here", "Clic izq: Llévame aquí"), 0.45, 0.92, 0.58)
    GameTooltip:Show()
end

-- Real Spawn Micro-Icons pool (crisp skull / loot / object / talk icons at actual spawn spots)
local MAX_MM_SPAWNS = 64
local mmSpawns = {}
for i = 1, MAX_MM_SPAWNS do
    local btn = CreateFrame("Frame", nil, overlay)
    btn:SetSize(11, 11)
    btn:EnableMouse(true)
    btn:SetFrameLevel(overlay:GetFrameLevel() + 1)
    btn:SetScript("OnEnter", function(self)
        if self._step then ShowMinimapPinTooltip(self, self._step) end
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    btn:SetScript("OnMouseUp", function(self, mouseBtn)
        if not self._step then return end
        if mouseBtn == "LeftButton" and WF.Nav then
            local st = self._step
            if st.kind == "objective" and st.questID and WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(st.questID)
                and WF.Router and WF.Router.SetLiveFocusQuest and not (WF.db and WF.db.routePaused) then
                if WF.Nav.manualTarget then WF.Nav.ClearManualTarget() end
                WF.Router.SetLiveFocusQuest(st.questID)
            else
                if WF.db and WF.db.routePaused and WF.Places and WF.Places.BeginTempTravel then
                    WF.Places.BeginTempTravel()
                    if WF.Places.SaveTempTravel then WF.Places.SaveTempTravel(st) end
                end
                if WF.Services and WF.Services.GoToPoint then
                    WF.Services.GoToPoint(st, false, false)
                else
                    WF.Nav.SetManualTarget(st)
                end
            end
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
        end
    end)
    btn:Hide()

    local sh = btn:CreateTexture(nil, "ARTWORK", nil, 0)
    sh:SetTexture(TEX_ORB)
    sh:SetVertexColor(0.02, 0.03, 0.05, 0.78)
    sh:SetPoint("CENTER")

    local icon = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    icon:SetPoint("CENTER")

    mmSpawns[i] = { btn = btn, sh = sh, icon = icon }
end

-- Minimap Atlas Lens interactive pins pool
local MAX_MM_PINS = 26
mmPins = {}
for i = 1, MAX_MM_PINS do
    local btn = CreateFrame("Frame", nil, overlay)
    btn:SetSize(13, 13)
    btn:EnableMouse(true)
    btn:SetFrameLevel(overlay:GetFrameLevel() + 2)
    btn:SetScript("OnEnter", function(self)
        if self._step then ShowMinimapPinTooltip(self, self._step) end
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    btn:SetScript("OnMouseUp", function(self, mouseBtn)
        if not self._step then return end
        if mouseBtn == "LeftButton" and WF.Nav then
            local st = self._step
            if st.kind == "objective" and st.questID and WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(st.questID)
                and WF.Router and WF.Router.SetLiveFocusQuest and not (WF.db and WF.db.routePaused) then
                if WF.Nav.manualTarget then WF.Nav.ClearManualTarget() end
                WF.Router.SetLiveFocusQuest(st.questID)
            else
                if WF.db and WF.db.routePaused and WF.Places and WF.Places.BeginTempTravel then
                    WF.Places.BeginTempTravel()
                    if WF.Places.SaveTempTravel then WF.Places.SaveTempTravel(st) end
                end
                if WF.Services and WF.Services.GoToPoint then
                    WF.Services.GoToPoint(st, false, false)
                else
                    WF.Nav.SetManualTarget(st)
                end
            end
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Guiding to: |cFFFFFFFF", "Llevándote a: |cFFFFFFFF") .. tostring(st.title) .. "|r")
        elseif mouseBtn == "RightButton" and WF.Nav and WF.Nav.manualTarget then
            WF.Nav.ClearManualTarget()
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
            WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
        end
    end)
    btn:Hide()

    local ring = btn:CreateTexture(nil, "ARTWORK", nil, 0)
    ring:SetTexture(TEX_ORB)
    ring:SetPoint("CENTER")

    local bg = btn:CreateTexture(nil, "ARTWORK", nil, 1)
    bg:SetTexture(TEX_ORB)
    bg:SetPoint("CENTER")

    local icon = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    icon:SetPoint("CENTER")

    mmPins[i] = { btn = btn, ring = ring, bg = bg, icon = icon }
end

-- Primary target interactive badge (sits above Blizzard's generic 'Map Pin' so our real tooltip wins!)
local radarRing = overlay:CreateTexture(nil, "ARTWORK", nil, 0)
radarRing:SetTexture(TEX_RING)
radarRing:SetBlendMode("ADD")
radarRing:Hide()

local endBtn = CreateFrame("Frame", nil, overlay)
endBtn:SetSize(18, 18)
endBtn:EnableMouse(true)
endBtn:SetFrameLevel(overlay:GetFrameLevel() + 28)
endBtn:SetScript("OnEnter", function(self)
    if self._step then ShowMinimapPinTooltip(self, self._step) end
end)
endBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
endBtn:SetScript("OnMouseUp", function(_, mouseBtn)
    if mouseBtn == "RightButton" and WF.Nav and WF.Nav.manualTarget then
        WF.Nav.ClearManualTarget()
        if WF.GuideFrame then WF.GuideFrame.Refresh() end
        WF.Print(WF.L("Returned to automatic route.", "De vuelta a la ruta automática."))
    end
end)
endBtn:Hide()

local endRing = endBtn:CreateTexture(nil, "ARTWORK", nil, 2)
endRing:SetTexture(TEX_ORB)
endRing:SetSize(16, 16)
endRing:SetPoint("CENTER")

local endBg = endBtn:CreateTexture(nil, "ARTWORK", nil, 3)
endBg:SetTexture(TEX_ORB)
endBg:SetSize(13, 13)
endBg:SetVertexColor(0.03, 0.04, 0.06, 0.94)
endBg:SetPoint("CENTER")

local endIcon = endBtn:CreateTexture(nil, "OVERLAY", nil, 3)
endIcon:SetSize(11, 11)
endIcon:SetPoint("CENTER")

local edgeShadow = overlay:CreateTexture(nil, "OVERLAY", nil, 1)
edgeShadow:SetTexture(TEX_CHEVRON)
edgeShadow:SetSize(13, 13)
edgeShadow:SetVertexColor(0, 0, 0, 0.85)
edgeShadow:Hide()

local edgeArrow = overlay:CreateTexture(nil, "OVERLAY", nil, 2)
edgeArrow:SetTexture(TEX_CHEVRON)
edgeArrow:SetSize(10, 10)
edgeArrow:Hide()

-- Compact transition markers on the minimap (climb / drop / ferry / elevator / portal)
-- Packed into a single table to stay well below Lua 5.1's 60-upvalue limit per closure!
local TRANS = {
    max = 4,
    markers = {},
    meta = {
        climb    = { glyph = "^", r = 0.35, g = 0.85, b = 1.00, en = "Climb / Ramp ahead",     es = "Subida / Rampa" },
        drop     = { glyph = "v", r = 1.00, g = 0.62, b = 0.22, en = "Drop / Descent ahead",   es = "Bajada / Desnivel" },
        boat     = { glyph = "F", r = 0.30, g = 0.78, b = 1.00, en = "Boat / Ferry dock",      es = "Muelle / Ferry" },
        zeppelin = { glyph = "Z", r = 0.95, g = 0.45, b = 0.35, en = "Zeppelin tower",         es = "Torre de zepelín" },
        elevator = { glyph = "E", r = 1.00, g = 0.84, b = 0.30, en = "Elevator",               es = "Ascensor" },
        portal   = { glyph = "P", r = 0.82, g = 0.48, b = 1.00, en = "Portal",                 es = "Portal" },
    },
}
for i = 1, TRANS.max do
    local tb = CreateFrame("Frame", nil, overlay)
    tb:SetSize(14, 14)
    tb:EnableMouse(true)
    tb:SetFrameLevel(overlay:GetFrameLevel() + 26)
    tb:SetScript("OnEnter", function(self)
        local m = self._meta
        if not m then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(WF.L(m.en, m.es), m.r, m.g, m.b)
        if self._detail and self._detail ~= "" then
            GameTooltip:AddLine(self._detail, 0.90, 0.92, 0.95, true)
        end
        GameTooltip:Show()
    end)
    tb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tb:Hide()

    local tring = tb:CreateTexture(nil, "ARTWORK", nil, 0)
    tring:SetTexture(TEX_ORB)
    tring:SetSize(14, 14)
    tring:SetPoint("CENTER")

    local tbg = tb:CreateTexture(nil, "ARTWORK", nil, 1)
    tbg:SetTexture(TEX_ORB)
    tbg:SetSize(11, 11)
    tbg:SetVertexColor(0.05, 0.06, 0.09, 0.95)
    tbg:SetPoint("CENTER")

    local ttxt = tb:CreateFontString(nil, "OVERLAY")
    ttxt:SetFont("Fonts\\FRIZQT__.TTF", 8, "OUTLINE")
    ttxt:SetPoint("CENTER", 0, 0)

    TRANS.markers[i] = { btn = tb, ring = tring, txt = ttxt }
end

local function HideTransMarkers()
    for i = 1, TRANS.max do
        TRANS.markers[i].btn._meta = nil
        TRANS.markers[i].btn._detail = nil
        TRANS.markers[i].btn:Hide()
    end
end

-- Pre-projected world-yard cache for Atlas Lens minimap markers & micro-spawns
local cachedMapID = nil
local cachedPins  = {}
local cachedSpawns = {}
local cacheDirty  = true

local function RebuildMinimapLensCache(mapID, pInst)
    wipe(cachedPins)
    wipe(cachedSpawns)
    cachedMapID = mapID
    cacheDirty = false

    if not (mapID and pInst and WF.db and WF.db.atlasLens and WF.AtlasLens and WF.Nav and WF.Nav.MapToWorld) then
        return
    end

    local lens = WF.AtlasLens.GetMarkers(mapID)
    if type(lens) ~= "table" then return end

    for i = 1, #lens do
        local m = lens[i]
        if m and m.mapID == mapID and m.x and m.y then
            local hasRealSpawns = (m.kind == "objective" and type(m.rawPts) == "table" and #m.rawPts >= 2)
            -- On the close-up minimap, skip the mathematical cluster-center pin when we have real spawn points!
            if not hasRealSpawns then
                local inst, wx, wy = WF.Nav.MapToWorld(mapID, m.x, m.y)
                if inst == pInst and wx and wy then
                    cachedPins[#cachedPins + 1] = {
                        wx   = wx,
                        wy   = wy,
                        step = m,
                    }
                end
            end
            if hasRealSpawns then
                for k = 1, #m.rawPts - 1, 2 do
                    local sInst, swx, swy = WF.Nav.MapToWorld(mapID, m.rawPts[k], m.rawPts[k + 1])
                    if sInst == pInst and swx and swy then
                        cachedSpawns[#cachedSpawns + 1] = {
                            wx          = swx,
                            wy          = swy,
                            questID     = m.questID,
                            objKind     = m.objKind,
                            isPreFarm   = m.isPreFarm,
                            isHighLevel = m.isHighLevel,
                            isPrime     = (m.isComboSpot == true) or (m.farmTier == "best"),
                            step        = m,
                        }
                    end
                end
            end
        end
    end
end

local function HideMarkers()
    for i = 1, MAX_MARKERS do
        markers[i].shadow:Hide()
        markers[i].core:Hide()
    end
end

local function HideRibbon()
    for i = 1, MAX_SEGS do
        lines[i].bg:Hide()
        lines[i].fg:Hide()
    end
    pulseHalo:Hide()
    pulseCore:Hide()
end

local function HideEndpoint()
    radarRing:Hide()
    endBtn._step = nil
    endBtn:Hide()
    edgeShadow:Hide()
    edgeArrow:Hide()
end

local function HideLens()
    for i = 1, MAX_MM_SPAWNS do
        mmSpawns[i].btn._step = nil
        mmSpawns[i].btn:Hide()
    end
    for i = 1, MAX_MM_PINS do
        mmPins[i].btn._step = nil
        mmPins[i].btn:Hide()
    end
end

local function HideAll()
    HideMarkers()
    HideRibbon()
    HideEndpoint()
    HideLens()
    HideTransMarkers()
end

local function IsInsideMinimap(x, y, halfW, halfH, isSq)
    local inset = 7
    if isSq then
        return math.abs(x) <= (halfW - inset) and math.abs(y) <= (halfH - inset)
    else
        local r = math.min(halfW, halfH) - inset
        return (x * x + y * y) <= (r * r)
    end
end

-- Project a point onto the minimap's outer edge for the directional edge pointer
local function ClampToEdge(x, y, halfW, halfH, isSq)
    local inset = 7
    if isSq then
        local limX = halfW - inset
        local limY = halfH - inset
        local sx = (math.abs(x) > 0.001) and (limX / math.abs(x)) or 9999
        local sy = (math.abs(y) > 0.001) and (limY / math.abs(y)) or 9999
        local s = math.min(sx, sy)
        return x * s, y * s
    else
        local r = math.min(halfW, halfH) - inset
        local len = math.sqrt(x * x + y * y)
        if len < 0.001 then return 0, r end
        return (x / len) * r, (y / len) * r
    end
end

-- Analytic segment clipping against round (quadratic circle) or square (Liang-Barsky rect) minimap face.
-- Handles long segments passing straight THROUGH the minimap with both endpoints outside!
local function ClipSegmentToFace(x1, y1, x2, y2, halfW, halfH, isSq)
    local dx, dy = x2 - x1, y2 - y1
    if isSq then
        local limX, limY = halfW - 6, halfH - 6
        local t0, t1 = 0.0, 1.0
        local function clip(p, q)
            if p == 0 then return q >= 0 end
            local r = q / p
            if p < 0 then
                if r > t1 then return false end
                if r > t0 then t0 = r end
            else
                if r < t0 then return false end
                if r < t1 then t1 = r end
            end
            return true
        end
        if clip(-dx, x1 + limX) and clip(dx, limX - x1)
            and clip(-dy, y1 + limY) and clip(dy, limY - y1) then
            return x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1
        end
        return nil
    else
        local r = math.min(halfW, halfH) - 6
        local a = dx * dx + dy * dy
        if a < 0.0001 then
            if (x1 * x1 + y1 * y1) <= (r * r) then return x1, y1, x2, y2 end
            return nil
        end
        local b = 2 * (x1 * dx + y1 * dy)
        local c = (x1 * x1 + y1 * y1) - (r * r)
        local disc = b * b - 4 * a * c
        if disc < 0 then return nil end
        local sq = math.sqrt(disc)
        local t0 = (-b - sq) / (2 * a)
        local t1 = (-b + sq) / (2 * a)
        if t1 < 0 or t0 > 1 then return nil end
        if t0 < 0 then t0 = 0 end
        if t1 > 1 then t1 = 1 end
        return x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1
    end
end

local LIGHT_MAP_ACCENT = { 0.88, 0.72, 0.46, 1.00 }
local LIGHT_MAP_OK     = { 0.36, 0.90, 0.56, 1.00 }
local LIGHT_MAP_DANGER = { 0.96, 0.40, 0.36, 1.00 }

local flowPhase = 0
local waveT = 0
local radarT = 0
local acc = 0
local appliedStyle = nil
local lastPosInst, lastPosWX, lastPosWY, lastPosAt = nil, nil, nil, -100

overlay:SetScript("OnUpdate", function(_, dt)
    local showTrail = WF.db and WF.db.minimapDots
    local showLens  = WF.db and WF.db.atlasLens
    if not showTrail and not showLens then
        HideAll()
        return
    end

    acc = acc + dt
    if acc < 0.06 then return end -- crisp ~16.7 Hz while mounted, negligible CPU
    local stepDt = acc
    acc = 0

    local N = WF.Nav
    if not (N and N.GetPlayerWorldPos) then
        HideAll()
        return
    end

    local pInst, pwx, pwy = N.GetPlayerWorldPos()
    local nowMM = GetTime and GetTime() or 0
    local inCombatMM = (InCombatLockdown and InCombatLockdown())
        or (UnitAffectingCombat and UnitAffectingCombat("player"))
    if pInst and pwx and pwy then
        lastPosInst, lastPosWX, lastPosWY, lastPosAt = pInst, pwx, pwy, nowMM
    elseif lastPosInst and lastPosWX and lastPosWY
        and ((nowMM - lastPosAt) <= 1.5 or inCombatMM)
        and not (IsInInstance and select(1, IsInInstance())) then
        -- Keep chevrons visible across zone borders AND throughout open-world combat (never hide when fleeing!)
        pInst, pwx, pwy = lastPosInst, lastPosWX, lastPosWY
    else
        HideAll()
        return
    end

    -- Cache infrequent minimap CVar/layout reads (~2 Hz instead of every tick!)
    if not overlay._mmMetaAt or (nowMM - overlay._mmMetaAt) >= 0.25 then
        overlay._mmMetaAt = nowMM
        overlay._mmRotate = (GetCVar and GetCVar("rotateMinimap") == "1") and true or false
        overlay._mmHalfW = (Minimap:GetWidth() or 140) * 0.5
        overlay._mmHalfH = (Minimap:GetHeight() or 140) * 0.5
        overlay._mmRadius = GetMinimapRadiusYards()
        overlay._mmSq = IsSquareMinimap()
    end
    local rotateMM = overlay._mmRotate
    local cosF, sinF = 1, 0
    if rotateMM then
        local facing = GetPlayerFacing and GetPlayerFacing() or 0
        if not WF.IsSecret(facing) then
            cosF, sinF = math.cos(facing), math.sin(facing)
        end
    end

    local halfW = overlay._mmHalfW
    local halfH = overlay._mmHalfH
    local mmRadiusYd = overlay._mmRadius
    local pxPerYardX = halfW / mmRadiusYd
    local pxPerYardY = halfH / mmRadiusYd
    local isSq = overlay._mmSq

    local function WorldToPx(wx, wy)
        local dNorth = wx - pwx
        local dEast  = -(wy - pwy)
        if rotateMM then
            -- WoW facing increases CCW from North; rotate world offsets CW (-facing) to keep player facing UP!
            local rx =  dEast * cosF + dNorth * sinF
            local ry = -dEast * sinF + dNorth * cosF
            dEast, dNorth = rx, ry
        end
        return dEast * pxPerYardX, dNorth * pxPerYardY
    end

    local p = WF.Theme.Get()
    local t = N.target
    local pts = N.polyline
    waveT = waveT + stepDt * 5.0
    radarT = (radarT + stepDt * 0.85) % 1.0

    -- =========================================================================
    -- 1. Minimap Atlas Lens: Real Spawn Micro-Pings + Compact Quest Pins
    -- =========================================================================
    local curMap = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if showLens and curMap then
        if cacheDirty or cachedMapID ~= curMap then
            RebuildMinimapLensCache(curMap, pInst)
        end

        -- 1B. Compact Atlas Lens Quest Pins (!, ?, kill, loot, object, talk, danger) with strict Z-order
        local pIdx = 0
        local placedMain = {}
        local baseMM = overlay:GetFrameLevel() or 5
        for i = 1, #cachedPins do
            if pIdx >= MAX_MM_PINS then break end
            local cp = cachedPins[i]
            local st = cp.step
            local isSameAsTarget = (t and t.questID == st.questID and t.kind == st.kind and st.kind ~= "objective")
            if not isSameAsTarget then
                local px, py = WorldToPx(cp.wx, cp.wy)
                if IsInsideMinimap(px, py, halfW, halfH, isSq) then
                    pIdx = pIdx + 1
                    local slot = mmPins[pIdx]
                    slot.btn._step = st
                    slot.btn._mx = px
                    slot.btn._my = py
                    slot.btn:ClearAllPoints()
                    slot.btn:SetPoint("CENTER", overlay, "CENTER", px, py)

                    if st.kind == "objective" then
                        local isPrime = (st.isComboSpot == true) or (st.farmTier == "best")
                        local isDanger = (st.isHighLevel == true)
                        local tex = isDanger and PIN_DANGER or (LENS_ICON_BY_KIND[st.objKind] or MM_KILL)
                        local sz = isPrime and 14 or (isDanger and 14.5 or 13)
                        slot.btn:SetFrameLevel(baseMM + ((isPrime or isDanger) and 4 or 2))

                        if isPrime then
                            slot.btn:SetSize(22, 22)
                            slot.ring:SetBlendMode("BLEND")
                            slot.ring:SetTexture(HALO_PRIME)
                            slot.ring:SetSize(22, 22)
                            slot.ring:SetVertexColor(1.0, 1.0, 1.0, 0.95)
                            slot.ring:Show()
                        elseif isDanger then
                            slot.btn:SetSize(18, 18)
                            slot.ring:SetBlendMode("ADD")
                            slot.ring:SetTexture(TEX_ORB)
                            slot.ring:SetSize(18, 18)
                            slot.ring:SetVertexColor(0.98, 0.24, 0.20, 0.36)
                            slot.ring:Show()
                        else
                            slot.btn:SetSize(sz + 2, sz + 2)
                            slot.ring:Hide()
                        end

                        slot.bg:Hide()
                        slot.icon:SetTexture(tex)
                        slot.icon:SetSize(sz, sz)
                        slot.icon:SetVertexColor(1.0, 1.0, 1.0, st.isPreFarm and 0.92 or 1.0)
                        slot.icon:Show()
                        placedMain[#placedMain + 1] = { x = px, y = py, r = 13 }
                    else
                        local isTurnIn = (st.kind == "turnin")
                        local tex = isTurnIn and PIN_TURNIN or PIN_ACCEPT
                        local sz = isTurnIn and 16.5 or 15.5
                        slot.btn:SetFrameLevel(baseMM + (isTurnIn and 8 or 6))
                        slot.btn:SetSize(sz + 2, sz + 2)
                        slot.ring:SetBlendMode("BLEND")
                        slot.ring:SetTexture(tex)
                        slot.ring:SetSize(sz, sz)
                        slot.ring:SetVertexColor(1.0, 1.0, 1.0, 1.0)
                        slot.ring:Show()
                        slot.bg:Hide()
                        slot.icon:Hide()
                        placedMain[#placedMain + 1] = { x = px, y = py, r = 15 }
                    end
                    slot.btn:Show()
                end
            end
        end
        for i = pIdx + 1, MAX_MM_PINS do
            mmPins[i].btn._step = nil
            mmPins[i].btn._mx = nil
            mmPins[i].btn._my = nil
            mmPins[i].btn:Hide()
        end

        -- 1A. Real Spawn Micro-Icons (crisp HD action icons with anti-overlap spacing!)
        local sIdx = 0
        local maxSpawnRangeSq = (mmRadiusYd * 1.15) ^ 2
        local placedSpawns = {}
        local SPAWN_MIN_SQ = 14 * 14
        for i = 1, #cachedSpawns do
            if sIdx >= MAX_MM_SPAWNS then break end
            local sp = cachedSpawns[i]
            local dwx = sp.wx - pwx
            local dwy = sp.wy - pwy
            if (dwx * dwx + dwy * dwy) <= maxSpawnRangeSq then
                local sx, sy = WorldToPx(sp.wx, sp.wy)
                if IsInsideMinimap(sx, sy, halfW, halfH, isSq) then
                    local collides = false
                    for m = 1, #placedMain do
                        local pm = placedMain[m]
                        local dx, dy = sx - pm.x, sy - pm.y
                        if (dx * dx + dy * dy) < (pm.r * pm.r) then
                            collides = true
                            break
                        end
                    end
                    if not collides then
                        for m = 1, #placedSpawns do
                            local ps = placedSpawns[m]
                            local dx, dy = sx - ps.x, sy - ps.y
                            if (dx * dx + dy * dy) < SPAWN_MIN_SQ then
                                collides = true
                                break
                            end
                        end
                    end
                    if not collides then
                        sIdx = sIdx + 1
                        placedSpawns[sIdx] = { x = sx, y = sy }
                        local slot = mmSpawns[sIdx]
                        local isTgt = (t and t.questID == sp.questID)
                        local iconSz = isTgt and 12.5 or 11.0
                        local sTex = sp.isHighLevel and PIN_DANGER or (SPAWN_ICON_BY_KIND[sp.objKind] or MM_KILL)

                        slot.btn._step = sp.step
                        slot.btn._mx = sx
                        slot.btn._my = sy
                        slot.btn:SetSize(iconSz + 2, iconSz + 2)
                        slot.btn:ClearAllPoints()
                        slot.btn:SetPoint("CENTER", overlay, "CENTER", sx, sy)

                        slot.sh:Hide()
                        slot.icon:SetTexture(sTex)
                        slot.icon:SetSize(iconSz, iconSz)
                        slot.icon:SetVertexColor(1.0, 1.0, 1.0, isTgt and 0.98 or 0.86)
                        slot.icon:Show()
                        slot.btn:Show()
                    end
                end
            end
        end
        for i = sIdx + 1, MAX_MM_SPAWNS do
            mmSpawns[i].btn._step = nil
            mmSpawns[i].btn._mx = nil
            mmSpawns[i].btn._my = nil
            mmSpawns[i].btn:Hide()
        end
    else
        HideLens()
    end

    -- =========================================================================
    -- 2. Curved Route Trail (only while traveling > 12 yd)
    -- =========================================================================
    local isPaused = WF.db and WF.db.routePaused and not (WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive())
    if isPaused or not (showTrail and t and pts and #pts >= 2) then
        HideMarkers()
        HideRibbon()
        HideEndpoint()
        return
    end

    local cAcc = p.isLight and LIGHT_MAP_ACCENT or p.accent
    local cOk  = p.isLight and LIGHT_MAP_OK     or p.ok
    local cDng = p.isLight and LIGHT_MAP_DANGER or p.danger
    local col = (t.kind == "turnin") and cOk or ((t.kind == "corpse") and cDng or cAcc)
    local style = (WF.db and WF.db.trailStyle) or "chevron"
    local rk = N.routeKind
    local fbLvl = N.fallbackLevel or 0
    local isDirectLike = (rk == "direct" or rk == "reentry" or (N.isProvisional and rk ~= "atlas"))
    local isAtlas = (rk == "atlas")
    local isDegraded3D = (rk == "3d") and (fbLvl > 0 or N.complete == false)
    local hideForState = (rk == "computing" or rk == "unreachable")
    local showRouteLine = (not hideForState) and (N.distance and N.distance > 12)
    local trackedZ = N.GetTrackedZ and N.GetTrackedZ() or nil

    -- Resolve exact goal screen position upfront for smooth endpoint feather fade
    local goalWX, goalWY = pts[#pts].wx, pts[#pts].wy
    if t and t.mapID and t.x and t.y and N.MapToWorld then
        local gKey = tostring(t.mapID) .. ":" .. tostring(t.x) .. ":" .. tostring(t.y)
        if overlay._goalKey ~= gKey then
            overlay._goalKey = gKey
            local gi, gxW, gyW = N.MapToWorld(t.mapID, t.x, t.y)
            overlay._goalInst, overlay._goalWX, overlay._goalWY = gi, gxW, gyW
        end
        if overlay._goalInst == pInst and overlay._goalWX and overlay._goalWY then
            goalWX, goalWY = overlay._goalWX, overlay._goalWY
        end
    end
    local gx, gy = WorldToPx(goalWX, goalWY)

    if showRouteLine then
        local effStyle = isDirectLike and "diamond" or ((isAtlas and style == "ribbon") and "dash" or style)
        local lineAlpha = isDegraded3D and 0.72 or 0.92
        local sizeMul = isDirectLike and 0.85 or (isAtlas and 0.85 or (isDegraded3D and 0.95 or 1.0))
        local spaceMul = isDirectLike and 1.40 or (isAtlas and 1.25 or (isDegraded3D and 1.25 or 1.0))
        local baseAlpha = isDirectLike and 0.62 or (isAtlas and 0.62 or (isDegraded3D and 0.72 or 1.0))
        local animateWave = true
        local flowSpeed = isDirectLike and 16 or 24

        if effStyle == "ribbon" then
            HideMarkers()
            local segIdx = 0
            local visSegs = {}
            local totalVisLen = 0

            local lx1, ly1 = WorldToPx(pts[1].wx, pts[1].wy)
            local leadLen = math.sqrt(lx1 * lx1 + ly1 * ly1)
            local leadYd = math.sqrt((pts[1].wx - pwx) ^ 2 + (pts[1].wy - pwy) ^ 2)
            overlay._mmLeadLenPx = leadLen
            -- Scale-independent lead-in: connect player -> pts[1] within <= 10 yd (clamped to <= 44 px)
            local rStart = (leadLen > 1.5 and leadYd <= 10 and leadLen <= 44) and 0 or 1

            for i = rStart, #pts - 1 do
                -- Never draw a line across a drop/teleport departure edge
                if not (i > 0 and pts[i].jump) then
                    local x1, y1, x2, y2
                    if i == 0 then
                        x1, y1, x2, y2 = 0, 0, lx1, ly1
                    else
                        x1, y1 = WorldToPx(pts[i].wx, pts[i].wy)
                        x2, y2 = WorldToPx(pts[i + 1].wx, pts[i + 1].wy)
                    end
                    local cx1, cy1, cx2, cy2 = ClipSegmentToFace(x1, y1, x2, y2, halfW, halfH, isSq)
                    if cx1 and segIdx < MAX_SEGS then
                        local len = math.sqrt((cx2 - cx1) ^ 2 + (cy2 - cy1) ^ 2)
                        if len > 1.5 then
                            segIdx = segIdx + 1
                            local l = lines[segIdx]
                            local segZ = (i > 0) and pts[i].wz or nil
                            local zAlpha = (segZ and trackedZ and math.abs(segZ - trackedZ) > 8) and 0.35 or 1.0
                            l.bg:SetColorTexture(0, 0, 0, 0.72 * zAlpha)
                            l.bg:SetStartPoint("CENTER", overlay, cx1, cy1)
                            l.bg:SetEndPoint("CENTER", overlay, cx2, cy2)
                            l.bg:Show()

                            l.fg:SetStartPoint("CENTER", overlay, cx1, cy1)
                            l.fg:SetEndPoint("CENTER", overlay, cx2, cy2)
                            l.fg:SetColorTexture(col[1], col[2], col[3], lineAlpha * zAlpha)
                            l.fg:Show()

                            visSegs[segIdx] = { x1 = cx1, y1 = cy1, x2 = cx2, y2 = cy2, len = len }
                            totalVisLen = totalVisLen + len
                        end
                    end
                end
            end
            for i = segIdx + 1, MAX_SEGS do
                lines[i].bg:Hide()
                lines[i].fg:Hide()
            end

            if totalVisLen > 12 then
                flowPhase = (flowPhase + stepDt * 62) % totalVisLen
                local rem = flowPhase
                local px, py = nil, nil
                for i = 1, segIdx do
                    local s = visSegs[i]
                    if rem <= s.len then
                        local f = rem / math.max(0.01, s.len)
                        px = s.x1 + (s.x2 - s.x1) * f
                        py = s.y1 + (s.y2 - s.y1) * f
                        break
                    end
                    rem = rem - s.len
                end
                if px and py then
                    pulseHalo:ClearAllPoints()
                    pulseHalo:SetPoint("CENTER", overlay, "CENTER", px, py)
                    pulseHalo:SetVertexColor(col[1], col[2], col[3], 0.55)
                    pulseHalo:Show()

                    pulseCore:ClearAllPoints()
                    pulseCore:SetPoint("CENTER", overlay, "CENTER", px, py)
                    pulseCore:Show()
                else
                    pulseHalo:Hide()
                    pulseCore:Hide()
                end
            else
                pulseHalo:Hide()
                pulseCore:Hide()
            end
        else
            HideRibbon()
            local tex, sz, shSz, baseSpacing, useRot
            if effStyle == "diamond" then
                tex, sz, shSz, baseSpacing, useRot = TEX_DIAMOND, 7.5 * sizeMul, 10.5 * sizeMul, 11 * spaceMul, false
            elseif effStyle == "dash" then
                tex, sz, shSz, baseSpacing, useRot = TEX_DASH, 8.5 * sizeMul, 11.0 * sizeMul, 12 * spaceMul, true
            else
                tex, sz, shSz, baseSpacing, useRot = TEX_CHEVRON, 9.0 * sizeMul, 11.5 * sizeMul, 11 * spaceMul, true
            end

            local styleSig = effStyle .. ":" .. tostring(math.floor(sizeMul * 100))
            if appliedStyle ~= styleSig then
                appliedStyle = styleSig
                for k = 1, MAX_MARKERS do
                    markers[k].shadow:SetTexture(tex)
                    markers[k].shadow:SetSize(shSz, shSz)
                    markers[k].core:SetTexture(tex)
                    markers[k].core:SetSize(sz, sz)
                end
            end

            -- Pre-clip segments to minimap face so dynamic spacing covers the whole visible trail
            local lx1, ly1 = WorldToPx(pts[1].wx, pts[1].wy)
            local leadLen = math.sqrt(lx1 * lx1 + ly1 * ly1)
            local leadYd = math.sqrt((pts[1].wx - pwx) ^ 2 + (pts[1].wy - pwy) ^ 2)
            overlay._mmLeadLenPx = leadLen
            -- Scale-independent lead-in: connect player -> pts[1] within <= 10 yd (clamped to <= 44 px)
            local mStart = (leadLen > 1.5 and leadYd <= 10 and leadLen <= 44) and 0 or 1
            local clippedSegs, totalVisPx = {}, 0
            for i = mStart, #pts - 1 do
                -- Never draw chevrons across a drop/teleport departure edge
                if not (i > 0 and pts[i].jump) then
                    local x1, y1, x2, y2
                    if i == 0 then
                        x1, y1, x2, y2 = 0, 0, lx1, ly1
                    else
                        x1, y1 = WorldToPx(pts[i].wx, pts[i].wy)
                        x2, y2 = WorldToPx(pts[i + 1].wx, pts[i + 1].wy)
                    end
                    local cx1, cy1, cx2, cy2 = ClipSegmentToFace(x1, y1, x2, y2, halfW, halfH, isSq)
                    if cx1 then
                        local len = math.sqrt((cx2 - cx1) ^ 2 + (cy2 - cy1) ^ 2)
                        if len > 0.5 then
                            local segZ = (i > 0) and pts[i].wz or nil
                            clippedSegs[#clippedSegs + 1] = { x1 = cx1, y1 = cy1, x2 = cx2, y2 = cy2, len = len, wz = segZ }
                            totalVisPx = totalVisPx + len
                        end
                    end
                end
            end

            local spacing = math.max(baseSpacing, totalVisPx / math.max(1, MAX_MARKERS - 1))
            if animateWave then
                flowPhase = (flowPhase + stepDt * flowSpeed) % spacing
            else
                flowPhase = 0
            end
            local mIdx = 0
            local carry = animateWave and (4 + flowPhase) or (spacing * 0.5)

            for si = 1, #clippedSegs do
                local s = clippedSegs[si]
                local dirX, dirY = (s.x2 - s.x1) / s.len, (s.y2 - s.y1) / s.len
                local rot = useRot and math.atan2(-dirX, dirY) or 0
                local zAlpha = (s.wz and trackedZ and math.abs(s.wz - trackedZ) > 8) and 0.35 or 1.0
                local pos = carry
                while pos <= s.len and mIdx < MAX_MARKERS do
                    local px = s.x1 + dirX * pos
                    local py = s.y1 + dirY * pos
                    local dPl = math.sqrt(px * px + py * py)
                    local dGoal = math.sqrt((px - gx) ^ 2 + (py - gy) ^ 2)
                    -- Feather fade near player arrow (8..20 px) and target pin (8..18 px)
                    local fadePl = math.max(0, math.min(1, (dPl - 8) / 12))
                    local fadeGl = math.max(0, math.min(1, (dGoal - 8) / 10))
                    local fAlpha = fadePl * fadeGl * zAlpha
                    if fAlpha > 0.04 then
                        mIdx = mIdx + 1
                        local m = markers[mIdx]
                        local wave = animateWave and (0.68 + 0.32 * math.sin(waveT - mIdx * 0.65)) or 1.0
                        local aFinal = baseAlpha * wave * fAlpha

                        m.shadow:SetRotation(rot)
                        m.shadow:SetPoint("CENTER", overlay, "CENTER", px, py)
                        m.shadow:SetVertexColor(0, 0, 0, 0.72 * aFinal)
                        m.shadow:Show()

                        m.core:SetRotation(rot)
                        m.core:SetPoint("CENTER", overlay, "CENTER", px, py)
                        m.core:SetVertexColor(col[1], col[2], col[3], aFinal)
                        m.core:Show()
                    end
                    pos = pos + spacing
                end
                carry = pos - s.len
                if mIdx >= MAX_MARKERS then break end
            end

            for i = mIdx + 1, MAX_MARKERS do
                markers[i].shadow:Hide()
                markers[i].core:Hide()
            end
        end
    else
        HideMarkers()
        HideRibbon()
    end

    -- =========================================================================
    -- 2b. Compact Transition Markers (Climb / Drop / Boat / Elevator / Portal)
    -- =========================================================================
    local tmIdx = 0
    if showRouteLine and pts and #pts >= 2 then
        local lastPlacedX, lastPlacedY = nil, nil
        for i = 1, #pts - 1 do
            if tmIdx >= TRANS.max then break end
            local a, b = pts[i], pts[i + 1]
            if a.wz and b.wz then
                local dz = b.wz - a.wz
                local adz = math.abs(dz)
                local segLen = math.sqrt((b.wx - a.wx) ^ 2 + (b.wy - a.wy) ^ 2)
                local isJump = a.jump and adz >= 10
                local isSteep = (adz >= 12) and (segLen <= 1 or (adz / segLen) >= 0.48)
                if isJump or isSteep then
                    local mx, my = WorldToPx(a.wx, a.wy)
                    local dPlSq = mx * mx + my * my
                    local dGlSq = (mx - gx) ^ 2 + (my - gy) ^ 2
                    local tooClosePrev = lastPlacedX and (((mx - lastPlacedX) ^ 2 + (my - lastPlacedY) ^ 2) < 484)
                    if not tooClosePrev and dPlSq >= 196 and dGlSq >= 324 and IsInsideMinimap(mx, my, halfW, halfH, isSq) then
                        local kind = (dz > 0) and "climb" or "drop"
                        local meta = TRANS.meta[kind]
                        tmIdx = tmIdx + 1
                        local tm = TRANS.markers[tmIdx]
                        tm.btn._meta = meta
                        tm.btn._detail = string.format("%+.0f yd", dz)
                        tm.btn:ClearAllPoints()
                        tm.btn:SetPoint("CENTER", overlay, "CENTER", mx, my)
                        tm.ring:SetVertexColor(meta.r, meta.g, meta.b, 0.95)
                        tm.txt:SetText(meta.glyph)
                        tm.txt:SetTextColor(meta.r, meta.g, meta.b, 1.0)
                        tm.btn:Show()
                        lastPlacedX, lastPlacedY = mx, my
                    end
                end
            end
        end
    end
    if tmIdx < TRANS.max and t and t.kind == "service" and t.service and TRANS.meta[t.service]
        and IsInsideMinimap(gx, gy, halfW, halfH, isSq) then
        local meta = TRANS.meta[t.service]
        tmIdx = tmIdx + 1
        local tm = TRANS.markers[tmIdx]
        tm.btn._meta = meta
        tm.btn._detail = t.npcName or t.title or ""
        tm.btn:ClearAllPoints()
        tm.btn:SetPoint("CENTER", overlay, "CENTER", gx, gy + 13)
        tm.ring:SetVertexColor(meta.r, meta.g, meta.b, 0.98)
        tm.txt:SetText(meta.glyph)
        tm.txt:SetTextColor(meta.r, meta.g, meta.b, 1.0)
        tm.btn:Show()
    end
    for i = tmIdx + 1, TRANS.max do
        TRANS.markers[i].btn._meta = nil
        TRANS.markers[i].btn._detail = nil
        TRANS.markers[i].btn:Hide()
    end

    -- =========================================================================
    -- 3. Primary Target Badge + Radar Arrival Pulse (or Edge Directional Pointer)
    -- =========================================================================
    if IsInsideMinimap(gx, gy, halfW, halfH, isSq) then
        edgeShadow:Hide()
        edgeArrow:Hide()

        -- Expanding radar arrival pulse ring
        local pulseSz = 16 + radarT * 22
        local pulseA = (1.0 - radarT) * 0.72
        radarRing:SetSize(pulseSz, pulseSz)
        radarRing:ClearAllPoints()
        radarRing:SetPoint("CENTER", overlay, "CENTER", gx, gy)
        radarRing:SetVertexColor(col[1], col[2], col[3], pulseA)
        radarRing:Show()

        -- Interactive primary target badge (replaces Blizzard's generic 'Map Pin' tooltip!)
        endBtn._step = t
        endBtn._mx = gx
        endBtn._my = gy
        endBtn:ClearAllPoints()
        endBtn:SetPoint("CENTER", overlay, "CENTER", gx, gy)

        if t.kind == "objective" then
            endRing:SetBlendMode("BLEND")
            endRing:SetTexture(HALO_PRIME)
            endRing:SetSize(22, 22)
            endRing:SetVertexColor(1.0, 1.0, 1.0, 0.95)
            endRing:Show()
            endBg:Hide()

            local oTex = t.isHighLevel and PIN_DANGER or ((t.objKind and SPAWN_ICON_BY_KIND[t.objKind]) or MM_KILL)
            endIcon:SetTexture(oTex)
            endIcon:SetSize(15, 15)
            endIcon:SetVertexColor(1.0, 1.0, 1.0, 1.0)
            endIcon:Show()
        else
            local bTex = (t.kind == "turnin") and PIN_TURNIN or ((t.kind == "corpse") and PIN_CORPSE or PIN_ACCEPT)
            endRing:SetBlendMode("BLEND")
            endRing:SetTexture(bTex)
            endRing:SetSize(18, 18)
            endRing:SetVertexColor(1.0, 1.0, 1.0, 1.0)
            endRing:Show()
            endBg:Hide()
            endIcon:Hide()
        end
        endBtn:Show()
    else
        -- Target is outside minimap radius: sleek directional edge pointer
        radarRing:Hide()
        endBtn._step = nil
        endBtn:Hide()

        local ex, ey = ClampToEdge(gx, gy, halfW, halfH, isSq)
        local rot = math.atan2(-gx, gy)
        edgeShadow:SetRotation(rot)
        edgeShadow:ClearAllPoints()
        edgeShadow:SetPoint("CENTER", overlay, "CENTER", ex, ey)
        edgeShadow:Show()

        edgeArrow:SetRotation(rot)
        edgeArrow:ClearAllPoints()
        edgeArrow:SetPoint("CENTER", overlay, "CENTER", ex, ey)
        edgeArrow:SetVertexColor(col[1], col[2], col[3], 0.98)
        edgeArrow:Show()
    end
end)

function Trail.GetDebugInfo()
    return {
        radiusYd  = overlay._mmRadius and (math.floor(overlay._mmRadius * 100 + 0.5) / 100) or nil,
        halfW     = overlay._mmHalfW and (math.floor(overlay._mmHalfW * 10 + 0.5) / 10) or nil,
        halfH     = overlay._mmHalfH and (math.floor(overlay._mmHalfH * 10 + 0.5) / 10) or nil,
        rotate    = overlay._mmRotate,
        square    = overlay._mmSq,
        leadLenPx = overlay._mmLeadLenPx and (math.floor(overlay._mmLeadLenPx * 10 + 0.5) / 10) or nil,
    }
end

function Trail.Invalidate()
    cacheDirty = true
end

function Trail.Refresh()
    cacheDirty = true
    if not (WF.db and (WF.db.minimapDots or WF.db.atlasLens)) then
        HideAll()
    end
end

WF.On("ROUTE_UPDATED", function() cacheDirty = true end)
WF.On("STATE_CHANGED", function() cacheDirty = true end)
WF.On("OPTIONS_CHANGED", function() cacheDirty = true end)
WF.On("ZONE_CHANGED", function() cacheDirty = true end)
