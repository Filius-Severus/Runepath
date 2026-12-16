<p align="center">
  <img src="assets/runepath_logo.png" alt="Runepath Leveling Guide" width="260" />
</p>

<h3 align="center">Dynamic 3D Leveling &amp; Navigation Companion for World of Warcraft: Forever</h3>

<p align="center">
  <a href="https://discord.gg/gpDjnup49x"><img src="https://img.shields.io/badge/Discord-Join_Community-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Join Discord" /></a>
  <a href="https://www.curseforge.com/wow/addons/runepath-leveling-guide"><img src="https://img.shields.io/badge/CurseForge-Runepath-F16436?style=for-the-badge&logo=curseforge&logoColor=white" alt="CurseForge" /></a>
  <img src="https://img.shields.io/badge/Version-1.0.0--beta-2ECC71?style=for-the-badge" alt="Version 1.0.0-beta" />
  <img src="https://img.shields.io/badge/WoW_Forever-Interface_16001-E0B450?style=for-the-badge" alt="WoW Forever 16001" />
  <img src="https://img.shields.io/badge/Languages-10_Built--in-F59E0B?style=for-the-badge" alt="10 Languages" />
  <img src="https://img.shields.io/badge/License-GPL--3.0-22C55E?style=for-the-badge" alt="GPL-3.0" />
</p>

---

**Runepath Leveling Guide** is a free, open-source, **dynamic 3D leveling guide, World Map overlay & gear advisor** built for **World of Warcraft: Forever**. No rigid step-by-step checklists that break when you skip a quest, run a dungeon, or play with friends — Runepath reads your live character and the real 3D terrain of Azeroth to guide you smoothly from level 1 to 60 in **Auto** or **Manual** mode.

> [!NOTE]
> **Open Beta (`v1.0.0-beta`) — Thank You for Testing!**
> Runepath is currently in **active Open Beta**, so some bugs, rough edges, or missing quest details are expected as we polish everything together. Every bug report, screenshot, or suggestion genuinely helps make Runepath better for the whole WoW Forever community — **thank you so much for your patience, help, and collaboration!**
>
> Found a bug or have an idea? Come say hi in our Discord: **https://discord.gg/gpDjnup49x** *(tip: type `/rp log` in-game for quick diagnostics)*.

<p align="center">
  <img src="assets/runepath_promo_en.png" alt="Runepath Leveling Guide Banner" width="840" />
</p>

---

## Key Features

### Dynamic Questing Engine — Auto & Manual Modes
- **1-Click `Auto | Manual` Mode Pill:** Stay in **Auto** for a complete dynamic zone route (automatically hiding obsolete breadcrumbs and pausing new pickups if your Quest Log is full), or switch to **Manual** anytime to accept whichever quests you want while Runepath optimizes your accepted quests in 3D.
- **Live Area, Target & Loot Awareness:** Walk into another quest's area, target a quest mob, or loot a quest item and Runepath promotes it to the top immediately. Overlapping active quests appear live under **Also in this area**.
- **Automatic Quest Shopping List:** When you carry quests requiring tradeable, crafted, or vendor materials, Runepath displays a discreet golden pill with 1-click **Go to Vendor** or **Auction House** routing.
- **Capital City Recommender:** Log in inside a capital with no quests there and Runepath shows a themed recommendation popup highlighting the zones where you already have active quests (or the best zones for your level).
- **4-Tab Command Dashboard (`/rp`):** **Zones** radar with live progress bars, **Active** quests with party announce & `Turn in ready` bar, **Services** finder, and **Settings**.
- **First-Time Welcome & XP/h Strip (`/rp welcome`):** Clean onboarding with live theme previews, plus a discreet `XP/h` & time-to-level strip docked under your Guide HUD.

### True 3D Multi-Floor Pathfinding & Multi-Stage Travel
- **Load-on-Demand 3D Navigation Meshes (`Runepath_Nav`):** Powered by embedded 3D multi-floor HPA* meshes — zero frame stutter, routes follow real roads, gates, bridges, caves, and multi-floor interiors while avoiding steep off-road mountains and cliffs.
- **Live Elevation & Environment Alerts:** Automatically detects when a target or NPC is above you, below you, indoors, or underground with clear **UP / DOWN** indicators.
- **Multi-Stage Travel (Flights, Boats & Zeppelins):** Need an Auction House, Class Trainer, Vendor, or a zone on the other continent? Runepath automatically plots **Flight Master → Boat / Zeppelin → Destination** and advances stages as you land or cross continents.
- **Blizzard 3D Diamond + Resizable HD Arrow + 4 Minimap Trail Styles:** Switch live between **Chevrons »**, **Laser Line**, **Crystals**, and **Tactical —**.

