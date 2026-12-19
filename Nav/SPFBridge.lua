-- =============================================================================
-- Runepath // SPFBridge (optional Shortest Path Forever integration)
-- When Shortest Path Forever (cjber, GPL-3.0-or-later) is installed, Runepath
-- hands its current target to SPF through SPF's public API
-- (ShortestPathForever.API.Navigate / Guidance / Cancel) and follows the route
-- SPF plans: walking corridors, doors, ramps, flights, boats and portals.
-- Runepath keeps its own arrow, trail and guide HUD; SPF only does the routing.
-- Without SPF, Runepath falls back to its built-in Runepath_Nav engine.
-- =============================================================================

local _, WF = ...

local B = {}
WF.SPFBridge = B

local OWNER = "Runepath"
local submittedKey = nil
local pendingStep  = nil

local function GetAPI()
    local spf = rawget(_G, "ShortestPathForever")
    if type(spf) == "table" and type(spf.API) == "table" then
        return spf.API
    end
    return nil
end

function B.Installed()
    return GetAPI() ~= nil
end

function B.Enabled()
    if not (WF.db and WF.db.useSPF == true) then return false end
    return GetAPI() ~= nil
end

function B.IsGuiding()
    if not B.Enabled() or not submittedKey then return false end
    local api = GetAPI()
    if not (api and type(api.Guidance) == "function") then return false end
    local ok, g = pcall(api.Guidance)
    return ok and type(g) == "table" and g.owner == OWNER
end

local function StepKey(st)
    local rx = math.floor(st.x * 2 + 0.5)
    local ry = math.floor(st.y * 2 + 0.5)
    return string.format("%s:%s:%d:%d:%d", tostring(st.kind), tostring(st.questID or st.npcId or st.title or ""),
        st.mapID, rx, ry)
end

function B.Cancel()
    pendingStep = nil
    if not submittedKey then return end
    submittedKey = nil
    local api = GetAPI()
    if api and type(api.Cancel) == "function" then
        pcall(api.Cancel, OWNER)
    end
end

-- Send (or refresh) Runepath's current target to SPF. Deduplicated so SPF only replans when the goal really moves.
function B.Submit(st)
    if not B.Enabled() then
        if submittedKey then B.Cancel() end
        return false
    end
    if not (st and st.mapID and st.x and st.y) then
        B.Cancel()
        return false
    end
    local key = StepKey(st)
    if key == submittedKey then return true end
    if InCombatLockdown and InCombatLockdown() then
        pendingStep = st
        return false
    end
    local api = GetAPI()
    if not (api and type(api.Navigate) == "function") then return false end
    local title = st.title or st.npcName or "Runepath"
    local ok, accepted = pcall(api.Navigate, OWNER, st.mapID, st.x / 100, st.y / 100, title, nil)
    if ok and accepted then
        submittedKey = key
        pendingStep = nil
        return true
    end
    pendingStep = st
    return false
end

-- Returns SPF's planned walk for the current leg as a world-yard polyline starting at the player,
-- plus (steerX, steerY, legZ, isFinalLeg). Nil when SPF is not guiding Runepath's journey.
function B.GetPolyline(pInst, pwx, pwy)
    if not submittedKey then return nil end
    local api = GetAPI()
    if not (api and type(api.Guidance) == "function") then return nil end
    local ok, g = pcall(api.Guidance)
    if not ok or type(g) ~= "table" or g.owner ~= OWNER then return nil end
    local wps, idx = g.waypoints, tonumber(g.index)
    if type(wps) ~= "table" or not idx then return nil end

    local MapToWorld = WF.Nav and WF.Nav.MapToWorld
    if not MapToWorld then return nil end

    local pts = {}
    local startIdx = math.max(1, idx)
    -- If SPF gave a previous waypoint behind `idx`, project the player onto segment [idx-1 -> idx]
    -- so the trail starts cleanly along the path ahead instead of stretching like a rubber band.
    if startIdx > 1 and wps[startIdx - 1] and wps[startIdx] then
        local a, b = wps[startIdx - 1], wps[startIdx]
        if a.map and a.x and a.y and b.map and b.x and b.y then
            local ia, ax, ay = MapToWorld(a.map, a.x * 100, a.y * 100)
            local ib, bx, by = MapToWorld(b.map, b.x * 100, b.y * 100)
            if ia == pInst and ib == pInst and ax and ay and bx and by then
                local dx, dy = bx - ax, by - ay
                local lenSq = dx * dx + dy * dy
                local u = 0
                if lenSq > 0.001 then
                    u = ((pwx - ax) * dx + (pwy - ay) * dy) / lenSq
                    if u < 0 then u = 0 elseif u > 1 then u = 1 end
                end
                local cz = (a.z and b.z) and (a.z + u * (b.z - a.z)) or (a.z or b.z)
                pts[1] = { wx = ax + u * dx, wy = ay + u * dy, wz = cz }
            end
        end
    end
    for i = startIdx, #wps do
        local p = wps[i]
        if type(p) == "table" and p.map and p.x and p.y then
            local inst, wx, wy = MapToWorld(p.map, p.x * 100, p.y * 100)
            if inst == pInst and wx and wy then
                pts[#pts + 1] = { wx = wx, wy = wy, wz = p.z }
            end
        end
    end
    if #pts < 2 then return nil end

    local sx, sy = nil, nil
    local aim = g.point
    if type(aim) == "table" and aim.map and aim.x and aim.y then
        local inst, wx, wy = MapToWorld(aim.map, aim.x * 100, aim.y * 100)
        if inst == pInst and wx and wy then sx, sy = wx, wy end
    end

    local legZ = pts[#pts].wz
    local isFinalLeg = true
    if type(api.Journey) == "function" then
        local okJ, j = pcall(api.Journey)
        if okJ and type(j) == "table" and type(j.legs) == "table" then
            local legIdx = tonumber(g.leg) or tonumber(j.index) or 1
            isFinalLeg = (legIdx >= #j.legs)
        end
    end
    return pts, sx, sy, legZ, isFinalLeg
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if pendingStep then B.Submit(pendingStep) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        submittedKey = nil
        if C_Timer and C_Timer.After then
            C_Timer.After(2.0, function()
                if WF.Nav and WF.Nav.target then B.Submit(WF.Nav.target) end
            end)
        end
    end
end)
