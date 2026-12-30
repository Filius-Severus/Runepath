-- =============================================================================
-- Runepath // NavHazards (Combat-Aware Avoidance Provider)
-- Combines:
--   1. High-level / elite hostile mob clusters on the active map (never blocks
--      the target area itself or mobs belonging to the active quest!).
--   2. Zone-level danger weighting (avoids routing across zones +4/+10 levels above
--      the player on long walks, while NEVER penalizing start or goal zones!).
--   3. Live self-healing stuck cells from NavTelemetry.
-- Zero per-frame allocation: bucketed spatial grid (64x64 yd) rebuilt only on
-- map change, level-up, or active target change.
-- =============================================================================

local _, WF = ...

local Hazards = {}
WF.NavHazards = Hazards

local BUCKET = 64.0
local SAFE_GOAL_SQ = 48 * 48 -- never penalize the destination area itself
local SAFE_START_SQ = 18 * 18
local DANGER_RAD_SQ = 28 * 28

local floor = math.floor

local cachedMapID = nil
local cachedGoalMapID = nil
local cachedInstID = nil
local cachedLevel = nil
local cachedSafeMobs = nil
local buckets = {}
local hazardCount = 0
local zoneDangerBoxes = {} -- dangerous zone world-yard AABBs on cachedInstID (excludes start & goal zones)
local safeZoneBoxes = {}   -- start/goal & lower-level zone AABBs so overlapping borders never false-spike
local questNpcSkip = {} -- updated cheaply in O(objectives) without re-scanning Runepath_Data!
local blockedBuckets = {}
local lastBlockedVer = -1
local lastBlockedRef = nil
local hasAnyBlocked = false

local ZONE_INSET = 15.0 -- keep rectangular zone borders from falsely charging adjacent roads

