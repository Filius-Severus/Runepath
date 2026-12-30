-- =============================================================================
-- AtlasLens.lua — Clustered World Map objective & spawn overlay engine
-- 100% original Runepath data pipeline built on Runepath_Data via DataBridge.
-- =============================================================================

local _, WF = ...
WF.AtlasLens = WF.AtlasLens or {}
local AL = WF.AtlasLens

local EMPTY = {}
local cache = {}

-- Spatial clustering tuning (0-100 map coordinate space)
local CLUSTER_RADIUS_SQ = 5.5 * 5.5
local MAX_CLUSTERS_PER_OBJ = 18

function AL.Invalidate()
    wipe(cache)
end

WF.On("STATE_CHANGED",   AL.Invalidate)
WF.On("ROUTE_UPDATED",   AL.Invalidate)
WF.On("INDEX_READY",     AL.Invalidate)
WF.On("OPTIONS_CHANGED", AL.Invalidate)

local function GetSafeMaxLevel()
    local pLvl = UnitLevel("player") or 1
    local mode = (WF.db and WF.db.mode) or "normal"
    local safeMobs = true
    local maxLvl = (WF.Engine and WF.Engine.GetSafeMaxMobLevel)
        and WF.Engine.GetSafeMaxMobLevel(pLvl, mode)
        or ((mode == "normal") and (pLvl + 2) or (pLvl + 4))
    return pLvl, safeMobs, maxLvl, mode
end

