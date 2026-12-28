-- =============================================================================
-- RunepathDataBaker // update_from_fdb.lua
-- Lossless incremental updater: applies fresh ForeverDB builds (ihz Z-heights,
-- spfar far spawns, DropTables kills/looted counts, metadata) directly onto an
-- existing Runepath_Data build WITHOUT losing LibForeverData, ForeverDB_Delta,
-- QuestVendors_MIT, or RunepathFixes data.
--
-- Usage:
--   luajit update_from_fdb.lua <fdb_dir> <rpdata_dir> <new_build_version>
-- =============================================================================

local tStart = os.clock()
local FDB_DIR = arg[1]
local RP_DIR  = arg[2]
local NEW_VER = arg[3] or os.date("%Y.%m.%d.1")

assert(FDB_DIR and RP_DIR, "Usage: luajit update_from_fdb.lua <fdb_dir> <rpdata_dir> [new_version]")
if not FDB_DIR:match("[\\/]$") then FDB_DIR = FDB_DIR .. "\\" end
if not RP_DIR:match("[\\/]$")  then RP_DIR  = RP_DIR  .. "\\" end

local function int(v, default)
    local n = tonumber(v)
    if n == nil then return default end
    return math.floor(n + (n >= 0 and 0.5 or -0.5))
end

