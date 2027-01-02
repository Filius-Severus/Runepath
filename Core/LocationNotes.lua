-- =============================================================================
-- Runepath // LocationNotes
-- 100% automatic, universal 3D spatial elevation & environment radar
-- powered by Runepath_Nav (works identically for every NPC & quest in Azeroth).
-- =============================================================================

local _, WF = ...

local LN = {}
WF.LocationNotes = LN

-- Build live 3D elevation + ceiling info from NavCore (works for 100% of Azeroth!)
function LN.BuildSpatialInfo(nav)
    if not nav then return nil end
    local dz = nav.targetDeltaZ
    local sp = nav.targetSpatial
    local absDz = dz and math.abs(dz) or 0
    local isAbove = (dz ~= nil and dz >= 6)
    local isBelow = (dz ~= nil and dz <= -6)
    local rounded = math.floor(absDz + 0.5)

    local elevTag = nil
    local elevShort = nil
    local elevFull = nil

    if isAbove then
        elevTag = string.format(WF.L("UP +%dy", "SUBE +%dy"), rounded)
        elevShort = string.format(WF.L("UP +%d yd (upstairs / climb ramp)", "SUBE +%d yd (planta superior / rampa)"), rounded)
        elevFull = string.format(WF.L("Elevation: +%d yd ABOVE you — climb stairs or ramp.", "Altura: +%d yd POR ENCIMA — sube escaleras o rampa."), rounded)
    elseif isBelow then
        elevTag = string.format(WF.L("DOWN -%dy", "BAJA -%dy"), rounded)
        elevShort = string.format(WF.L("DOWN -%d yd (lower floor / underground)", "BAJA -%d yd (planta inferior / subterráneo)"), rounded)
        elevFull = string.format(WF.L("Elevation: -%d yd BELOW you — go downstairs or underground.", "Altura: -%d yd POR DEBAJO — baja escaleras o a la cueva."), rounded)
    elseif sp and sp.groundRel == "up" then
        elevShort = WF.L("UP — Upper floor / elevated platform", "SUBE — Planta superior / plataforma elevada")
        elevFull = WF.L("Location: Upper floor or elevated structure (climb ramp/stairs).", "Ubicación: Planta superior o estructura elevada (sube rampa/escalera).")
    elseif sp and sp.groundRel == "down" then
        elevShort = WF.L("DOWN — Underground / lower level", "BAJA — Bajo tierra / planta inferior")
        elevFull = WF.L("Location: Underground or lower level.", "Ubicación: Bajo tierra o nivel inferior.")
    end

    local envShort = nil
    local envFull = nil
    local playerOut = (IsOutdoors and IsOutdoors()) and true or false
    local isUndergroundTarget = (sp and sp.ceilingKind == "terrain") or (isBelow and absDz >= 12)
    local isElevatedTarget = (sp and sp.groundRel == "up") or (isAbove and absDz >= 8)
    if isElevatedTarget then
        -- Target sits on an upper floor, tower, or treehouse above you:
        -- clearly explain that Runepath is routing you to the entrance / ramp / stairs!
        if isAbove then
            elevShort = string.format(
                WF.L("Heading to entrance / ramp — above (+%d yd, upper floor / tower)",
                     "Yendo a la entrada / rampa — arriba (+%d yd, piso superior / torre)"),
                rounded
            )
            elevFull = string.format(
                WF.L("Target is +%d yd above you (upper floor, tower, or tree). Follow the route to the entrance or ramp.",
                     "El objetivo está +%d yd por encima (piso superior, torre o árbol). Sigue la ruta hasta la entrada o rampa."),
                rounded
            )
        else
            envShort = WF.L("Heading to entrance / ramp — upper floor / tower",
                            "Yendo a la entrada / rampa — piso superior / torre")
            envFull = WF.L("Location: Upper floor, tower, or treehouse (follow route to the entrance or ramp).",
                           "Ubicación: Piso superior, torre o árbol (sigue la ruta hasta la entrada o rampa).")
        end
    elseif playerOut and isUndergroundTarget then
        -- Player is still outdoors while destination lies underground / inside a cave, hive, or mine:
        -- clearly explain that Runepath is routing them to the entrance first!
        if isBelow then
            elevShort = string.format(
                WF.L("Heading to entrance — underground (-%d yd, inside cave/tunnel)",
                     "Yendo a la entrada — bajo tierra (-%d yd, dentro de cueva/túnel)"),
                rounded
            )
            elevFull = string.format(
                WF.L("Target is -%d yd underground inside a cave or tunnel. Follow the route to the entrance.",
                     "El objetivo está -%d yd bajo tierra dentro de una cueva o túnel. Sigue la ruta hasta la entrada."),
                rounded
            )
        else
            envShort = WF.L("Heading to entrance — inside cave / tunnel",
                            "Yendo a la entrada — dentro de cueva / túnel")
            envFull = WF.L("Environment: Underground (follow route to the cave or tunnel entrance).",
                           "Entorno: Subterráneo (sigue la ruta hasta la entrada de la cueva o túnel).")
        end
    elseif sp and sp.ceilingKind == "terrain" then
        envShort = WF.L("Inside cave / mine", "Dentro de cueva / mina")
        envFull = WF.L("Environment: Underground (inside a cave or mine).", "Entorno: Subterráneo (dentro de una cueva o mina).")
    elseif sp and sp.ceilingKind == "structure" then
        envShort = WF.L("Indoors / inside building", "En interior / edificio")
        envFull = WF.L("Environment: Indoors (inside a building, tower, or tree).", "Entorno: Interior (dentro de un edificio, torre o árbol).")
    end

    if not (elevTag or elevShort or envShort) then return nil end

    local shortText = elevShort or envShort
    if elevShort and envShort then
        shortText = elevShort .. " • " .. envShort
    end

    return {
        elevTag   = elevTag,
        isAbove   = isAbove,
        isBelow   = isBelow,
        deltaZ    = dz,
        short     = shortText,
        elevFull  = elevFull,
        envFull   = envFull,
    }
