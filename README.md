<p align="center">
  <img src="assets/runepath_logo.png" alt="Runepath Leveling Guide" width="260" />
</p>

<h3 align="center">Dynamic 3D Leveling &amp; Navigation Companion for World of Warcraft: Forever</h3>

<p align="center">
  <a href="https://discord.gg/gpDjnup49x"><img src="https://img.shields.io/badge/Discord-Join_Community-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Join Discord" /></a>
  <a href="https://www.curseforge.com/wow/addons/runepath-leveling-guide"><img src="https://img.shields.io/badge/CurseForge-Runepath-F16436?style=for-the-badge&logo=curseforge&logoColor=white" alt="CurseForge" /></a>
  <img src="https://img.shields.io/badge/Version-2.5.0-2ECC71?style=for-the-badge" alt="Version 2.5.0" />
  <img src="https://img.shields.io/badge/WoW_Forever-Interface_16001-E0B450?style=for-the-badge" alt="WoW Forever 16001" />
  <img src="https://img.shields.io/badge/Languages-10_Built--in-F59E0B?style=for-the-badge" alt="10 Languages" />
  <img src="https://img.shields.io/badge/License-GPL--3.0-22C55E?style=for-the-badge" alt="GPL-3.0" />
</p>

---

**Runepath Leveling Guide 2.0** is a **100% standalone**, free, open-source **dynamic 3D leveling guide, World Map overlay &amp; gear advisor** built for **World of Warcraft: Forever**. No external database downloads, no rigid checklists that break when you skip a quest, run a dungeon, or play with friends — Runepath ships with its own unified **`Runepath_Data`** database and reads your live character and the real 3D terrain of Azeroth to guide you smoothly from level 1 to 60.

Found a bug or have an idea? Join our Discord community: **https://discord.gg/gpDjnup49x** *(tip: type `/rp dump` in-game for quick diagnostics)*.

<p align="center">
  <img src="assets/Runepath_01_Hero.png" alt="Meet Runepath" width="900" />
</p>

<p align="center">
  <img src="assets/Runepath_02_Orchestrator.png" alt="Orchestrator and Smart Zones" width="445" />
  <img src="assets/Runepath_03_CommandCenter.png" alt="Quests, Services and Popups" width="445" />
</p>

<p align="center">
  <img src="assets/Runepath_04_Grimoire_Themes.png" alt="Grimoire and 13 Live Themes" width="900" />
</p>

<p align="center">
  <img src="assets/01_Runepath_Dungeon_Update_Hero.png" alt="Runepath 2.5.0 Dungeon Update" width="900" />
</p>

<p align="center">
  <img src="assets/02_Runepath_Dungeon_Workflow.png" alt="Dungeon Quest Workflow" width="445" />
  <img src="assets/03_Runepath_Dungeon_Routing.png" alt="3D Dungeon Routing" width="445" />
</p>

<p align="center">
  <img src="assets/04_Runepath_Dungeon_NPC_Finder.png" alt="Dungeon NPC Finder" width="445" />
  <img src="assets/05_Runepath_Dungeon_Quest_Chains.png" alt="Outdoor Quest Chains" width="445" />
</p>

<p align="center">
  <img src="assets/06_Runepath_Dungeon_Update_Cover.png" alt="Runepath Dungeon Update Cover" width="900" />
</p>

---

## What's New in Runepath 2.5.0 — The Dungeon &amp; High-Precision Navigation Update

