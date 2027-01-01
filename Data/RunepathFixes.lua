-- =============================================================================
-- Runepath // Curated Quest & Item Gap-Filler (Data/RunepathFixes.lua)
-- Strictly fill-gaps-only: supplies missing vendor/drop/object links, exact
-- summon/use-item coordinates, and concise context notes for custom WoW Forever
-- quests whose item_source rows are not yet present in upstream open datasets.
-- Never overwrites official DB entries once upstream databases add them.
-- =============================================================================

local _, WF = ...

WF.RunepathFixes = {
    -- questID -> { mutuallyExclusiveQuestID, ... }
    -- Supplies missing exclusiveTo links absent from upstream open tables.
    exclusiveQuests = {
        -- [1282] They Call Him Smiling Jim (Theramore) <-> [1302] James Hyal (Wetlands)
        [1282] = { 1302 },
    },

    -- questID -> requiredClasses bitmask (fill-gaps-only when upstream DB has classes = 0)
    -- Bitmask matches WoW classID: 2^(classID-1) (e.g. Shaman classID=7 -> 64)
    questClasses = {
        -- [95753] Challenge of the Desert Wolf (Odd Totem, Tanaris) — Shaman only
        [95753] = 64,
    },

    -- questID -> profession skillID (material/craft profession chains omitted from upstream reqSkill).
    -- Excluded from open-world leveling routes so e.g. Warriors aren't sent 2,400+ yd for Leatherworking.
    professionQuests = {
        -- Leatherworking (165): Wild Leather chain (Feralas, Alliance & Horde)
        [2847] = 165, [2848] = 165, [2849] = 165, [2850] = 165,
        [2851] = 165, [2852] = 165, [2853] = 165, [82657] = 165,
        [2854] = 165, [2855] = 165, [2856] = 165, [2857] = 165,
        [2858] = 165, [2859] = 165, [2860] = 165, [82656] = 165,
    },

    -- itemID -> { vendors = { npcID, ... }, npcDrops = { npcID, ... }, objectDrops = { objID, ... } }
    -- All entity IDs verified directly against spawned WoW Forever Riverglades (map 2548) records.
    itemSources = {
        -- [95988] Goes Down Smooth (Powderfuse Port, Riverglades)
        [271650] = { npcDrops    = { 256807 } },          -- Crawler Spittle -> Shore Crawler
        [271657] = { vendors     = { 260487 } },          -- Fresh Chum -> Gritta Chumwater (Fisherman)
        [271653] = { vendors     = { 260565 } },          -- Goblin Degreaser -> Kor'gar (Engineering Supplies)
        [271654] = { vendors     = { 260560 } },          -- Expired Poison -> Krikshank (Poison Vendor)

        -- [95986 / 96105] King of the Wild Plains (Riverglades)
        [281052] = { npcDrops    = { 263315 } },          -- Ombassa's Hide -> Ombassa

        -- Riverglades World Objects & Named Targets (verified spawns on map 2548)
        [262640] = { objectDrops = { 616740 } },          -- [93787] Feed Satchel -> Feed Satchel
        [265357] = { npcDrops    = { 255906 } },          -- [94533/94679] Snargl's Snout -> Snargl
        [265738] = { npcDrops    = { 258522 } },          -- [94617] Sootfur's Pelt -> Sootfur
        [265806] = { objectDrops = { 620422 } },          -- [94734] Riverweed -> Riverweed
        [265837] = { npcDrops    = { 256881 } },          -- [94768/94890] Kilgar's Head -> Overlord Kilgar
        [266157] = { npcDrops    = { 258588 } },          -- [94842] Jumbo Crawfish Shell -> Jumbo Crawfish
        [266156] = { objectDrops = { 626594 } },          -- [94842] Fresh Manure -> Fresh Manure
        [267266] = { npcDrops    = { 258573, 258574 } },  -- [94842] Mudfin Murloc Head -> Mudfin Oracle / Warrior
        [266251] = { objectDrops = { 622001 } },          -- [94858] Discarded Doll -> Discarded Doll
        [266889] = { npcDrops    = { 259056 } },          -- [94926] Komuk's Warmaul -> Komuk
        [268345] = { npcDrops    = { 255901 } },          -- [95121] Sand Crawler Meat -> Sand Crawler
        [268346] = { objectDrops = { 629451 } },          -- [95123] Eastsea Powder Keg -> Powder Keg
        [268506] = { npcDrops    = { 257861 } },          -- [95124] Lamora's Loot -> Admiral Lamora
        [268536] = { objectDrops = { 629484 } },          -- [95156] Bundle of Hay -> Hay Bale
        [271892] = { objectDrops = { 649094 } },          -- [95183/96027] Good Rock -> Rock Pile
        [268586] = { npcDrops    = { 260235 } },          -- [95254] Trapclaw's Pincer -> Trapclaw
        [274975] = { objectDrops = { 654618 } },          -- [95426] Rog'mar Supply Crate -> Rog'mar Supply Crate
        [265750] = { npcDrops    = { 256899 } },          -- [95427/95562] Chogg's Head -> Chogg'Zac
        [265751] = { npcDrops    = { 256899 } },          -- [95427/95562] Zac's Head -> Chogg'Zac
        [269351] = { npcDrops    = { 256891 } },          -- [95433] Executioner's Mace -> Executioner Morg
        [271431] = { objectDrops = { 645233 } },          -- [95561] Fresh Apple -> Fresh Apple
        [268581] = { npcDrops    = { 260211 } },          -- [95882] Scoutmaster's Eye -> Scoutmaster Vargas
        [271425] = { npcDrops    = { 263071 } },          -- [95912] Blademaster's Banner -> Blademaster Kaijo
        [271432] = { npcDrops    = { 259267, 259263 } },  -- [95913] Coyote Pelt -> Plains Coyote / Coyote Prowler
        [271612] = { npcDrops    = { 263141 } },          -- [95935] Head of Scaldaron -> Scaldaron
        [271613] = { npcDrops    = { 263141 } },          -- [95936] Head of Scaldaron -> Scaldaron
        [271620] = { objectDrops = { 645449 } },          -- [95943] Foreman's Crate -> Foreman's Crate
        [271823] = { objectDrops = { 648994 } },          -- [95975] Wildflower -> Wildflower
        [271778] = { npcDrops    = { 263348 } },          -- [95984/96104] Intact Tallstrider Beak -> Roving Tallstrider
        [271828] = { npcDrops    = { 263380 } },          -- [95991/95992] Ghostmaw's Fang -> Ghostmaw
        [271877] = { objectDrops = { 645516 } },          -- [96009] Wood Bundle -> Bundle of Wood
        [271793] = { npcDrops    = { 259269, 263343 } },  -- [96107] Plains Buzzard Feather -> High/Low Plains Buzzard
        [271776] = { npcDrops    = { 263307 } },          -- [96108] Glade Viper Venom -> Glade Viper
        [272190] = { npcDrops    = { 263749 } },          -- [96126] Gronok's Key -> Gronok the Butcher
        [278868] = { objectDrops = { 668295 } },          -- [97884] Tremayne Family Blacksmithing Techniques
        [263972] = { npcDrops    = { 256433 } },          -- [93788] Woodworker's Axe -> Woodworker
        [266424] = { objectDrops = { 623246 } },          -- [94879] Twilight Page -> Twilight Page

        -- Zone 16593 (Highlands / Nimbus custom WoW Forever zone)
        [251918] = { npcDrops    = { 250926 } },          -- [92473] Scrawny Ursera Claw -> Scrawny Ursera
        [252661] = { npcDrops    = { 251966 } },          -- [92550] Commander Cyclas's Head -> Commander Cyclas
        [252665] = { npcDrops    = { 251115 } },          -- [92470] Head of Urs'anah -> Urs'anah
        [253591] = { objectDrops = { 578937 } },          -- [92682] Ripe Stormapple -> Ripe Stormapple
        [253595] = { objectDrops = { 578959 } },          -- [92683] Flutterfly Dust -> Flutterfly Dust
        [254871] = { objectDrops = { 617704 } },          -- [93927] Bloody Note -> Bloody Note
        [255658] = { objectDrops = { 616907 } },          -- [93740] Al'Aketh Windstone Charm -> Windstone
        [257107] = { npcDrops    = { 253283 } },          -- [92850] Shriekling Matriarch's Head -> Shriekling Matriarch
        [257128] = { objectDrops = { 613238 } },          -- [93160] Zephyrseed -> Zephyrseed Cone
        [257941] = { npcDrops    = { 254588 } },          -- [93317] Windsong Crawler Meat -> Windsong Crawler
        [257942] = { npcDrops    = { 254589 } },          -- [93318] Vulgara's Head -> Vulgara the Insatiable
        [257945] = { objectDrops = { 616907 } },          -- [93319] Pilfered Windstone -> Windstone
        [258772] = { objectDrops = { 616907 } },          -- [93552] Windstone Cluster -> Windstone
        [262357] = { npcDrops    = { 251676 } },          -- [93736] Wind Hollow Essence -> Wind Hollow
        [263493] = { objectDrops = { 617839 } },          -- [93951] Hippogryph Down -> Hippogryph Down
        [265105] = { objectDrops = { 619450 } },          -- [94485] Lady's Tear Moss -> Lady's Tear Moss
        [265475] = { npcDrops    = { 264713, 253622 } },  -- [94488] Commander Haalien's Severed Head -> Commander Haalien
        [266433] = { objectDrops = { 623295 } },          -- [94896] Abandoned Belongings -> Abandoned Belongings
        [266434] = { npcDrops    = { 259013 } },          -- [94897] Resaan's Heirloom -> Resaan Nimbuswalker

        -- Zone 16651 (Valley of Bones, Lv 38-45)
        [255657] = { objectDrops = { 607123, 607122 } },  -- [96010] Pylon Shard -> Pylon Shard
        [255945] = { objectDrops = { 587276 } },          -- [93041] Accursed Skull -> Accursed Skull
        [259893] = { npcDrops    = { 253394 } },          -- [93574] Corpsefeeder's Carapace -> Corpsefeeder

        -- Dun Morogh (Zone 1)
        [280413] = { objectDrops = { 672508 } },          -- [98321] Flintfire's Shipment -> Flintfire's Shipment
        [286325] = { npcDrops    = { 276009 } },          -- [99161] Avala's Core -> Avala
        [286358] = { objectDrops = { 695222 } },          -- [99162] Coalbeard's Rifle -> Coalbeard's Rifle
        [286359] = { objectDrops = { 695223 } },          -- [99162] Sunhammer's Rifle -> Sunhammer's Rifle
        [286360] = { objectDrops = { 695277 } },          -- [99162] Stoneanvil's Rifle -> Stoneanvil's Rifle

        -- Wetlands (Zone 11)
        [279821] = { objectDrops = { 670773, 670771 } },  -- [98197] Khaz Modan Timber -> Khaz Modan Timber
        [279822] = { objectDrops = { 670774 } },          -- [98197] Khaz Modan Iron -> Khaz Modan Iron
        [280132] = { objectDrops = { 671931 } },          -- [98246] Perfect Razormaw Egg -> Razormaw Egg
        [280330] = { npcDrops    = { 271336 } },          -- [98283] Carnage's Head -> Carnage
        [280369] = { objectDrops = { 672330 } },          -- [98293] Dragonmaw Armaments -> Dragonmaw Armaments
        [280395] = { npcDrops    = { 271338 } },          -- [98310] Heart of Ados -> Ados
        [280396] = { npcDrops    = { 271460 } },          -- [98310] Heart of Modr -> Modr
        [280397] = { npcDrops    = { 271462 } },          -- [98310] Heart of Golm -> Golm
        [280398] = { npcDrops    = { 271458 } },          -- [98310] Heart of Neru -> Neru

        -- Elwynn Forest (Zone 12)
        [247805] = { objectDrops = { 561159 } },          -- [91725] Stolen Enchanting Supplies -> Stolen Enchanting Supplies
        [247813] = { objectDrops = { 562103 } },          -- [91733] Waterlogged Saw -> Waterlogged Saw
        [247816] = { objectDrops = { 562114 } },          -- [91732] Mining Tools -> Mining Tools
        [247817] = { objectDrops = { 562105 } },          -- [91733] Waterlogged Axe -> Waterlogged Axe
        [247818] = { objectDrops = { 562106 } },          -- [91733] Waterlogged Toolbox -> Waterlogged Toolbox
        [247839] = { objectDrops = { 83763 } },           -- [91743] Stolen Book -> Stolen Books

        -- Durotar (Zone 14)
        [275713] = { objectDrops = { 656180 } },          -- [96822] Raider's Bow -> Raider's Bow
        [275716] = { objectDrops = { 656181 } },          -- [96822] Raider's Battleaxe -> Raider's Battleaxe
        [275717] = { objectDrops = { 656182 } },          -- [96822] Raider's Shield -> Raider's Shield
        [275718] = { objectDrops = { 656177 } },          -- [96825] Prickly Pear Fruit -> Prickly Pear Fruit
        [277128] = { npcDrops    = { 268530 } },          -- [97223] Bloodtalon Matriarch Eggs -> Bloodtalon Matriarch
        [277135] = { objectDrops = { 660647 } },          -- [97225] Forgotten Loa Idol -> Forgotten Loa Idol
        [277653] = { objectDrops = { 673476 } },          -- [97279] Abandoned Training Weapon -> Abandoned Training Weapon
        [286009] = { npcDrops    = { 275666 } },          -- [99052] Aggor's Belt -> Aggor the Young

        -- The Barrens (Zone 17)
        [253710] = { npcDrops    = { 209797 } },          -- [92706] Bruuz's Dorsal Fin -> Bruuz
        [276070] = { npcDrops    = { 267307 } },          -- [97005] Chol'aruk's Head -> Chol'aruk
        [277277] = { npcDrops    = { 268614 } },          -- [95774] Olgra's Adornments -> Ghost of Olgra

        -- Stranglethorn Vale (Zone 33)
        [277986] = { objectDrops = { 665153 } },          -- [97420] Drum of Crude Oil -> Drum of Crude Oil

        -- Tirisfal Glades (Zone 85)
        [286200] = { npcDrops    = { 1496 } },            -- [99141] Dillinger's Report -> Deathguard Dillinger
        [286201] = { npcDrops    = { 251001 } },          -- [99141] Kristof's Report -> Deathguard Kristof
        [286202] = { npcDrops    = { 10666 } },           -- [99141] Gordo's Report -> Gordo
        [286204] = { objectDrops = { 694732 } },          -- [99142] Tomb Weed -> Tomb Weed
        [286269] = { objectDrops = { 694895 } },          -- [99153] Glowing Crystal Fragment -> Glowing Crystal Fragment
        [286326] = { npcDrops    = { 276020 } },          -- [99156] Riptear's Heart -> Riptear

        -- Mulgore (Zone 215)
        [270302] = { npcDrops    = { 268558 } },          -- [96130] Chakuyak's Pelt -> Chakuyak
        [281035] = { objectDrops = { 673494 } },          -- [98424] Shredder Operation Instructions -> Shredder Operation Instructions
        [281036] = { objectDrops = { 673496 } },          -- [98424] Barrens Operations Best Practices -> Barrens Operations Best Practices
        [286075] = { npcDrops    = { 275767 } },          -- [99080] Herak's Head -> Herak the Pillager

        -- Desolace (Zone 405)
        [255878] = { objectDrops = { 22246, 587299, 422896 } }, -- [93044] Tear of Theradras -> Tear of Theradras
        [256061] = { npcDrops    = { 5397 } },            -- [93045] Uthek's Draenethyst Staff -> Uthek the Wise
        [258774] = { npcDrops    = { 255003 } },          -- [93465] Gimashi's Findings -> Gimashi

        -- Mount Hyjal (Zone 616, Lv 55-60)
        [247889] = { objectDrops = { 562377 } },          -- [91754] Untainted Soil -> Untainted Soil
        [251781] = { npcDrops    = { 251199 } },          -- [92446] Head Scratcher's Scratchers -> Head Scratcher
        [253249] = { objectDrops = { 577731 } },          -- [91794] Horde Flag -> Horde Flag
        [253341] = { npcDrops    = { 261914 } },          -- [92609] Hyjal Owl Feather -> Tainted Hyjal Owl
        [262802] = { objectDrops = { 617262 } },          -- [93825] Moonveil Moss -> Moonveil Moss
        [262803] = { npcDrops    = { 256714 } },          -- [93834] Burrow Beetle Bits -> Burrow Beetle
        [262818] = { objectDrops = { 617265 } },          -- [93831] Bear Berries -> Bear Berries
        [267289] = { objectDrops = { 626685 } },          -- [93759] Scarlet Dart Tuber -> Scarlet Dart Tuber
        [268573] = { npcDrops    = { 260148 } },          -- [92592] Reanimator's Amulet -> Scourge Reanimator
        [268998] = { npcDrops    = { 254131 } },          -- [91883] Omnuron's Spear -> Skylord Omnuron
        [269244] = { objectDrops = { 572028 } },          -- [92011] Calcified Excrement -> Calcified Excrement
        [269920] = { objectDrops = { 644820 } },          -- [95569] Hyjal Owl Egg -> Hyjal Owl Egg
        [272974] = { objectDrops = { 650219 } },          -- [92500] The Jewel of the Horizon -> The Jewel of the Horizon
        [273164] = { objectDrops = { 650902 } },          -- [96252] Tarnished Highfeather Bangle -> Tarnished Highfeather Bangle
        [273304] = { objectDrops = { 651048 } },          -- [96262] Prickly Pinecone -> Prickly Pinecone
        [273322] = { npcDrops    = { 249219 } },          -- [90865] Watcher's Eye -> Barkskin Den Watcher
        [274586] = { npcDrops    = { 249474 } },          -- [92014] Rustleaf Fox Tail -> Rustleaf Fox
        [274617] = { objectDrops = { 653120 } },          -- [92702] Sturdy Tree Branch -> Sturdy Tree Branch
        [274979] = { objectDrops = { 654624 } },          -- [96616] Hyjal Silphium -> Hyjal Silphium
        [275927] = { objectDrops = { 656518 } },          -- [96957] Sun-Bleached Bone -> Sun-Bleached Bonepile
        [275958] = { objectDrops = { 656604 } },          -- [96971] Abandoned Supplies -> Abandoned Supplies
        [276088] = { objectDrops = { 656812 } },          -- [96992] Metal Bracket -> Bracket
        [282028] = { npcDrops    = { 249051 } },          -- [91923] Broken Frond of Celastrus -> Celastrus the Bitter

        -- Remaining Normal World Zones (verified WoW Forever spawns across EK & Kalimdor)
        [262668] = { objectDrops = { 616860 } },          -- [93797] Wind-Infused Bough
        [270435] = { npcDrops    = { 259431 } },          -- [91317] Rudolph Gelhardt's Head -> Rudolph Gelhardt
        [275635] = { objectDrops = { 656100 } },          -- [96782] Blade of House Perenolde
        [275636] = { objectDrops = { 656101 } },          -- [96782] Royal Aegis of Perenolde
        [277267] = { npcDrops    = { 268602 } },          -- [97244] Faladiel's Heart -> Skypriest Faladiel
        [277269] = { npcDrops    = { 268605 } },          -- [97245] Kuramaa's Mask -> Kuramaa
        [279915] = { objectDrops = { 670962 } },          -- [98208] Nord'el
        [280502] = { objectDrops = { 672821 } },          -- [98404] Relic of the Fang
        [280679] = { objectDrops = { 673093 } },          -- [98404] Relic of the Claw
        [280680] = { objectDrops = { 673094 } },          -- [98404] Relic of the Silent Shadow
        [278404] = { objectDrops = { 667676 } },          -- [97617] Pristine Mattock (Badlands)
        [280181] = { npcDrops    = { 5990 } },            -- [87295] Redstone Basilisk Scale (Blasted Lands)
        [219399] = { objectDrops = { 439557 } },          -- [81739] Nightmare Moss (Duskwood)
        [219405] = { objectDrops = { 441113 } },          -- [81737] Ogre Magi Text (Duskwood)
        [219406] = { objectDrops = { 441119 } },          -- [81738] Unhatched Green Dragon Egg (Duskwood)
        [280806] = { objectDrops = { 673206 } },          -- [88756] Stolen Explosives (Wetlands)
        [279934] = { objectDrops = { 671148 } },          -- [98215] Shed Dark Dragonscale (Dustwallow Marsh)
        [280092] = { objectDrops = { 671644 } },          -- [98231] Wyrmtail (Dustwallow Marsh)
        [238057] = { npcDrops    = { 8408 } },            -- [88813] Krellian's Head -> Warlord Krellian (Azshara)
        [238517] = { objectDrops = { 525677 } },          -- [89038] Mark of the Queen (Azshara)
        [280610] = { npcDrops    = { 239939 } },          -- [88809] Lord Sarthiss' Head -> Lord Sarthiss (Azshara)
        [279415] = { npcDrops    = { 270451 } },          -- [8961] Ash of Asharell -> Executor Asharell
        [278398] = { objectDrops = { 665282 } },          -- [86613] Excavation Tools (Loch Modan)
        [280839] = { objectDrops = { 673385 } },          -- [98387] Blackrock Supplies (Redridge)
        [280841] = { objectDrops = { 673399 } },          -- [98387] Stolen Weapon (Redridge)
        [213527] = { npcDrops    = { 267065 } },          -- [79677] Smuggler's Spice Blend -> Syndicate Smuggler (Arathi)
        [253711] = { npcDrops    = { 218032 } },          -- [92707] Goliath's Wristguards -> Witherbark Goliath (Arathi)
        [278462] = { objectDrops = { 667686 } },          -- [92519] Packaged Tonics (Arathi)
        [226698] = { objectDrops = { 456814 } },          -- [84211] Vertically Composited Patch Hampler (Burning Steppes)
        [226699] = { objectDrops = { 456815 } },          -- [84211] Brass-fitted Flam-Tamp Flange (Burning Steppes)
        [219454] = { objectDrops = { 439762 } },          -- [81833] Star Lotus (Hinterlands)
        [219491] = { objectDrops = { 441141 } },          -- [81832] Dreampearl (Hinterlands)
        [279225] = { objectDrops = { 669105 } },          -- [86616] Vilebranch Totem (Hinterlands)
        [279913] = { npcDrops    = { 270772 } },          -- [98203] Ti'ik's Head -> Witch Doctor Ti'ik (Hinterlands)
        [277976] = { objectDrops = { 664122 } },          -- [97277] Gozwin's Mechanic's Log
        [279991] = { objectDrops = { 671154 } },          -- [86784] Dry Branch (Tirisfal)
        [279082] = { objectDrops = { 668493, 668482 } },  -- [97977] Gnarlpine Totem (Teldrassil)
        [280831] = { npcDrops    = { 272034 } },          -- [98392] Hatescreech's Amulet -> Hatescreech (Teldrassil)
        [280832] = { npcDrops    = { 272044 } },          -- [98392] Windmistress Gaedress' Amulet (Teldrassil)
        [280834] = { npcDrops    = { 272046 } },          -- [98392] Witchmother Arysa's Amulet (Teldrassil)
        [281038] = { npcDrops    = { 270196, 270298 } },  -- [98025] Feather of Jai'vhanel -> Jai'vhanel (Darkshore)
        [279389] = { objectDrops = { 670348 } },          -- [98071] Sack of Homebrew Hops (Hillsbrad)
        [279171] = { objectDrops = { 668515 } },          -- [86615] Diplomatic Satchel (Aerie Peak)
        [279229] = { objectDrops = { 669115 } },          -- [86620] Lost Gryphon Egg (Aerie Peak)
        [219514] = { objectDrops = { 439810 } },          -- [81865] Moonroot (Feralas)
        [219515] = { objectDrops = { 439815 } },          -- [81866] Greater Moonstone (Feralas)
        [219518] = { objectDrops = { 441314 } },          -- [81864] Harpy Screed (Feralas)
        [219519] = { objectDrops = { 441312 } },          -- [81863] Mad Keeper's Notes (Feralas)
        [254877] = { npcDrops    = { 222286 } },          -- [92878] Namida's Hoof -> Namida Grimtotem (Feralas)
        [279383] = { objectDrops = { 670338 } },          -- [98069] Stolen Freewind Supplies (Thousand Needles)
        [280417] = { objectDrops = { 672518 } },          -- [87492] Damaged Blue Crystal (Un'Goro)
        [278097] = { npcDrops    = { 269275 } },          -- [97404] Kuroma's Head -> Kuroma (Winterspring)
        [278098] = { npcDrops    = { 269276 } },          -- [97404] Kamuro's Head -> Kamuro (Winterspring)
        [281241] = { npcDrops    = { 7448 } },            -- [92859] Chillwind Chimaera Fur (Winterspring)
        [281242] = { npcDrops    = { 7455 } },            -- [92859] Winterspring Owl Feather (Winterspring)
        [277194] = { objectDrops = { 660730 } },          -- [97237] Trollbane Conquests (Stormwind)
        [277195] = { objectDrops = { 660729 } },          -- [97237] The Forsaken Ally (Stormwind)
        [277196] = { objectDrops = { 660731 } },          -- [97237] Field Accounts of Horde Razings (Stormwind)
        [277197] = { objectDrops = { 660732 } },          -- [97237] Cycles of Morality (Stormwind)
        [277278] = { objectDrops = { 661093 } },          -- [97242] Handful of Cattails (Orgrimmar)
        [277279] = { objectDrops = { 661092 } },          -- [97242] Speargrass Cuttings (Orgrimmar)
        [277952] = { objectDrops = { 661448, 661446, 661449 } }, -- [97326] Smooth Boulder (Orgrimmar)
        [281300] = { objectDrops = { 673933 } },          -- [97291] Blisterweed
        [274289] = { objectDrops = { 457387 } },          -- [96403] Dwarven Heirloom
    },

    -- Exact use-item / summon / exploration trigger coordinates for quests without NPC/object spawns
    questPoints = {
        [155]   = { mapID = 1436, x = 55.7, y = 47.5, name = "The Defias Traitor (Escort)" },
        [870]   = { mapID = 1413, x = 45.0, y = 22.0, name = "The Forgotten Pools (Fissure)" },
        [1448]  = { mapID = 1435, x = 70.0, y = 52.8, name = "Pool of Tears (Sunken Temple)" },
        [2989]  = { mapID = 1425, x = 49.0, y = 65.8, name = "The Altar of Zul" },
        [92914] = { mapID = 2652, x = 43.7, y = 34.7, name = "Shen'dralar Pylon" },
        [93341] = { mapID = 2652, x = 66.2, y = 80.6, name = "Forlorn Gardens Pedestal" },
        [94748] = { mapID = 2548, x = 27.6, y = 39.8, name = "Rog'mar Scout Cages" },
        [94888] = { mapID = 2548, x = 27.5, y = 38.8, name = "Farholde Scout Cages" },
        [95198] = { mapID = 1445, x = 66.3, y = 49.4, name = "Theramore Mage Tower" },
        [95602] = { mapID = 2548, x = 48.2, y = 49.9, name = "Twilight Ritual Circles (Cave)" },
        [95770] = { mapID = 1434, x = 21.7, y = 27.1, name = "The Vile Reef Cave Entrance" },
        [95986] = { mapID = 2548, x = 59.5, y = 53.8, name = "Ombassa (Tallstrider Call)" },
        [96067] = { mapID = 2548, x = 68.2, y = 48.6, name = "G45-B4G (Sleebo Fizzlespout)" },
        [96105] = { mapID = 2548, x = 59.5, y = 53.8, name = "Ombassa (Tallstrider Call)" },
    },

    -- Short contextual tips shown in the Guide HUD for special-mechanic quests
    questNotes = {
        [155] = {
            en = "Escort The Defias Traitor from Sentinel Hill (55.7, 47.5) to the hidden Deadmines hideout, then report to Gryan Stoutmantle.",
            es = "Escolta al Traidor Defias desde Colina del Centinela (55.7, 47.5) hasta la guarida secreta de las Minas de la Muerte y vuelve con Gryan Stoutmantle.",
        },
        [870] = {
            en = "Dive to the bottom of The Forgotten Pools (45.0, 22.0) and swim directly over the bubbling fissure to trigger completion.",
            es = "Bucea hasta el fondo de Las Pozas Olvidadas (45.0, 22.0) y pasa sobre la grieta con burbujas para completar la exploración.",
        },
        [1448] = {
            en = "Swim out into the Pool of Tears (70.0, 52.8) in Swamp of Sorrows above the sunken temple to trigger completion, then return to Brohann Caskbelly.",
            es = "Nada hasta el centro del Charco de Lágrimas (70.0, 52.8) en Pantano de las Penas sobre el templo sumergido y vuelve con Brohann Caskbelly.",
        },
        [2989] = {
            en = "Climb to the top of the Altar of Zul pyramid (49.0, 68.7) in The Hinterlands to trigger completion, then return to Gryphon Master Talonaxe.",
            es = "Sube a lo alto de la pirámide del Altar de Zul (49.0, 68.7) en Tierras del Interior para completar la exploración y vuelve con el Maestro de grifos Talonaxe.",
        },
        [4735] = {
            en = "Loot Rookery Eggs inside Blackrock Spire (LBRS/UBRS rookery room), then return to Tinkee Steamboil.",
            es = "Recoge Huevos de criadero dentro de Cumbre de Roca Negra (sala del criadero en LBRS/UBRS) y vuelve con Tinkee Steamboil.",
        },
        [4941] = {
            en = "Speak with Eitrigg inside Grommash Hold in Orgrimmar, then complete the dialogue with Thrall.",
            es = "Habla con Eitrigg dentro del Fuerte Grommash en Orgrimmar y completa el diálogo con Thrall.",
        },
        [5383] = {
            en = "Defeat Jandice Barov inside Scholomance to loot Krastinov's Bag of Horrors, then turn in outside the instance.",
            es = "Derrota a Jandice Barov dentro de Scholomance para obtener la Bolsa de horrores de Krastinov y entrégala fuera de la mazmorra.",
        },
        [5464] = {
            en = "Interact with Menethil's Gift inside Stratholme, then bring the Soulbound Keepsake to Leonid Barthalomew the Revered (EPL).",
            es = "Interactúa con el Regalo de Menethil dentro de Stratholme y lleva el recuerdo a Leonid Barthalomew el Reverenciado (Tierras de la Peste del Este).",
        },
        [6022] = {
            en = "With all 7 rots in your bags, use the Mortar and Pestle to craft Coagulated Rot, then return to Nathanos Blightcaller.",
            es = "Con los 7 tipos de podredumbre en tus bolsas, usa el Mortero para crear Podredumbre coagulada y vuelve con Nathanos Clamañublo.",
        },
        [6403] = {
            en = "Escort Reginald Windsor through Stormwind Keep to trigger the event with Highlord Bolvar Fordragon.",
            es = "Escolta a Reginald Windsor hasta el Castillo de Ventormenta para completar el evento con el Alto señor Bolvar Fordragon.",
        },
        [6566] = {
            en = "Listen to Thrall's story inside Grommash Hold in Orgrimmar until the quest completes.",
            es = "Escucha la historia de Thrall dentro del Fuerte Grommash en Orgrimmar hasta que se complete la misión.",
        },
        [6627] = {
            en = "Answer Braug Dimspirit's question with \"Neltharion\" (read Legacy of the Aspects in Dor'danil Barrow Den first if needed).",
            es = "Responde \"Neltharion\" a la pregunta de Braug Dimspirit (lee Legado de los Aspectos en el Túmulo de Dor'danil antes si hace falta).",
        },
        [8946] = {
            en = "Speak with Ysida Harmon inside Stratholme (45-min timed run) and deliver Ysida's Locket to Anthion Harmon outside.",
            es = "Habla con Ysida Harmon dentro de Stratholme (contrarreloj de 45 min) y entrega su medallón a Anthion Harmon en la entrada.",
        },
        [92434] = {
            en = "Use the Grimy Key to enter Dalaran's sewers along Lordamere Lake and speak with the Image of Archmage Modera.",
            es = "Usa la Llave mugrienta para entrar en las cloacas de Dalaran junto al Lago Lordamere y habla con la Imagen de la archimaga Modera.",
        },
        [92749] = {
            en = "Bring 10x Rough Dynamite (Engineering or Auction House) to Sprite Jumpsprocket in Stormwind's Dwarven District (61.9, 30.6).",
            es = "Lleva 10x Dinamita gruesa (Ingeniería o Subasta) a Sprite Jumpsprocket en el Distrito de los Enanos de Ventormenta (61.9, 30.6).",
        },
        [92914] = {
            en = "Locate all 3 crystal pylons across Shen'dralas (West, East, and Temple/South; starter pylon ~43.7, 34.7), then report to Mordent Evenshade.",
            es = "Explora los 3 pilones de cristal en Shen'dralas (Oeste, Este y Templo/Sur; pilón inicial ~43.7, 34.7) y vuelve con Mordent Evenshade.",
        },
        [93341] = {
            en = "Investigate the pedestal/shrine in Forlorn Gardens (66.2, 80.6) in Shen'dralas, then return to Mithera at the temple.",
            es = "Investiga el pedestal/santuario en Jardines Abandonados (66.2, 80.6) en Shen'dralas y vuelve con Mithera en el templo.",
        },
        [94748] = {
            en = "Collect Twilight Keys from enemies in Twilight's Shroud (Riverglades) and unlock 5 Rog'mar Scout cages (~27.6, 39.8).",
            es = "Consigue Llaves Crepusculares en el Velo del Crepúsculo (Riverglades) y libera a 5 exploradores Rog'mar (~27.6, 39.8).",
        },
        [94888] = {
            en = "Collect Twilight Keys from Twilight Champions in Twilight's Shroud (Riverglades) and free 5 Farholde Scouts (~27.5, 38.8).",
            es = "Consigue Llaves Crepusculares en el Velo del Crepúsculo (Riverglades) y libera a 5 exploradores Farholde (~27.5, 38.8).",
        },
        [95198] = {
            en = "Use the SI:7 Disguise Kit outside the Theramore Mage Tower (66.3, 49.4), climb to the top floor to eavesdrop, then return to Sully McCleary (63.5, 42.3).",
            es = "Usa el Kit de disfraz de IV:7 antes de entrar en la Torre de Magos de Theramore (66.3, 49.4), sube arriba para espiar y vuelve con Sully McCleary (63.5, 42.3).",
        },
        [95602] = {
            en = "Enter the Twilight cave beneath Sunnyglade (Riverglades) and destroy 5 purple Twilight Ritual Circles (~48.2, 49.9).",
            es = "Entra en la cueva Crepuscular bajo Claro Soleado (Riverglades) y destruye 5 círculos rituales morados (~48.2, 49.9).",
        },
        [95770] = {
            en = "Swim down to the underwater cave entrance of The Drowned City at The Vile Reef (21.7, 27.1) in STV, then return to Kin'weelay.",
            es = "Bucea hasta la cueva submarina de La Ciudad Ahogada en El Arrecife Vil (21.7, 27.1) en Vega de Tuercespina y vuelve con Kin'weelay.",
        },
        [3520] = {
            en = "Use Yeh'kinya's Bramble on Vale Screecher corpses in Feralas (approx. 46,40–58,58) to summon and speak with 3 Screecher Spirits, then turn in at Yeh'kinya in Tanaris.",
            es = "Usa Zarza de Yeh'kinya sobre cadáveres de Aulladores del valle en Feralas (aprox. 46,40–58,58) para invocar y hablar con 3 espíritus, y entrega luego en Yeh'kinya (Tanaris).",
        },
        [95988] = {
            en = "Buy Fresh Chum (Gritta Chumwater), Goblin Degreaser (Kor'gar) and Expired Poison (Krikshank) in Powderfuse Port.",
            es = "Compra Carnaza fresca (Gritta Chumwater), Desengrasante goblin (Kor'gar) y Veneno caducado (Gritopincho) en Puerto Polvofusil.",
        },
        [95986] = {
            en = "Use the Tallstrider Call whistle on the lion hilltop (59.5, 53.8) to summon Ombassa (Lv41 Elite; no Skinning required).",
            es = "Usa el silbato Reclamo de zancudo en la colina de los leones (59.5, 53.8) para invocar a Ombassa (Élite 41; no requiere Desuello).",
        },
        [96105] = {
            en = "Use the Tallstrider Call whistle on the lion hilltop (59.5, 53.8) to summon Ombassa (Lv41 Elite; no Skinning required).",
            es = "Usa el silbato Reclamo de zancudo en la colina de los leones (59.5, 53.8) para invocar a Ombassa (Élite 41; no requiere Desuello).",
        },
    },
}
