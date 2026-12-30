-- =============================================================================
-- Runepath // NavTelemetry (Self-Healing Navigation Graph)
-- Learns silently from real player movement inside SavedVariables:
--   * Detects stuck/blocked cells when moving along a route (penalized live!)
--   * Records confirmed walkable 8-yd cell transitions
--   * Compact capped storage (<= 400 blocked cells, <= 600 confirmed edges)
--   * Slash commands: /rp navstats, /rp navclear
-- =============================================================================

local _, WF = ...

local Tel = {}
WF.NavTelemetry = Tel

local CELL_YD = 8.0
local MAX_BLOCKED = 400
local BLOCK_TTL_SEC = 1800 -- decay stale stuck-cell flags after 30 minutes
local STUCK_TIME = 4.5
local STUCK_RADIUS_SQ = 3.5 * 3.5
local BLOCK_PENALTY = 3.5 -- extra cost multiplier applied to verified stuck cells

local floor = math.floor

-- Runtime tracking state
local anchorWX, anchorWY, anchorInst = nil, nil, nil
local anchorAt = 0
local lastCellGX, lastCellGY = nil, nil
local lastMoveInst, lastMoveWX, lastMoveWY = nil, nil, nil
local lastBlockReportAt = -100
local blockedCount = nil
local blockedVersion = 0

local function EnsureStore()
    if not WF.db then return nil end
    local st = WF.db.navTelemetry
    if type(st) ~= "table" then
        st = { blocked = {}, stats = { blockedHits = 0, edgeHits = 0, detours = 0 } }
        WF.db.navTelemetry = st
    end
    if type(st.blocked) ~= "table" then st.blocked = {} end
    if st.edges ~= nil then st.edges = nil end -- drop dead write-only SavedVars bloat
    if type(st.stats) ~= "table" then st.stats = { blockedHits = 0, edgeHits = 0, detours = 0 } end
    return st
end

local function CellKey(instID, wx, wy)
    return instID .. ":" .. floor(wx / CELL_YD) .. ":" .. floor(wy / CELL_YD)
end

local function CountMap(tbl)
    local c = 0
    for _ in pairs(tbl) do c = c + 1 end
    return c
end

