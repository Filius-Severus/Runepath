# Runepath_Data — Informe de Compilacion, Validacion y Comparativa

- **Build generada:** `2026.12.27.1` (schema `1`)
- **Estado:** **INACTIVA** (`## LoadOnDemand: 1`, no conectada a `Runepath`)
- **Licencia:** GPL-3.0 limpia (sin archivos crudos de `QuestieDB` copiados)
- **Fuentes fusionadas:** `LibForeverData 2026.11.2` + `ForeverDB_Delta 2026.12.1` + `ForeverDB 2026-12-26` (322773 kills, 72 grabaciones) + `QuestVendors_MIT` + `RunepathFixes`

## 1. Comparativa general (Tamano, Carga, Memoria y Cobertura)

| Metrica | LibForeverData | ForeverDB | Runepath_Data (Fusionada) |
|---|---:|---:|---:|
| Tamano Lua en disco | 3.86 MB | 17.59 MB | **7.33 MB** (2.9x menos que LFD+FDB) |
| Tiempo de carga (LuaJIT) | 9.0 ms | 342.0 ms | **16.0 ms** (21.4x mas rapida que FDB) |
| RAM tras cargar (sin decodificar) | 3.9 MB | 82.5 MB | **10.3 MB** |
| Misiones (quests) | 5967 | 6357 | **6308** |
| Misiones con XP | 4862 | 3722 | **4989** (+80 recuperadas vs LFD) |
| NPCs | 15310 | 15114 | **15369** |
| Objetos | 10733 | 12608 | **12522** |
| Items | 25924 | 32349 | **27176** |
| NPCs con spawns | n/d | ~6896 | **9589** |
| Objetos con spawns | n/d | ~2044 | **7632** |
| Alturas Z reales (`ihz`) | 0 | 1064 | **1064** (NPC 843 + Obj 221) |
| Spawns lejanos/evento (`spfar`) | 0 | 67 | **67** (NPC 54 + Obj 13) |
| Items con stock limitado (`vlim`) | 0 | 296 vendors | **265 items all-limited** (1038 pares invertidos) |
| Items marcados `worldDrop` | 0 | no precalculado | **4855** |
| Items con kills reales (>=20) | 0 | si | **2441** |
| Misiones con `exclusiveTo` (simetrico) | 0 | 717 (no sim.) | **726** |
| Misiones `isBreadcrumb` | parcial | 231 | **1144** |
| Misiones con `blockedBy` precalculado | 0 | 0 | **1703** |
| Border-bleed (`start` / `finish`) | 0 | 0 | **190 / 203** |
| Pasos / Notas (CC BY 4.0) | si | no | **2415 pasos / 0 notas** |
| Vuelos (`taxi` / `ftime` / `recipes`) | 0 | si | **101 / 1181 / 2255** |

> Referencia de tamano (sin copiar datos): `QuestieDB/QuestieDB_Forever.toc` pesa **17.52 MB** en disco.

## 2. Validacion de Integridad (100% de los registros decodificados)

- Decodificar **todas** las 6308 misiones: **169.0 ms** (0.027 ms / mision)
- Misiones con titulo vacio: **0**
- Coordenadas fuera de rango `[0..100]`: **0**
- Misiones con inicio / fin / objetivos: **6107 / 6131 / 4096**
- Items por `shopKind`: vendor=3294, limitedVendor=265, craft=2191, questItem=2512, worldDrop=4656, fieldDrop=4185, reward=2890, unknown=7183

## 3. Spot-Checks de Casos Reales (13/13 PASS)