- **Complete Dungeon Preparation System (All 35 WoW Forever Dungeons):** Ready for a dungeon run? Runepath now guides you through every dungeon quest and optional outdoor quest chain across all 35 dungeons (Classic + all 9 WoW Forever dungeons). Pick whether you want quick pickups or full chains — Runepath remembers your choice, walks you through each outdoor pre-quest step with clear hints and 1-click quest-item buttons, protects your dungeon quests from being accidentally dropped when you return to normal questing, and sends you straight to the entrance as soon as you're fully loaded.
- **Discreet Collapsible Dungeon Mini-Tab:** Replaced the wide permanent zone dungeon bar with a sleek mini pull-tab tucked cleanly beneath the guide box (complete with the classic Dungeon Portal icon). It stays subtly muted when a dungeon is below your level, unfolds with one click to show all dungeons and available quests in your zone, and tucks neatly back away when you close it.
- **High-Precision 3D Navigation &amp; Real Roads Across All of Azeroth:** Rebuilt the entire world navigation meshes across Eastern Kingdoms, Kalimdor, Riverglades, Mount Hyjal, and Zephras Isle for dramatically sharper terrain accuracy, real roads and city plazas, accurate water/shore detection, and smooth curved routes. Long cross-zone rides, mountain passes, the Thousand Needles Great Lift, ferries, boats, and flight paths now connect cleanly across the entire continent without straight-line mountain cuts or rubber-banding.
- **Zero-Freeze Performance Overhaul:** Eliminated micro-freezes while riding across zones, crossing borders, looting, and killing quest mobs so gameplay stays silky-smooth at full FPS.
- **Full-Clarity Travel Card &amp; Session Persistence:** Heading to a dungeon, capital, flight master, vendor, boat, or party member now shows a clean, full-width Travel Card with zero cut-off text — and remembers your active travel destination across `/reload` and game restarts with zero flicker of the default Blizzard quest tracker.
- **UI, Language &amp; Map Polish:**
  - Auto-detects your game client language on first login (while still letting you switch anytime in Settings).
  - Clicking any `?`, `!`, or objective pin on the World Map or Minimap now routes you immediately — even across zones/continents or while your main guide is paused.
  - Redesigned Paused Card with crisp contrast on every theme and a clean theme-matched Resume button, plus pixel-centered close `X` buttons across every window.
  - Fixed mob hover tooltips so completed objectives never display another mob's progress count, and live kill counts stay 100% in sync.

---

## Previously in Runepath 2.4.2

- **Harbor Pier Routing Fix (`PolyNav`):** Fixed an issue where boat destinations slightly off the edge of wooden piers (such as **Menethil Harbor → Theramore**) snapped to the sloped seabed polygon underneath instead of the pier deck above. Un-Z'd destinations sitting above low seabed geometry now expand the deck search radius to `14 yd` and only swap when height genuinely improves — routing straight down the wooden pier (**`285.0 yd` backtracking underwater → `96.1 yd` across the pier**, `4 pts`, `0` water). Protects docks and piers across all of Azeroth.

---

## Previously in Runepath 2.4.1

- **`Runepath_Data` Database Update (`2026.12.31.1`):** Updated our unified database with **+67,591** additional real kill samples (`377,343` → **`444,934`**), **+231** new items with verified drop rates (`2,644` → **`2,875`**), **+526** new drop sources across **`6,073`** updated items, **+12** newly classified world-drop items (`4,891` → **`4,903`**), **+184** new real 3D Z-heights (**`1,406`** total: `1,104` NPCs & `302` objects, plus `128` refined heights), and **+7** new in-game recordings (`78` → **`85`**) — all in just **`+0.02 MB`** (`7.38 MB` total).
- **Cross-Tile Seam Detour Fix (`PolyNav`):** When two neighboring tiles share multiple linked edges, the pathfinder now always picks the **longest shared seam** instead of stopping at the first short corner edge. Eliminates unnecessary boomerang detours (e.g. Forgotten Coast corpse run in Feralas dropped from **`454.8 yd` → `213.6 yd`**).
- **Elevated NPC Target Height Fix (`NpcFloor`):** Added single-floor destination Z resolution (`GetTargetZ`) so targets sitting on towers, balconies, or platforms route straight up instead of snapping to the ground underneath (e.g. Stormwind Auction House → Flight Master dropped from **`1,613.3 yd` → `180.0 yd`** and **`60.4 ms` → `1.0 ms`**).

