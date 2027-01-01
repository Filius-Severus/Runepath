-- =============================================================================
-- Runepath // FloorAnchors (Sparse Multi-Floor / Bridge / Deck Height Lookup)
--   * Lazy-parses FA._raw[instID] for 16-yd cells with >= 2 stacked floors
--     (bridges, harbor piers, Ironforge/Undercity tiers, pyramids, towers).
-- =============================================================================

local _, WF = ...
local FA = WF.FloorAnchors or {}
WF.FloorAnchors = FA

local floor, abs = math.floor, math.abs
local tonumber, gmatch = tonumber, string.gmatch

local FCELL = 16.0
local parsed = {}

local function EnsureParsed(instID)
    local p = parsed[instID]
    if p ~= nil then return p or nil end
    local raw = FA._raw and FA._raw[instID]
    if not raw or raw == "" then
        parsed[instID] = false
        return nil
    end
    local cells = {}
    for fx, fy, zstr in gmatch(raw, "(%-?%d+),(%-?%d+):([%-%d,]+)") do
        local k = tonumber(fx) * 8192 + tonumber(fy)
        local zs = {}
        for z in gmatch(zstr, "%-?%d+") do
            zs[#zs + 1] = tonumber(z)
        end
        if #zs >= 2 then cells[k] = zs end
    end
    FA._raw[instID] = nil
    parsed[instID] = cells
    return cells
end

function FA.IsMultiFloor(instID, wx, wy)
    local c = EnsureParsed(instID)
    if not c then return false end
    local k = floor(wx / FCELL) * 8192 + floor(wy / FCELL)
    return c[k] ~= nil
end

function FA.GetNearestFloorZ(instID, wx, wy, refZ)
    local c = EnsureParsed(instID)
    if not c then return nil end
    local k = floor(wx / FCELL) * 8192 + floor(wy / FCELL)
    local zs = c[k]
    if not zs then return nil end
    if refZ == nil then return zs[#zs] end
    local best, bestD = zs[1], abs(zs[1] - refZ)
    for i = 2, #zs do
        local d = abs(zs[i] - refZ)
        if d < bestD then best, bestD = zs[i], d end
    end
    return best
end