local function RebuildZoneDanger(instID, startMapID, goalMapID, pLvl)
    wipe(zoneDangerBoxes)
    wipe(safeZoneBoxes)
    local ZI = WF.ZoneIndex
    if not (ZI and ZI.zones and WF.Nav and WF.Nav.MapToWorld) then return end
    local DB = WF.Data
    local cityMaps = (DB and DB.CITY_MAPS) or {}
    local exclMaps = (DB and DB.EXCLUDED_MAPS) or {}
    for mapID, z in pairs(ZI.zones) do
        if not exclMaps[mapID] then
            local i0, x0, y0 = WF.Nav.MapToWorld(mapID, 0, 0)
            local i1, x1, y1 = WF.Nav.MapToWorld(mapID, 100, 100)
            if i0 == instID and i1 == instID and x0 and y0 and x1 and y1 then
                local minX, maxX = math.min(x0, x1), math.max(x0, x1)
                local minY, maxY = math.min(y0, y1), math.max(y0, y1)
                local isEndpoint = (mapID == startMapID or mapID == goalMapID)
                local zMin = tonumber(z.minLevel)
                if isEndpoint or cityMaps[mapID] or (not zMin) or zMin >= 99 or zMin < (pLvl + 4) then
                    safeZoneBoxes[#safeZoneBoxes + 1] = { minX = minX, maxX = maxX, minY = minY, maxY = maxY }
                else
                    local pen = (zMin > (pLvl + 10)) and 19.0 or 2.0 -- matches 20x / 3x total cost multiplier
                    zoneDangerBoxes[#zoneDangerBoxes + 1] = {
                        minX = minX + ZONE_INSET,
                        maxX = maxX - ZONE_INSET,
                        minY = minY + ZONE_INSET,
                        maxY = maxY - ZONE_INSET,
                        pen  = pen,
                    }
                end
            end
        end
    end
end

local function GetZoneDangerPenalty(wx, wy)
    if #zoneDangerBoxes == 0 then return 0 end
    local best = 0
    for i = 1, #zoneDangerBoxes do
        local b = zoneDangerBoxes[i]
        if wx >= b.minX and wx <= b.maxX and wy >= b.minY and wy <= b.maxY then
            if b.pen > best then best = b.pen end
        end
    end
    if best == 0 then return 0 end
    -- Never penalize a point overlapping a safe, city, start, or goal zone border
    for i = 1, #safeZoneBoxes do
        local s = safeZoneBoxes[i]
        if wx >= s.minX and wx <= s.maxX and wy >= s.minY and wy <= s.maxY then
            return 0
        end
    end
    return best
end

local function BucketKey(bx, by)
    return bx * 10000 + by
end

local function RefreshBlockedBuckets()
    local st = WF.db and WF.db.navTelemetry
    local blk = st and st.blocked
    local ver = (WF.NavTelemetry and WF.NavTelemetry.GetBlockedVersion and WF.NavTelemetry.GetBlockedVersion()) or 0
    if blk == lastBlockedRef and ver == lastBlockedVer then return end
    lastBlockedRef = blk
    lastBlockedVer = ver
    wipe(blockedBuckets)
    hasAnyBlocked = false
    if not blk then return end
    for key in pairs(blk) do
        local instStr, bxStr, byStr = key:match("^(-?%d+):(-?%d+):(-?%d+)$")
        if instStr then
            local instN, gx, gy = tonumber(instStr), tonumber(bxStr), tonumber(byStr)
            if instN and gx and gy then
                local bkt = BucketKey(floor((gx * 8.0) / BUCKET), floor((gy * 8.0) / BUCKET))
                local k2 = instN * 100000000 + bkt
                blockedBuckets[k2] = true
                hasAnyBlocked = true
            end
        end
    end
end

local function UpdateQuestNpcSkip(activeQuestID)
    wipe(questNpcSkip)
    if activeQuestID and WF.Data and WF.Data.GetQuest then
        local q = WF.Data.GetQuest(activeQuestID)
        if q then
            if type(q.objectives) == "table" then
                for _, obj in ipairs(q.objectives) do
                    if obj.kind == "kill" and obj.target then
                        questNpcSkip[obj.target] = true
                    end
                end
            end
            if type(q.finish) == "table" then
                for _, fEnt in ipairs(q.finish) do
                    if fEnt and fEnt.kind == "npc" and fEnt.id then
                        questNpcSkip[fEnt.id] = true
                    end
                end
            end
        end
    end
end

-- Build compact spatial hazard index of high-level/elite hostile NPCs on mapID and zone danger bounds.
-- Cached strictly by (mapID, goalMapID, instID, pLvl, safeMobs) so changing quests on the same map NEVER rescans Runepath_Data!
function Hazards.Rebuild(mapID, instID, activeQuestID, goalMapID)
    if not (mapID and instID and WF.Data and WF.Nav and WF.Nav.MapToWorld) then return end
    UpdateQuestNpcSkip(activeQuestID)
    local pLvl = (UnitLevel and UnitLevel("player")) or 1
    local safeOn = not (WF.db and WF.db.safeMobs == false)
    local gMap = goalMapID or mapID
    if cachedMapID == mapID and cachedGoalMapID == gMap and cachedInstID == instID
        and cachedLevel == pLvl and cachedSafeMobs == safeOn then
        return
    end
    local needNpcScan = (cachedMapID ~= mapID or cachedGoalMapID ~= gMap or cachedInstID ~= instID or cachedLevel ~= pLvl or cachedSafeMobs ~= safeOn)
    cachedMapID, cachedGoalMapID, cachedInstID, cachedLevel, cachedSafeMobs = mapID, gMap, instID, pLvl, safeOn

    if not safeOn then
        wipe(buckets)
        wipe(zoneDangerBoxes)
        wipe(safeZoneBoxes)
        hazardCount = 0
        if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
            _G.RunepathNav3D.BumpHazardVersion()
        end
        return
    end

    RebuildZoneDanger(instID, mapID, gMap, pLvl)

    if not needNpcScan then
        if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
            _G.RunepathNav3D.BumpHazardVersion()
        end
        return
    end
    wipe(buckets)
    hazardCount = 0

    local pFac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local friendlyCode = (pFac == "Horde") and "H" or "A"

    local mapsToScan = { mapID }
    if gMap and gMap ~= mapID then
        mapsToScan[#mapsToScan + 1] = gMap
    end
    for mi = 1, #mapsToScan do
        local scanMap = mapsToScan[mi]
        local listFn = WF.Data.GetMapHostiles
        local npcs = listFn and listFn(scanMap) or nil
        local usedRawNpcs = false
        if type(npcs) ~= "table" and WF.Data.GetMapNpcs then
            npcs = WF.Data.GetMapNpcs(scanMap)
            usedRawNpcs = (type(npcs) == "table")
        end
        if type(npcs) ~= "table" then
            if mi == 1 then
                cachedMapID = nil
                if WF.Data.BuildNpcMapIndexAsync then
                    WF.Data.BuildNpcMapIndexAsync()
                end
                return
            end
        elseif usedRawNpcs then
            for i = 1, #npcs do
                local npc = npcs[i]
                local npcID = npc and npc.id
                local coords = npc and type(npc.spawns) == "table" and npc.spawns[scanMap] or nil
                if coords and #coords >= 2 then
                    local rank = npc.rank or 0
                    local isElite = (rank == 1 or rank == 2 or rank == 3)
                    local minL = npc.minLevel or 0
                    local maxL = npc.maxLevel or minL
                    local fac  = npc.friendTo
                    local friendly = (type(fac) == "string" and fac:find(friendlyCode, 1, true) ~= nil)
                    local dangerous = (not friendly) and ((isElite and maxL >= pLvl - 1) or (minL >= pLvl + 3) or (maxL >= pLvl + 4))
                    if dangerous then
                        local pen = isElite and 1.8 or ((minL >= pLvl + 5) and 1.6 or 0.9)
                        local maxPts = math.min(#coords, 12)
                        for s = 1, maxPts - 1, 2 do
                            local x, y = coords[s], coords[s + 1]
                            if x and y then
                                local cInst, wx, wy = WF.Nav.MapToWorld(scanMap, x, y)
                                if cInst == instID and wx and wy then
                                    local bk = BucketKey(floor(wx / BUCKET), floor(wy / BUCKET))
                                    local list = buckets[bk]
                                    if not list then list = {}; buckets[bk] = list end
                                    list[#list + 1] = { wx = wx, wy = wy, pen = pen, npcId = npcID }
                                    hazardCount = hazardCount + 1
                                end
                            end
                        end
                    end
                end
            end
        else
            for _, n in ipairs(npcs) do
                if n then
                    local rank = n.rank or 0
                    local isElite = (rank == 1 or rank == 2 or rank == 3)
                    local minL = n.minLvl or 0
                    local maxL = n.maxLvl or minL
                    local dangerous = (isElite and maxL >= pLvl - 1) or (minL >= pLvl + 3) or (maxL >= pLvl + 4)
                    if dangerous and n.x and n.y then
                        local cInst, wx, wy = WF.Nav.MapToWorld(scanMap, n.x, n.y)
                        if cInst == instID and wx and wy then
                            local pen = isElite and 1.8 or ((minL >= pLvl + 5) and 1.6 or 0.9)
                            local bk = BucketKey(floor(wx / BUCKET), floor(wy / BUCKET))
                            local list = buckets[bk]
                            if not list then list = {}; buckets[bk] = list end
                            list[#list + 1] = { wx = wx, wy = wy, pen = pen, npcId = n.id }
                            hazardCount = hazardCount + 1
                        end
                    end
                end
            end
        end
    end

    if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
        _G.RunepathNav3D.BumpHazardVersion()
    end
end

-- Fast O(1)-bucket rectangle check used by Runepath_Nav `hz.Charged`:
-- ZERO pairs()/string.match loops during pathfinding!
function Hazards.HasAnyInRect(instID, x0, y0, x1, y1)
    RefreshBlockedBuckets()
    local minX, maxX = math.min(x0, x1) - 28, math.max(x0, x1) + 28
    local minY, maxY = math.min(y0, y1) - 28, math.max(y0, y1) + 28
    local bx0, bx1 = floor(minX / BUCKET), floor(maxX / BUCKET)
    local by0, by1 = floor(minY / BUCKET), floor(maxY / BUCKET)
    if hasAnyBlocked then
        local base = instID * 100000000
        for bx = bx0, bx1 do
            for by = by0, by1 do
                if blockedBuckets[base + BucketKey(bx, by)] then
                    return true
                end
            end
        end
    end
    if instID == cachedInstID and #zoneDangerBoxes > 0 then
        for i = 1, #zoneDangerBoxes do
            local b = zoneDangerBoxes[i]
            if maxX >= b.minX and minX <= b.maxX and maxY >= b.minY and minY <= b.maxY then
                return true
            end
        end
    end
    if hazardCount == 0 or instID ~= cachedInstID then return false end
    for bx = bx0, bx1 do
        for by = by0, by1 do
            if buckets[BucketKey(bx, by)] then
                return true
            end
        end
    end
    return false
end

-- Fast O(1) point penalty queried by Runepath_Nav Bridge.lua (`hz.Point`)
function Hazards.GetPenalty(instID, wx, wy, swx, swy, gwx, gwy)
    local total = 0
    if hasAnyBlocked and WF.NavTelemetry and WF.NavTelemetry.GetBlockedPenalty then
        total = total + WF.NavTelemetry.GetBlockedPenalty(instID, wx, wy)
    end
    if instID == cachedInstID and #zoneDangerBoxes > 0 then
        local zPen = GetZoneDangerPenalty(wx, wy)
        if zPen > 0 then
            total = total + zPen
        end
    end
    if hazardCount > 0 and instID == cachedInstID then
        if gwx and gwy and ((wx - gwx) ^ 2 + (wy - gwy) ^ 2) <= SAFE_GOAL_SQ then
            return total
        end
        if swx and swy and ((wx - swx) ^ 2 + (wy - swy) ^ 2) <= SAFE_START_SQ then
            return total
        end
        local bx, by = floor(wx / BUCKET), floor(wy / BUCKET)
        local best = 0
        for dx = -1, 1 do
            for dy = -1, 1 do
                local list = buckets[BucketKey(bx + dx, by + dy)]
                if list then
                    for i = 1, #list do
                        local h = list[i]
                        if not (h.npcId and questNpcSkip[h.npcId]) then
                            local dSq = (wx - h.wx) ^ 2 + (wy - h.wy) ^ 2
                            if dSq <= DANGER_RAD_SQ and h.pen > best then
                                best = h.pen
                            end
                        end
                    end
                end
            end
        end
        total = total + best
    end
    return total
end

function Hazards.GetCount()
    return hazardCount
end

-- Register ourselves as the hazard provider for Runepath_Nav whenever it finishes loading
function Hazards.RegisterBridge()
    local N3 = _G.RunepathNav3D
    if N3 and N3.SetHazardProvider then
        N3.SetHazardProvider({
            Point   = Hazards.GetPenalty,
            Charged = Hazards.HasAnyInRect,
        })
        return true
    end
    return false
end

if WF.On then
    WF.On("INDEX_READY", function()
        cachedGoalMapID = nil
    end)
    WF.On("NPC_INDEX_READY", function()
        cachedMapID = nil
    end)
end