---

## Previously in Runepath 2.4.0

- **Standalone 3D Convex-Polygon NavMesh (`PolyNav`) Across All of Azeroth:** Replaces legacy `Runepath_Nav`, `Runepath_NavEK`, and `Runepath_NavKAL` with **`Runepath_PolyEK`** and **`Runepath_PolyKAL`** (DotRecast 3D convex polygons covering Eastern Kingdoms, Kalimdor, Riverglades, Mount Hyjal, and Zephras Isle). Adds `holes_high_res` cave/gate support (including Ironforge Great Gate), multi-floor `softZ` height tracking (Ironforge, Undercity, Stormwind Harbor piers), road preference, and slope/ramp cost weighting so chevrons follow real streets and mountain switchbacks instead of cutting through walls or cliffs.
- **Same-Continent Island Ferry Routing (Feralas):** Detects when you and your target are on opposite sides of the Feathermoon Stronghold channel and routes you to the ferry dock (`Feathermoon Stronghold <-> Forgotten Coast`) instead of drawing a swim line across the ocean, automatically resuming your quest once you cross.
- **5 FPS Indoor Fallback Loop Fix:** Eliminated a critical 12.5 Hz A\* recompute loop triggered on disconnected upper floors where a truncated 2D fallback path sat `< 160 yd` away. Progressive retry backoff (`2.2 s -> 4.4 s -> 8.8 s -> 12 s`) keeps frame rates silky smooth while snapping back to full 3D chevrons in `0.08 s` the moment you step down a floor or move `>= 12 yd`.
- **Field Bug Reporter (`/rp navbug [note]`):** Logs your exact position, Z height, tile, facing, active target, route status, and note into `RunepathDB._navReports` (also supports `/rp navbug list` and `/rp navbug clear`).
- **Wayfinder Optimization & Stability Pass:** Improved XP/time Orchestrator zone scoring for longer stays, stricter over-level/elite filtering and quest overlap handling in `Router`, road/detour ETA accuracy in `Services`, hazard avoidance, and minimap/world-map trail stability.