### Atlas Lens — Interactive World Map (`M`) & Minimap
- **Refined Dotted Quest Contours:** Clean, zoom-invariant dotted boundaries and soft translucent fills around real spawn territories.
- **Clustered Spawn Pins & Hover Tooltips:** Shows exact spawn counts, drop percentages, and red danger warnings for high-level/elite camps. Left-click any pin to focus that quest immediately.
- **Full OpenMap Compatibility:** Aligns cleanly with both the default World Map and **OpenMap**.

### Armory Lens, Party Play & 12 Eye-Friendly Themes
- **Armory Lens (Gear Upgrade Advisor):** Detects real gear upgrades for your class/spec on loot, shows a 1-click **Equip** card beside your HUD, adds green upgrade arrows on bag items, and highlights upgrades & best vendor value on quest rewards.
- **Seamless Party Play:** Auto-shares newly accepted quests, announces completed objectives in party chat (combat-safe), and broadcasts current quest progress with one click.
- **12 Eye-Friendly Dark Themes:** **Nebula Void**, **Eternal Night**, **Toxic Fel**, **Inferno Core**, **Frostbite**, **Celestial Sky**, **Crimson Blood**, **Emerald Dream**, **Royal Gold**, **Sakura Blossom**, **Ghost Clear**, and **Pure HUD**.
- **10 Languages Built-In:** `enUS/enGB`, `esES`, `esMX`, `deDE`, `frFR`, `ptBR`, `ruRU`, `koKR`, `zhCN`, and `zhTW`.

---

## Quest Databases (Out-of-the-Box + Recommended Optional Addon)

Runepath uses a **zero-overlap, automatic 3-tier database engine** so you always get the most complete WoW Forever quest data with zero conflicts:

1. **Included Out of the Box (`LibForeverData` + `forever-db 2026.12.1` + `pfQuest` MIT Vendors):** Ready to play immediately with **6,142 WoW Forever quests**, updated objectives/prereqs, spawns, and Classic quest vendor locations for the Shopping List. No separate download required!
2. **Automatic Companion Enrichment — `QuestieDB`:** When installed via the CurseForge App, **[QuestieDB](https://www.curseforge.com/wow/addons/questiedb)** is included automatically as a companion dependency (optional on manual ZIP installs). Runepath detects it automatically (`ForeverDB 2026.12.1 + QuestieDB` in `/rp`) and queries it **strictly to fill missing gaps** — extra item drops/vendors, spawns, and daily community quest fixes — without ever overwriting `forever-db` data.
3. **Live WoW Forever Fallback:** Brand-new server quests not yet in any database are still detected live from your Quest Log with automatic zone-mob name matching.

---

## Installation

1. **Recommended:** Install **Runepath Leveling Guide** via the **CurseForge App** ([CurseForge Project](https://www.curseforge.com/wow/addons/runepath-leveling-guide)). *(Optionally install **QuestieDB** for automatic live gap-filling!)*
2. **Manual Install:** Download the latest `Runepath.zip` release and extract all three folders into:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\
     ├── Runepath
     ├── Runepath_Nav
     └── LibForeverData
   ```
3. Launch **World of Warcraft: Forever** and type **`/rp`** (or click the **`RP`** minimap button).

---

## Slash Commands

| Command | Action |
| :--- | :--- |
| `/rp` | Open or close the **Runepath Command Dashboard** |
| `/rp guide` | Show or hide the compact **Tactical HUD** |
| `/rp welcome` | Reopen the **Welcome & Theme Preview** screen |
| `/rp minimap` | Show or hide the draggable **`RP`** minimap button |
| `/rp reset` | Reset window & HUD positions to default |
| `/rp log` | Open built-in diagnostics for bug reports |

---

## Credits, Special Thanks & Open-Source Licenses

A huge thank-you to the WoW Classic & WoW Forever open-source community whose work makes Runepath possible:

- **QuestieDB Team ([Questie/QuestieDB](https://github.com/Questie/QuestieDB) · [CurseForge](https://www.curseforge.com/wow/addons/questiedb))** — Special thanks to the Questie & QuestieDB authors and contributors for providing an open public runtime library API for WoW Forever addons (`OptionalDeps: QuestieDB`).
- **LibForeverData & forever-db 2026.12.1** — Thanks to the `forever-db` / Polestar community for maintaining the open WoW Forever quest/NPC/item database (GPL-3.0 / CC BY 4.0).
- **Runepath_Nav (Shortest Path Forever)** — Powered by [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) 3D HPA* pathfinding engine & meshes by Cillian Berragan (GPL-3.0-or-later).
- **Classic Quest Vendors** — Extracted from [shagu/pfQuest](https://github.com/shagu/pfQuest) by Eric Mauser (MIT License).
- **Runepath Leveling Guide** — GPL-3.0-or-later by [Filius-Severus](https://github.com/Filius-Severus).

<p align="center">
  <strong>Runepath Leveling Guide — Make it your way.</strong><br/>
  <a href="https://discord.gg/gpDjnup49x">Join our Discord Community</a>
</p>