local function split(s, sep)
    local out = {}
    if not s or s == "" then return out end
    local start = 1
    while true do
        local pos = s:find(sep, start, true)
        if not pos then
            out[#out + 1] = s:sub(start)
            break
        end
        out[#out + 1] = s:sub(start, pos - 1)
        start = pos + #sep
    end
    return out
end

local function writeFile(path, content)
    local f, err = io.open(path, "wb")
    if not f then error("Cannot write " .. path .. ": " .. tostring(err)) end
    f:write(content)
    f:close()
end

local function readFile(path)
    local f, err = io.open(path, "rb")
    if not f then error("Cannot read " .. path .. ": " .. tostring(err)) end
    local s = f:read("*a")
    f:close()
    return s
end

local function longBracket(text)
    local eq = ""
    while text:find("]" .. eq .. "]", 1, true) do
        eq = eq .. "="
    end
    return "[" .. eq .. "[" .. text .. "]" .. eq .. "]"
end

local function writeShardedChunks(baseName, kind, entries, headerComment, maxChunkBytes, maxFileBytes)
    maxChunkBytes = maxChunkBytes or 320000
    maxFileBytes  = maxFileBytes  or 3200000
    table.sort(entries, function(a, b) return a[1] < b[1] end)

    local chunks = {}
    local buf, bufLen, lo, hi = {}, 0, nil, nil
    for i = 1, #entries do
        local id, payload = entries[i][1], entries[i][2]
        local line = "\n" .. tostring(id) .. "\t" .. payload
        if bufLen > 0 and bufLen + #line > maxChunkBytes then
            chunks[#chunks + 1] = { lo = lo, hi = hi, text = "\n" .. table.concat(buf) .. "\n" }
            buf, bufLen, lo, hi = {}, 0, nil, nil
        end
        if not lo then lo = id end
        hi = id
        buf[#buf + 1] = line
        bufLen = bufLen + #line
    end
    if bufLen > 0 then
        chunks[#chunks + 1] = { lo = lo, hi = hi, text = "\n" .. table.concat(buf) .. "\n" }
    end

    local files = {}
    local fileChunks, fileLen = {}, 0
    for i = 1, #chunks do
        local c = chunks[i]
        local cSize = #c.text + 64
        if fileLen > 0 and fileLen + cSize > maxFileBytes then
            files[#files + 1] = fileChunks
            fileChunks, fileLen = {}, 0
        end
        fileChunks[#fileChunks + 1] = c
        fileLen = fileLen + cSize
    end
    if #fileChunks > 0 then
        files[#files + 1] = fileChunks
    end

    local written = {}
    for fi = 1, #files do
        local fname = (#files == 1) and (baseName .. ".lua") or (baseName .. "_" .. fi .. ".lua")
        local out = {
            "-- " .. headerComment,
            "-- Updated incrementally by RunepathDataBaker/update_from_fdb.lua (build " .. NEW_VER .. "). Do not edit.",
            "local RP = RunepathData",
            "if not (RP and RP._AddChunk) then return end",
            "local A = RP._AddChunk",
            "",
        }
        for _, c in ipairs(files[fi]) do
            out[#out + 1] = "A(" .. string.format("%q", kind) .. "," .. tostring(c.lo) .. "," .. tostring(c.hi) .. "," .. longBracket(c.text) .. ")"
        end
        out[#out + 1] = ""
        writeFile(RP_DIR .. fname, table.concat(out, "\n"))
        written[#written + 1] = fname
    end
    return written, #chunks
end

local function loadRawRecords(fileList, expectedKind)
    local map = {}
    local prev = _G.RunepathData
    _G.RunepathData = {
        _AddChunk = function(kind, _, _, text)
            if kind ~= expectedKind then return end
            for line in text:gmatch("[^\n]+") do
                local tab = line:find("\t", 1, true)
                if tab then
                    local id = tonumber(line:sub(1, tab - 1))
                    if id then
                        map[id] = line:sub(tab + 1)
                    end
                end
            end
        end
    }
    for _, f in ipairs(fileList) do
        assert(loadfile(RP_DIR .. f))()
    end
    _G.RunepathData = prev
    return map
end

print("[1/5] Loading ForeverDB from " .. FDB_DIR)
for _, f in ipairs({
    "ForeverDB.lua", "ForeverDB_2.lua", "ForeverDB_3.lua",
    "ForeverDB_4.lua", "ForeverDB_5.lua", "ForeverDB_6.lua", "ForeverDB_API.lua",
}) do
    assert(loadfile(FDB_DIR .. f))()
end
local FDB = _G.ForeverDB
local fdbBuild = tostring(FDB.meta and FDB.meta.build or "")
local fdbKills = FDB.meta and FDB.meta.dropTables and FDB.meta.dropTables.kills or 0
local fdbRecs  = FDB.meta and FDB.meta.recordings or 0
local fdbFixes = FDB.meta and FDB.meta.fixes or 0
print(string.format("  ForeverDB %s (kills=%d, recs=%d, fixes=%d)", fdbBuild, fdbKills, fdbRecs, fdbFixes))

-- Index ForeverDB ihz & spfar
local hzNpc, hzObj, farNpc, farObj = {}, {}, {}, {}
for key, rows in pairs(FDB.ihz or {}) do
    if type(key) == "string" and type(rows) == "table" and #rows > 0 then
        local p = key:sub(1, 1)
        local id = tonumber(key:sub(2))
        if id then
            if p == "c" then hzNpc[id] = rows
            elseif p == "o" then hzObj[id] = rows end
        end
    end
end
for key, groups in pairs(FDB.spfar or {}) do
    if type(key) == "string" and type(groups) == "table" and #groups > 0 then
        local p = key:sub(1, 1)
        local id = tonumber(key:sub(2))
        if id then
            if p == "c" then farNpc[id] = groups
            elseif p == "o" then farObj[id] = groups end
        end
    end
end

print("[2/5] Updating Data_Spawns_N.lua & Data_Spawns_O.lua (ihz + spfar)...")
local function encodeHz(rows)
    local parts = {}
    for _, h in ipairs(rows) do
        parts[#parts + 1] = string.format("%s:%s:%s:%s:%s", tostring(h[1]), tostring(h[2]), tostring(h[3]), tostring(h[4]), tostring(h[5]))
    end
    return table.concat(parts, ",")
end

local function encodeFar(groups)
    local parts = {}
    for _, g in ipairs(groups) do
        local c = g[1]
        for k = 2, #g - 1, 2 do
            parts[#parts + 1] = string.format("%s:%s:%s", tostring(c), tostring(g[k]), tostring(g[k + 1]))
        end
    end
    return table.concat(parts, ",")
end

local function updateSpawns(fileName, kind, hzStore, farStore, header)
    local raw = loadRawRecords({ fileName }, kind)
    local allIDs = {}
    for id in pairs(raw) do allIDs[id] = true end
    for id in pairs(hzStore) do allIDs[id] = true end
    for id in pairs(farStore) do allIDs[id] = true end

    local hzCount, farCount, addedHz, updatedHz = 0, 0, 0, 0
    local entries = {}
    for id in pairs(allIDs) do
        local spPart, hzPart, farPart = "", "", ""
        local old = raw[id]
        if old then
            local f = split(old, ";")
            spPart  = f[1] or ""
            hzPart  = f[2] or ""
            farPart = f[3] or ""
        end
        if hzStore[id] then
            local newHz = encodeHz(hzStore[id])
            if hzPart == "" then addedHz = addedHz + 1
            elseif hzPart ~= newHz then updatedHz = updatedHz + 1 end
            hzPart = newHz
        end
        if farStore[id] then
            farPart = encodeFar(farStore[id])
        end
        if hzPart ~= "" then hzCount = hzCount + 1 end
        if farPart ~= "" then farCount = farCount + 1 end
        entries[#entries + 1] = { id, spPart .. ";" .. hzPart .. ";" .. farPart }
    end
    local base = fileName:gsub("%.lua$", "")
    local _, nChunks = writeShardedChunks(base, kind, entries, header, 320000, 3200000)
    print(string.format("  %s: total=%d chunks=%d | hz=%d (+%d new, %d updated) | far=%d",
        fileName, #entries, nChunks, hzCount, addedHz, updatedHz, farCount))
    return hzCount, farCount, nChunks
end

local newHzNpc, newFarNpc, snChunks = updateSpawns("Data_Spawns_N.lua", "sn", hzNpc, farNpc, "Runepath_Data // NPC Spawns + Heights + FarSpawns")
local newHzObj, newFarObj, soChunks = updateSpawns("Data_Spawns_O.lua", "so", hzObj, farObj, "Runepath_Data // Object Spawns + Heights + FarSpawns")

print("[3/5] Updating Data_Items_1.lua & Data_Items_2.lua (DropTables kills/looted)...")
-- Index fresh ForeverDB drops by itemID
local fdbDrops = {}
for _, spec in ipairs({ { "drop", "c" }, { "odrop", "o" }, { "idrop", "i" } }) do
    local tb, kind = FDB[spec[1]], spec[2]
    if type(tb) == "table" then
        for itemID, flat in pairs(tb) do
            if type(itemID) == "number" and type(flat) == "table" then
                local dm = fdbDrops[itemID]
                if not dm then dm = {}; fdbDrops[itemID] = dm end
                for i = 1, #flat - 1, 2 do
                    local sid = flat[i]
                    local ch = flat[i + 1] or -1
                    local skey = kind .. tostring(sid)
                    local seenEntry = FDB.seen and FDB.seen[skey] and FDB.seen[skey][itemID]
                    local looted = seenEntry and int(seenEntry[2], 0) or 0
                    local dkey = kind .. tostring(sid)
                    dm[dkey] = { kind = kind, id = sid, chance = (ch > 0) and int(ch, -1) or -1, looted = looted }
                end
            end
        end
    end
end

local rawItems = loadRawRecords({ "Data_Items_1.lua", "Data_Items_2.lua" }, "i")
local itemEntries = {}
local updatedItems, upgradedDrops, worldDropCount, realDropCount = 0, 0, 0, 0

for id, line in pairs(rawItems) do
    local f = split(line, ";")
    -- Ensure 18 fields
    while #f < 18 do f[#f + 1] = "" end

    local flagsStr = f[9] or ""
    local questItem = flagsStr:find("q", 1, true) ~= nil
    local limitedStock = flagsStr:find("l", 1, true) ~= nil
    local hasLimitedStock = flagsStr:find("L", 1, true) ~= nil
    local hasVendors = (f[12] ~= nil and f[12] ~= "")
    local hasRecipes = (f[16] ~= nil and f[16] ~= "")
    local hasQuests  = (f[15] ~= nil and f[15] ~= "")
    local oldDropStr = f[14] or ""
    local oldDropCount = tonumber(f[11]) or 0

    local dm = fdbDrops[id]
    local changed = false
    if dm then
        -- Merge existing drops with fresh ForeverDB drops
        local merged = {}
        if oldDropStr ~= "" then
            for _, part in ipairs(split(oldDropStr, ",")) do
                local df = split(part, ":")
                if #df >= 3 and #df[1] >= 2 then
                    local k = df[1]:sub(1, 1)
                    local sid = tonumber(df[1]:sub(2))
                    if sid then
                        merged[k .. sid] = {
                            kind = k,
                            id = sid,
                            chance = tonumber(df[2]) or -1,
                            looted = tonumber(df[3]) or 0,
                        }
                    end
                end
            end
        end
        for dkey, nd in pairs(dm) do
            local ex = merged[dkey]
            if not ex then
                merged[dkey] = nd
                changed = true
            elseif nd.looted > ex.looted or (nd.looted == ex.looted and nd.chance ~= ex.chance) then
                merged[dkey] = {
                    kind = nd.kind,
                    id = nd.id,
                    chance = (nd.chance > 0) and nd.chance or ex.chance,
                    looted = math.max(nd.looted, ex.looted),
                }
                changed = true
            end
        end

        if changed then
            local arr = {}
            local npcDropCount, anyHighChanceNpc = 0, false
            for _, d in pairs(merged) do
                arr[#arr + 1] = d
                if d.kind == "c" then
                    npcDropCount = npcDropCount + 1
                    if d.chance < 0 or d.chance >= 1000 then
                        anyHighChanceNpc = true
                    end
                end
            end
            local newDropCount = math.max(oldDropCount, #arr)
            if #arr > oldDropCount then upgradedDrops = upgradedDrops + 1 end
            local worldDrop = (not questItem) and (npcDropCount > 20 or (npcDropCount > 0 and not anyHighChanceNpc))

            table.sort(arr, function(a, b)
                local ra = (a.looted >= 20) and 1 or 0
                local rb = (b.looted >= 20) and 1 or 0
                if ra ~= rb then return ra > rb end
                if a.chance ~= b.chance then return a.chance > b.chance end
                if a.looted ~= b.looted then return a.looted > b.looted end
                if a.kind ~= b.kind then return a.kind < b.kind end
                return a.id < b.id
            end)

            local maxDrops = questItem and 60 or 30
            local dropParts = {}
            for i = 1, math.min(#arr, maxDrops) do
                local d = arr[i]
                dropParts[#dropParts + 1] = d.kind .. d.id .. ":" .. d.chance .. ":" .. d.looted
            end

            f[9] = (questItem and "q" or "") .. (worldDrop and "w" or "") .. (limitedStock and "l" or "") .. (hasLimitedStock and "L" or "")
            f[11] = tostring(newDropCount)
            f[14] = table.concat(dropParts, ",")

            -- Recompute shopKind using exact bake.lua priority
            if hasVendors and not limitedStock then
                f[10] = "vendor"
            elseif limitedStock then
                f[10] = "limitedVendor"
            elseif hasRecipes then
                f[10] = "craft"
            elseif questItem and #dropParts > 0 then
                f[10] = "questItem"
            elseif worldDrop then
                f[10] = "worldDrop"
            elseif #dropParts > 0 then
                f[10] = "fieldDrop"
            elseif hasQuests then
                f[10] = "reward"
            else
                f[10] = "unknown"
            end
            updatedItems = updatedItems + 1
        end
    end

    -- Recount stats across all items
    if (f[9] or ""):find("w", 1, true) then worldDropCount = worldDropCount + 1 end
    local ds = f[14] or ""
    if ds ~= "" then
        for _, part in ipairs(split(ds, ",")) do
            local df = split(part, ":")
            if (tonumber(df[3]) or 0) >= 20 then
                realDropCount = realDropCount + 1
                break
            end
        end
    end

    itemEntries[#itemEntries + 1] = { id, table.concat(f, ";") }
end

local iFiles, iChunks = writeShardedChunks("Data_Items", "i", itemEntries, "Runepath_Data // Items", 320000, 3200000)
print(string.format("  Data_Items (%s): total=%d chunks=%d | updated=%d (+drop sources=%d) | worldDrops=%d realDrops=%d",
    table.concat(iFiles, ", "), #itemEntries, iChunks, updatedItems, upgradedDrops, worldDropCount, realDropCount))
assert(#iFiles == 2, "Expected 2 item shard files (Data_Items_1.lua, Data_Items_2.lua), got " .. #iFiles)

print("[4/5] Updating metadata (Data_World.lua, API.lua, Runepath_Data.toc)...")
-- Update RP.meta line in Data_World.lua
local dw = readFile(RP_DIR .. "Data_World.lua")
dw = dw:gsub('%["build"%]%s*=%s*"[^"]*"', '["build"]="' .. NEW_VER .. '"')
dw = dw:gsub('%["fdbBuild"%]%s*=%s*"[^"]*"', '["fdbBuild"]="' .. fdbBuild .. '"')
dw = dw:gsub('%["fdbKills"%]%s*=%s*%d+', '["fdbKills"]=' .. tostring(fdbKills))
dw = dw:gsub('%["fdbRecordings"%]%s*=%s*%d+', '["fdbRecordings"]=' .. tostring(fdbRecs))
dw = dw:gsub('%["heightsNpc"%]%s*=%s*%d+', '["heightsNpc"]=' .. tostring(newHzNpc))
dw = dw:gsub('%["heightsObj"%]%s*=%s*%d+', '["heightsObj"]=' .. tostring(newHzObj))
dw = dw:gsub('%["farNpc"%]%s*=%s*%d+', '["farNpc"]=' .. tostring(newFarNpc))
dw = dw:gsub('%["farObj"%]%s*=%s*%d+', '["farObj"]=' .. tostring(newFarObj))
dw = dw:gsub('%["realDropItems"%]%s*=%s*%d+', '["realDropItems"]=' .. tostring(realDropCount))
dw = dw:gsub('%["worldDrops"%]%s*=%s*%d+', '["worldDrops"]=' .. tostring(worldDropCount))
dw = dw:gsub('%["sn"%]%s*=%s*%d+', '["sn"]=' .. tostring(snChunks))
dw = dw:gsub('%["so"%]%s*=%s*%d+', '["so"]=' .. tostring(soChunks))
dw = dw:gsub('%["i"%]%s*=%s*%d+', '["i"]=' .. tostring(iChunks))
writeFile(RP_DIR .. "Data_World.lua", dw)

local api = readFile(RP_DIR .. "API.lua")
api = api:gsub('(RP%.VERSION = %(RP%.meta and RP%.meta%.build%) or )"[^"]*"', '%1"' .. NEW_VER .. '"')
writeFile(RP_DIR .. "API.lua", api)

local toc = readFile(RP_DIR .. "Runepath_Data.toc")
toc = toc:gsub("(## Version: )[^\r\n]+", "%1" .. NEW_VER)
writeFile(RP_DIR .. "Runepath_Data.toc", toc)

print(string.format("[5/5] DONE in %.2fs -> Runepath_Data build %s", os.clock() - tStart, NEW_VER))