local function CollectSpawnSources(obj, mapID)
    local DB = WF.Data
    local candidates = {}
    if obj.kind == "kill" or obj.kind == "talk" then
        local npc = DB.GetNPC(obj.target)
        if npc then
            candidates[#candidates + 1] = { rec = npc, entKind = "npc" }
        end
    elseif obj.kind == "object" then
        local o = DB.GetObject(obj.target)
        if o then
            candidates[#candidates + 1] = { rec = o, entKind = "object" }
        end
    elseif obj.kind == "item" then
        local it = DB.GetItem(obj.target)
        if it and type(it.sources) == "table" then
            for _, src in ipairs(it.sources) do
                if src.kind == "npc" then
                    local npc = DB.GetNPC(src.id)
                    if npc then
                        candidates[#candidates + 1] = { rec = npc, entKind = "npc", chance = src.chance }
                    end
                elseif src.kind == "object" then
                    local o = DB.GetObject(src.id)
                    if o then
                        candidates[#candidates + 1] = { rec = o, entKind = "object", chance = src.chance }
                    end
                end
            end
        end
        if #candidates == 0 and it and it.name and mapID and DB.FindMatchingZoneMobs then
            local matched = DB.FindMatchingZoneMobs(it.name, mapID)
            if matched then
                for _, npc in ipairs(matched) do
                    candidates[#candidates + 1] = { rec = npc, entKind = "npc" }
                end
            end
        end
    end
    return candidates
end

local function Cross2D(o, a, b)
    return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
end

-- Chaikin corner-cutting subdivision: turns sharp polygons into silky organic territory curves
local function SmoothClosedCurve(verts, passes)
    local cur = verts
    for _ = 1, passes do
        local nxt = {}
        local n = #cur
        for i = 1, n do
            local a = cur[i]
            local b = cur[(i < n) and (i + 1) or 1]
            nxt[#nxt + 1] = { x = 0.75 * a.x + 0.25 * b.x, y = 0.75 * a.y + 0.25 * b.y }
            nxt[#nxt + 1] = { x = 0.25 * a.x + 0.75 * b.x, y = 0.25 * a.y + 0.75 * b.y }
        end
        cur = nxt
    end
    return cur
end

-- Rounded organic capsule around 2 endpoints (or collinear points) so no generic circles appear
local function BuildCapsuleOutline(a, b, pad)
    local dx, dy = b.x - a.x, b.y - a.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.001 then return nil end
    local ux, uy = dx / len, dy / len
    local nx, ny = -uy, ux
    local w = pad * 0.92
    local base = {
        { x = a.x - ux * pad - nx * w, y = a.y - uy * pad - ny * w },
        { x = b.x + ux * pad - nx * w, y = b.y + uy * pad - ny * w },
        { x = b.x + ux * pad + nx * w, y = b.y + uy * pad + ny * w },
        { x = a.x - ux * pad + nx * w, y = a.y - uy * pad + ny * w },
    }
    return SmoothClosedCurve(base, 2)
end

-- Andrew's Monotone Chain convex hull + Chaikin organic curve smoothing
local function BuildPaddedConvexHull(flatPts, cx, cy)
    local pts = {}
    for i = 1, #flatPts - 1, 2 do
        local x, y = flatPts[i], flatPts[i + 1]
        local dup = false
        for j = 1, #pts do
            local dx, dy = pts[j].x - x, pts[j].y - y
            if (dx * dx + dy * dy) < 0.0225 then
                dup = true
                break
            end
        end
        if not dup then
            pts[#pts + 1] = { x = x, y = y }
        end
    end
    if #pts < 2 then return nil end

    table.sort(pts, function(a, b)
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
    end)

    local PAD = 0.92
    local smoothed

    if #pts == 2 then
        smoothed = BuildCapsuleOutline(pts[1], pts[2], PAD)
    else
        local lower = {}
        for i = 1, #pts do
            local p = pts[i]
            while #lower >= 2 and Cross2D(lower[#lower - 1], lower[#lower], p) <= 0 do
                lower[#lower] = nil
            end
            lower[#lower + 1] = p
        end

        local upper = {}
        for i = #pts, 1, -1 do
            local p = pts[i]
            while #upper >= 2 and Cross2D(upper[#upper - 1], upper[#upper], p) <= 0 do
                upper[#upper] = nil
            end
            upper[#upper + 1] = p
        end

        local hull = {}
        for i = 1, #lower - 1 do hull[#hull + 1] = lower[i] end
        for i = 1, #upper - 1 do hull[#hull + 1] = upper[i] end

        if #hull < 3 then
            smoothed = BuildCapsuleOutline(pts[1], pts[#pts], PAD)
        else
            local padded = {}
            for i = 1, #hull do
                local p = hull[i]
                local dx, dy = p.x - cx, p.y - cy
                local len = math.sqrt(dx * dx + dy * dy)
                local vx, vy = p.x, p.y
                if len > 0.001 then
                    vx = vx + (dx / len) * PAD
                    vy = vy + (dy / len) * PAD
                end
                padded[#padded + 1] = { x = vx, y = vy }
            end
            local passes = (#padded <= 10) and 3 or 2
            smoothed = SmoothClosedCurve(padded, passes)
        end
    end

    if not smoothed or #smoothed < 3 then return nil end

    local out = {}
    for i = 1, #smoothed do
        out[#out + 1] = math.max(0.5, math.min(99.5, smoothed[i].x))
        out[#out + 1] = math.max(0.5, math.min(99.5, smoothed[i].y))
    end
    return out
end

-- Downsample real spawn coordinates inside a cluster for organic translucent interior wash
local function SampleFillPoints(flatPts)
    local out = {}
    for i = 1, #flatPts - 1, 2 do
        local x, y = flatPts[i], flatPts[i + 1]
        local tooClose = false
        for j = 1, #out - 1, 2 do
            local dx, dy = out[j] - x, out[j + 1] - y
            if (dx * dx + dy * dy) < 2.89 then
                tooClose = true
                break
            end
        end
        if not tooClose then
            out[#out + 1] = x
            out[#out + 1] = y
            if #out >= 12 then break end -- max 6 fill blobs per camp
        end
    end
    return out
end

local function ClusterObjectiveSpawns(mapID, questID, questTitle, questLvl, objKind, objText, candidates, isPreFarm, maxMobLvl, safeMobs, out)
    local clusters = {}
    local Engine = WF.Engine

    for _, c in ipairs(candidates) do
        local rec = c.rec
        local sp = rec.spawns and rec.spawns[mapID]
        if type(sp) == "table" and #sp >= 2 then
            local recName = rec.name or ((c.entKind == "object") and "Object" or "Creature")
            local mobMin = rec.minLevel
            local mobMax = rec.maxLevel or mobMin
            local mobRank = tonumber(rec.rank) or 0
            local isRareMob = (mobRank == 4)
            local isEliteMob = (mobRank == 1 or mobRank == 2 or mobRank == 3)
            local chance = c.chance

            for k = 1, #sp - 1, 2 do
                local sx, sy = sp[k], sp[k + 1]
                if sx and sy then
                    local placed = false
                    for _, cl in ipairs(clusters) do
                        local dx = sx - cl.x
                        local dy = sy - cl.y
                        if (dx * dx + dy * dy) <= CLUSTER_RADIUS_SQ then
                            cl.count = cl.count + 1
                            cl.sumX = cl.sumX + sx
                            cl.sumY = cl.sumY + sy
                            cl.x = cl.sumX / cl.count
                            cl.y = cl.sumY / cl.count
                            cl.pts[#cl.pts + 1] = sx
                            cl.pts[#cl.pts + 1] = sy
                            if isEliteMob then cl.hasElite = true end
                            if not cl.sourceMap[recName] then
                                cl.sourceMap[recName] = true
                                cl.sources[#cl.sources + 1] = {
                                    name    = recName,
                                    minLvl  = mobMin,
                                    maxLvl  = mobMax,
                                    isElite = isEliteMob,
                                    isRare  = isRareMob,
                                    chance  = chance,
                                }
                            end
                            if not isRareMob then
                                if mobMin and (not cl.normMinLvl or mobMin < cl.normMinLvl) then cl.normMinLvl = mobMin end
                                if mobMax and (not cl.normMaxLvl or mobMax > cl.normMaxLvl) then cl.normMaxLvl = mobMax end
                            end
                            if mobMin and (not cl.minLvl or mobMin < cl.minLvl) then cl.minLvl = mobMin end
                            if mobMax and (not cl.maxLvl or mobMax > cl.maxLvl) then cl.maxLvl = mobMax end
                            if chance and (not cl.maxChance or chance > cl.maxChance) then cl.maxChance = chance end
                            placed = true
                            break
                        end
                    end

                    if not placed then
                        clusters[#clusters + 1] = {
                            x          = sx,
                            y          = sy,
                            sumX       = sx,
                            sumY       = sy,
                            count      = 1,
                            pts        = { sx, sy },
                            primary    = recName,
                            minLvl     = mobMin,
                            maxLvl     = mobMax,
                            normMinLvl = (not isRareMob) and mobMin or nil,
                            normMaxLvl = (not isRareMob) and mobMax or nil,
                            hasElite   = isEliteMob,
                            maxChance  = chance,
                            sourceMap  = { [recName] = true },
                            sources    = {
                                { name = recName, minLvl = mobMin, maxLvl = mobMax, isElite = isEliteMob, isRare = isRareMob, chance = chance },
                            },
                        }
                    end
                end
            end
        end
    end

    if #clusters == 0 then return false end

    -- Always rank densest farming camps first!
    table.sort(clusters, function(a, b) return a.count > b.count end)
    local maxCount = clusters[1].count or 1

    -- Smart sparse-spawn filter: when good camps exist (maxCount >= 5), hide lonely 1-2 mob outliers
    -- so the World Map stays clean and focused on real farming spots (never hides unique 1-spawn bosses!).
    local filtered = {}
    for i = 1, #clusters do
        local cl = clusters[i]
        local isLonelyOutlier = (maxCount >= 5) and (cl.count <= 2) and (cl.count < maxCount * 0.22) and (#filtered >= 2)
        if not isLonelyOutlier then
            filtered[#filtered + 1] = cl
        end
    end
    if #filtered == 0 then filtered = clusters end

    -- Detect single-target objectives (e.g. "0/1 Ombassa's Hide") so we never label a unique boss as "Low Density / Best Farm Spot"!
    local reqCount = type(objText) == "string" and tonumber(objText:match("/(%d+)")) or nil
    local isSingleTarget = (reqCount == 1)

    local emitted = 0
    for i = 1, math.min(#filtered, MAX_CLUSTERS_PER_OBJ) do
        local cl = filtered[i]
        local farmTier = nil
        if (not isSingleTarget) and maxCount >= 4 then
            if cl.count >= math.max(4, math.floor(maxCount * 0.72 + 0.5)) then
                farmTier = "best"
            elseif cl.count >= math.max(3, math.floor(maxCount * 0.35 + 0.5)) then
                farmTier = "good"
            else
                farmTier = "low"
            end
        end
        table.sort(cl.sources, function(a, b)
            return (a.chance or 0) > (b.chance or 0)
        end)
        local primaryName = (cl.sources[1] and cl.sources[1].name) or cl.primary

        -- Compute real geographic convex hull & organic interior fill points for this camp
        local maxSpread = 0
        for p = 1, #cl.pts - 1, 2 do
            local dx = cl.pts[p] - cl.x
            local dy = cl.pts[p + 1] - cl.y
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist > maxSpread then maxSpread = dist end
        end
        local zoneRadius = math.max(2.4, math.min(5.6, maxSpread + 1.6))
        local hullPts = BuildPaddedConvexHull(cl.pts, cl.x, cl.y)
        local fillPts = hullPts and SampleFillPoints(cl.pts) or nil

        -- Prevent a single rare mob (rank==4, e.g. Bloodroar the Stalker Lv48) from poisoning
        -- the entire camp's level range when normal mobs (e.g. Yetis Lv43-46) are present.
        -- Keep a dedicated flag so tooltips can still warn about the wandering rare!
        if cl.normMaxLvl then
            if cl.maxLvl and maxMobLvl and cl.maxLvl > maxMobLvl and cl.normMaxLvl <= maxMobLvl then
                cl.hasRareOverLevel = true
            end
            cl.maxLvl = cl.normMaxLvl
            if cl.normMinLvl then cl.minLvl = cl.normMinLvl end
        end

        local nearDanger, dangerReason = false, nil
        if safeMobs and Engine and Engine.IsNearDangerSpot then
            nearDanger, dangerReason = Engine.IsNearDangerSpot(mapID, cl.x, cl.y, maxMobLvl)
        end
        local highLvl = false
        if safeMobs then
            local unsafeByRec
            if Engine and Engine.IsMobUnsafe then
                unsafeByRec = Engine.IsMobUnsafe({
                    rank     = cl.hasElite and 1 or 0,
                    maxLevel = cl.maxLvl,
                    minLevel = cl.minLvl,
                }, maxMobLvl, true)
            else
                unsafeByRec = cl.hasElite or (cl.maxLvl and cl.maxLvl > maxMobLvl)
            end
            if unsafeByRec or nearDanger then
                highLvl = true
            end
        end

        -- Keep up to 40 distinct real spawn points for close-up Minimap micro-icons
        local mmSpawns = {}
        for p = 1, #cl.pts - 1, 2 do
            local sx, sy = cl.pts[p], cl.pts[p + 1]
            local tooClose = false
            for j = 1, #mmSpawns - 1, 2 do
                local dx, dy = mmSpawns[j] - sx, mmSpawns[j + 1] - sy
                if (dx * dx + dy * dy) < 0.10 then
                    tooClose = true
                    break
                end
            end
            if not tooClose then
                mmSpawns[#mmSpawns + 1] = sx
                mmSpawns[#mmSpawns + 1] = sy
                if #mmSpawns >= 80 then break end -- max 40 micro-spawns per camp
            end
        end

        -- Snap pin position to the real spawn nearest the camp centroid (medoid)
        -- so curved camps (coastlines/rivers) never place a pin in empty space!
        local pinX, pinY = cl.x, cl.y
        local bestMedSq = 1e12
        for p = 1, #cl.pts - 1, 2 do
            local sx, sy = cl.pts[p], cl.pts[p + 1]
            local ddx, ddy = sx - cl.x, sy - cl.y
            local dSq = ddx * ddx + ddy * ddy
            if dSq < bestMedSq then
                bestMedSq = dSq
                pinX, pinY = sx, sy
            end
        end

        -- Pick up to 3 well-separated real spawns for broad farming camps so the World Map
        -- shows Questie-like spatial spread inside large territories (never stacking at 1 dot).
        local spreadPts = nil
        if cl.count >= 5 and maxSpread >= 2.2 then
            spreadPts = {}
            local SPREAD_MIN_SQ = 3.2 * 3.2
            for p = 1, #cl.pts - 1, 2 do
                local sx, sy = cl.pts[p], cl.pts[p + 1]
                local dxp, dyp = sx - pinX, sy - pinY
                if (dxp * dxp + dyp * dyp) >= SPREAD_MIN_SQ then
                    local ok = true
                    for j = 1, #spreadPts - 1, 2 do
                        local dx, dy = spreadPts[j] - sx, spreadPts[j + 1] - sy
                        if (dx * dx + dy * dy) < SPREAD_MIN_SQ then
                            ok = false
                            break
                        end
                    end
                    if ok then
                        spreadPts[#spreadPts + 1] = sx
                        spreadPts[#spreadPts + 1] = sy
                        if #spreadPts >= 6 then break end -- up to 3 extra spread markers per camp
                    end
                end
            end
            if #spreadPts == 0 then spreadPts = nil end
        end

        out[#out + 1] = {
            kind         = "objective",
            objKind      = objKind,
            questID      = questID,
            title        = questTitle,
            level        = questLvl,
            mapID        = mapID,
            x            = pinX,
            y            = pinY,
            radius       = zoneRadius,
            hull         = hullPts,
            fillPts      = fillPts,
            rawPts       = mmSpawns,
            spreadPts    = spreadPts,
            npcName      = primaryName,
            objText      = objText,
            sources      = cl.sources,
            maxChance    = cl.maxChance,
            minLvl       = cl.minLvl,
            maxLvl       = cl.maxLvl,
            spawnCount   = cl.count,
            maxCampCount = maxCount,
            farmTier     = farmTier,
            isPreFarm        = isPreFarm and true or false,
            isHighLevel      = highLvl,
            hasRareOverLevel = cl.hasRareOverLevel and true or false,
            dangerReason     = cl.hasElite and "elite" or dangerReason,
        }
        emitted = emitted + 1
    end
    return emitted > 0
end

-- Build and cache all Atlas Lens markers for `mapID`
function AL.GetMarkers(mapID, ignoreToggle)
    if not mapID then return EMPTY end
    if (not ignoreToggle) and not (WF.db and WF.db.atlasLens) then return EMPTY end
    if cache[mapID] then return cache[mapID] end

    local DB = WF.Data
    local Engine = WF.Engine
    if not (DB and Engine) then return EMPTY end

    local pLvl, safeMobs, maxMobLvl, mode = GetSafeMaxLevel()
    local elites = (WF.db and WF.db.elites) == true
    local markers = {}
    local activeSet = {}

    -- 1. Active Quest Log quests: ready turn-ins + all clustered incomplete objective spawns
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local num = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, num do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
                local qId = info.questID
                activeSet[qId] = true

                local q = DB.GetQuest(qId)
                local qTitle = info.title or DB.GetQuestTitle(qId) or ("Quest #" .. qId)
                local qLvl = (q and q.level) or info.level
                local ready = Engine.IsQuestReadyToTurnIn(qId)

                if ready then
                    local pt = q and q.finish and DB.ResolveEntityPoint(q.finish.kind, q.finish.id, mapID)
                    local liveWp = DB.GetLiveQuestMapPoint(qId, mapID) or DB.GetLiveWaypoint(qId)
                    if liveWp and liveWp.mapID == mapID and liveWp.x and liveWp.y then
                        pt = {
                            mapID = mapID,
                            x     = liveWp.x,
                            y     = liveWp.y,
                            name  = (pt and pt.name) or nil,
                        }
                    end
                    if pt and pt.mapID == mapID and pt.x and pt.y then
                        markers[#markers + 1] = {
                            kind    = "turnin",
                            questID = qId,
                            title   = qTitle,
                            level   = qLvl,
                            mapID   = mapID,
                            x       = pt.x,
                            y       = pt.y,
                            npcName = pt.name,
                        }
                    end
                else
                    local liveObjs = DB.GetLiveObjectives(qId)
                    local addedForQuest = false

                    local qPt = WF.RunepathFixes and WF.RunepathFixes.questPoints and WF.RunepathFixes.questPoints[qId]
                    if qPt and qPt.mapID == mapID and qPt.x and qPt.y then
                        local liveText = (liveObjs and liveObjs[1] and liveObjs[1].text) or nil
                        markers[#markers + 1] = {
                            kind    = "objective",
                            objKind = "kill",
                            questID = qId,
                            title   = qTitle,
                            level   = qLvl,
                            mapID   = mapID,
                            x       = qPt.x,
                            y       = qPt.y,
                            radius  = 2.6,
                            npcName = qPt.name,
                            objText = liveText,
                            objs    = liveObjs,
                        }
                        addedForQuest = true
                    elseif q and type(q.objectives) == "table" and #q.objectives > 0 then
                        for idx, obj in ipairs(q.objectives) do
                            local live = liveObjs and liveObjs[idx]
                            local isFinished = live and live.finished
                            if not isFinished then
                                local objText = (live and live.text and live.text ~= "" and live.text) or nil
                                local cands = CollectSpawnSources(obj, mapID)
                                if ClusterObjectiveSpawns(
                                    mapID, qId, qTitle, qLvl,
                                    obj.kind or "kill", objText, cands,
                                    false, maxMobLvl, safeMobs, markers
                                ) then
                                    addedForQuest = true
                                end
                            end
                        end
                    end

                    -- Fallback for brand-new / live-only quests not in DB
                    if not addedForQuest then
                        local liveWp = DB.GetLiveWaypoint(qId)
                        if liveWp and liveWp.mapID == mapID and liveWp.x and liveWp.y then
                            local liveText = (liveObjs and liveObjs[1] and liveObjs[1].text) or nil
                            markers[#markers + 1] = {
                                kind    = "objective",
                                objKind = "kill",
                                questID = qId,
                                title   = qTitle,
                                level   = qLvl,
                                mapID   = mapID,
                                x       = liveWp.x,
                                y       = liveWp.y,
                                objText = liveText,
                                objs    = liveObjs,
                            }
                        end
                    end
                end
            end
        end
    end

    -- 2. Reachable unaccepted quests on `mapID`: available (!) + pre-farmable tradeable item drops
    local zone = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    local ev = zone and Engine.EvaluateZone(zone, pLvl, mode, elites)
    if ev and type(ev.reachable) == "table" then
        for qId, entry in pairs(ev.reachable) do
            if not activeSet[qId] then
                local q = DB.GetQuest(qId)
                local qTitle = DB.GetQuestTitle(qId) or ("Quest #" .. qId)
                local qLvl = entry.level or (q and q.level)

                if q and q.start and Engine.ArePrereqsMet(entry.prereqs) then
                    local pt = DB.ResolveEntityPoint(q.start.kind, q.start.id, mapID)
                    if pt and pt.mapID == mapID and pt.x and pt.y then
                        markers[#markers + 1] = {
                            kind    = "accept",
                            questID = qId,
                            title   = qTitle,
                            level   = qLvl,
                            mapID   = mapID,
                            x       = pt.x,
                            y       = pt.y,
                            npcName = pt.name,
                        }
                    end
                end

                if q and type(q.objectives) == "table" then
                    for _, obj in ipairs(q.objectives) do
                        if obj.kind == "item" and obj.target then
                            local okPF, itRec = DB.IsTradeablePreFarmItem(obj.target)
                            if okPF and itRec then
                                local need = tonumber(obj.count) or 1
                                local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(obj.target, true))
                                    or (GetItemCount and GetItemCount(obj.target, true)) or 0
                                if have < need then
                                    local itemName = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(obj.target))
                                        or (GetItemInfo and GetItemInfo(obj.target))
                                        or itRec.name or ("Item #" .. obj.target)
                                    local objText = string.format("%d/%d %s", have, need, itemName)
                                    local cands = CollectSpawnSources(obj, mapID)
                                    -- Skip unknown/tiny random world drops (< 10%, e.g. Healing Potion on beasts)
                                    local goodCands = {}
                                    if type(cands) == "table" then
                                        for ci = 1, #cands do
                                            local cd = cands[ci]
                                            local ch = cd and tonumber(cd.chance)
                                            if ch and ch >= 10 then
                                                goodCands[#goodCands + 1] = cd
                                            end
                                        end
                                    end
                                    if #goodCands > 0 then
                                        ClusterObjectiveSpawns(
                                            mapID, qId, qTitle, qLvl,
                                            "item", objText, goodCands,
                                            true, maxMobLvl, safeMobs, markers
                                        )
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- Combo-Spot Detector: highlight camps where multiple objectives of the same quest overlap,
    -- and track cross-quest overlap so routing prefers spots where multiple active quests converge!
    for i = 1, #markers do
        local a = markers[i]
        if a.kind == "objective" and not a.isPreFarm and a.questID and a.x and a.y then
            for j = i + 1, #markers do
                local b = markers[j]
                if b.kind == "objective" and not b.isPreFarm and b.questID and b.x and b.y then
                    local dx = a.x - b.x
                    local dy = a.y - b.y
                    if (dx * dx + dy * dy) <= 42.25 then -- within 6.5 map units
                        if b.questID == a.questID and b.objText ~= a.objText then
                            a.isComboSpot = true
                            b.isComboSpot = true
                        elseif b.questID ~= a.questID then
                            a.crossQuestOverlap = (a.crossQuestOverlap or 0) + 1
                            b.crossQuestOverlap = (b.crossQuestOverlap or 0) + 1
                        end
                    end
                end
            end
        end
    end

    -- Assign deterministic palette index per active questID so overlapping farm areas stay visually distinct
    local questTintMap = {}
    local nextTint = 0
    for i = 1, #markers do
        local m = markers[i]
        if m.kind == "objective" and not m.isPreFarm and m.questID then
            local idx = questTintMap[m.questID]
            if not idx then
                nextTint = (nextTint % 6) + 1
                idx = nextTint
                questTintMap[m.questID] = idx
            end
            m.questTint = idx
        end
    end

    cache[mapID] = markers
    return markers
end

-- Unified routing target selector: picks the best real camp (Combo Spot > Best Farm Spot > Good > Closest)
-- snapped directly to a real spawn inside the camp so the route trail & pin match Atlas Lens 1:1.
function AL.GetBestObjectiveCamp(questID, mapID, refX, refY, safeMobs)
    if not (questID and mapID) then return nil end
    local markers = AL.GetMarkers(mapID, true)
    if not markers or #markers == 0 then return nil end

    refX = refX or 50
    refY = refY or 50

    local bestSafe, bestSafeScore = nil, 1e12
    local bestAny,  bestAnyScore  = nil, 1e12

    for i = 1, #markers do
        local m = markers[i]
        if m.kind == "objective" and m.questID == questID and not m.isPreFarm and m.x and m.y then
            local rawDist = math.sqrt((m.x - refX) ^ 2 + (m.y - refY) ^ 2)
            local weight = 1.0
            if m.isComboSpot then
                weight = 0.42
            elseif m.farmTier == "best" then
                weight = 0.55
            elseif m.farmTier == "good" then
                weight = 0.78
            elseif m.farmTier == "low" then
                weight = 1.45
            end
            if (m.crossQuestOverlap or 0) > 0 then
                weight = weight * 0.88
            end

            -- Base offset (+6) prevents a nearby 2-mob camp from beating a rich Best Farm Spot just down the road
            local score = (rawDist + 6.0) * weight

            if score < bestAnyScore then
                bestAnyScore = score
                bestAny = m
            end
            local isSafe = (not safeMobs) or (not m.isHighLevel)
            if isSafe and score < bestSafeScore then
                bestSafeScore = score
                bestSafe = m
            end
        end
    end

    local chosen = bestSafe or bestAny
    if not chosen then return nil end

    return {
        mapID       = mapID,
        x           = chosen.x,
        y           = chosen.y,
        name        = chosen.npcName,
        kind        = (chosen.objKind == "object") and "object" or "npc",
        minLvl      = chosen.minLvl,
        maxLvl      = chosen.maxLvl,
        farmTier    = chosen.farmTier,
        isComboSpot = chosen.isComboSpot,
        spawnCount  = chosen.spawnCount,
    }
end