| Caso | Estado | Detalle |
|---|---|---|
| Q1282 Smiling Jim (exclusiveTo + blockedBy) | PASS | `excl=[1302] blockedBy=[1252,1253,1284,1302] breadcrumb=true homeMap=1445` |
| Q1203 / Item 3853 Moonsteel Broadsword | PASS | `worldDrop=false shopKind=craft vendors=0 recipes=1 drops=0` |
| Q715 / Item 929 Healing Potion (worldDrop) | PASS | `worldDrop=true dropCount=687 storedDrops=30 vendors=12 shopKind=limitedVendor` |
| Q715 / Item 3823 Lesser Invisibility Potion | PASS | `worldDrop=false shopKind=craft recipes=1 vendors=0` |
| Q714 / Item 4389 Gyrochronatom (vlim 21/23) | PASS | `hasLimitedStock=true (21/23) allLimited=false billibub5519=1 / 10800s` |
| Q712 / Item 4628 Bracers of Rock Binding | PASS | `questItem=true worldDrop=false shopKind=questItem drops=1` |
| Q98903 Darkspear Islands (exclusiveTo + custom zone) | PASS | `zone=16606 homeMap=2524 excl=[98904,98905] xp=3000` |
| Q194 / Q202 / NPC 715 Hemet Nesingwary STV | PASS | `q194 homeMap=1434, q202 homeMap=1434, npc715@1434=(35.7,10.7)` |
| Q78823 Terror of the Desert Skies (turn-in NPC 715 in STV!) | PASS | `zone=3 homeMap=1418 finish=npc:715 finishBorderRehomed=true` |
| Riverglades (2548) custom quests + RunepathFixes items | PASS | `94889:2548 94888:2548 96015:2548 95219:2548 95123:2548 | 268346.objDrops=1 271657.vendors=1` |
| RunepathFixes questNotes (95988) & questPoints (95986) | PASS | `note95988=OK pt95986=map=2548 (59.5,53.8)` |
| Heights (ihz) & FarSpawns (spfar) API | PASS | `npc3547 heights=1 (z=34), npc13326 farSpawns=1` |
| World layer (taxi + ftime + recipes) | PASS | `taxi=101 ftime=1181 recipes=2255 ftime(53>80)=357` |

## 4. Muestras de revision (para afinar en la v2 del Baker)

### Conflictos de zona detectados (`LFD` vs `ForeverDB`, primeros 10)
- q545 (Dalaran Patrols): LFD zone=267 vs FDB zone=36
- q6031 (Runecloth): LFD zone=1769 vs FDB zone=1216
- q6032 (Sacred Cloth): LFD zone=1769 vs FDB zone=1216
- q8181 (Confront Yeh'kinya): LFD zone=1977 vs FDB zone=19
- q8467 (Feathers for Nafien): LFD zone=361 vs FDB zone=1769
- q8469 (Beads for Salfa): LFD zone=361 vs FDB zone=1769
- q83934 (Show Me the Money!): LFD zone=33 vs FDB zone=35
- q91741 (Nibbled-On Book): LFD zone=12 vs FDB zone=24
- q91743 (Rascally Rodents): LFD zone=12 vs FDB zone=9
- q91745 (Mining Consultant): LFD zone=12 vs FDB zone=9

### Muestras de `isBreadcrumb` inferidos (no marcados `b` en `ForeverDB.qflag`)
- 5 (Jitters' Growling Gut) blockedBy=[93]
- 8 (A Rogue's Deal) blockedBy=[590]
- 26 (A Lesson to Learn) blockedBy=[29]
- 27 (A Lesson to Learn) blockedBy=[28]
- 32 (Rise of the Silithid) blockedBy=[4494]
- 35 (Further Concerns) blockedBy=[37]
- 36 (Westfall Stew) blockedBy=[38]
- 39 (Deliver Thomas' Report) blockedBy=[46,59]
- 40 (A Fishy Peril) blockedBy=[35]
- 65 (The Defias Brotherhood) blockedBy=[132]
- 66 (The Legend of Stalvan) blockedBy=[67]
- 68 (The Legend of Stalvan) blockedBy=[69]

## 5. Archivos generados en `Runepath_Data/`

| Archivo | Tamano |
|---|---:|
| `Store.lua` | 3.1 KB |
| `Data_Quests.lua` | 731.2 KB |
| `Data_Npcs.lua` | 615.0 KB |
| `Data_Objects.lua` | 368.7 KB |
| `Data_Items_1.lua` | 3123.5 KB |
| `Data_Items_2.lua` | 611.4 KB |
| `Data_Spawns_N.lua` | 1061.1 KB |
| `Data_Spawns_O.lua` | 489.5 KB |
| `Data_Steps.lua` | 259.4 KB |
| `Data_World.lua` | 235.1 KB |
| `API.lua` | 12.8 KB |