> **Upgrade Note:** Legacy `Runepath_Nav`, `Runepath_NavEK`, and `Runepath_NavKAL` folders are no longer needed and can be safely removed from your `Interface\AddOns\` folder.

---

## Previously in Runepath 2.3.0

- **`ArmoryLens 2.0` — Built-In `Equip:` Stat Scanner &amp; 21 Spec Profiles:** Scans real Classic/Forever item tooltips (EN + ES, cached per `itemLink`) for Crit%, Spell Crit%, Hit%, Spell Hit%, Dodge%, Parry%, Block%, Block Value, Defense, MP5, AP/RAP, Spell Power, Healing, spell schools (Fire/Frost/Shadow/Nature/Arcane), and weapon DPS/Speed. Now features **21 tailored spec profiles** (Warrior Arms/Fury/Tank, Druid Cat/Bear/Balance/Heal, Mage Fire/Frost/Arcane, etc.) with accurate multi-API talent detection (`GetTalentInfo`, `GetSpecialization`, `GetTalentTabInfo`, and full-tree `C_Traits`).
- **Live Tooltip Upgrade Lines &amp; Clickable Role Pill:** Adds a clean, cached `+X%` / `NEW` (or muted downgrade `%`) line directly on item tooltips across bags, loot, vendors, AH, and chat links. `ArmoryPopup` now shows the active profile as a clickable pill to cycle **`Auto / DPS / Tank / Heal`** live and labels BoE items clearly as **`Bind &amp; Equip`**.
- **New `/rp armory` Test &amp; Diagnostic Commands:** `/rp armory` (status + detected talents), `/rp armory role &lt;auto|dps|tank|heal&gt;`, `/rp armory scan` (list bag upgrades &amp; scores), `/rp armory test [itemLink]` (full stat breakdown), and `/rp armory demo` (preview upgrade card).
- **Settings UI Polish:** Improved top spacing and vertical alignment for the `Animations`, `Language`, and `APPEARANCE &amp; THEMES` header row in `/rp` Settings.

---

## What's New in Runepath 2.2.4

- **Smarter Pre-Accept Danger Check:** Before suggesting a quest pickup in normal mode, `Router` now checks the real target mob level (`maxLvl`). Quests whose mobs are **`>= +4` levels higher** (such as Level 50 *Centipaar* for *Noxious Lair Investigation* at Level 45) are skipped until you are ready, avoiding wasted pickups and quest-log clutter.
- **Off-Zone Objective Detection &amp; Clear Notice:** Added `Engine.GetObjectiveOtherMap` to detect quests that start and turn in locally while their targets live exclusively in another map (such as *Screecher Spirits* -&gt; Feralas). The guide card now clearly shows `Objective in another zone: &lt;Zone&gt;`.
- **Event-Only / Seasonal Vendor Filter:** Excluded Darkmoon Faire and holiday merchants (including `Lhara` in Elwynn Forest) from Shopping List vendor routing so limited event items like *Thick Leather* cleanly fall back to **Auction House / Craft** instead of sending you to an empty field.

---

## What's New in Runepath 2.2.3

- **True Per-Map Yard Scaling in `Router`:** Replaced the fixed `YARDS_PER_PCT = 40` assumption with exact per-map yard scaling from `WF.Nav.MapToWorld` (cached per zone). Distance scoring and town hub cohesion now stay accurate on large zones like Tanaris (`~71.8 yd/%`), Feralas, Barrens, and Stranglethorn Vale instead of underestimating distances by nearly 2x.
- **Anti-Backtrack Safety Guard on Hysteresis (`lockBonus`):** Route lock-on can no longer pull players backward (`> 380 yd`) when another valid quest step is more than twice as close (`< 0.55 * d`) — fixing the Steamwheedle Port vs. Gadgetzan flip-flop.
- **Fresh Route Rebuild on Boat &amp; Flight Arrival:** Forces `Router.Rebuild(false, true)` immediately upon disembarking or entering a new zone before re-evaluating flights, so nearby dock-side pickups are grabbed right away instead of skipped.

---

## What's New in Runepath 2.2.2

- **Smart Hearthstone Advisor &amp; Dynamic 1-Click Button (`RunepathHearthButton`):** Automatically checks whether your Hearthstone (`item:6948`) is ready and genuinely beats **both** walking and flying (or skips a cross-continent boat/zeppelin trip!). Learns custom WoW Forever inn coordinates automatically when you bind or visit your home inn, displays a dynamic combat-safe secure button beside the guide with estimated time saved (`-3m`, `PORT`), and highlights it from the `Action Needed` pill.
- **Disabled Escort Filtering &amp; Accurate `Wayfinder` Pre-Notice:** Added WoW Forever custom escort IDs (`94861`, `94963`) plus event-objective text detection (`go with`, `escort`, `escape`, `rescue`, `follow`, `protect`). When `Escort Quests` is off, incomplete escorts are no longer counted toward zone work or routed, so the *Almost done* pre-notice fires right on time — and any incomplete escorts already in your log now surface inside `Drop off-guide quests` for 1-click cleanup (while keeping completed turn-ins safe).
- **Clean Zone-Leave Action (`Switch &amp; clean`):** Clicking `Go Early` on the `Wayfinder` pre-notice now lists the unfinished local quests from the zone you are leaving and abandons them cleanly when you confirm — **always preserving** completed quests ready to turn in (even across continents).
- **Clear Transport Labels:** Boats, zeppelins, and dungeons/places now display **`Board boat:`**, **`Board zeppelin:`**, and **`Head to`** instead of `Talk to` on the guide card.

---

## What's New in Runepath 2.2.1

- **Brand-New HD Map &amp; Minimap Icon Suite (9 Supersampled Icons):** Replaced the flat monochrome diamond with 9 razor-sharp `128x128` vector-rendered RGBA icons (`rp_pin_kill`, `rp_pin_loot`, `rp_pin_object`, `rp_pin_talk`, `rp_pin_danger`, `rp_pin_accept`, `rp_pin_turnin`, `rp_pin_corpse`, and `rp_halo_prime`). Bold silhouettes, dark outer contours, and rich gradients stay unmistakably readable down to `12 px` over forest, desert sand, and dark stone.
- **Anti-Overlap Distribution, Z-Order &amp; Combined Tooltips:** Large farming camps now spread up to 3 extra well-separated action pins on the World Map with per-quest territory wash tints. Minimap spawns enforce `14 px` anti-overlap spacing. Strict draw order keeps `turnin (?)` &gt; `accept (!)` &gt; `prime/danger` &gt; objectives, and hovering clustered pins shows every nearby quest together in one tooltip.
- **OpenMap &amp; Blizzard 3D Pin Layer Fix:** Anchored the active target pin directly to `ScrollContainer` at `scale = 1.0` (`HIGH` strata, clipped cleanly to viewport bounds) so it always renders crisp above both Blizzard's `WaypointLocationPinTemplate` and OpenMap's stitched waypoint diamond at any zoom level.
- **Meet `Wayfinder` (Renamed from Orchestrator):** Full **Wayfinder** branding across the HUD mode pill (widened cleanly), Command Dashboard tab, onboarding wizard, toast banners, and all 8 built-in locales — plus `/rp wayfinder` and `/rp wf` aliases (keeping `/rp orch` and all `SavedVariables` keys 100% compatible).
- **Tighter Wayfinder Pre-Notice &amp; Smoother Floating Arrow:** The soft *Almost done* toast now counts local turn-ins and only appears when `&lt;= 2` quests remain (`&lt;= 3` if nearly finished), clearly reporting e.g. `1 turn-in + 1 left`. Floating arrow steering now uses a steady `28 yd` forward look-ahead and GPS-like smoothing (`rate = 7.0`, damped on sharp flips, `~1.8°` deadzone) while keeping minimap trail reactivity at `11 yd`.

---

## What's New in Runepath 2.2

- **Massive Startup &amp; Reload Optimization (13x–59x Faster):** Replaced synchronous 15,369-NPC scans on login/reload with unified, frame-sliced async indexing (`DataBridge`, `Services`, `ZoneIndex`, `NavHazards`, `Orchestrator`). First route calculation dropped from **~1,045 ms to ~40 ms**, Orchestrator scan from **~695 ms to ~55 ms**, and `SavedVariables/Runepath.lua` shrank **11x** (from ~901 KB to ~79 KB).
- **Continent-Split Load-on-Demand 3D Navigation:** Split the monolithic 3D mesh bundle into **`Runepath_Nav`** (core engine + roads, 4.37 MB), **`Runepath_NavEK`** (Eastern Kingdoms, 12.65 MB, Load-on-Demand), and **`Runepath_NavKAL`** (Kalimdor, 15.85 MB, Load-on-Demand). WoW now loads only the continent you are standing on (~35 ms load time) with faster 5.5 ms/frame pathfinding budgets.
- **Instant Provisional Chevrons &amp; Off-Mesh Re-Entry Connector:** Navigation chevrons appear immediately while the continent pack finishes loading and seamlessly upgrade to full 3D paths. Taking a shortcut off the mesh now draws a live re-entry connector back to the route corridor instead of hiding your trail.
- **Smarter Travel &amp; Questing Flow:** Talk-only quests (such as *Saving Marshal Ryan*) are no longer deferred behind level-diff filters, and neighboring-zone flights now clearly display the real destination zone (e.g. `Flight -&gt; Burning Steppes (Riverglades)`), fixing the empty trailing `then ` note on quest targets.
- **Safe Gossip Auto-Close &amp; Quest Warnings:** Quest windows close automatically only after a Runepath accept/turn-in batch when nothing remains (never closing vendors, flight masters, or escorts; hold Shift to bypass), plus a 1-line summary when quests remain outside your filters. Added warnings/confirmations for `elite`, `escort`, `grey`, `skipped`, `high`, and `cross-zone` quests.
- **Live Diagnostics &amp; Bug Fixes:** Added `/rp dump clear` and `/rp perf`, fixed a Lua 5.1 `UnitClass` bug in `Engine/Places.lua`, removed an unused variable in `Nav/NavTelemetry.lua`, and updated all 8 locales of the missing-data dialog to list all 5 folders.

---

## What's New in Runepath 2.1

- **New Default Theme — `Grimoire` (`Grimorio`):** Collector's-edition aged vellum parchment, dark walnut bookbinder leather header with double gold filigree, crisp espresso ink typography, fixed brass-trimmed HUD border, and embossed walnut-and-brass mini-buttons. All 12 dark themes remain included and selectable anytime in `/rp` -> Settings.
- **Live 3D NPC Portrait in the Guide HUD (`UI/NpcPortrait.lua`):** Displays a live 3D `PlayerModel` bust of the active NPC inside the HUD's left badge column with a semantic corner pip and automatic fallback to a crisp **`40x40` HD emblem medallion** (crossed swords, `!`, `?`, corpse cross, compass) when no creature model is active or cached.
- **1-Click Vendor Shopping Card (`UI/VendorCard.lua`):** Docks neatly beside the merchant window whenever a vendor sells an item from your Shopping List — showing icons, counts, coin prices, stock status, and explicit 1-click **Buy** buttons (never purchases automatically).
- **High-Contrast World Arrow:** Floating 3D arrow and distance/quest text stay bright antique gold and ivory over the 3D world even when using the light **Grimoire** parchment theme.

---

## Previous Release Highlights (Runepath 2.0)

- **Built-In `Runepath_Data` Engine (Zero External Dependencies):** One unified, Load-on-Demand database (**6,308 quests**, **15,369 NPCs**, **12,522 objects**, **27,176 items**, **101 taxi nodes**, **1,181 flight times**, **2,255 recipes**, real Forever kill drop rates, Z-heights, and limited-stock vendor metadata). **2.9x smaller on disk (7.33 MB), 21x faster to load, and 8x less RAM** than stacking separate databases.
- **Exact EK &amp; Kalimdor Flight Map Calibration:** Live WoW Forever `TaxiFrame` calibration for both Eastern Kingdoms and Kalimdor so flight recommendations pick the exact closest discovered flight master.
- **New WoW Forever Boats &amp; Smart Total-Trip Port Selection:** Supports **Powderfuse Port &lt;-&gt; Steamwheedle Port** (neutral) and **Stormwind Harbor &lt;-&gt; Auberdine** (Alliance), picking the route that minimizes total travel time from player to pier to destination.
- **Strict Zone Parity (Exact Quest Counts):** Orchestrator, Zone Radar, and Router agree on the exact number of playable in-zone quests, cleanly splitting **available now** vs **chain** quests (`+N`), warning before you accept cross-zone turn-ins, holding you in a zone until local turn-ins are finished, and boosting zones before quests turn grey.

---

## Key Features

### Dynamic Questing Engine — Auto, Manual &amp; Orchestrator
- **1-Click `Auto | Manual` Mode Pill:** Stay in **Auto** for a complete dynamic zone route (hiding obsolete breadcrumbs and pausing new pickups if your Quest Log is full), or switch to **Manual** anytime while Runepath optimizes your accepted quests in 3D.
- **Runepath Orchestrator:** Automatically tracks zone progression across Eastern Kingdoms and Kalimdor, finishes ready local turn-ins cleanly before leaving, warns when quests are about to go grey, and alerts you with a confirmation popup before accepting quests that turn in on another zone.
- **Live Area, Target &amp; Loot Awareness:** Walk into another quest's area, target a quest mob, or loot a quest item and Runepath promotes it to the top immediately. Overlapping active quests appear live under **Also in this area**.
- **Automatic Quest Shopping List:** When quests require tradeable, crafted, or vendor materials, Runepath displays a discreet golden pill with 1-click **Go to Vendor** or **Auction House** routing.
- **4-Tab Command Dashboard (`/rp`):** **Zones** radar with live progress bars, **Active** quests with party announce &amp; `Turn in ready` bar, **Services** finder, and **Settings**.
- **First-Time Welcome &amp; XP/h Strip (`/rp welcome`):** Clean onboarding with live theme previews, plus a discreet `XP/h` &amp; time-to-level strip docked under your Guide HUD.

### True 3D Multi-Floor Pathfinding &amp; Multi-Stage Travel
- **Load-on-Demand 3D Navigation Meshes (`Runepath_Nav`):** Embedded 3D multi-floor HPA* meshes — zero frame stutter, routes follow real roads, gates, bridges, caves, and multi-floor interiors while avoiding steep off-road mountains and cliffs.
- **Live Elevation &amp; Environment Alerts:** Automatically detects when a target or NPC is above you, below you, indoors, or underground with clear **UP / DOWN** indicators, backed by baked `Runepath_Data` Z-heights.
- **Multi-Stage Travel (Flights, Boats &amp; Zeppelins):** Need an Auction House, Class Trainer, Vendor, or a zone on the other continent? Runepath plots **Flight Master -&gt; Boat / Zeppelin -&gt; Destination** automatically using calibrated WoW Forever flight maps and cross-continent ports.
- **Blizzard 3D Diamond + Resizable HD Arrow + 4 Minimap Trail Styles:** Switch live between **Chevrons**, **Laser Line**, **Crystals**, and **Tactical**.

### Atlas Lens — Interactive World Map (`M`) &amp; Minimap
- **Refined Dotted Quest Contours:** Clean, zoom-invariant dotted boundaries and soft translucent fills around real spawn territories.
- **Clustered Spawn Pins &amp; Hover Tooltips:** Shows exact spawn counts, real Forever drop percentages, and red danger warnings for high-level/elite camps. Left-click any pin to focus that quest immediately.
- **Full OpenMap Compatibility:** Aligns cleanly with both the default World Map and **OpenMap**.

### Armory Lens, Party Play &amp; 13 Themes
- **Armory Lens (Gear Upgrade Advisor):** Detects real gear upgrades for your class/spec on loot, shows a 1-click **Equip** card beside your HUD, adds green upgrade arrows on bag items, and highlights upgrades &amp; best vendor value on quest rewards.
- **Seamless Party Play:** Auto-shares newly accepted quests, announces completed objectives in party chat (combat-safe), and broadcasts current quest progress with one click.
- **13 Themes (New Default: Grimoire):** **Grimoire** *(parchment, walnut leather &amp; antique brass)*, plus 12 eye-friendly dark themes: **Nebula Void**, **Eternal Night**, **Toxic Fel**, **Inferno Core**, **Frostbite**, **Celestial Sky**, **Crimson Blood**, **Emerald Dream**, **Royal Gold**, **Sakura Blossom**, **Ghost Clear**, and **Pure HUD**.
- **10 Languages Built-In:** `enUS/enGB`, `esES`, `esMX`, `deDE`, `frFR`, `ptBR`, `ruRU`, `koKR`, `zhCN`, and `zhTW`.

---

## Standalone Database (`Runepath_Data`)

Starting with **Runepath 2.0**, everything you need is **bundled directly inside Runepath**:

- **Zero external database addons required** — works completely standalone on both CurseForge and manual ZIP installs.
- **Unified &amp; Load-on-Demand:** `Runepath_Data` loads cleanly in chunks with precomputed flags, real kill drop rates, Z-heights, limited-stock vendor data, and curated WoW Forever fixes (`Data\RunepathFixes.lua`).
- **Live WoW Forever Client Fallback:** Brand-new server quests not yet in any database are still detected live from your Quest Log with automatic zone-mob name matching.
- **Reproducible Open-Source Build:** The database compiler is included in `Tools/RunepathDataBaker/` (`bake.lua`, `compare.lua`).

---

## Installation

1. **Recommended:** Install **Runepath Leveling Guide** via the **CurseForge App** ([CurseForge Project](https://www.curseforge.com/wow/addons/runepath-leveling-guide)) — all 5 bundled folders install automatically with zero extra dependencies.
2. **Manual Install:** Download the latest `Runepath.zip` release and extract all five folders into:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\
     ├── Runepath
     ├── Runepath_Data
     ├── Runepath_Nav
     ├── Runepath_NavEK
     └── Runepath_NavKAL
   ```
