-- =============================================================================
-- Runepath // Offline Telemetry Merger (LuaJIT CLI)
-- Usage:
--   luajit Runepath\Tools\merge_telemetry.lua <path-to-SavedVariables\Runepath.lua> [out.lua]
-- Summarizes learned blocked cells and confirmed walkable edges across players
-- so recurring terrain obstacles can be promoted into future builds.
-- =============================================================================

local inPath = arg and arg[1]
local outPath = arg and arg[2]
if not inPath then
    print("Usage: luajit merge_telemetry.lua <SavedVariables\\Runepath.lua> [out.lua]")
    os.exit(1)
end

local env = {}
local chunk, err = loadfile(inPath)
if not chunk then
    print("ERROR loading SavedVariables:", err)
    os.exit(1)
end
setfenv(chunk, env)
local ok, rerr = pcall(chunk)
if not ok then
    print("ERROR executing SavedVariables:", rerr)
    os.exit(1)
end

local db = env.RunepathDB
local tel = db and db.navTelemetry
if not tel then
    print("No navTelemetry found in " .. inPath)
    os.exit(0)
end

local blocked, edges = {}, {}
local bCount, eCount = 0, 0
for k, v in pairs(tel.blocked or {}) do
    local hits = (type(v) == "table" and v.c) or 1
    blocked[#blocked + 1] = { key = k, hits = hits }
    bCount = bCount + 1
end
for k, v in pairs(tel.edges or {}) do
    local hits = (type(v) == "table" and v.c) or 1
    edges[#edges + 1] = { key = k, hits = hits }
    eCount = eCount + 1
end

table.sort(blocked, function(a, b) return a.hits > b.hits end)
table.sort(edges, function(a, b) return a.hits > b.hits end)

print(string.format("[merge_telemetry] Blocked cells: %d | Confirmed edges: %d", bCount, eCount))
for i = 1, math.min(10, #blocked) do
    print(string.format("  BLOCKED %-22s hits=%d", blocked[i].key, blocked[i].hits))
end

if outPath then
    local f = assert(io.open(outPath, "w"))
    f:write("-- Auto-generated Runepath telemetry overlay\n")
    f:write("return {\n  blocked = {\n")
    for i = 1, #blocked do
        if blocked[i].hits >= 2 then
            f:write(string.format("    [%q] = %d,\n", blocked[i].key, blocked[i].hits))
        end
    end
    f:write("  },\n  edges = {\n")
    for i = 1, #edges do
        if edges[i].hits >= 2 then
            f:write(string.format("    [%q] = %d,\n", edges[i].key, edges[i].hits))
        end
    end
    f:write("  },\n}\n")
    f:close()
    print("[merge_telemetry] Wrote overlay -> " .. outPath)
end
