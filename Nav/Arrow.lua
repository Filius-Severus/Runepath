-- =============================================================================
-- Runepath // Custom Tactical Arrow
-- Ultra-clean vector-style rotating arrow with live distance, ETA, arrival pulse,
-- and theme-synced colors. Zero external heavy sprite sheets!
-- =============================================================================

local _, WF = ...

local Arrow = {}
WF.Arrow = Arrow

local f = CreateFrame("Frame", "RunepathArrowFrame", UIParent)
f:SetSize(74, 86)
f:SetPoint("TOP", UIParent, "TOP", 0, -130)
f:SetFrameStrata("MEDIUM")
f:SetClampedToScreen(true)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:Hide()

f:SetScript("OnDragStart", function(self)
    if WF.db and WF.db.arrowLocked then return end
    self:StartMoving()
end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if WF.db then
        local pt, _, relPt, x, y = self:GetPoint()
        WF.db.arrowPos = { pt = pt, relPt = relPt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    end
end)

-- Subtle HD 256x256 circular compass ring behind arrow
local ring = f:CreateTexture(nil, "BACKGROUND")
ring:SetSize(52, 52)
ring:SetPoint("TOP", f, "TOP", 0, -2)
ring:SetTexture("Interface\\AddOns\\Runepath\\Media\\arrow_ring_hd.png")
ring:SetVertexColor(0.85, 0.88, 0.94, 0.32)

-- Rotating 256x256 HD faceted spearhead pointer (razor-sharp up to 200% scale!)
local ptr = f:CreateTexture(nil, "ARTWORK")
ptr:SetSize(44, 44)
ptr:SetPoint("CENTER", ring, "CENTER", 0, 0)
ptr:SetTexture("Interface\\AddOns\\Runepath\\Media\\arrow_hd.png")

-- Arrival checkmark/glow ring
local arriveGlow = f:CreateTexture(nil, "OVERLAY")
arriveGlow:SetSize(34, 34)
arriveGlow:SetPoint("CENTER", ring, "CENTER", 0, 0)
arriveGlow:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
arriveGlow:SetVertexColor(0.30, 0.90, 0.55, 0.0)
arriveGlow:Hide()

local distText = f:CreateFontString(nil, "OVERLAY")
distText:SetFont(_G.STANDARD_TEXT_FONT or "Fonts\\ARIALN.TTF", 13, "OUTLINE")
distText:SetPoint("TOP", ring, "BOTTOM", 0, -2)
distText:SetShadowColor(0, 0, 0, 1)
distText:SetShadowOffset(1, -1)

local labelText = f:CreateFontString(nil, "OVERLAY")
labelText:SetFont(_G.STANDARD_TEXT_FONT or "Fonts\\ARIALN.TTF", 11, "OUTLINE")
labelText:SetPoint("TOP", distText, "BOTTOM", 0, -1)
labelText:SetWidth(190)
labelText:SetJustifyH("CENTER")
labelText:SetWordWrap(false)
labelText:SetShadowColor(0, 0, 0, 1)
labelText:SetShadowOffset(1, -1)

f:SetScript("OnEnter", function(self)
    local t = WF.Nav and WF.Nav.target
    if not t then return end
    local p = WF.Theme.Get()
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(t.title or "", p.accent[1], p.accent[2], p.accent[3])
    if t.npcName then
        GameTooltip:AddLine("NPC: " .. t.npcName, 0.9, 0.9, 0.9)
    end
    GameTooltip:AddLine(WF.L("Drag to move arrow", "Arrastra para mover la flecha"), 0.65, 0.68, 0.74)
    GameTooltip:Show()
end)
f:SetScript("OnLeave", function() GameTooltip:Hide() end)

local pulseT = 0
local arrowAcc = 0
local lastLabel, lastDistStr = nil, nil
local isBehind = false -- TurnAround hysteresis: dim at >120 deg, restore at <=100 deg
local dispAngle = nil  -- shortest-arc exponentially smoothed display angle
local lastAppliedRot = nil

f:SetScript("OnUpdate", function(_, dt)
    arrowAcc = arrowAcc + dt
    if arrowAcc < 0.05 then return end -- crisp 20 Hz, zero per-frame string churn!
    local stepDt = arrowAcc
    arrowAcc = 0

    local isPaused = WF.db and WF.db.routePaused and not (WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive())
    if not (WF.db and WF.db.customArrow) or isPaused then
        f:Hide()
        return
    end
    local N = WF.Nav
    local t = N and N.target
    if not t then
        f:Hide()
        return
    end

    local p = WF.Theme.Get()
    -- Floating world-space arrow ALWAYS uses bright high-contrast colors even on light parchment themes!
    local aText   = p.isLight and { 0.99, 0.95, 0.84, 1.0 } or p.text
    local aDim    = p.isLight and { 0.88, 0.80, 0.64, 1.0 } or p.textDim
    local aAccent = p.isLight and { 0.98, 0.80, 0.36, 1.0 } or p.accent
    local aOk     = p.isLight and { 0.36, 0.92, 0.56, 1.0 } or p.ok

    local curLbl = t.title or ""
    if curLbl ~= lastLabel then
        lastLabel = curLbl
        labelText:SetText(curLbl)
    end
    labelText:SetTextColor(aText[1], aText[2], aText[3])

    if not N.distance then
        ptr:SetRotation(0)
        ptr:SetVertexColor(aDim[1], aDim[2], aDim[3], 0.65)
        local zName = WF.Data.GetMapName(t.mapID)
        if zName ~= lastDistStr then
            lastDistStr = zName
            distText:SetText(zName)
        end
        distText:SetTextColor(aDim[1], aDim[2], aDim[3])
        arriveGlow:Hide()
        return
    end

    if N.arrived then
        pulseT = pulseT + stepDt * 4
        local a = 0.25 + 0.20 * math.sin(pulseT)
        arriveGlow:SetVertexColor(aOk[1], aOk[2], aOk[3], a)
        arriveGlow:Show()
        ptr:SetVertexColor(aOk[1], aOk[2], aOk[3], 1.0)
        local arrStr = WF.L("Arrived", "Llegaste")
        if arrStr ~= lastDistStr then
            lastDistStr = arrStr
            distText:SetText(arrStr)
        end
        distText:SetTextColor(aOk[1], aOk[2], aOk[3])
    else
        arriveGlow:Hide()
        local ang = N.angle or 0
        if dispAngle == nil then
            dispAngle = ang
        else
            local diff = ang - dispAngle
            while diff > math.pi do diff = diff - math.pi * 2 end
            while diff < -math.pi do diff = diff + math.pi * 2 end
            -- Gentle GPS-like smoothing with deadzone (~1.8 deg) and soft damping on sudden route flips
            if math.abs(diff) >= 0.031 then
                local rate = (math.abs(diff) > 1.05) and 4.2 or 7.0
                local k = 1 - math.exp(-rate * stepDt)
                dispAngle = dispAngle + diff * k
                while dispAngle > math.pi do dispAngle = dispAngle - math.pi * 2 end
                while dispAngle < -math.pi do dispAngle = dispAngle + math.pi * 2 end
            end
        end
        if lastAppliedRot == nil or math.abs(dispAngle - lastAppliedRot) >= 0.008 then
            lastAppliedRot = dispAngle
            ptr:SetRotation(dispAngle)
        end
        -- Subtle TurnAround cue (inspired by Shortest Path Forever): gently dim arrow when facing >120 deg away
        local deg = math.abs(ang) * (180 / math.pi)
        isBehind = (deg > 120) or (isBehind and deg >= 100)
        local alpha = isBehind and 0.68 or 1.0
        if N.distance <= 45 then
            ptr:SetVertexColor(aOk[1], aOk[2], aOk[3], alpha)
            distText:SetTextColor(aOk[1], aOk[2], aOk[3], math.max(0.75, alpha))
        else
            ptr:SetVertexColor(aAccent[1], aAccent[2], aAccent[3], alpha)
            distText:SetTextColor(aAccent[1], aAccent[2], aAccent[3], math.max(0.75, alpha))
        end

        local distYd = math.floor(N.distance + 0.5)
        local speed = GetUnitSpeed and GetUnitSpeed("player") or 0
        local etaStr = ""
        if speed and not WF.IsSecret(speed) and type(speed) == "number" and speed > 1 and distYd > 25 then
            local secs = math.floor((distYd / speed) + 0.5)
            if secs < 60 then
                etaStr = string.format("  |cFF9AA0AA(%ds)|r", secs)
            else
                etaStr = string.format("  |cFF9AA0AA(%dm%02ds)|r", math.floor(secs / 60), secs % 60)
            end
        end
        -- Subtle cave/interior/elevation cue when target is underground, inside a structure, or on another floor
        local spCue = ""
        local sp = N.targetSpatial
        local dz = N.targetDeltaZ
        if sp then
            if sp.ceilingKind == "terrain" then
                spCue = " · " .. WF.L("Cave", "Cueva")
            elseif sp.ceilingKind == "structure" then
                spCue = " · " .. WF.L("Indoors", "Interior")
            elseif sp.groundRel == "up" and dz and dz >= 6 then
                spCue = string.format(" · +%d yd", math.floor(dz + 0.5))
            elseif sp.groundRel == "down" and dz and dz <= -6 then
                spCue = string.format(" · %d yd", math.floor(dz - 0.5))
            end
        elseif dz and math.abs(dz) >= 8 then
            spCue = string.format(" · %s%d yd", dz > 0 and "+" or "", math.floor(dz + 0.5))
        end
        local rk = N.routeKind
        local stateCue = ""
        if rk == "computing" then
            stateCue = " · " .. WF.L("Calc...", "Calc...")
        elseif rk == "direct" then
            stateCue = " · " .. WF.L("Direct", "Directo")
        elseif rk == "reentry" then
            stateCue = " · " .. WF.L("Re-entry", "Reentrada")
        elseif rk == "unreachable" then
            stateCue = " · " .. WF.L("Off-path", "Sin ruta")
        end
        local dStr = distYd .. " yd" .. spCue .. stateCue .. etaStr
        if dStr ~= lastDistStr then
            lastDistStr = dStr
            distText:SetText(dStr)
        end
    end
end)

function Arrow.ApplyScale()
    local sc = (WF.db and tonumber(WF.db.arrowScale)) or 1.25
    sc = math.max(0.60, math.min(2.00, sc))
    f:SetScale(sc)
end

function Arrow.RefreshVisibility()
    Arrow.ApplyScale()
    local isPaused = WF.db and WF.db.routePaused and not (WF.Places and WF.Places.IsTempTravelActive and WF.Places.IsTempTravelActive())
    if WF.db and WF.db.customArrow and not isPaused and WF.Nav and WF.Nav.target then
        f:Show()
    else
        f:Hide()
    end
end

function Arrow.ResetPosition()
    f:ClearAllPoints()
    f:SetPoint("TOP", UIParent, "TOP", 0, -130)
    if WF.db then WF.db.arrowPos = nil end
end

WF.On("DB_READY", function()
    if WF.db and WF.db.arrowPos then
        local ap = WF.db.arrowPos
        f:ClearAllPoints()
        f:SetPoint(ap.pt or "TOP", UIParent, ap.relPt or "TOP", ap.x or 0, ap.y or -130)
    end
    Arrow.RefreshVisibility()
end)

WF.On("NAV_TARGET_CHANGED", function()
    dispAngle = nil
    lastAppliedRot = nil
    Arrow.RefreshVisibility()
end)

WF.On("THEME_CHANGED", function()
    lastLabel = nil
    lastDistStr = nil
end)