3. Launch **World of Warcraft: Forever** and type **`/rp`** (or click the **`RP`** minimap button).

---

## Slash Commands

| Command | Action |
| :--- | :--- |
| `/rp` | Open or close the **Runepath Command Dashboard** |
| `/rp guide` | Show or hide the compact **Tactical HUD** |
| `/rp wayfinder` | Open the **Wayfinder** tab (`/rp wayfinder on`, `off`, `stay`, `cont both/ek/kal`; alias `/rp orch`, `/rp wf`) |
| `/rp db` | Show built-in **`Runepath_Data`** build &amp; hit statistics |
| `/rp pause` | Pause or resume routing, arrows &amp; flight markers |
| `/rp setup` | Reopen the 5-step interactive **Setup Wizard** |
| `/rp lang` | Open the live in-game **Language** switcher |
| `/rp unskip` | Restore all skipped quests and restart the guide (`/rp unskip zone` for current zone) |
| `/rp welcome` | Reopen the **Welcome &amp; Theme Preview** screen |
| `/rp minimap` | Show or hide the draggable **`RP`** minimap button |
| `/rp reset` | Reset window &amp; HUD positions to default |
| `/rp dump` | Save a compact diagnostic snapshot (`/rp dump clear` to reset) |
| `/rp perf` | Print startup &amp; reload performance timings |