local function TrimMap(tbl, count, maxCount, scoreFn)
    if count <= maxCount then return count end
    local items = {}
    for k, v in pairs(tbl) do
        items[#items + 1] = { k = k, s = scoreFn(v) }
    end
    table.sort(items, function(a, b) return a.s < b.s end)
    local toDrop = count - maxCount
    for i = 1, toDrop do
        tbl[items[i].k] = nil
    end
    return maxCount
end

local function RecordBlocked(instID, wx, wy)
    local st = EnsureStore()
    if not st then return end
    if blockedCount == nil then blockedCount = CountMap(st.blocked) end
    local now = time and time() or 0
    local key = CellKey(instID, wx, wy)
    local rec = st.blocked[key]
    if rec then
        rec.c = (rec.c or 1) + 1
        rec.t = now
    else
        st.blocked[key] = { c = 1, t = now }
        blockedCount = TrimMap(st.blocked, blockedCount + 1, MAX_BLOCKED, function(v) return (v.c or 1) * 1000000 + (v.t or 0) end)
    end
    st.stats.blockedHits = (st.stats.blockedHits or 0) + 1
    blockedVersion = blockedVersion + 1
    if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
        _G.RunepathNav3D.BumpHazardVersion()
    end
end

function Tel.GetBlockedVersion()
    return blockedVersion
end

-- Fast lookup called by Bridge.lua (3D Path.Find) and PathEngine.lua (2D A*)
function Tel.GetBlockedPenalty(instID, wx, wy)
    local st = WF.db and WF.db.navTelemetry
    if not (st and st.blocked and instID and wx and wy) then return 0 end
    local key = CellKey(instID, wx, wy)
    local rec = st.blocked[key]
    if not rec then return 0 end
    local now = time and time() or 0
    if now > 0 and (rec.t or 0) > 0 and (now - rec.t) > BLOCK_TTL_SEC then
        st.blocked[key] = nil
        if blockedCount and blockedCount > 0 then blockedCount = blockedCount - 1 end
        blockedVersion = blockedVersion + 1
        if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
            _G.RunepathNav3D.BumpHazardVersion()
        end
        return 0
    end
    local hits = rec.c or 1
    return (hits >= 2) and BLOCK_PENALTY or (BLOCK_PENALTY * 0.52)
end

function Tel.IsBlocked(instID, wx, wy)
    return Tel.GetBlockedPenalty(instID, wx, wy) >= BLOCK_PENALTY
end

-- Self-healing: clear/decrement a previously blocked cell when player walks cleanly straight across it!
local function UnblockWalkedCell(instID, wx, wy)
    local st = WF.db and WF.db.navTelemetry
    if not (st and st.blocked) then return end
    local key = CellKey(instID, wx, wy)
    local rec = st.blocked[key]
    if not rec then return end
    if (rec.c or 1) <= 1 then
        st.blocked[key] = nil
        if blockedCount and blockedCount > 0 then blockedCount = blockedCount - 1 end
    else
        rec.c = rec.c - 1
    end
    blockedVersion = blockedVersion + 1
    if _G.RunepathNav3D and _G.RunepathNav3D.BumpHazardVersion then
        _G.RunepathNav3D.BumpHazardVersion()
    end
end

-- Called from NavCore OnUpdate when player is following a route
function Tel.Update(instID, wx, wy, now, hasTarget, arrived)
    if not (instID and wx and wy) then return end
    if (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player"))
        or (UnitAffectingCombat and UnitAffectingCombat("player"))
        or (UnitOnTaxi and UnitOnTaxi("player"))
        or (IsSwimming and IsSwimming())
        or (IsFalling and IsFalling())
        or (UnitCastingInfo and UnitCastingInfo("player"))
        or (UnitChannelInfo and UnitChannelInfo("player")) then
        anchorWX, anchorWY, anchorInst = nil, nil, nil
        lastMoveInst, lastMoveWX, lastMoveWY = nil, nil, nil
        return
    end

    local speed = GetUnitSpeed and GetUnitSpeed("player") or 0
    if WF.IsSecret and WF.IsSecret(speed) then speed = 0 end

    -- 1. Self-healing walk-through check (ZERO string GC while inside same cell!)
    local gx, gy = floor(wx / CELL_YD), floor(wy / CELL_YD)
    if lastMoveInst == instID and lastMoveWX and lastMoveWY then
        if gx ~= lastCellGX or gy ~= lastCellGY then
            local mdSq = (wx - lastMoveWX) ^ 2 + (wy - lastMoveWY) ^ 2
            if mdSq >= 16 and mdSq <= 900 and type(speed) == "number" and speed >= 5.5 then
                -- Heal the cell the player just walked cleanly OUT OF (never the cell they just entered!)
                UnblockWalkedCell(instID, lastMoveWX, lastMoveWY)
            end
            lastCellGX, lastCellGY = gx, gy
            lastMoveWX, lastMoveWY = wx, wy
        end
    else
        lastMoveInst = instID
        lastMoveWX, lastMoveWY = wx, wy
        lastCellGX, lastCellGY = gx, gy
    end

    -- 2. Stuck-spot detection (only while actively trying to move toward a route target)
    if not hasTarget or arrived or type(speed) ~= "number" or speed < 2.0 then
        anchorWX, anchorWY, anchorInst = nil, nil, nil
        return
    end

    if anchorInst ~= instID or not anchorWX or not anchorWY then
        anchorInst, anchorWX, anchorWY, anchorAt = instID, wx, wy, now
        return
    end

    local dSq = (wx - anchorWX) ^ 2 + (wy - anchorWY) ^ 2
    if dSq > STUCK_RADIUS_SQ then
        -- Making progress: reset stuck anchor
        anchorWX, anchorWY, anchorAt = wx, wy, now
    elseif (now - anchorAt) >= STUCK_TIME and (now - lastBlockReportAt) >= 8.0 then
        lastBlockReportAt = now
        RecordBlocked(instID, wx, wy)
        anchorWX, anchorWY, anchorAt = wx, wy, now
        -- Force a gentle recompute so the player immediately routes around the obstacle!
        if WF.Nav and WF.Nav.RequestRecompute then
            WF.Nav.RequestRecompute()
        end
    end
end

function Tel.GetStats()
    local st = EnsureStore()
    local nBlocked = 0
    if st then
        for _ in pairs(st.blocked) do nBlocked = nBlocked + 1 end
    end
    return nBlocked, 0, st and st.stats.blockedHits or 0, 0
end

function Tel.Clear()
    if WF.db then
        WF.db.navTelemetry = { blocked = {}, stats = { blockedHits = 0, edgeHits = 0, detours = 0 } }
    end
    anchorWX, anchorWY, anchorInst = nil, nil, nil
    lastCellGX, lastCellGY = nil, nil
    blockedCount = 0
    blockedVersion = blockedVersion + 1
end

function Tel.PrintStats()
    local nb, _, bh = Tel.GetStats()
    WF.Print(string.format(
        WF.L("Nav telemetry: %d active blocked cells (%d hits, TTL 30m + auto-heal).",
             "Telemetría nav: %d celdas bloqueadas activas (%d eventos, TTL 30m + autocuración)."),
        nb, bh
    ))
end
