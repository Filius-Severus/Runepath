-- =============================================================================
-- Runepath // DungeonPrep (Pre-Dungeon Quest Checklist & Group Quest Share)
--   * Indexes dungeon quests (type == 81 + curated exceptions) from Runepath_Data.
--   * When a player clicks a dungeon in Services -> Dungeons, lists missing
--     quests for their faction & level with 1-click routing to pickup NPCs or
--     heading straight to the dungeon entrance.
--   * When entering a dungeon in a group with shareable quests, offers a 1-click
--     "Share quests" action with friendly Runepath shoutout (toggleable).
-- =============================================================================

local _, WF = ...

local DP = {}
WF.DungeonPrep = DP

-- Map Places.DUNGEONS keys -> AreaTable IDs in Runepath_Data (ALL 35/35 dungeons covered!)
local DUNGEON_AREA_IDS = {
    rfc   = 2437,
    wc    = 718,
    dm    = 1581,
    sfk   = 209,
    bfd   = 719,
    stk   = 717,
    gnom  = 133,
    rfk   = 1717,
    smgy  = 796,
    smlib = 796,
    smarm = 796,
    smcat = 796,
    rfd   = 722,
    ulda  = 1517,
    zf    = 978,
    mara  = 2100,
    st    = 1417,
    brd   = 1584,
    lbrs  = 1583,
    ubrs  = 1583,
    dme   = 2557,
    dmn   = 2557,
    dmw   = 2557,
    schol = 2057,
    strl  = 2017,
    stru  = 2017,
    -- WoW Forever custom dungeons (8/8 mapped!)
    hot   = 16919, -- Hall of Thanes
    rol   = 16611, -- Ruins of Lordaeron
    esw   = 16732, -- Excavation Site: Wetlands
    dal   = 16544, -- City of Dalaran
    dc    = 16550, -- The Drowned City
    kds   = 16842, -- Krol'dok Stronghold
    alcaz = 16620, -- Alcaz Prison
    bmh   = 16554, -- Blackmaw Hold
    shap  = 16985, -- Shaper's Terrace
}

-- WoW Forever custom dungeon zones where quests are tagged type == 0 instead of type == 81
local FOREVER_ALL_TYPE_AREAS = {
    [16919] = true,
    [16611] = true,
    [16732] = true,
    [16544] = true,
    [16550] = true,
    [16842] = true,
    [16620] = true,
    [16554] = true,
    [16985] = true,
}

-- Extra curated quest IDs whose Blizzard areaID/type metadata is 0, 62 (raid), or points to an outdoor zone
local EXTRA_DUNGEON_QUESTS = {
    dm    = { 166, 167, 168, 2040, 214, 373, 92753 },
    wc    = { 914, 962, 1486, 1487, 1491, 959, 6981 },
    rfc   = { 5722, 5723, 5724, 5725, 5726, 5727, 5728, 5761 },
    stk   = { 377, 378, 386, 387, 388, 391 },
    sfk   = { 1013, 1014, 1098 },
    bfd   = { 971, 1198, 1199, 1200, 1275, 6561, 6562, 6563, 6564, 6565, 6921, 6922, 78916, 78917 },
    smgy  = { 1051, 1113, 96800 },
    smlib = { 1051, 1113, 96800 },
    smarm = { 1051, 1113, 96800 },
    smcat = { 1051, 1113, 96800 },
    rfd   = { 93604, 96773, 97196 },
    ulda  = { 3375 },
    zf    = { 2768, 2769, 2770, 2846, 2865, 2936, 2991, 3042, 3520, 3527 },
    mara  = { 93404, 96776 },
    st    = { 4143 },
    brd   = { 3906, 4262, 82062, 97197 },
    dme   = { 5526, 84555, 98685 },
    dmn   = { 5526, 84555, 98685 },
    dmw   = { 5526, 84555, 98685 },
    lbrs  = { 4734, 4735, 4764, 4765, 4768, 4974, 5102, 6502, 6569, 6602, 8995, 98325 },
    ubrs  = { 4734, 4735, 4764, 4765, 4768, 4974, 5102, 6502, 6569, 6602, 8995, 98325 },
    strl  = { 5281, 5522 },
    stru  = { 5281, 5522 },
}

-- Cached index: [areaID] = { questID, ... } (built lazily once from Runepath_Data)
local areaIndex = nil
local lastSharedInInst = nil
local activePrepQueue = nil -- { entry = ..., list = { ... }, mode = ... }
local lastPrepSnapshot = nil -- last dungeon prep viewed/started (for /rp dungeonbug)
local livePrepCache, livePrepCacheAt = nil, -1e9
local readyShownForKey = nil
local pendingAccepted = {} -- [questID] = GetTime() short bridge for delayed quest log updates
local transitPortsCache = nil -- cached world coords for TRANSIT_PORTS (computed once!)
-- Reusable DP scratch tables for Held-Karp (eliminates 512 table allocations/call!)
local hkDP, hkParent, hkBitPow = {}, {}, {}

local function InvalidateLivePrep()
    livePrepCache = nil
    livePrepCacheAt = -1e9
end

local function IsChainActiveMode(mode)
    return mode == "all"
end

local function IsPendingAccepted(qid)
    local t = pendingAccepted[qid]
    if not t then return false end
    local now = GetTime and GetTime() or 0
    if (now - t) < 1.5 then return true end
    pendingAccepted[qid] = nil
    return false
end

local function ClearPrepManualTarget()
    local j = WF.Services and WF.Services.journey
    local isPrepJourney = (j and j.finalStep and j.finalStep.isDungeonPrep) and true or false
    if isPrepJourney then
        WF.Services.journey = nil
    end
    local mt = WF.Nav and WF.Nav.manualTarget
    if mt and (mt.isDungeonPrep or isPrepJourney) then
        if WF.Nav.ClearManualTarget then
            WF.Nav.ClearManualTarget(true)
        else
            WF.Nav.manualTarget = nil
        end
    end
end

-- =============================================================================
-- Optimal Pickup Order Solver (Travel-Time TSP: Player -> Stops -> Dungeon)
--   * Groups multiple quests on the same NPC/spot (< 35 yd) into one stop.
--   * Costs same-continent legs by mount/flight time + small zone-switch bias.
--   * Costs cross-continent legs via real faction-filtered boat/zeppelin hubs.
--   * Uses exact Held-Karp DP for <= 8 stops, multi-start NN + 2-opt for > 8.
-- =============================================================================
local function GetPlayerTravelPos()
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        local pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
        if pInst ~= nil and pwx and pwy then
            return { inst = pInst, wx = pwx, wy = pwy, mapID = pMap }
        end
    end
    return nil
end

local function ResolveWorldPoint(mapID, x, y)
    if not (mapID and x and y) then return nil end
    local inst, wx, wy = nil, nil, nil
    if WF.Nav and WF.Nav.MapToWorld then
        inst, wx, wy = WF.Nav.MapToWorld(mapID, x, y)
    end
    if inst ~= nil and wx and wy then
        return { inst = inst, wx = wx, wy = wy, mapID = mapID, x = x, y = y }
    end
    return { inst = nil, wx = nil, wy = nil, mapID = mapID, x = x, y = y }
end

local function EstimateLegSeconds(a, b, isLastToDungeon)
    if not (a and b) then return 600 end
    if a.inst == nil or b.inst == nil then
        if a.mapID and b.mapID and a.mapID == b.mapID then return 60 end
        return 420
    end
    local function LocalSec(p1, p2, skipZoneBias)
        local dx = (p1.wx or 0) - (p2.wx or 0)
        local dy = (p1.wy or 0) - (p2.wy or 0)
        local d = math.sqrt(dx * dx + dy * dy)
        if d < 35 then return 0 end
        -- Smooth ground/mount vs flight-master curve (intersects cleanly at 675 yd, no discontinuity!)
        local t = math.min(d / 10.0, 45 + d / 30.0)
        if not skipZoneBias and p1.mapID and p2.mapID and p1.mapID ~= p2.mapID then
            t = t + 22 -- gentle preference to finish all pickups in the current zone first
        end
        return t
    end
    if a.inst == b.inst then
        return LocalSec(a, b, isLastToDungeon)
    end
    -- Cross-continent: compute cheapest real faction boat/zeppelin pair (cached world coords!)
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local fChar = (fac == "Horde") and "H" or "A"
    if not transitPortsCache and WF.Services and WF.Services.GetTransitPorts and WF.Nav and WF.Nav.MapToWorld then
        local ports = WF.Services.GetTransitPorts()
        if type(ports) == "table" and #ports > 0 then
            local cache = {}
            for i = 1, #ports do
                local p = ports[i]
                local si, sx, sy = WF.Nav.MapToWorld(p.mapID, p.x, p.y)
                local di, dx, dy = WF.Nav.MapToWorld(p.destMapID, p.destX, p.destY)
                if si == p.fromInst and di == p.toInst and sx and sy and dx and dy then
                    cache[#cache + 1] = {
                        fromInst = p.fromInst, toInst = p.toInst, faction = p.faction,
                        waitRide = p.waitRide or 195,
                        srcMap = p.mapID, sx = sx, sy = sy,
                        dstMap = p.destMapID, dx = dx, dy = dy,
                    }
                end
            end
            transitPortsCache = cache
        end
    end
    local best = math.huge
    if transitPortsCache then
        for i = 1, #transitPortsCache do
            local p = transitPortsCache[i]
            if p.fromInst == a.inst and p.toInst == b.inst and (p.faction == "B" or p.faction == fChar) then
                local cost = LocalSec(a, { wx = p.sx, wy = p.sy, mapID = p.srcMap }, true)
                    + p.waitRide
                    + LocalSec({ wx = p.dx, wy = p.dy, mapID = p.dstMap }, b, true)
                if cost < best then best = cost end
            end
        end
    end
    return (best < math.huge) and best or 780
