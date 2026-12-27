# RunepathDataBaker

Compilador determinista en LuaJIT que fusiona las bases de datos abiertas de WoW Forever en un unico addon nativo de Runepath (`Runepath_Data`), sin copiar archivos crudos de `QuestieDB` (mantiene licencia GPL-3.0 limpia para GitHub y CurseForge).

## Fuentes que fusiona (bitmask `src`)
1. `0x01` `LibForeverData` (GPL-3.0 / CC BY 4.0)
2. `0x02` `Runepath/Data/ForeverDB_Delta.lua` (GPL-3.0)
3. `0x04` `ForeverDB` (GPL-3.0 — incluye kills reales de DropTables, grabaciones in-game, alturas Z `ihz`, `spfar`, `vlim`, `qx`, `qflag`, `taxi`, `ftime`, `recipe`, `zbord`)
4. `0x08` `Runepath/Data/QuestVendors_MIT.lua` (MIT, `shagu/pfQuest`)
5. `0x10` `Runepath/Data/RunepathFixes.lua` (GPL-3.0 — siempre gana)

## Uso
```powershell
& "C:\Users\baalw\AppData\Local\Programs\LuaJIT\bin\luajit.exe" bake.lua
& "C:\Users\baalw\AppData\Local\Programs\LuaJIT\bin\luajit.exe" compare.lua
```

## Estado
`Runepath_Data` tiene `## LoadOnDemand: 1` y **no esta activado** en `Runepath`.