---

## Credits &amp; Open-Source Licenses

Runepath is free, open-source software built on the work of the WoW Classic &amp; WoW Forever open-source community. Detailed provenance and licenses for the unified `Runepath_Data` pack are included in `Runepath_Data/LICENSE-DATA.txt` and `Runepath_Data/LICENSE-GPL.txt`.

- **Runepath_Data Open Sources:** Compiled with `Tools/RunepathDataBaker/bake.lua` (GPL-3.0) from open WoW Forever community datasets including [forever-db](https://github.com/foreverfraddons/forever-db) (GPL-3.0), [Polestar / forever-db](https://github.com/fitzforge/polestar/tree/main/forever-db) (GPL-3.0; quest steps &amp; notes CC BY 4.0), Drop Tables (CC BY-SA 4.0), AllTheThings (MIT), LegacyForever (GPL-3.0+), [shagu/pfQuest](https://github.com/shagu/pfQuest) (MIT), InFlight (MIT), cMaNGOS classic-db, VMaNGOS, and curated Runepath fixes. No raw external addon database files are copied verbatim.
- **Runepath_Nav (Shortest Path Forever):** Powered by [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) 3D HPA* pathfinding engine &amp; meshes by Cillian Berragan (GPL-3.0-or-later).
- **Runepath Leveling Guide:** GPL-3.0-or-later by [Filius-Severus](https://github.com/Filius-Severus).

<p align="center">
  <strong>Runepath Leveling Guide — Make it your way.</strong><br/>
  <a href="https://discord.gg/gpDjnup49x">Join our Discord Community</a>
</p>
