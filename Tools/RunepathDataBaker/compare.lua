-- =============================================================================
-- RunepathDataBaker // compare.lua
-- Thorough verification & side-by-side comparison:
--   - LibForeverData (base)
--   - LibForeverData + ForeverDB_Delta
--   - ForeverDB (2026-12-26)
--   - Runepath_Data (unified baked addon)
--   - Read-only sanity check vs QuestieDB (NO data copied!)
-- Writes full markdown report to RunepathDataBaker/REPORT.md
-- =============================================================================

local ADDONS_DIR = [[C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\]]
local WORKSPACE_DIR = [[c:\Users\baalw\Desktop\Forever\Warrior\]]
local RP_DATA_OUT = WORKSPACE_DIR .. [[Runepath_Data\]]
local BAKER_DIR = WORKSPACE_DIR .. [[RunepathDataBaker\]]

local function fileSize(path)
    local f = io.open(path, "rb")
    if not f then return 0 end
    local sz = f:seek("end") or 0
    f:close()
    return sz
end

local function dirLuaSize(dir, files)
    local total = 0
    for _, f in ipairs(files) do total = total + fileSize(dir .. f) end
    return total
end

local function parseTocLuaFiles(tocPath)
    local f = io.open(tocPath, "r")
    if not f then return {} end
    local out = {}
    for line in f:lines() do
        line = line:gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if line ~= "" and line:sub(1, 1) ~= "#" and line:match("%.lua$") then
            out[#out + 1] = line:gsub("\\", "/")
        end
    end
    f:close()
    return out
end

-- 1. Load LibForeverData
local lfdDir = ADDONS_DIR .. [[LibForeverData\]]
local lfdFiles = parseTocLuaFiles(lfdDir .. "LibForeverData.toc")
local lfdBytes = dirLuaSize(lfdDir, lfdFiles)
local lfdNs = {}
collectgarbage("collect")
local mem0 = collectgarbage("count")
local t0 = os.clock()
for _, f in ipairs(lfdFiles) do
    assert(loadfile(lfdDir .. f))("LibForeverData", lfdNs)
end
local lfdLoadMs = (os.clock() - t0) * 1000
local lfdMemKB = collectgarbage("count") - mem0
local LFD = LibForeverData

-- 2. Load ForeverDB
local fdbDir = ADDONS_DIR .. [[ForeverDB\]]
local fdbFiles = parseTocLuaFiles(fdbDir .. "ForeverDB.toc")
local fdbBytes = dirLuaSize(fdbDir, fdbFiles)
collectgarbage("collect")
mem0 = collectgarbage("count")
t0 = os.clock()
for _, f in ipairs(fdbFiles) do
    assert(loadfile(fdbDir .. f))()
end
local fdbLoadMs = (os.clock() - t0) * 1000
local fdbMemKB = collectgarbage("count") - mem0
local FDB = ForeverDB

-- 3. Load Runepath_Data (using its real .toc order!)
local rpdFiles = parseTocLuaFiles(RP_DATA_OUT .. "Runepath_Data.toc")
local rpdBytes = dirLuaSize(RP_DATA_OUT, rpdFiles)
RunepathData = nil
collectgarbage("collect")
mem0 = collectgarbage("count")
t0 = os.clock()
for _, f in ipairs(rpdFiles) do
    assert(loadfile(RP_DATA_OUT .. f))("Runepath_Data", {})
end
local rpdLoadMs = (os.clock() - t0) * 1000
local rpdMemKB = collectgarbage("count") - mem0
local RP = RunepathData
assert(RP and RP.GetQuest and RP.GetItem, "RunepathData API failed to load")

-- 4. Count entities & decode benchmark (100% round-trip validation on quests, sample on others)
local function countKeys(t)
    local c = 0
    for _ in pairs(t or {}) do c = c + 1 end
    return c
end

local lfdQIds = LFD.Ids("quest")
local lfdNIds = LFD.Ids("npc")
local lfdOIds = LFD.Ids("object")
local lfdIIds = LFD.Ids("item")

local rpQIds = RP.Ids("quest")
local rpNIds = RP.Ids("npc")
local rpOIds = RP.Ids("object")
local rpIIds = RP.Ids("item")

-- Validate ALL quests round-trip & compute stats
t0 = os.clock()
local rpQWithXp, rpQWithStart, rpQWithFinish, rpQWithObj, rpQExcl, rpQBread, rpQBlocked, rpQRehomeS, rpQRehomeF = 0, 0, 0, 0, 0, 0, 0, 0, 0
local rpQEmptyTitle = 0
local badCoords = 0
local qZoneConflicts = {}
local qXpGained = 0
local pureBreadSamples = {}
for _, id in ipairs(rpQIds) do
    local q = RP.GetQuest(id)
    assert(q and q.id == id, "Failed to decode quest " .. id)
    if q.title == "" then rpQEmptyTitle = rpQEmptyTitle + 1 end
    if q.xp > 0 then rpQWithXp = rpQWithXp + 1 end
    if #q.start > 0 then rpQWithStart = rpQWithStart + 1 end
    if #q.finish > 0 then rpQWithFinish = rpQWithFinish + 1 end
    if #q.objectives > 0 then rpQWithObj = rpQWithObj + 1 end
    if #q.exclusiveTo > 0 then rpQExcl = rpQExcl + 1 end
    if q.isBreadcrumb then
        rpQBread = rpQBread + 1
        local fdbFl = FDB.qflag and FDB.qflag[id] or ""
        if not fdbFl:find("b", 1, true) and #pureBreadSamples < 12 then
            pureBreadSamples[#pureBreadSamples + 1] = string.format("%d (%s) blockedBy=[%s]", id, q.title, table.concat(q.blockedBy, ","))
        end
    end
    if #q.blockedBy > 0 then rpQBlocked = rpQBlocked + 1 end
    if q.borderRehomed then rpQRehomeS = rpQRehomeS + 1 end
    if q.finishBorderRehomed then rpQRehomeF = rpQRehomeF + 1 end

    -- Compare vs LFD
    local lq = LFD.Quest(id)
    if lq then
        if (lq.xp or 0) == 0 and q.xp > 0 then qXpGained = qXpGained + 1 end
        local fdbQx = FDB.qx and FDB.qx[id]
        if (lq.zone or 0) > 0 and fdbQx and (fdbQx[11] or 0) > 0 and lq.zone ~= fdbQx[11] and #qZoneConflicts < 10 then
            qZoneConflicts[#qZoneConflicts + 1] = string.format("q%d (%s): LFD zone=%d vs FDB zone=%d", id, q.title, lq.zone, fdbQx[11])
        end
    end
end
local decodeAllQMs = (os.clock() - t0) * 1000

-- Validate coords for ALL NPCs & Objects
local npcWithSpawns, npcWithHeights, npcWithFar = 0, 0, 0
for _, id in ipairs(rpNIds) do
    local n = RP.GetNPC(id)
    assert(n and n.id == id, "Failed to decode npc " .. id)
    if next(n.spawns) ~= nil then
        npcWithSpawns = npcWithSpawns + 1
        for _, flat in pairs(n.spawns) do
            for i = 1, #flat - 1, 2 do
                if flat[i] < 0 or flat[i] > 100 or flat[i + 1] < 0 or flat[i + 1] > 100 then
                    badCoords = badCoords + 1
                end
            end
        end
    end
    if n.heights then npcWithHeights = npcWithHeights + 1 end
    if n.farSpawns then npcWithFar = npcWithFar + 1 end
end

local objWithSpawns, objWithHeights, objWithFar = 0, 0, 0
for _, id in ipairs(rpOIds) do
    local o = RP.GetObject(id)
    assert(o and o.id == id, "Failed to decode object " .. id)
    if next(o.spawns) ~= nil then
        objWithSpawns = objWithSpawns + 1
        for _, flat in pairs(o.spawns) do
            for i = 1, #flat - 1, 2 do
                if flat[i] < 0 or flat[i] > 100 or flat[i + 1] < 0 or flat[i + 1] > 100 then
                    badCoords = badCoords + 1
                end
            end
        end
    end
    if o.heights then objWithHeights = objWithHeights + 1 end
    if o.farSpawns then objWithFar = objWithFar + 1 end
end

-- Validate ALL items
local itWithVendor, itWithDrop, itWorldDrop, itLimited, itQuest, itRealKill = 0, 0, 0, 0, 0, 0
local shopKindCounts = {}
for _, id in ipairs(rpIIds) do
    local it = RP.GetItem(id)
    assert(it and it.id == id, "Failed to decode item " .. id)
    if #it.vendors > 0 then itWithVendor = itWithVendor + 1 end
    if #it.drops > 0 then itWithDrop = itWithDrop + 1 end
    if it.worldDrop then itWorldDrop = itWorldDrop + 1 end
    if it.limitedStock then itLimited = itLimited + 1 end
    if it.questItem then itQuest = itQuest + 1 end
    local hasReal = false
    for i = 1, #it.drops do if (it.drops[i].looted or 0) >= 20 then hasReal = true; break end end
    if hasReal then itRealKill = itRealKill + 1 end
    shopKindCounts[it.shopKind] = (shopKindCounts[it.shopKind] or 0) + 1
end

-- LFD XP count for comparison
local lfdQWithXp = 0
for _, id in ipairs(lfdQIds) do
    local q = LFD.Quest(id)
    if q and (q.xp or 0) > 0 then lfdQWithXp = lfdQWithXp + 1 end
end
local fdbQWithXp = 0
for _, r in pairs(FDB.qrw or {}) do
    if type(r) == "table" and (r[2] or 0) > 0 then fdbQWithXp = fdbQWithXp + 1 end
end

-- 5. Spot-checks of ALL real-life session cases!
local checks = {}
local function check(name, ok, detail)
    checks[#checks + 1] = { name = name, ok = ok, detail = detail }
end

local function hasNum(t, v)
    for i = 1, #(t or {}) do if t[i] == v then return true end end
    return false
end

-- Case 1: 1282 They Call Him Smiling Jim
local q1282 = RP.GetQuest(1282)
check("Q1282 Smiling Jim (exclusiveTo + blockedBy)",
    q1282 and hasNum(q1282.exclusiveTo, 1302) and hasNum(q1282.blockedBy, 1302)
        and hasNum(q1282.blockedBy, 1252) and hasNum(q1282.blockedBy, 1253) and hasNum(q1282.blockedBy, 1284),
    q1282 and string.format("excl=[%s] blockedBy=[%s] breadcrumb=%s homeMap=%d",
        table.concat(q1282.exclusiveTo, ","), table.concat(q1282.blockedBy, ","), tostring(q1282.isBreadcrumb), q1282.homeMap) or "MISSING")

-- Case 2: 1203 Jarl Needs a Blade -> 3853 Moonsteel Broadsword
local q1203 = RP.GetQuest(1203)
local i3853 = RP.GetItem(3853)
check("Q1203 / Item 3853 Moonsteel Broadsword",
    q1203 and i3853 and (not i3853.worldDrop) and i3853.shopKind == "craft",
    i3853 and string.format("worldDrop=%s shopKind=%s vendors=%d recipes=%d drops=%d",
        tostring(i3853.worldDrop), i3853.shopKind, #i3853.vendors, #i3853.recipes, i3853.dropCount) or "MISSING")

-- Case 3: 715 Liquid Stone -> 929 Healing Potion (worldDrop!) & 3823 Lesser Invisibility Potion
local q715 = RP.GetQuest(715)
local i929 = RP.GetItem(929)
local i3823 = RP.GetItem(3823)
check("Q715 / Item 929 Healing Potion (worldDrop)",
    q715 and i929 and i929.worldDrop and i929.dropCount > 20,
    i929 and string.format("worldDrop=%s dropCount=%d storedDrops=%d vendors=%d shopKind=%s",
        tostring(i929.worldDrop), i929.dropCount, #i929.drops, #i929.vendors, i929.shopKind) or "MISSING")
check("Q715 / Item 3823 Lesser Invisibility Potion",
    i3823 and (not i3823.worldDrop) and i3823.shopKind == "craft",
    i3823 and string.format("worldDrop=%s shopKind=%s recipes=%d vendors=%d",
        tostring(i3823.worldDrop), i3823.shopKind, #i3823.recipes, #i3823.vendors) or "MISSING")

-- Case 4: 714 Gyro... What? -> 4389 Gyrochronatom (21/23 limitedStock, incl Billibub Cogspinner 5519!)
local i4389 = RP.GetItem(4389)
local lim5519 = i4389 and i4389.limited and i4389.limited[5519]
check("Q714 / Item 4389 Gyrochronatom (vlim 21/23)",
    i4389 and i4389.hasLimitedStock and i4389.limitedCount == 21 and lim5519 and lim5519.stock == 1,
    i4389 and string.format("hasLimitedStock=%s (%d/%d) allLimited=%s billibub5519=%s",
        tostring(i4389.hasLimitedStock), i4389.limitedCount or 0, #i4389.vendors, tostring(i4389.limitedStock),
        lim5519 and (lim5519.stock .. " / " .. lim5519.respawn .. "s") or "NO") or "MISSING")

-- Case 5: 712 Study of the Elements: Rock -> 4628 Bracers of Rock Binding
local q712 = RP.GetQuest(712)
local i4628 = RP.GetItem(4628)
check("Q712 / Item 4628 Bracers of Rock Binding",
    q712 and i4628 and i4628.questItem and (not i4628.worldDrop),
    i4628 and string.format("questItem=%s worldDrop=%s shopKind=%s drops=%d",
        tostring(i4628.questItem), tostring(i4628.worldDrop), i4628.shopKind, #i4628.drops) or "MISSING")

-- Case 6: 98903 The Battle for Darkspear Islands!
local q98903 = RP.GetQuest(98903)
check("Q98903 Darkspear Islands (exclusiveTo + custom zone)",
    q98903 and hasNum(q98903.exclusiveTo, 98904) and hasNum(q98903.exclusiveTo, 98905) and q98903.homeMap == 2524,
    q98903 and string.format("zone=%d homeMap=%d excl=[%s] xp=%d",
        q98903.zone, q98903.homeMap, table.concat(q98903.exclusiveTo, ","), q98903.xp) or "MISSING")

-- Case 7: 194 / 202 Hemet Nesingwary STV
local q194 = RP.GetQuest(194)
local q202 = RP.GetQuest(202)
local n715 = RP.GetNPC(715)
local n715Sp = n715 and n715.spawns and n715.spawns[1434]
check("Q194 / Q202 / NPC 715 Hemet Nesingwary STV",
    q194 and q202 and q194.homeMap == 1434 and n715Sp and #n715Sp >= 2,
    string.format("q194 homeMap=%s, q202 homeMap=%s, npc715@1434=(%.1f,%.1f)",
        tostring(q194 and q194.homeMap), tostring(q202 and q202.homeMap),
        n715Sp and n715Sp[1] or -1, n715Sp and n715Sp[2] or -1))

-- Case 8: 78823 Terror of the Desert Skies (diagnostic!)
local q78823 = RP.GetQuest(78823)
check("Q78823 Terror of the Desert Skies (turn-in NPC 715 in STV!)",
    q78823 and q78823.homeMap == 1418 and q78823.finish[1] and q78823.finish[1].id == 715,
    q78823 and string.format("zone=%d homeMap=%d finish=%s:%d finishBorderRehomed=%s",
        q78823.zone, q78823.homeMap,
        q78823.finish[1] and q78823.finish[1].kind or "?",
        q78823.finish[1] and q78823.finish[1].id or 0,
        tostring(q78823.finishBorderRehomed)) or "MISSING")

-- Case 9: Riverglades custom quests + RunepathFixes
local rgOk = true
local rgParts = {}
for _, qid in ipairs({94889, 94888, 96015, 95219, 95123}) do
    local q = RP.GetQuest(qid)
    if not q or q.homeMap ~= 2548 then rgOk = false end
    rgParts[#rgParts + 1] = string.format("%d:%s", qid, q and q.homeMap or "MISS")
end
local i268346 = RP.GetItem(268346)
local i271657 = RP.GetItem(271657)
check("Riverglades (2548) custom quests + RunepathFixes items",
    rgOk and i268346 and #i268346.objectDrops > 0 and i271657 and #i271657.vendors > 0,
    table.concat(rgParts, " ") .. string.format(" | 268346.objDrops=%d 271657.vendors=%d",
        i268346 and #i268346.objectDrops or 0, i271657 and #i271657.vendors or 0))

-- Case 10: RunepathFixes questNote & questPoint preserved (95986 / 95988)
local fn95988 = RP.GetFixNote(95988)
local fp95986 = RP.GetFixPoint(95986)
check("RunepathFixes questNotes (95988) & questPoints (95986)",
    fn95988 and fn95988.es and fn95988.es ~= "" and fp95986 and fp95986.mapID == 2548,
    string.format("note95988=%s pt95986=%s",
        fn95988 and "OK" or "MISS",
        fp95986 and string.format("map=%d (%.1f,%.1f)", fp95986.mapID, fp95986.x, fp95986.y) or "MISS"))

-- Case 11: Real heights & farSpawns preserved
local anyH = RP.GetHeights("npc", 3547)
local anyF = RP.GetSpawns("npc", 13326)
check("Heights (ihz) & FarSpawns (spfar) API",
    anyH and #anyH > 0 and anyH[1].z ~= nil and anyF and anyF.farSpawns and #anyF.farSpawns > 0,
    string.format("npc3547 heights=%d (z=%s), npc13326 farSpawns=%d",
        anyH and #anyH or 0, anyH and anyH[1] and tostring(anyH[1].z) or "?",
        anyF and anyF.farSpawns and #anyF.farSpawns or 0))

-- Case 12: Flight times & recipes
local ft = RP.GetFlightTime(53, 80)
check("World layer (taxi + ftime + recipes)",
    countKeys(RP.taxi) == 101 and countKeys(RP.ftime) == 1181 and countKeys(RP.recipes) == 2255 and ft ~= nil,
    string.format("taxi=%d ftime=%d recipes=%d ftime(53>80)=%s", countKeys(RP.taxi), countKeys(RP.ftime), countKeys(RP.recipes), tostring(ft)))

-- Read-only QuestieDB file size note (no data loaded/copied)
local qdbBytes = fileSize(ADDONS_DIR .. [[QuestieDB\QuestieDB_Forever.toc]])

-- Build REPORT.md
local passCount = 0
for _, c in ipairs(checks) do if c.ok then passCount = passCount + 1 end end

local out = {}
local function w(s) out[#out + 1] = s end

w("# Runepath_Data — Informe de Compilacion, Validacion y Comparativa")
w("")
w(string.format("- **Build generada:** `%s` (schema `%d`)", RP.VERSION, RP.SCHEMA))
w("- **Estado:** **INACTIVA** (`## LoadOnDemand: 1`, no conectada a `Runepath`)")
w("- **Licencia:** GPL-3.0 limpia (sin archivos crudos de `QuestieDB` copiados)")
w(string.format("- **Fuentes fusionadas:** `LibForeverData %s` + `ForeverDB_Delta %s` + `ForeverDB %s` (%d kills, %d grabaciones) + `QuestVendors_MIT` + `RunepathFixes`",
    tostring(RP.meta.lfdVersion), tostring(RP.meta.deltaVersion), tostring(RP.meta.fdbBuild),
    RP.meta.fdbKills or 0, RP.meta.fdbRecordings or 0))
w("")
w("## 1. Comparativa general (Tamano, Carga, Memoria y Cobertura)")
w("")
w("| Metrica | LibForeverData | ForeverDB | Runepath_Data (Fusionada) |")
w("|---|---:|---:|---:|")
w(string.format("| Tamano Lua en disco | %.2f MB | %.2f MB | **%.2f MB** (%.1fx menos que LFD+FDB) |",
    lfdBytes / 1048576, fdbBytes / 1048576, rpdBytes / 1048576, (lfdBytes + fdbBytes) / rpdBytes))
w(string.format("| Tiempo de carga (LuaJIT) | %.1f ms | %.1f ms | **%.1f ms** (%.1fx mas rapida que FDB) |",
    lfdLoadMs, fdbLoadMs, rpdLoadMs, fdbLoadMs / math.max(rpdLoadMs, 0.1)))
w(string.format("| RAM tras cargar (sin decodificar) | %.1f MB | %.1f MB | **%.1f MB** |",
    lfdMemKB / 1024, fdbMemKB / 1024, rpdMemKB / 1024))
w(string.format("| Misiones (quests) | %d | %d | **%d** |", #lfdQIds, countKeys(FDB.quest), #rpQIds))
w(string.format("| Misiones con XP | %d | %d | **%d** (+%d recuperadas vs LFD) |", lfdQWithXp, fdbQWithXp, rpQWithXp, qXpGained))
w(string.format("| NPCs | %d | %d | **%d** |", #lfdNIds, countKeys(FDB.npc), #rpNIds))
w(string.format("| Objetos | %d | %d | **%d** |", #lfdOIds, countKeys(FDB.obj), #rpOIds))
w(string.format("| Items | %d | %d | **%d** |", #lfdIIds, countKeys(FDB.item), #rpIIds))
w(string.format("| NPCs con spawns | n/d | ~%d | **%d** |", 6896, npcWithSpawns))
w(string.format("| Objetos con spawns | n/d | ~%d | **%d** |", 2044, objWithSpawns))
w(string.format("| Alturas Z reales (`ihz`) | 0 | %d | **%d** (NPC %d + Obj %d) |", countKeys(FDB.ihz), npcWithHeights + objWithHeights, npcWithHeights, objWithHeights))
w(string.format("| Spawns lejanos/evento (`spfar`) | 0 | %d | **%d** (NPC %d + Obj %d) |", countKeys(FDB.spfar), npcWithFar + objWithFar, npcWithFar, objWithFar))
w(string.format("| Items con stock limitado (`vlim`) | 0 | %d vendors | **%d items all-limited** (%d pares invertidos) |", countKeys(FDB.vlim), itLimited, RP.meta.counts.vlimPairs or 0))
w(string.format("| Items marcados `worldDrop` | 0 | no precalculado | **%d** |", itWorldDrop))
w(string.format("| Items con kills reales (>=20) | 0 | si | **%d** |", itRealKill))
w(string.format("| Misiones con `exclusiveTo` (simetrico) | 0 | %d (no sim.) | **%d** |", countKeys(FDB.qx and (function() local t={} for k,v in pairs(FDB.qx) do if v[5] then t[k]=true end end return t end)()), rpQExcl))
w(string.format("| Misiones `isBreadcrumb` | parcial | %d | **%d** |", (function() local c=0 for _,s in pairs(FDB.qflag or {}) do if s:find("b",1,true) then c=c+1 end end return c end)(), rpQBread))
w(string.format("| Misiones con `blockedBy` precalculado | 0 | 0 | **%d** |", rpQBlocked))
w(string.format("| Border-bleed (`start` / `finish`) | 0 | 0 | **%d / %d** |", rpQRehomeS, rpQRehomeF))
w(string.format("| Pasos / Notas (CC BY 4.0) | si | no | **%d pasos / %d notas** |", RP.meta.counts.steps or 0, RP.meta.counts.notes or 0))
w(string.format("| Vuelos (`taxi` / `ftime` / `recipes`) | 0 | si | **%d / %d / %d** |", countKeys(RP.taxi), countKeys(RP.ftime), countKeys(RP.recipes)))
w("")
w(string.format("> Referencia de tamano (sin copiar datos): `QuestieDB/QuestieDB_Forever.toc` pesa **%.2f MB** en disco.", qdbBytes / 1048576))
w("")
w("## 2. Validacion de Integridad (100% de los registros decodificados)")
w("")
w(string.format("- Decodificar **todas** las %d misiones: **%.1f ms** (%.3f ms / mision)", #rpQIds, decodeAllQMs, decodeAllQMs / #rpQIds))
w(string.format("- Misiones con titulo vacio: **%d**", rpQEmptyTitle))
w(string.format("- Coordenadas fuera de rango `[0..100]`: **%d**", badCoords))
w(string.format("- Misiones con inicio / fin / objetivos: **%d / %d / %d**", rpQWithStart, rpQWithFinish, rpQWithObj))
w(string.format("- Items por `shopKind`: vendor=%d, limitedVendor=%d, craft=%d, questItem=%d, worldDrop=%d, fieldDrop=%d, reward=%d, unknown=%d",
    shopKindCounts.vendor or 0, shopKindCounts.limitedVendor or 0, shopKindCounts.craft or 0,
    shopKindCounts.questItem or 0, shopKindCounts.worldDrop or 0, shopKindCounts.fieldDrop or 0,
    shopKindCounts.reward or 0, shopKindCounts.unknown or 0))
w("")
w("## 3. Spot-Checks de Casos Reales (%d/%d PASS)")
out[#out] = string.format("## 3. Spot-Checks de Casos Reales (%d/%d PASS)", passCount, #checks)
w("")
w("| Caso | Estado | Detalle |")
w("|---|---|---|")
for _, c in ipairs(checks) do
    w(string.format("| %s | %s | `%s` |", c.name, c.ok and "PASS" or "FAIL", c.detail))
end
w("")
w("## 4. Muestras de revision (para afinar en la v2 del Baker)")
w("")
w("### Conflictos de zona detectados (`LFD` vs `ForeverDB`, primeros 10)")
for _, s in ipairs(qZoneConflicts) do w("- " .. s) end
if #qZoneConflicts == 0 then w("- Ninguno.") end
w("")
w("### Muestras de `isBreadcrumb` inferidos (no marcados `b` en `ForeverDB.qflag`)")
for _, s in ipairs(pureBreadSamples) do w("- " .. s) end
if #pureBreadSamples == 0 then w("- Ninguno.") end
w("")
w("## 5. Archivos generados en `Runepath_Data/`")
w("")
w("| Archivo | Tamano |")
w("|---|---:|")
for _, f in ipairs(rpdFiles) do
    w(string.format("| `%s` | %.1f KB |", f, fileSize(RP_DATA_OUT .. f) / 1024))
end
w("")

local report = table.concat(out, "\n")
local rf = assert(io.open(BAKER_DIR .. "REPORT.md", "wb"))
rf:write(report)
rf:close()

print(string.format("REPORT written to %sREPORT.md", BAKER_DIR))
print(string.format("Sizes: LFD=%.2f MB | FDB=%.2f MB | Runepath_Data=%.2f MB (%.1fx smaller than LFD+FDB)",
    lfdBytes/1048576, fdbBytes/1048576, rpdBytes/1048576, (lfdBytes+fdbBytes)/rpdBytes))
print(string.format("Load:  LFD=%.1f ms | FDB=%.1f ms | Runepath_Data=%.1f ms (%.1fx faster than FDB)",
    lfdLoadMs, fdbLoadMs, rpdLoadMs, fdbLoadMs/math.max(rpdLoadMs, 0.1)))
print(string.format("RAM:   LFD=%.1f MB | FDB=%.1f MB | Runepath_Data=%.1f MB",
    lfdMemKB/1024, fdbMemKB/1024, rpdMemKB/1024))
print(string.format("Integrity: emptyTitles=%d badCoords=%d decodeAllQ=%.1f ms",
    rpQEmptyTitle, badCoords, decodeAllQMs))
print(string.format("Spot-checks: %d/%d PASS", passCount, #checks))
for _, c in ipairs(checks) do
    print(string.format("  [%s] %s -> %s", c.ok and "PASS" or "FAIL", c.name, c.detail))
end
print("Pure breadcrumb samples (first 6):")
for i = 1, math.min(6, #pureBreadSamples) do print("  " .. pureBreadSamples[i]) end
print("Zone conflicts (first 6):")
for i = 1, math.min(6, #qZoneConflicts) do print("  " .. qZoneConflicts[i]) end