end

-- Portal-only indoor hubs where X/Y matches outdoor grass/courtyard (verified in-game!)
local SANCTUM_NPCS = {
    [331] = true,    -- Maginor Dumas
    [2485] = true,   -- Larimaine Purdue
    [2708] = true,   -- Archmage Malin
    [5497] = true,   -- Jennea Cannon
    [5498] = true,   -- Elsharin
    [5694] = true,   -- High Sorcerer Andromath
    [211033] = true, -- Garion Wendell
}

local function GetPortalAccessHint(tgt)
    if not tgt then return nil end
    if tgt.mapID == 1453 then
        local inSanctum = (tgt.npcId and SANCTUM_NPCS[tgt.npcId])
            or ((not tgt.npcId) and tgt.kind ~= "corpse" and tgt.kind ~= "service"
                and tgt.x and tgt.y and tgt.x >= 48.0 and tgt.x <= 51.0 and tgt.y >= 85.2 and tgt.y <= 88.2)
        if inSanctum then
            local indoors = (IsIndoors and IsIndoors()) and true or false
            if not indoors then
                return WF.L(
                    "Enter the Mage Tower, climb the spiral ramp & take the portal",
                    "Entra en la Torre de los Magos, sube la espiral y cruza el portal"
                )
            end
        end
    end
    return nil
end

-- Universal spatial lookup for GuideFrame & Tooltips (100% automatic + verified portal hints)
function LN.GetForTarget(tgt)
    if not tgt then return nil end
    local portalHint = GetPortalAccessHint(tgt)
    local spatial = LN.BuildSpatialInfo(WF.Nav)
    if portalHint then
        local line = "|cFF7EC8FF" .. portalHint .. "|r"
        if spatial and spatial.short then
            line = line .. "|cFFFFD666 • " .. spatial.short .. "|r"
        end
        return {
            hudLine    = line,
            portalHint = portalHint,
            spatial    = spatial,
            elevTag    = spatial and spatial.elevTag or nil,
            isAbove    = spatial and spatial.isAbove or false,
            isBelow    = spatial and spatial.isBelow or false,
        }
    end
    if not spatial then return nil end
    return {
        hudLine = spatial.short,
        spatial = spatial,
        elevTag = spatial.elevTag,
        isAbove = spatial.isAbove,
        isBelow = spatial.isBelow,
    }
end