end

-- Build list of candidate pickup items from prep.list (deduping shared direct/chain questIDs!)
local function CollectCandidateTargets(prep, includeChains)
    local items = {}
    local seenQ = {}
    if not (prep and prep.list) then return items end
    -- Pass 0: ready-to-turn-in outdoor pre-quests / breadcrumbs (e.g. Tran'rek in Gadgetzan unlocking Scarab Shells!)
    for i = 1, #prep.list do
        local row = prep.list[i]
        if row.status == "ready" and (not row.isFinal) and row.turnIn and row.questID and not seenQ[row.questID] then
            seenQ[row.questID] = true
            items[#items + 1] = {
                row      = row,
                questID  = row.questID,
                title    = row.title,
                pickup   = row.turnIn,
                isChain  = false,
                isTurnIn = true,
                pos      = ResolveWorldPoint(row.turnIn.mapID, row.turnIn.x, row.turnIn.y),
            }
        elseif includeChains and row.status == "chain" and row.chain and row.chain.inLog and row.chain.turnIn and row.chain.questID and not seenQ[row.chain.questID] then
            local cq = row.chain.questID
            local chDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(cq)
            if not chDone then
                seenQ[cq] = true
                items[#items + 1] = {
                    row         = row,
                    questID     = cq,
                    parentTitle = row.title,
                    title       = row.chain.title or row.title,
                    pickup      = row.chain.turnIn,
                    chainSteps  = row.chain.steps or 1,
                    isChain     = true,
                    isTurnIn    = true,
                    pos         = ResolveWorldPoint(row.chain.turnIn.mapID, row.chain.turnIn.x, row.chain.turnIn.y),
                }
            end
        end
    end
    -- Pass 1: direct available dungeon quests first (so a direct quest is never duplicated as a chain starter!)
    for i = 1, #prep.list do
        local row = prep.list[i]
        if row.status == "available" and row.pickup and row.questID and not seenQ[row.questID] then
            local isOn = IsPendingAccepted(row.questID) or (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(row.questID))
            local isDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(row.questID)
            if not isOn and not isDone then
                seenQ[row.questID] = true
                items[#items + 1] = {
                    row     = row,
                    questID = row.questID,
                    title   = row.title,
                    pickup  = row.pickup,
                    isChain = false,
                    pos     = ResolveWorldPoint(row.pickup.mapID, row.pickup.x, row.pickup.y),
                }
            end
        end
    end
    -- Pass 2: chain starter quests (skipped if already emitted as a direct quest or another row's chain starter)
    if includeChains then
        for i = 1, #prep.list do
            local row = prep.list[i]
            if row.status == "chain" and row.chain and row.chain.pickup and not row.chain.inLog then
                local isOn = IsPendingAccepted(row.questID) or (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(row.questID))
                local isDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(row.questID)
                local cq = row.chain.questID
                if not isOn and not isDone and cq and not seenQ[cq] then
                    local chOn = IsPendingAccepted(cq) or (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(cq))
                    local chDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(cq)
                    if not chOn and not chDone then
                        seenQ[cq] = true
                        items[#items + 1] = {
                            row         = row,
                            questID     = cq,
                            parentTitle = row.title,
                            title       = row.chain.title or row.title,
                            pickup      = row.chain.pickup,
                            chainSteps  = row.chain.steps or 1,
                            isChain     = true,
                            pos         = ResolveWorldPoint(row.chain.pickup.mapID, row.chain.pickup.x, row.chain.pickup.y),
                        }
                    end
                end
            end
        end
    end
    return items
end

-- Group candidates that share the same NPC or sit within 35 yd into a single stop
local function GroupIntoStops(items)
    local stops = {}
    for i = 1, #items do
        local it = items[i]
        local merged = nil
        for s = 1, #stops do
            local st = stops[s]
            if st.npcId and it.pickup.npcId and st.npcId == it.pickup.npcId and st.mapID == it.pickup.mapID then
                merged = st
                break
            elseif st.pos and it.pos and st.pos.inst ~= nil and st.pos.inst == it.pos.inst then
                local dx = st.pos.wx - it.pos.wx
                local dy = st.pos.wy - it.pos.wy
                if (dx * dx + dy * dy) <= (35 * 35) then
                    merged = st
                    break
                end
            end
        end
        if merged then
            merged.items[#merged.items + 1] = it
        else
            stops[#stops + 1] = {
                npcId = it.pickup.npcId,
                mapID = it.pickup.mapID,
                pos   = it.pos,
                items = { it },
            }
        end
    end
    return stops
end

-- Solve shortest open path: startPos -> visit all stops -> endPos (optional dungeon entrance)
local function SolveStopOrder(stops, startPos, endPos)
    local n = #stops
    if n == 0 then return {}, 0 end
    if n == 1 then
        local t = startPos and EstimateLegSeconds(startPos, stops[1].pos, false) or 0
        if endPos then t = t + EstimateLegSeconds(stops[1].pos, endPos, true) end
        return { 1 }, t
    end

    local startCost = {}
    local rawStartCost = {}
    local endCost = {}
    local dist = {}
    for i = 1, n do
        local sc = startPos and EstimateLegSeconds(startPos, stops[i].pos, false) or 0
        rawStartCost[i] = sc
        startCost[i] = sc
        -- Never tell the player to leave behind an NPC standing right next to them (<= 250 yd on same map)
        if startPos and stops[i].pos and startPos.inst ~= nil and startPos.inst == stops[i].pos.inst
            and startPos.mapID and startPos.mapID == stops[i].pos.mapID then
            local dx = (startPos.wx or 0) - (stops[i].pos.wx or 0)
            local dy = (startPos.wy or 0) - (stops[i].pos.wy or 0)
            if (dx * dx + dy * dy) <= (250 * 250) then
                startCost[i] = sc - 120
            end
        end
        endCost[i]   = endPos and EstimateLegSeconds(stops[i].pos, endPos, true) or 0
        dist[i] = {}
        for j = 1, n do
            dist[i][j] = (i == j) and 0 or EstimateLegSeconds(stops[i].pos, stops[j].pos, false)
        end
    end

    local function RealPathCost(ord)
        if not ord or #ord == 0 then return 0 end
        local c = rawStartCost[ord[1]] + endCost[ord[#ord]]
        for i = 1, #ord - 1 do
            c = c + dist[ord[i]][ord[i + 1]]
        end
        return c
    end

    if n <= 8 then
        -- Exact Held-Karp DP reusing module scratch tables (zero GC churn, < 0.05 ms for n=8!)
        local totalMasks = 2 ^ n
        for i = 1, n do hkBitPow[i] = 2 ^ (i - 1) end
        local INF = 1e18
        for m = 0, totalMasks - 1 do
            local dRow = hkDP[m]
            if not dRow then dRow = {}; hkDP[m] = dRow else for k = 1, n do dRow[k] = nil end end
            local pRow = hkParent[m]
            if not pRow then pRow = {}; hkParent[m] = pRow else for k = 1, n do pRow[k] = nil end end
        end
        for i = 1, n do
            hkDP[hkBitPow[i]][i] = startCost[i]
        end
        for m = 1, totalMasks - 1 do
            local row = hkDP[m]
            for last = 1, n do
                local cur = row[last]
                if cur then
                    for nxt = 1, n do
                        local nb = hkBitPow[nxt]
                        if math.floor(m / nb) % 2 == 0 then
                            local nm = m + nb
                            local cand = cur + dist[last][nxt]
                            local prevBest = hkDP[nm][nxt]
                            if not prevBest or cand < prevBest then
                                hkDP[nm][nxt] = cand
                                hkParent[nm][nxt] = last
                            end
                        end
                    end
                end
            end
        end
        local full = totalMasks - 1
        local bestLast, bestCost = 1, INF
        for i = 1, n do
            local c = hkDP[full][i] and (hkDP[full][i] + endCost[i])
            if c and c < bestCost then
                bestCost, bestLast = c, i
            end
        end
        local order = {}
        local curM, curI = full, bestLast
        while curI do
            order[#order + 1] = curI
            local prevI = hkParent[curM][curI]
            curM = curM - hkBitPow[curI]
            curI = prevI
        end
        -- Reverse into forward traversal order
        local fwd = {}
        for i = #order, 1, -1 do fwd[#fwd + 1] = order[i] end
        return fwd, RealPathCost(fwd)
    end

    -- Multi-start Nearest-Neighbor + capped 2-opt for larger sets (n > 8)
    local function PathCost(ord)
        local c = startCost[ord[1]] + endCost[ord[#ord]]
        for i = 1, #ord - 1 do
            c = c + dist[ord[i]][ord[i + 1]]
        end
        return c
    end
    local bestOrd, bestCost = nil, 1e18
    local maxStarts = math.min(n, 8)
    for first = 1, maxStarts do
        local used = { [first] = true }
        local ord = { first }
        for _ = 2, n do
            local last = ord[#ord]
            local nxt, nxtD = nil, 1e18
            for j = 1, n do
                if not used[j] and dist[last][j] < nxtD then
                    nxtD, nxt = dist[last][j], j
                end
            end
            if not nxt then break end
            used[nxt] = true
            ord[#ord + 1] = nxt
        end
        -- 2-opt local polish with pass cap to guarantee bounded frame time
        local curC = PathCost(ord)
        local passes = 0
        local improved = true
        while improved and passes < 8 do
            passes = passes + 1
            improved = false
            for i = 1, #ord - 1 do
                for j = i + 1, #ord do
                    local a, b = i, j
                    while a < b do ord[a], ord[b] = ord[b], ord[a]; a = a + 1; b = b - 1 end
                    local c = PathCost(ord)
                    if c + 0.5 < curC then
                        curC = c
                        improved = true
                    else
                        a, b = i, j
                        while a < b do ord[a], ord[b] = ord[b], ord[a]; a = a + 1; b = b - 1 end
                    end
                end
            end
        end
        if curC < bestCost then bestCost, bestOrd = curC, ord end
    end
    return bestOrd or {}, RealPathCost(bestOrd)
end

-- Compute the full optimized pickup plan from the player's current location.
-- Returns { items = { ... }, stops = { ... }, totalSec = N, estMinutes = N, questCount = N, chainCount = N, includeChains = bool }
function DP.ComputeOptimalOrder(prep, includeChains)
    local inc = (includeChains == true)
    local candidates = CollectCandidateTargets(prep, inc)
    if #candidates == 0 then
        return {
            items = {}, stops = {}, totalSec = 0, estMinutes = 0,
            questCount = 0, chainCount = 0, includeChains = inc,
        }
    end
    local stops = GroupIntoStops(candidates)
    local startPos = GetPlayerTravelPos()
    local endPos = nil
    if prep and prep.entry and prep.entry.mapID and prep.entry.x and prep.entry.y then
        endPos = ResolveWorldPoint(prep.entry.mapID, prep.entry.x, prep.entry.y)
    end
    local idxOrder, totalSec = SolveStopOrder(stops, startPos, endPos)
    local orderedStops = {}
    local orderedItems = {}
    local chainCount = 0
    for i = 1, #idxOrder do
        local st = stops[idxOrder[i]]
        orderedStops[#orderedStops + 1] = st
        for j = 1, #st.items do
            local it = st.items[j]
            orderedItems[#orderedItems + 1] = it
            if it.isChain then chainCount = chainCount + 1 end
        end
    end
    local estMin = math.max(1, math.floor((totalSec / 60) + 0.5))
    return {
        items         = orderedItems,
        stops         = orderedStops,
        totalSec      = totalSec,
        estMinutes    = estMin,
        questCount    = #orderedItems,
        chainCount    = chainCount,
        includeChains = inc,
    }
end

local function SavePersistentPrep(entry, mode, ch, extra)
    if not (WF.char and entry and entry.key) then return end
    local wasAuto = (WF.Places and WF.Places.autoPaused == true)
    local prev = WF.char.activeDungeonPrep
    -- Preserve autoPaused across dungeon switches AND /reload!
    if prev and prev.autoPaused then wasAuto = true end
    local sameKey = (prev and prev.key == entry.key)
    local readyShownVal
    if extra and extra.readyShown ~= nil then
        readyShownVal = extra.readyShown and true or nil
    else
        readyShownVal = (sameKey and prev.readyShown) or nil
    end
    WF.char.activeDungeonPrep = {
        key               = entry.key,
        en                = entry.en,
        es                = entry.es,
        mapID             = entry.mapID,
        x                 = entry.x,
        y                 = entry.y,
        mode              = mode or "quests",
        chainQ            = ch and ch.questID or nil,
        chainTitle        = ch and ch.title or nil,
        autoPaused        = wasAuto,
        headingToEntrance = (extra and extra.headingToEntrance ~= nil) and (extra.headingToEntrance and true or nil) or nil,
        readyShown        = readyShownVal,
    }
    InvalidateLivePrep()
end

function DP.IsRoutingPrep()
    if WF.db and WF.db.companionEnabled == false then return false end
    local cfg = WF.char and WF.char.activeDungeonPrep
    if not cfg or cfg.headingToEntrance then return false end
    if activePrepQueue ~= nil then return true end
    if cfg.mode == "chain" and cfg.chainQ then
        local on = WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(cfg.chainQ)
        local done = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(cfg.chainQ)
        return (not on) and (not done)
    end
    return (cfg.mode == "quests" or cfg.mode == "all") and not cfg.readyShown
end

-- Clear active DungeonPrep when user explicitly routes to a DIFFERENT place (e.g. capital/ally/other dungeon)
function DP.ClearForNewPlace(newKey)
    local cfg = WF.char and WF.char.activeDungeonPrep
    if not cfg then
        activePrepQueue = nil
        return
    end
    if newKey and cfg.key == newKey then return end
    activePrepQueue = nil
    readyShownForKey = nil
    if WF.char then WF.char.activeDungeonPrep = nil end
    InvalidateLivePrep()
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Hide then
        WF.DungeonPrepTracker.Hide(_G.RunepathGuideFrame)
    end
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then
        WF.ZoneDungeonPill.Refresh()
    end
end

-- Route to dungeon entrance cleanly without redirecting back to missing pickups on portals/reloads
function DP.BeginEntranceTravel(entry)
    if not entry then return end
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    local cfg = WF.char and WF.char.activeDungeonPrep
    activePrepQueue = nil
    readyShownForKey = entry.key
    if cfg and cfg.key == entry.key then
        SavePersistentPrep(entry, cfg.mode, nil, { headingToEntrance = true, readyShown = true })
    else
        DP.ClearForNewPlace(entry.key)
    end
    if WF.Places and WF.Places.GoToPlace then
        WF.Places.GoToPlace(entry, true)
    end
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
        WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
    end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then
        WF.ZoneDungeonPill.Hide()
    end
end

function DP.HasActivePrep()
    return (WF.char and type(WF.char.activeDungeonPrep) == "table" and WF.char.activeDungeonPrep.key ~= nil) and true or false
end

function DP.GetActivePrepConfig()
    return WF.char and WF.char.activeDungeonPrep or nil
end

-- Returns live-recomputed prep table for the persisted active dungeon (0.35s cache for zero idle CPU)
function DP.GetLivePrep(force)
    local cfg = DP.GetActivePrepConfig()
    if not cfg then return nil end
    local now = GetTime and GetTime() or 0
    if (not force) and livePrepCache and livePrepCache.entry and livePrepCache.entry.key == cfg.key and (now - livePrepCacheAt) < 0.35 then
        return livePrepCache
    end
    local entry = { key = cfg.key, en = cfg.en, es = cfg.es, mapID = cfg.mapID, x = cfg.x, y = cfg.y }
    local prep = DP.GetQuestsForDungeon(entry, true)
    livePrepCache = prep
    livePrepCacheAt = now
    return prep
end

-- ONLY explicit exit from persistent dungeon preparation (called by "Stop tracking" or Ready -> "Continue Guide")
function DP.StopTracking(silent)
    local cfg = WF.char and WF.char.activeDungeonPrep
    local wasAuto = (cfg and cfg.autoPaused == true) or (WF.Places and WF.Places.autoPaused == true)
    if WF.char then WF.char.activeDungeonPrep = nil end
    activePrepQueue = nil
    readyShownForKey = nil
    InvalidateLivePrep()
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Hide then
        WF.DungeonPrepTracker.Hide(_G.RunepathGuideFrame)
    end
    if WF.CompanionPopup and WF.CompanionPopup.HideIfSticky then
        WF.CompanionPopup.HideIfSticky("ready:")
    end
    if WF.Places and WF.Places.ClearState then WF.Places.ClearState() end
    if wasAuto and WF.db then WF.db.routePaused = false end
    if WF.Services then
        WF.Services.journey = nil
        if WF.Services.ResetDismissed then WF.Services.ResetDismissed() end
    end
    if WF.Nav then
        if WF.Nav.ClearManualTarget then
            WF.Nav.ClearManualTarget(true)
        else
            WF.Nav.manualTarget = nil
            if WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
        end
    end
    if not (WF.db and WF.db.routePaused) and WF.Services and WF.Services.AutoRouteIfFar then
        local st = (WF.Services.GetRoutableTargetStep and WF.Services.GetRoutableTargetStep())
            or (WF.Router and WF.Router.steps and WF.Router.steps[1])
        if st then WF.Services.AutoRouteIfFar(st) end
    end
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
    if WF.WorldMapTrail and WF.WorldMapTrail.Draw then WF.WorldMapTrail.Draw() end
    if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
    if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
    if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Refresh then WF.ZoneDungeonPill.Refresh() end
    if wasAuto and WF.OrchestratorPopup and WF.OrchestratorPopup.ShowIfPending then
        WF.OrchestratorPopup.ShowIfPending()
    end
    if not silent then
        WF.Print(WF.L("Stopped tracking dungeon quests — returned to your guide.",
                      "Dejaste de preparar la mazmorra — de vuelta a tu guía."))
    end
end

local function BuildAreaIndex()
    if areaIndex then return areaIndex end
    areaIndex = {}
    if not (WF.Data and WF.Data.GetQuest) then return areaIndex end
    local wanted = {}
    for _, aid in pairs(DUNGEON_AREA_IDS) do
        wanted[aid] = true
        areaIndex[aid] = areaIndex[aid] or {}
    end
    local idsFn = WF.Data.GetAllQuestIDs
    if idsFn then
        local allIds = idsFn()
        if type(allIds) == "table" then
            for i = 1, #allIds do
                local q = WF.Data.GetQuest(allIds[i])
                if q and q.zone and wanted[q.zone] and not q.unobtainable then
                    if q.type == 81 or (FOREVER_ALL_TYPE_AREAS[q.zone] and not q.isBreadcrumb) then
                        local bucket = areaIndex[q.zone]
                        bucket[#bucket + 1] = allIds[i]
                    end
                end
            end
        end
    end
    return areaIndex
end

-- O(1) lazy cache of ALL dungeon quests + their prerequisite chain steps across every dungeon,
-- so off-guide cleanup never accidentally abandons a player's dungeon prep work.
local protectedDungeonQuests = nil

local function BuildProtectedDungeonSet()
    if protectedDungeonQuests then return protectedDungeonQuests end
    if not (WF.Data and WF.Data.GetQuest) then return nil end
    local set = {}
    local idx = BuildAreaIndex()
    local function MarkWithPrereqs(qid, depth)
        if type(qid) == "table" then
            if depth > 12 then return end
            if type(qid.quest) == "number" then
                MarkWithPrereqs(qid.quest, depth + 1)
            end
            for j = 1, #qid do MarkWithPrereqs(qid[j], depth + 1) end
            return
        end
        if type(qid) ~= "number" or set[qid] or depth > 12 then return end
        set[qid] = true
        local q = WF.Data.GetQuest(qid)
        if q and type(q.prereqs) == "table" then
            for i = 1, #q.prereqs do
                MarkWithPrereqs(q.prereqs[i], depth + 1)
            end
        end
    end
    for _, bucket in pairs(idx) do
        for i = 1, #bucket do
            MarkWithPrereqs(bucket[i], 0)
        end
    end
    for _, extras in pairs(EXTRA_DUNGEON_QUESTS) do
        for i = 1, #extras do
            MarkWithPrereqs(extras[i], 0)
        end
    end
    protectedDungeonQuests = set
    return set
end

function DP.IsProtectedDungeonQuest(qId)
    if not qId then return false end
    local set = BuildProtectedDungeonSet()
    if set and set[qId] then return true end
    local q = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(qId)
    if q and q.type == 81 then return true end
    -- Also protect any quest currently tied to the active dungeon prep session
    local cfg = DP.GetActivePrepConfig and DP.GetActivePrepConfig()
    if cfg and cfg.mode == "chain" and cfg.chainQ == qId then return true end
    return false
end

local function IsQuestAllowedForPlayer(q)
    if not q or q.unobtainable then return false end
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local isHorde = (fac == "Horde")
    if q.side == 1 and isHorde then return false end
    if q.side == 2 and not isHorde then return false end
    local pLvl = (UnitLevel and UnitLevel("player")) or 1
    local minL = tonumber(q.minLevel) or 0
    if minL > 0 and pLvl < minL then return false end
    if WF.HasBit then
        if UnitRace then
            local _, _, raceID = UnitRace("player")
            if raceID and not WF.HasBit(q.races, raceID) then return false end
        end
        if UnitClass then
            local _, _, classID = UnitClass("player")
            local qClasses = (q.classes and q.classes ~= 0) and q.classes
                or (WF.RunepathFixes and WF.RunepathFixes.questClasses and WF.RunepathFixes.questClasses[q.id])
                or 0
            if classID and not WF.HasBit(qClasses, classID) then return false end
        end
    end
    return true
end

local function FindNpcListLocation(npcList)
    if not (type(npcList) == "table" and WF.Data) then return nil end
    local fac = (UnitFactionGroup and UnitFactionGroup("player")) or "Alliance"
    local fChar = (fac == "Horde") and "H" or "A"
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end
    local bestFac, bestFacD = nil, math.huge
    local bestAny, bestAnyD = nil, math.huge
    for i = 1, #npcList do
        local st = npcList[i]
        if st and st.kind == "npc" and st.id then
            local npc = WF.Data.GetNPC and WF.Data.GetNPC(st.id)
            local fTo = npc and npc.friendTo
            local hasFac = (type(fTo) == "string" and fTo ~= "")
            local facOk = (not hasFac) or (fTo:find(fChar, 1, true) ~= nil)
            local spMap = facOk and npc and npc.spawns
            if type(spMap) == "table" then
                for mapID, coords in pairs(spMap) do
                    if type(coords) == "table" and coords[1] and coords[2] then
                        local d = 1e18
                        if pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld then
                            local si, sx, sy = WF.Nav.MapToWorld(mapID, coords[1], coords[2])
                            if si == pInst and sx and sy then
                                d = (sx - pwx) ^ 2 + (sy - pwy) ^ 2
                            end
                        end
                        local cand = {
                            npcId   = st.id,
                            npcName = (npc and npc.name) or ("NPC #" .. tostring(st.id)),
                            mapID   = mapID,
                            x       = coords[1],
                            y       = coords[2],
                        }
                        if hasFac then
                            if d < bestFacD or not bestFac then bestFacD, bestFac = d, cand end
                        else
                            if d < bestAnyD or not bestAny then bestAnyD, bestAny = d, cand end
                        end
                    end
                end
            end
        end
    end
    return bestFac or bestAny
end

local function FindPickupLocation(q)
    return q and FindNpcListLocation(q.start) or nil
end

local function FindTurnInLocation(q)
    return q and FindNpcListLocation(q.finish) or nil
end

-- Resolve the nearest unfinished objective coordinate for an in-log outdoor chain quest
-- (reuses RunepathFixes.questPoints, WF.Engine.ResolveObjectivePoint, and raw object/npc/item spawns).
local function AreAllLiveObjectivesDone(qid)
    if not (qid and WF.Data and WF.Data.GetLiveObjectives) then return false end
    local liveObjs = WF.Data.GetLiveObjectives(qid)
    if type(liveObjs) ~= "table" or #liveObjs == 0 then return false end
    for i = 1, #liveObjs do
        local o = liveObjs[i]
        if not (o and o.finished) then return false end
    end
    return true
end

local function CheckObjectiveEntity(ent, q, isObject, pInst, pwx, pwy, state)
    if not (ent and type(ent.spawns) == "table") then return end
    for mapID, coords in pairs(ent.spawns) do
        if type(coords) == "table" and coords[1] and coords[2] and not (WF.Data.EXCLUDED_MAPS and WF.Data.EXCLUDED_MAPS[mapID]) then
            local d = 1e18
            local sameInst = false
            if pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld then
                local si, sx, sy = WF.Nav.MapToWorld(mapID, coords[1], coords[2])
                if si == pInst and sx and sy then
                    sameInst = true
                    d = (sx - pwx) ^ 2 + (sy - pwy) ^ 2
                end
            end
            local cand = {
                mapID    = mapID,
                x        = coords[1],
                y        = coords[2],
                name     = ent.name or q.title,
                kind     = "objective",
                isObject = isObject and true or nil,
            }
            if sameInst then
                if d < state.bestSameD then state.bestSameD, state.bestSame = d, cand end
            else
                if d < state.bestAnyD or not state.bestAny then state.bestAnyD, state.bestAny = d, cand end
            end
        end
    end
end

local function FindChainObjectiveLocation(q)
    if not (q and q.id and WF.Data) then return nil end
    local qid = q.id
    local qPt = WF.RunepathFixes and WF.RunepathFixes.questPoints and WF.RunepathFixes.questPoints[qid]
    if qPt and qPt.mapID and qPt.x and qPt.y then
        return { mapID = qPt.mapID, x = qPt.x, y = qPt.y, name = qPt.name or q.title, kind = "objective", isObject = true }
    end
    local pInst, pwx, pwy, pMap = nil, nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
    end
    local pLvl = (UnitLevel and UnitLevel("player")) or 40
    local safeMobs = (WF.db and WF.db.safeMobs ~= false) and true or false
    local mode = (WF.db and WF.db.mode) or "normal"
    -- 1. Ask Runepath's own ResolveObjectivePoint on the player's map or the quest's objective map
    if WF.Engine and WF.Engine.ResolveObjectivePoint then
        local hintMap = pMap
        if WF.Engine.GetObjectiveOtherMap and pMap then
            local localPt = WF.Engine.ResolveObjectivePoint(qid, pMap, pLvl, mode, safeMobs)
            if localPt and localPt.mapID and localPt.x and localPt.y then
                return { mapID = localPt.mapID, x = localPt.x, y = localPt.y, name = localPt.name or q.title, kind = "objective", isObject = (localPt.objKind == "object") or nil }
            end
            hintMap = WF.Engine.GetObjectiveOtherMap(qid, pMap) or pMap
        end
        if hintMap then
            local pt = WF.Engine.ResolveObjectivePoint(qid, hintMap, pLvl, mode, safeMobs)
            if pt and pt.mapID and pt.x and pt.y then
                return { mapID = pt.mapID, x = pt.x, y = pt.y, name = pt.name or q.title, kind = "objective", isObject = (pt.objKind == "object") or nil }
            end
        end
    end
    -- 2. Direct spawn fallback over unfinished objectives (handles multi-object quests like Witherbark Cages 2988)
    if type(q.objectives) ~= "table" or #q.objectives == 0 then return nil end
    local liveObjs = WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(qid) or nil
    local state = { bestSame = nil, bestSameD = math.huge, bestAny = nil, bestAnyD = math.huge }
    for idx, obj in ipairs(q.objectives) do
        local isFin = liveObjs and liveObjs[idx] and liveObjs[idx].finished
        if not isFin and obj and obj.target then
            if obj.kind == "object" and WF.Data.GetObject then
                CheckObjectiveEntity(WF.Data.GetObject(obj.target), q, true, pInst, pwx, pwy, state)
            elseif (obj.kind == "kill" or obj.kind == "talk" or obj.kind == "npc") and WF.Data.GetNPC then
                CheckObjectiveEntity(WF.Data.GetNPC(obj.target), q, false, pInst, pwx, pwy, state)
            elseif obj.kind == "item" and WF.Data.GetItem then
                local it = WF.Data.GetItem(obj.target)
                if it and type(it.sources) == "table" then
                    for s = 1, math.min(6, #it.sources) do
                        local src = it.sources[s]
                        if src and src.kind == "npc" and WF.Data.GetNPC then
                            CheckObjectiveEntity(WF.Data.GetNPC(src.id), q, false, pInst, pwx, pwy, state)
                        elseif src and src.kind == "object" and WF.Data.GetObject then
                            CheckObjectiveEntity(WF.Data.GetObject(src.id), q, true, pInst, pwx, pwy, state)
                        end
                    end
                end
            end
        end
    end
    return state.bestSame or state.bestAny
end

-- In full "+CHAINS" mode ("all"), once all direct pickups and chain starts are collected,
-- keep guiding the player through the nearest in-log chain quest's objective or turn-in
-- until the final dungeon quests are genuinely unlocked!
local function PickNextInLogChainStep(prep)
    if not (prep and prep.chainInLogList and #prep.chainInLogList > 0 and WF.Data and WF.Data.GetQuest) then
        return nil
    end
    local pInst, pwx, pwy = nil, nil, nil
    if WF.Nav and WF.Nav.GetPlayerWorldPos then
        pInst, pwx, pwy = WF.Nav.GetPlayerWorldPos()
    end
    local bestSame, bestSameD = nil, math.huge
    local bestAny, bestAnyD = nil, math.huge
    for i = 1, #prep.chainInLogList do
        local ch = prep.chainInLogList[i]
        local cq = ch and ch.questID
        local q = cq and WF.Data.GetQuest(cq) or nil
        if q and WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(cq) then
            local isReadyQ = (WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(cq))
                or AreAllLiveObjectivesDone(cq)
            local kind = isReadyQ and "turnin" or "objective"
            local tgt = isReadyQ and FindTurnInLocation(q) or FindChainObjectiveLocation(q)
            if tgt and tgt.mapID and tgt.x and tgt.y then
                local sameInst, d = false, 1e18
                if pInst and pwx and pwy and WF.Nav and WF.Nav.MapToWorld then
                    local si, sx, sy = WF.Nav.MapToWorld(tgt.mapID, tgt.x, tgt.y)
                    if si == pInst and sx and sy then
                        sameInst = true
                        d = (sx - pwx) ^ 2 + (sy - pwy) ^ 2
                    end
                end
                local cand = {
                    questID = cq,
                    title   = q.title or ch.title,
                    parent  = ch.parent,
                    kind    = kind,
                    target  = tgt,
                    isChain = true,
                }
                if sameInst then
                    if d < bestSameD then bestSameD, bestSame = d, cand end
                else
                    if d < bestAnyD or not bestAny then bestAnyD, bestAny = d, cand end
                end
            end
        end
    end
    return bestSame or bestAny
end

-- Walk back through q.prereqs to find the first pending step the player can pick up right now.
-- Returns { questID, title, pickup, steps } or nil (never loops on cyclic prereqs).
local function FindChainEntry(q)
    if not (q and type(q.prereqs) == "table" and #q.prereqs > 0 and WF.Data and WF.Data.GetQuest) then
        return nil
    end
    local seen = { [q.id] = true }
    local cur = q
    local steps = 0
    local bestEntry = nil
    while type(cur.prereqs) == "table" and #cur.prereqs > 0 and steps < 12 do
        local nextId = nil
        for _, pr in ipairs(cur.prereqs) do
            local pid = pr and pr.quest
            if pid and pid > 0 and not seen[pid] then
                local isDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(pid)
                if not isDone then
                    nextId = pid
                    break
                end
            end
        end
        if not nextId then break end
        seen[nextId] = true
        local pq = WF.Data.GetQuest(nextId)
        if not pq or not IsQuestAllowedForPlayer(pq) then break end
        steps = steps + 1
        local isOn = WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(nextId)
        if isOn then
            local isReadyP = WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(nextId)
            local ti = isReadyP and FindTurnInLocation(pq) or nil
            bestEntry = { questID = nextId, title = pq.title, steps = steps, inLog = true, turnIn = ti }
            break
        end
        local pk = FindPickupLocation(pq)
        if pk then
            bestEntry = { questID = nextId, title = pq.title, pickup = pk, steps = steps }
        end
        cur = pq
    end
    return bestEntry
end

-- Returns { entry = entry, list = { ... }, missing = N, active = N, done = N, chains = N } or nil
function DP.GetQuestsForDungeon(entry, noSnapshot)
    if not (entry and entry.key and WF.Data and WF.Data.GetQuest) then return nil end
    local aid = DUNGEON_AREA_IDS[entry.key]
    local extras = EXTRA_DUNGEON_QUESTS[entry.key]
    if not aid and not extras then return nil end

    local seen = {}
    local rawIds = {}
    local function AddID(qid)
        if qid and not seen[qid] then
            seen[qid] = true
            rawIds[#rawIds + 1] = qid
        end
    end
    if aid then
        local idx = BuildAreaIndex()
        for _, qid in ipairs(idx[aid] or {}) do AddID(qid) end
    end
    if extras then
        for _, qid in ipairs(extras) do AddID(qid) end
    end
    if #rawIds == 0 then return nil end

    local list = {}
    local missing, active, done, chains = 0, 0, 0, 0
    local finalHave, finalTotal, starterInLog = 0, 0, 0
    local chainInLogList, seenChainInLog = {}, {}
    for i = 1, #rawIds do
        local qid = rawIds[i]
        local q = WF.Data.GetQuest(qid)
        if q and q.title and IsQuestAllowedForPlayer(q) then
            -- Real inside-dungeon quest vs breadcrumb/outdoor pre-quest (still included in the optimal route!)
            local isFinal = (not q.isBreadcrumb) and (aid == nil or q.zone == aid)
            local isDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(qid)
            local isOn = WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(qid)
            local isReady = isOn and WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(qid)
            local status
            if isDone then
                status = "done"
                done = done + 1
            elseif isReady then
                status = "ready"
                active = active + 1
            elseif isOn then
                status = "active"
                active = active + 1
            else
                local prereqOk = true
                if WF.Engine and WF.Engine.ArePrereqsMet and type(q.prereqs) == "table" and #q.prereqs > 0 then
                    local okP, met = pcall(WF.Engine.ArePrereqsMet, q.prereqs)
                    if okP and met == false then prereqOk = false end
                end
                if prereqOk then
                    local pickup = FindPickupLocation(q)
                    if pickup then
                        status = "available"
                        missing = missing + 1
                        list[#list + 1] = {
                            questID = qid,
                            title   = q.title,
                            level   = q.level or q.minLevel,
                            status  = status,
                            pickup  = pickup,
                            isFinal = isFinal,
                        }
                    end
                else
                    local chain = FindChainEntry(q)
                    if chain then
                        status = "chain"
                        chains = chains + 1
                        if chain.inLog and chain.questID and not seenChainInLog[chain.questID] then
                            seenChainInLog[chain.questID] = true
                            chainInLogList[#chainInLogList + 1] = {
                                questID = chain.questID,
                                title   = chain.title or q.title,
                                parent  = q.title,
                            }
                        end
                        list[#list + 1] = {
                            questID = qid,
                            title   = q.title,
                            level   = q.level or q.minLevel,
                            status  = status,
                            chain   = chain,
                            isFinal = isFinal,
                        }
                    end
                end
            end
            if status then
                if isFinal then
                    finalTotal = finalTotal + 1
                    if status == "active" or status == "ready" or status == "done" then
                        finalHave = finalHave + 1
                    end
                elseif status == "active" or status == "ready" then
                    starterInLog = starterInLog + 1
                end
            end
            if status and status ~= "available" and status ~= "chain" then
                list[#list + 1] = {
                    questID = qid,
                    title   = q.title,
                    level   = q.level or q.minLevel,
                    status  = status,
                    isFinal = isFinal,
                    turnIn  = (status == "ready" and not isFinal) and FindTurnInLocation(q) or nil,
                }
            end
        end
    end

    table.sort(list, function(a, b)
        local rank = { available = 1, active = 2, ready = 3, chain = 4, done = 5 }
        local ra, rb = rank[a.status] or 9, rank[b.status] or 9
        if ra ~= rb then return ra < rb end
        return (a.level or 0) < (b.level or 0)
    end)

    local result = {
        entry          = entry,
        list           = list,
        missing        = missing,
        active         = active,
        done           = done,
        chains         = chains,
        finalHave      = finalHave,
        finalTotal     = finalTotal,
        starterInLog   = starterInLog,
        chainsInLog    = #chainInLogList,
        chainInLogList = chainInLogList,
    }
    if not noSnapshot then
        lastPrepSnapshot = result
    end
    return result
end

-- Diagnostic snapshot for /rp dungeonbug (SavedVariables -> RunepathDB._dungeonReports)
function DP.GetDebugSnapshot()
    local src = activePrepQueue or lastPrepSnapshot
    local rows = {}
    if src and src.list then
        for i = 1, #src.list do
            local r = src.list[i]
            local row = {
                id        = r.questID,
                title     = r.title,
                level     = r.level,
                status    = r.status,
                onQuest   = (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(r.questID)) and true or false,
                completed = (WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(r.questID)) and true or false,
                ready     = (WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(r.questID)) and true or false,
            }
            if r.pickup then
                row.npcId = r.pickup.npcId
                row.npcName = r.pickup.npcName
                row.mapID = r.pickup.mapID
                row.x = r.pickup.x
                row.y = r.pickup.y
            end
            if r.chain then
                row.chainQ = r.chain.questID
                row.chainTitle = r.chain.title
                row.chainSteps = r.chain.steps
                row.chainInLog = r.chain.inLog and true or false
                if r.chain.pickup then
                    row.chainNpcId = r.chain.pickup.npcId
                    row.chainNpcName = r.chain.pickup.npcName
                    row.chainMapID = r.chain.pickup.mapID
                    row.chainX = r.chain.pickup.x
                    row.chainY = r.chain.pickup.y
                end
            end
            rows[#rows + 1] = row
        end
    end
    return {
        queueActive = (activePrepQueue ~= nil),
        dungeonKey  = src and src.entry and src.entry.key or nil,
        dungeonName = src and src.entry and src.entry.en or nil,
        missing     = src and src.missing or 0,
        active      = src and src.active or 0,
        done        = src and src.done or 0,
        chains      = src and src.chains or 0,
        quests      = rows,
    }
end

function DP.ClearQueue()
    activePrepQueue = nil
end

local function RefreshVisuals()
    if WF.Arrow and WF.Arrow.RefreshVisibility then WF.Arrow.RefreshVisibility() end
    if WF.Waypoint3D and WF.Waypoint3D.Sync then WF.Waypoint3D.Sync(true) end
    if WF.MinimapTrail and WF.MinimapTrail.Refresh then WF.MinimapTrail.Refresh() end
    if WF.WorldMapTrail and WF.WorldMapTrail.Draw then WF.WorldMapTrail.Draw() end
    if WF.Services and WF.Services.RefreshTaxiBeacon then WF.Services.RefreshTaxiBeacon() end
    if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
    if WF.GuideFrame and WF.GuideFrame.UpdateXpStrip then WF.GuideFrame.UpdateXpStrip() end
end

-- Route the player straight to the first pending NPC step of a dungeon quest prerequisite chain
function DP.GuideToChainStart(row, parentEntry)
    local ch = row and row.chain
    local pk = ch and ch.pickup
    if not (pk and pk.mapID and pk.x and pk.y) then return false end
    activePrepQueue = nil
    readyShownForKey = nil
    if WF.Places and WF.Places.ClearAlly then WF.Places.ClearAlly() end
    if WF.Places and WF.Places.BeginTempTravel then WF.Places.BeginTempTravel() end
    local entry = parentEntry or (lastPrepSnapshot and lastPrepSnapshot.entry) or nil
    if entry then SavePersistentPrep(entry, "chain", ch, { headingToEntrance = false, readyShown = false }) end
    local step = {
        kind          = "accept",
        service       = "place",
        isDungeonPrep = true,
        questID       = ch.questID,
        title         = ch.title or row.title,
        npcId         = pk.npcId,
        npcName       = pk.npcName,
        mapID         = pk.mapID,
        x             = pk.x,
        y             = pk.y,
    }
    if WF.Services and WF.Services.GoToPoint then
        WF.Services.GoToPoint(step, false, false)
    elseif WF.Nav and WF.Nav.SetManualTarget then
        WF.Nav.SetManualTarget(step)
    end
    RefreshVisuals()
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame) end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then WF.ZoneDungeonPill.Hide() end
    local zone = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(pk.mapID)) or ""
    WF.Print(string.format(
        WF.L("Chain start for |cFFFFFFFF%s|r: pickup |cFFD8A4FF%s|r at %s (%s)",
             "Inicio de cadena para |cFFFFFFFF%s|r: coge |cFFD8A4FF%s|r en %s (%s)"),
        row.title or "?", ch.title or "?", pk.npcName or "?", zone
    ))
    return true
end

-- Returns true when questID is part of the player's active Dungeon Prep pickup queue (incl. chains in "all"/"chain" modes).
function DP.IsPrepQuest(questID)
    if not questID then return false end
    if WF.db and WF.db.companionEnabled == false then return false end
    local mt = WF.Nav and WF.Nav.manualTarget
    if mt and mt.isDungeonPrep and mt.questID == questID then
        return true
    end
    local cfg = DP.GetActivePrepConfig()
    if cfg and cfg.mode == "chain" and cfg.chainQ == questID then
        return true
    end
    if activePrepQueue and activePrepQueue.list then
        local incChains = IsChainActiveMode(activePrepQueue.mode)
        for i = 1, #activePrepQueue.list do
            local r = activePrepQueue.list[i]
            if r.questID == questID and r.status == "available" then
                return true
            end
            if incChains and r.status == "chain" and r.chain and r.chain.questID == questID then
                return true
            end
        end
    end
    return false
end

-- Start an optimally ordered prep run from the player's current location (with or without chain starters).
function DP.StartOptimizedPrep(prep, includeChains)
    if not (prep and prep.entry) then return false end
    local mode = includeChains and "all" or "quests"
    prep.mode = mode
    activePrepQueue = prep
    readyShownForKey = nil
    if WF.char and WF.char.activeDungeonPrep and WF.char.activeDungeonPrep.key == prep.entry.key then
        WF.char.activeDungeonPrep.readyShown = nil
        WF.char.activeDungeonPrep.headingToEntrance = nil
    end
    return DP.GuideToNextMissing(prep, includeChains)
end

-- Guide player along the mathematically optimal pickup order (or show Ready card when none left).
function DP.GuideToNextMissing(prep, includeChains)
    local p = prep or activePrepQueue
    if not (p and p.list) then return false end
    local cfg = DP.GetActivePrepConfig()
    local inc
    if includeChains ~= nil then
        inc = (includeChains == true)
    elseif p.mode ~= nil then
        inc = IsChainActiveMode(p.mode)
    elseif cfg and cfg.mode ~= nil then
        inc = IsChainActiveMode(cfg.mode)
    else
        inc = false
    end
    local mode = inc and "all" or "quests"
    -- Refresh live quest state when called without an explicit prep table so abandoned/unlocked quests sync cleanly!
    if not prep and p.entry then
        InvalidateLivePrep()
        local fresh = DP.GetQuestsForDungeon(p.entry)
        if fresh then
            fresh.mode = mode
            p = fresh
        end
    end
    p.mode = mode

    local plan = DP.ComputeOptimalOrder(p, inc)
    local best = plan.items and plan.items[1] or nil
    if not best then
        -- Full "+CHAINS" mode: once all pickups & starters are collected, keep guiding the player
        -- through the outdoor objectives & turn-ins of in-log chains until final dungeon quests unlock!
        local chStep = inc and PickNextInLogChainStep(p) or nil
        if chStep and chStep.target then
            local tgt = chStep.target
            if WF.Places and WF.Places.ClearAlly then WF.Places.ClearAlly() end
            p.optimalPlan = plan
            activePrepQueue = p
            readyShownForKey = nil
            if WF.Places and WF.Places.BeginTempTravel then WF.Places.BeginTempTravel() end
            if p.entry then SavePersistentPrep(p.entry, p.mode, nil, { headingToEntrance = false, readyShown = false }) end
            local step = {
                kind          = chStep.kind,
                service       = "place",
                isDungeonPrep = true,
                isChainStep   = true,
                isObject      = tgt.isObject and true or nil,
                questID       = chStep.questID,
                title         = chStep.title,
                npcId         = (not tgt.isObject) and tgt.npcId or nil,
                npcName       = (not tgt.isObject) and (tgt.npcName or tgt.name) or nil,
                mapID         = tgt.mapID,
                x             = tgt.x,
                y             = tgt.y,
            }
            if WF.Services and WF.Services.GoToPoint then
                WF.Services.GoToPoint(step, false, false)
            elseif WF.Nav and WF.Nav.SetManualTarget then
                WF.Nav.SetManualTarget(step)
            end
            RefreshVisuals()
            local zone = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(tgt.mapID)) or ""
            if chStep.kind == "turnin" then
                WF.Print(string.format(
                    WF.L("Dungeon prep (chain): turn in |cFF6EE7B7%s|r at %s (%s)",
                         "Prep. mazmorra (cadena): entrega |cFF6EE7B7%s|r en %s (%s)"),
                    chStep.title, tostring(tgt.npcName or "?"), zone
                ))
            else
                WF.Print(string.format(
                    WF.L("Dungeon prep (chain): complete |cFFD8A4FF%s|r (%s) to unlock %s",
                         "Prep. mazmorra (cadena): completa |cFFD8A4FF%s|r (%s) para desbloquear %s"),
                    chStep.title, zone, tostring(chStep.parent or "?")
                ))
            end
            if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame) end
            if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then WF.ZoneDungeonPill.Hide() end
            return true
        end
        local remChains = (not inc and p.chains and p.chains > 0) and p.chains or 0
        local entryKey = p.entry and p.entry.key or nil
        -- Check alreadyShown BEFORE saving readyShown = true (so ShowDungeonReady actually fires once!)
        local alreadyShown = (readyShownForKey == entryKey)
            or (WF.char and WF.char.activeDungeonPrep and WF.char.activeDungeonPrep.key == entryKey and WF.char.activeDungeonPrep.readyShown == true)
        if p.entry then SavePersistentPrep(p.entry, mode, nil, { readyShown = true }) end
        activePrepQueue = nil
        InvalidateLivePrep()
        ClearPrepManualTarget()
        if WF.Nav and WF.Nav.ResolveTarget then WF.Nav.ResolveTarget() end
        RefreshVisuals()
        if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame) end
        if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then WF.ZoneDungeonPill.Hide() end
        if p.entry and WF.CompanionPopup and WF.CompanionPopup.ShowDungeonReady and not alreadyShown then
            readyShownForKey = entryKey
            local pendingChains = (inc and p.chainInLogList and #p.chainInLogList > 0) and p.chainInLogList or nil
            WF.CompanionPopup.ShowDungeonReady(p.entry, remChains, pendingChains)
            return true
        end
        if p.entry and WF.Places and WF.Places.GoToPlace and not DP.HasActivePrep() then
            WF.Places.GoToPlace(p.entry, true)
        end
        return false
    end
    if WF.Places and WF.Places.ClearAlly then WF.Places.ClearAlly() end
    p.optimalPlan = plan
    activePrepQueue = p
    readyShownForKey = nil
    if WF.Places and WF.Places.BeginTempTravel then WF.Places.BeginTempTravel() end
    if p.entry then SavePersistentPrep(p.entry, p.mode, nil, { headingToEntrance = false, readyShown = false }) end
    local pk = best.pickup
    local step = {
        kind          = best.isTurnIn and "turnin" or "accept",
        service       = "place",
        isDungeonPrep = true,
        questID       = best.questID,
        title         = best.title,
        npcId         = pk.npcId,
        npcName       = pk.npcName,
        mapID         = pk.mapID,
        x             = pk.x,
        y             = pk.y,
        isChainStep   = best.isChain and true or nil,
    }
    if WF.Services and WF.Services.GoToPoint then
        WF.Services.GoToPoint(step, false, false)
    elseif WF.Nav and WF.Nav.SetManualTarget then
        WF.Nav.SetManualTarget(step)
    end
    RefreshVisuals()
    local zone = (WF.Data and WF.Data.GetMapName and WF.Data.GetMapName(pk.mapID)) or ""
    if best.isTurnIn then
        WF.Print(string.format(
            WF.L("Dungeon prep (auto 1/%d, ~%dm): turn in |cFF6EE7B7%s|r at %s (%s)",
                 "Prep. mazmorra (auto 1/%d, ~%dm): entrega |cFF6EE7B7%s|r en %s (%s)"),
            plan.questCount, plan.estMinutes, best.title, pk.npcName, zone
        ))
    elseif best.isChain then
        WF.Print(string.format(
            WF.L("Dungeon prep (chain %d/%d, ~%dm): pickup |cFFD8A4FF%s|r at %s (%s)",
                 "Prep. mazmorra (cadena, %d/%d, ~%dm): coge |cFFD8A4FF%s|r en %s (%s)"),
            1, plan.questCount, plan.estMinutes, best.title, pk.npcName, zone
        ))
    else
        WF.Print(string.format(
            WF.L("Dungeon prep (auto 1/%d, ~%dm): pickup |cFFFFFFFF%s|r at %s (%s)",
                 "Prep. mazmorra (auto 1/%d, ~%dm): coge |cFFFFFFFF%s|r en %s (%s)"),
            plan.questCount, plan.estMinutes, best.title, pk.npcName, zone
        ))
    end
    if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame) end
    if WF.ZoneDungeonPill and WF.ZoneDungeonPill.Hide then WF.ZoneDungeonPill.Hide() end
    return true
end

local function CollectPushableQuestIDs()
    local ids = {}
    local num = (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetNumQuestLogEntries()) or 0
    local isPushable = C_QuestLog and C_QuestLog.IsPushableQuest
    if not isPushable then return ids end
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID
            and not (WF.IsSecret and WF.IsSecret(info.questID)) then
            local okP, canPush = pcall(isPushable, info.questID)
            if okP and canPush then
                ids[#ids + 1] = info.questID
            end
        end
    end
    return ids
end

local function GetShareChatChannel()
    local instCat = _G.LE_PARTY_CATEGORY_INSTANCE or 2
    if IsInGroup and IsInGroup(instCat) then return "INSTANCE_CHAT" end
    if IsInRaid and IsInRaid() then return "RAID" end
    if IsInGroup and IsInGroup() then return "PARTY" end
    return nil
end

-- Share all shareable quests currently in the player's quest log (staggered so the server accepts each push!)
function DP.ShareGroupQuests()
    local chan = GetShareChatChannel()
    if not chan then
        WF.Print(WF.L("Join a party or raid first to share quests.", "Únete a un grupo o banda para compartir misiones."))
        return 0
    end
    if InCombatLockdown and InCombatLockdown() then
        WF.Print(WF.L("Cannot share quests during combat.", "No se pueden compartir misiones en combate."))
        return 0
    end
    local ids = CollectPushableQuestIDs()
    local pushFn = _G.QuestLogPushQuest
    local setSel = C_QuestLog and C_QuestLog.SetSelectedQuest
    local getSel = C_QuestLog and C_QuestLog.GetSelectedQuest
    if #ids == 0 or not pushFn then
        WF.Print(WF.L("No shareable quests found in your log.", "No hay misiones compartibles en tu diario."))
        return 0
    end
    local prevSel = nil
    if getSel then
        local okG, cur = pcall(getSel)
        if okG and cur and not (WF.IsSecret and WF.IsSecret(cur)) then prevSel = cur end
    end
    local function PushOne(qid)
        if InCombatLockdown and InCombatLockdown() then return end
        local okS = true
        if setSel then okS = pcall(setSel, qid) end
        if okS then pcall(pushFn) end
    end
    if C_Timer and C_Timer.After then
        for i = 1, #ids do
            local qid = ids[i]
            C_Timer.After((i - 1) * 0.25, function()
                PushOne(qid)
                if i == #ids and prevSel and setSel then
                    C_Timer.After(0.15, function() pcall(setSel, prevSel) end)
                end
            end)
        end
    else
        for i = 1, #ids do PushOne(ids[i]) end
        if prevSel and setSel then pcall(setSel, prevSel) end
    end
    local chatLocked = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
    local sendFn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if WF.db and WF.db.companionBranding ~= false and sendFn and not chatLocked then
        local msg = string.format(
            WF.L("Sharing %d quest(s) via Runepath — your 3D leveling companion for WoW Forever!",
                 "¡Compartiendo %d misión(es) con Runepath — tu compañero 3D de leveo en WoW Forever!"),
            #ids
        )
        pcall(sendFn, msg, chan)
    end
    WF.Print(string.format(WF.L("Sharing %d quest(s) with your group.", "Compartiendo %d misión(es) con tu grupo."), #ids))
    return #ids
end

-- Intercept dungeon clicks from Services -> Dungeons: show prep card if missing quests OR chains exist
function DP.OpenOrRoute(entry)
    if not entry then return false end
    local prep = DP.GetQuestsForDungeon(entry)
    if prep and (prep.missing > 0 or (prep.chains or 0) > 0) and WF.CompanionPopup and WF.CompanionPopup.ShowDungeonPrep then
        return WF.CompanionPopup.ShowDungeonPrep(prep) == true
    end
    return false
end

-- Watch for accepting/turning-in/abandoning quests (live tracker refresh + persistence across /reload!)
local pendingLogRefresh = false
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("QUEST_ACCEPTED")
f:RegisterEvent("QUEST_TURNED_IN")
f:RegisterEvent("QUEST_REMOVED")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if WF.db and WF.db.companionEnabled == false then return end
    if event == "QUEST_LOG_UPDATE" then
        if DP.HasActivePrep() and not pendingLogRefresh and C_Timer and C_Timer.After then
            pendingLogRefresh = true
            C_Timer.After(0.4, function()
                pendingLogRefresh = false
                InvalidateLivePrep()
                local prep = DP.GetLivePrep(true)
                local cfg = DP.GetActivePrepConfig()
                if prep and activePrepQueue and cfg and not cfg.headingToEntrance and cfg.key == prep.entry.key then
                    prep.mode = cfg.mode
                    activePrepQueue = prep
                end
                -- In full "+CHAINS" mode (and active prep in general), immediately advance a chain objective ->
                -- turn-in (or cage 1 -> cage 2) AND self-heal if manualTarget was ever cleared while work remains!
                local mt = WF.Nav and WF.Nav.manualTarget
                if prep and cfg and not cfg.headingToEntrance then
                    local inc = IsChainActiveMode(cfg.mode)
                    if inc and mt and mt.isDungeonPrep and mt.isChainStep and mt.kind == "objective" and mt.questID then
                        local nowReady = (WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(mt.questID))
                            or AreAllLiveObjectivesDone(mt.questID)
                        if nowReady then
                            prep.mode = cfg.mode
                            DP.GuideToNextMissing(prep, true)
                            return
                        end
                        local qObj = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(mt.questID)
                        local nxtPt = qObj and FindChainObjectiveLocation(qObj) or nil
                        if nxtPt and (nxtPt.mapID ~= mt.mapID or ((nxtPt.x - (mt.x or 0)) ^ 2 + (nxtPt.y - (mt.y or 0)) ^ 2) > 4.0) then
                            prep.mode = cfg.mode
                            DP.GuideToNextMissing(prep, true)
                            return
                        end
                    elseif (cfg.mode == "quests" or inc) and not (mt and (mt.isDungeonPrep or mt.service)) then
                        local planNow = DP.ComputeOptimalOrder and DP.ComputeOptimalOrder(prep, inc) or nil
                        local hasWork = (planNow and planNow.items and #planNow.items > 0)
                            or (inc and PickNextInLogChainStep(prep) ~= nil)
                        if hasWork then
                            prep.mode = cfg.mode
                            DP.GuideToNextMissing(prep, inc)
                            return
                        end
                    end
                end
                if prep and WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                    WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
                end
            end)
        end
        return
    end
    if event == "QUEST_REMOVED" then
        local rq = (arg1 ~= nil and not (WF.IsSecret and WF.IsSecret(arg1))) and tonumber(arg1) or nil
        if rq then pendingAccepted[rq] = nil end
        if rq and DP.HasActivePrep() and C_Timer and C_Timer.After then
            C_Timer.After(0.35, function()
                local cfg = DP.GetActivePrepConfig()
                if not cfg or cfg.headingToEntrance then return end
                -- Ignore normal turn-ins (which also fire QUEST_REMOVED after completion)
                if WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(rq) then return end
                InvalidateLivePrep()
                local prep = DP.GetLivePrep(true)
                if not prep then return end
                local inc = IsChainActiveMode(cfg.mode)
                if cfg.mode == "chain" and cfg.chainQ == rq then
                    for i = 1, #prep.list do
                        local r = prep.list[i]
                        if r.status == "chain" and r.chain and r.chain.questID == rq and r.chain.pickup then
                            DP.GuideToChainStart(r, prep.entry)
                            return
                        end
                    end
                elseif cfg.mode == "quests" or inc then
                    local plan = DP.ComputeOptimalOrder(prep, inc)
                    local found = false
                    for i = 1, #plan.items do
                        if plan.items[i].questID == rq then found = true; break end
                    end
                    if found then
                        prep.mode = cfg.mode
                        readyShownForKey = nil
                        WF.Print(WF.L("Quest abandoned — re-routing to pick it up again.",
                                      "Misión abandonada — volviendo a guiarte para cogerla de nuevo."))
                        DP.GuideToNextMissing(prep, inc)
                        return
                    end
                end
                if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                    WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
                end
            end)
        end
        return
    end
    if event == "QUEST_TURNED_IN" then
        local tq = (arg1 ~= nil and not (WF.IsSecret and WF.IsSecret(arg1))) and tonumber(arg1) or nil
        if tq then pendingAccepted[tq] = nil end
        if DP.HasActivePrep() then
            InvalidateLivePrep()
            if C_Timer and C_Timer.After then
                C_Timer.After(0.45, function()
                    local cfg = DP.GetActivePrepConfig()
                    if not cfg or cfg.headingToEntrance then return end
                    local prep = DP.GetLivePrep(true)
                    if not prep then return end
                    if cfg.mode == "all" then
                        prep.mode = "all"
                        activePrepQueue = prep
                        DP.GuideToNextMissing(prep, true)
                    elseif cfg.mode == "quests" and prep.missing > 0 then
                        prep.mode = "quests"
                        activePrepQueue = prep
                        DP.GuideToNextMissing(prep, false)
                    elseif WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                        WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
                    end
                end)
            end
        end
        return
    end
    if event == "QUEST_ACCEPTED" then
        InvalidateLivePrep()
        local a1 = (arg1 ~= nil and not (WF.IsSecret and WF.IsSecret(arg1))) and tonumber(arg1) or nil
        local a2 = (arg2 ~= nil and not (WF.IsSecret and WF.IsSecret(arg2))) and tonumber(arg2) or nil
        local qid = a2 or a1
        if qid then pendingAccepted[qid] = GetTime and GetTime() or 0 end
        if activePrepQueue and qid and DP.IsPrepQuest(qid) then
            for i = 1, #activePrepQueue.list do
                local r = activePrepQueue.list[i]
                if r.questID == qid then
                    r.status = "active"
                elseif r.status == "chain" and r.chain and r.chain.questID == qid then
                    r.chain.inLog = true
                end
            end
            local expectedKey = activePrepQueue.entry and activePrepQueue.entry.key or nil
            if C_Timer and C_Timer.After then
                C_Timer.After(0.35, function()
                    local cfg = DP.GetActivePrepConfig()
                    local curKey = activePrepQueue and activePrepQueue.entry and activePrepQueue.entry.key or nil
                    if activePrepQueue and (not cfg or not cfg.headingToEntrance) and curKey == expectedKey then
                        DP.GuideToNextMissing()
                    end
                end)
            end
        elseif DP.HasActivePrep() and WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
            WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
        end
        return
    end
    -- Resume persisted Dungeon Prep cleanly after /reload or full game restart!
    if event == "PLAYER_ENTERING_WORLD" and DP.HasActivePrep() and not activePrepQueue and C_Timer and C_Timer.After then
        C_Timer.After(1.6, function()
            local cfg = DP.GetActivePrepConfig()
            if not cfg or activePrepQueue then return end
            -- Restore Places.autoPaused across /reload so cancelling/stopping always resumes the guide!
            if WF.Places and cfg.autoPaused then
                WF.Places.autoPaused = true
                WF.Places.tempTravel = true
            end
            -- Auto-clear if player entered the dungeon while heading to its entrance
            local inI, iType
            if IsInInstance then inI, iType = IsInInstance() end
            local inDungeon = inI and (iType == "party" or iType == "raid")
            if cfg.headingToEntrance then
                if inDungeon then
                    DP.StopTracking(true)
                    return
                end
                if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                    WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
                end
                return
            end
            -- Don't re-route outdoors or block ShowShareQuests when zoning into a dungeon instance
            if inDungeon then
                if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                    WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
                end
                return
            end
            InvalidateLivePrep()
            local prep = DP.GetLivePrep(true)
            if not prep or ((prep.missing or 0) == 0 and (prep.chains or 0) == 0 and (prep.active or 0) == 0) then
                DP.StopTracking(true)
                return
            end
            local inc = IsChainActiveMode(cfg.mode)
            if cfg.mode == "chain" and cfg.chainQ then
                local chOn = WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(cfg.chainQ)
                local chDone = WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(cfg.chainQ)
                if not chOn and not chDone then
                    for i = 1, #prep.list do
                        local r = prep.list[i]
                        if r.status == "chain" and r.chain and r.chain.questID == cfg.chainQ and r.chain.pickup then
                            DP.GuideToChainStart(r, prep.entry)
                            return
                        end
                    end
                end
            elseif (cfg.mode == "quests" and prep.missing > 0) or inc then
                local plan = DP.ComputeOptimalOrder(prep, inc)
                if plan.questCount > 0 or (inc and (prep.chainsInLog or 0) > 0) then
                    prep.mode = cfg.mode
                    DP.GuideToNextMissing(prep, inc)
                    return
                end
            end
            if WF.DungeonPrepTracker and WF.DungeonPrepTracker.Update then
                WF.DungeonPrepTracker.Update(_G.RunepathGuideFrame)
            end
        end)
    end
    local inInst, instType
    if IsInInstance then
        inInst, instType = IsInInstance()
    end
    if not (inInst and (instType == "party" or instType == "raid")) then
        lastSharedInInst = nil
        return
    end
    local name, instID
    if GetInstanceInfo then
        local n, _, _, _, _, _, _, id = GetInstanceInfo()
        name, instID = n, id
    end
    local key = tostring(instID or name or "inst")
    if key == lastSharedInInst then return end
    if not GetShareChatChannel() then return end
    lastSharedInInst = key
    if C_Timer and C_Timer.After then
        C_Timer.After(2.0, function()
            if WF.db and WF.db.companionEnabled == false then return end
            local ii, it
            if IsInInstance then ii, it = IsInInstance() end
            if not (ii and (it == "party" or it == "raid")) then return end
            if not GetShareChatChannel() then return end
            if InCombatLockdown and InCombatLockdown() then return end
            if #CollectPushableQuestIDs() == 0 then return end
            if WF.CompanionPopup and WF.CompanionPopup.ShowShareQuests then
                WF.CompanionPopup.ShowShareQuests(name or WF.L("Dungeon", "Mazmorra"))
            end
        end)
    end
end)
