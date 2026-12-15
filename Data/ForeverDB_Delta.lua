-- =============================================================================
-- Runepath // forever-db 2026.12.1 Delta Patch (GPL-3.0)
-- Auto-generated from official open-source forever-db 2026.12.1 JSONL tables
-- (https://github.com/Polestar-Guides/polestar/tree/main/forever-db)
-- Applied automatically only when LibForeverData is older than 2026.12.1.
-- =============================================================================
local _, WF = ...
local D = { version = "2026.12.1", quests = {}, npcs = {}, npcRanks = {}, objects = {}, items = {}, npcSpawns = {}, objSpawns = {} }
WF.ForeverDBDelta = D

D.quests[304]={id=304,name="A Grim Task",title="A Grim Task",level=34,minLevel=26,races=4294967373,classes=0,side=1,xp=3350,type=1,zone=11,repeatable=false,start={{kind="npc",id=1071}},finish={{kind="npc",id=1071}},objectives={{kind="item",target=3639,count=1}},prereqs={{quest=472,mode="any",breadcrumb=true}},rewards={{kind="choice",id=2916,count=1},{kind="choice",id=2917,count=1},{kind="rep",id=47,count=350}}}
D.quests[305]={id=305,name="In Search of the Excavation Team",title="In Search of the Excavation Team",level=24,minLevel=21,races=4294967373,classes=0,side=1,xp=975,type=0,zone=11,repeatable=false,start={{kind="npc",id=2096}},finish={{kind="npc",id=1076}},objectives={},prereqs={{quest=98461,mode="any",breadcrumb=true}},rewards={{kind="rep",id=47,count=75}}}
D.quests[339]={id=339,name="Chapter I",title="Chapter I",level=40,minLevel=30,races=0,classes=0,side=0,xp=775,type=0,zone=33,repeatable=false,start={{kind="npc",id=716}},finish={{kind="npc",id=716}},objectives={{kind="item",target=2725,count=1},{kind="item",target=2728,count=1},{kind="item",target=2730,count=1},{kind="item",target=2732,count=1}},prereqs={{quest=338,mode="all",breadcrumb=false}},rewards={{kind="item",id=2756,count=1}}}
D.quests[340]={id=340,name="Chapter II",title="Chapter II",level=40,minLevel=30,races=0,classes=0,side=0,xp=775,type=0,zone=33,repeatable=false,start={{kind="npc",id=716}},finish={{kind="npc",id=716}},objectives={{kind="item",target=2734,count=1},{kind="item",target=2735,count=1},{kind="item",target=2738,count=1},{kind="item",target=2740,count=1}},prereqs={{quest=338,mode="all",breadcrumb=false}},rewards={{kind="item",id=2757,count=1}}}
D.quests[341]={id=341,name="Chapter III",title="Chapter III",level=40,minLevel=30,races=0,classes=0,side=0,xp=775,type=0,zone=33,repeatable=false,start={{kind="npc",id=716}},finish={{kind="npc",id=716}},objectives={{kind="item",target=2742,count=1},{kind="item",target=2744,count=1},{kind="item",target=2745,count=1},{kind="item",target=2748,count=1}},prereqs={{quest=338,mode="all",breadcrumb=false}},rewards={{kind="item",id=2758,count=1}}}
D.quests[342]={id=342,name="Chapter IV",title="Chapter IV",level=40,minLevel=30,races=0,classes=0,side=0,xp=775,type=0,zone=33,repeatable=false,start={{kind="npc",id=716}},finish={{kind="npc",id=716}},objectives={{kind="item",target=2749,count=1},{kind="item",target=2750,count=1},{kind="item",target=2751,count=1}},prereqs={{quest=338,mode="all",breadcrumb=false}},rewards={{kind="item",id=2759,count=1}}}
D.quests[484]={id=484,name="Young Crocolisk Skins",title="Young Crocolisk Skins",level=22,minLevel=18,races=4294967373,classes=0,side=1,xp=1750,type=0,zone=11,repeatable=false,start={{kind="npc",id=2094}},finish={{kind="npc",id=2094}},objectives={{kind="item",target=3397,count=6}},prereqs={{quest=469,mode="any",breadcrumb=true}},rewards={{kind="rep",id=72,count=250}}}
D.quests[536]={id=536,name="Down the Coast",title="Down the Coast",level=30,minLevel=25,races=4294967373,classes=0,side=1,xp=1850,type=0,zone=267,repeatable=false,start={{kind="npc",id=2228}},finish={{kind="npc",id=2228}},objectives={{kind="kill",target=2377,count=10},{kind="kill",target=2376,count=10}},prereqs={{quest=98219,mode="any",breadcrumb=true}},rewards={}}
D.quests[1122]={id=1122,name="Report Back to Fizzlebub",title="Report Back to Fizzlebub",level=44,minLevel=35,races=0,classes=0,side=0,xp=1850,type=0,zone=400,repeatable=false,start={{kind="npc",id=4452}},finish={{kind="npc",id=2498}},objectives={},prereqs={{quest=1120,mode="any",breadcrumb=false},{quest=1121,mode="any",breadcrumb=false}},rewards={}}
D.quests[1148]={id=1148,name="Parts of the Swarm",title="Parts of the Swarm",level=35,minLevel=28,races=8589934770,classes=0,side=2,xp=2750,type=0,zone=400,repeatable=false,start={{kind="item",id=5877}},finish={{kind="npc",id=3428}},objectives={{kind="item",target=5855,count=1},{kind="item",target=5854,count=5},{kind="item",target=5853,count=3}},prereqs={},rewards={{kind="rep",id=530,count=250}}}
D.quests[1462]={id=1462,name="Earth Sapta",title="Earth Sapta",level=4,minLevel=4,races=8589934754,classes=64,side=2,xp=0,type=0,zone=0,repeatable=true,start={{kind="npc",id=5888}},finish={{kind="npc",id=5888}},objectives={},prereqs={{quest=1517,mode="any",breadcrumb=false},{quest=1520,mode="any",breadcrumb=false}},rewards={{kind="item",id=6635,count=1}}}
D.quests[1517]={id=1517,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=8589934754,classes=64,side=2,xp=270,type=0,zone=0,repeatable=false,start={{kind="npc",id=5887}},finish={{kind="npc",id=5891}},objectives={},prereqs={{quest=1516,mode="any",breadcrumb=false},{quest=1519,mode="any",breadcrumb=false},{quest=92466,mode="any",breadcrumb=false},{quest=94373,mode="any",breadcrumb=false}},rewards={}}
D.quests[1518]={id=1518,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=8589934754,classes=64,side=2,xp=450,type=0,zone=0,repeatable=false,start={{kind="npc",id=5891}},finish={{kind="npc",id=5887}},objectives={},prereqs={{quest=1517,mode="any",breadcrumb=false},{quest=1520,mode="any",breadcrumb=false},{quest=92467,mode="any",breadcrumb=false},{quest=94374,mode="any",breadcrumb=false}},rewards={{kind="item",id=5175,count=1}}}
D.quests[1520]={id=1520,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=8589934754,classes=64,side=2,xp=180,type=0,zone=0,repeatable=false,start={{kind="npc",id=5888}},finish={{kind="npc",id=5891}},objectives={},prereqs={{quest=1516,mode="any",breadcrumb=false},{quest=1519,mode="any",breadcrumb=false},{quest=92466,mode="any",breadcrumb=false},{quest=94373,mode="any",breadcrumb=false}},rewards={}}
D.quests[1521]={id=1521,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=8589934754,classes=64,side=2,xp=450,type=0,zone=0,repeatable=false,start={{kind="npc",id=5891}},finish={{kind="npc",id=5888}},objectives={},prereqs={{quest=1517,mode="any",breadcrumb=false},{quest=1520,mode="any",breadcrumb=false},{quest=92467,mode="any",breadcrumb=false},{quest=94374,mode="any",breadcrumb=false}},rewards={{kind="item",id=5175,count=1}}}
D.quests[1525]={id=1525,name="Call of Fire",title="Call of Fire",level=12,minLevel=10,races=8589934754,classes=64,side=2,xp=900,type=0,zone=0,repeatable=false,start={{kind="npc",id=5900}},finish={{kind="npc",id=5900}},objectives={{kind="item",target=5026,count=1},{kind="item",target=6652,count=1}},prereqs={{quest=1524,mode="any",breadcrumb=false}},rewards={{kind="item",id=6636,count=1}}}
D.quests[1639]={id=1639,name="Bartleby the Drunk",title="Bartleby the Drunk",level=10,minLevel=10,races=4294967373,classes=1,side=1,xp=85,type=0,zone=0,repeatable=false,start={{kind="npc",id=6089}},finish={{kind="npc",id=6090}},objectives={},prereqs={},rewards={}}
D.quests[1661]={id=1661,name="The Tome of Nobility",title="The Tome of Nobility",level=40,minLevel=40,races=5,classes=2,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=6171}},finish={{kind="npc",id=6171}},objectives={},prereqs={{quest=4485,mode="any",breadcrumb=true},{quest=4486,mode="any",breadcrumb=true}},rewards={}}
D.quests[4001]={id=4001,name="What Is Going On?",title="What Is Going On?",level=54,minLevel=48,races=8589934770,classes=0,side=2,xp=12600,type=81,zone=1584,repeatable=false,start={{kind="npc",id=9020}},finish={{kind="npc",id=4949}},objectives={{kind="kill",target=9021,count=1}},prereqs={{quest=3982,mode="any",breadcrumb=false}},rewards={{kind="rep",id=76,count=350}}}
D.quests[5542]={id=5542,name="Demon Dogs",title="Demon Dogs",level=56,minLevel=52,races=0,classes=0,side=0,xp=5800,type=0,zone=139,repeatable=false,start={{kind="npc",id=1855}},finish={{kind="npc",id=1855}},objectives={{kind="kill",target=8596,count=20},{kind="kill",target=8597,count=5},{kind="kill",target=8598,count=5}},prereqs={},rewards={}}
D.quests[5543]={id=5543,name="Blood Tinged Skies",title="Blood Tinged Skies",level=56,minLevel=52,races=0,classes=0,side=0,xp=5800,type=0,zone=139,repeatable=false,start={{kind="npc",id=1855}},finish={{kind="npc",id=1855}},objectives={{kind="kill",target=8600,count=30}},prereqs={},rewards={}}
D.quests[5544]={id=5544,name="Carrion Grubbage",title="Carrion Grubbage",level=56,minLevel=52,races=0,classes=0,side=0,xp=5800,type=0,zone=139,repeatable=false,start={{kind="npc",id=1855}},finish={{kind="npc",id=1855}},objectives={{kind="item",target=13853,count=15}},prereqs={},rewards={}}
D.quests[6101]={id=6101,name="Taming the Beast",title="Taming the Beast",level=10,minLevel=10,races=8,classes=4,side=1,xp=850,type=0,zone=0,repeatable=false,start={{kind="npc",id=3601}},finish={{kind="npc",id=3601}},objectives={{kind="kill",target=2043,count=1}},prereqs={{quest=6063,mode="any",breadcrumb=false}},rewards={}}
D.quests[6136]={id=6136,name="The Corpulent One",title="The Corpulent One",level=60,minLevel=56,races=8589934770,classes=0,side=2,xp=6600,type=1,zone=139,repeatable=false,start={{kind="npc",id=11878}},finish={{kind="npc",id=11878}},objectives={{kind="kill",target=11896,count=1}},prereqs={{quest=6022,mode="all",breadcrumb=false},{quest=6042,mode="all",breadcrumb=false},{quest=6133,mode="all",breadcrumb=false}},rewards={{kind="choice",id=17002,count=1},{kind="choice",id=17003,count=1},{kind="choice",id=17004,count=1}}}
D.quests[6501]={id=6501,name="The Dragon's Eye",title="The Dragon's Eye",level=60,minLevel=50,races=4294967373,classes=0,side=1,xp=6600,type=62,zone=1519,repeatable=false,start={{kind="npc",id=1748}},finish={{kind="npc",id=10929}},objectives={},prereqs={{quest=6403,mode="any",breadcrumb=false},{quest=99435,mode="any",breadcrumb=false}},rewards={}}
D.quests[6564]={id=6564,name="Allegiance to the Old Gods",title="Allegiance to the Old Gods",level=22,minLevel=17,races=8589934770,classes=0,side=2,xp=1300,type=81,zone=719,repeatable=false,start={{kind="item",id=16790}},finish={{kind="npc",id=12736}},objectives={},prereqs={},rewards={{kind="rep",id=530,count=150}}}
D.quests[7641]={id=7641,name="The Work of Grimand Elmore",title="The Work of Grimand Elmore",level=60,minLevel=60,races=5,classes=2,side=1,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=928}},finish={{kind="npc",id=1416}},objectives={},prereqs={{quest=7640,mode="any",breadcrumb=false}},rewards={}}
D.quests[8114]={id=8114,name="Control Four Bases",title="Control Four Bases",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=9950,type=41,zone=3358,repeatable=false,start={{kind="npc",id=14983}},finish={{kind="npc",id=14983}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=8105,mode="any",breadcrumb=false}},rewards={{kind="rep",id=509,count=1000}}}
D.quests[8922]={id=8922,name="A Supernatural Device",title="A Supernatural Device",level=60,minLevel=58,races=4294967373,classes=0,side=1,xp=6600,type=0,zone=440,repeatable=false,start={{kind="npc",id=16013}},finish={{kind="npc",id=16014}},objectives={},prereqs={{quest=84147,mode="any",breadcrumb=false},{quest=84148,mode="any",breadcrumb=false},{quest=84149,mode="any",breadcrumb=false},{quest=84150,mode="any",breadcrumb=false},{quest=84151,mode="any",breadcrumb=false},{quest=84152,mode="any",breadcrumb=false},{quest=84153,mode="any",breadcrumb=false},{quest=84154,mode="any",breadcrumb=false},{quest=97447,mode="any",breadcrumb=false}},rewards={}}
D.quests[8923]={id=8923,name="A Supernatural Device",title="A Supernatural Device",level=60,minLevel=58,races=8589934770,classes=0,side=2,xp=6600,type=0,zone=440,repeatable=false,start={{kind="npc",id=16012}},finish={{kind="npc",id=16014}},objectives={},prereqs={{quest=84155,mode="any",breadcrumb=false},{quest=84156,mode="any",breadcrumb=false},{quest=84157,mode="any",breadcrumb=false},{quest=84158,mode="any",breadcrumb=false},{quest=84159,mode="any",breadcrumb=false},{quest=84160,mode="any",breadcrumb=false},{quest=84161,mode="any",breadcrumb=false},{quest=84162,mode="any",breadcrumb=false},{quest=97411,mode="any",breadcrumb=false}},rewards={}}
D.quests[8929]={id=8929,name="In Search of Anthion",title="In Search of Anthion",level=60,minLevel=58,races=4294967373,classes=0,side=1,xp=6600,type=0,zone=139,repeatable=false,start={{kind="npc",id=16013}},finish={{kind="npc",id=16016}},objectives={},prereqs={{quest=84163,mode="any",breadcrumb=false},{quest=84164,mode="any",breadcrumb=false},{quest=84165,mode="any",breadcrumb=false},{quest=84166,mode="any",breadcrumb=false},{quest=84167,mode="any",breadcrumb=false},{quest=84168,mode="any",breadcrumb=false},{quest=84169,mode="any",breadcrumb=false},{quest=84170,mode="any",breadcrumb=false},{quest=97448,mode="any",breadcrumb=false}},rewards={}}
D.quests[8930]={id=8930,name="In Search of Anthion",title="In Search of Anthion",level=60,minLevel=58,races=8589934770,classes=0,side=2,xp=6600,type=0,zone=139,repeatable=false,start={{kind="npc",id=16012}},finish={{kind="npc",id=16016}},objectives={},prereqs={{quest=84171,mode="any",breadcrumb=false},{quest=84172,mode="any",breadcrumb=false},{quest=84173,mode="any",breadcrumb=false},{quest=84174,mode="any",breadcrumb=false},{quest=84175,mode="any",breadcrumb=false},{quest=84176,mode="any",breadcrumb=false},{quest=84177,mode="any",breadcrumb=false},{quest=84178,mode="any",breadcrumb=false},{quest=97412,mode="any",breadcrumb=false}},rewards={}}
D.quests[8960]={id=8960,name="Bodley's Unfortunate Fate",title="Bodley's Unfortunate Fate",level=60,minLevel=58,races=4294967373,classes=0,side=1,xp=1650,type=0,zone=25,repeatable=false,start={{kind="npc",id=16013}},finish={{kind="npc",id=16033}},objectives={},prereqs={{quest=84179,mode="any",breadcrumb=false},{quest=84180,mode="any",breadcrumb=false},{quest=84181,mode="any",breadcrumb=false},{quest=84182,mode="any",breadcrumb=false},{quest=84183,mode="any",breadcrumb=false},{quest=84184,mode="any",breadcrumb=false},{quest=84185,mode="any",breadcrumb=false},{quest=84186,mode="any",breadcrumb=false},{quest=84187,mode="any",breadcrumb=false},{quest=84188,mode="any",breadcrumb=false},{quest=84189,mode="any",breadcrumb=false},{quest=84190,mode="any",breadcrumb=false},{quest=84191,mode="any",breadcrumb=false},{quest=84192,mode="any",breadcrumb=false},{quest=84193,mode="any",breadcrumb=false},{quest=84194,mode="any",breadcrumb=false},{quest=97413,mode="any",breadcrumb=false},{quest=97449,mode="any",breadcrumb=false}},rewards={}}
D.quests[9032]={id=9032,name="Bodley's Unfortunate Fate",title="Bodley's Unfortunate Fate",level=60,minLevel=58,races=8589934770,classes=0,side=2,xp=1650,type=0,zone=25,repeatable=false,start={{kind="npc",id=16012}},finish={{kind="npc",id=16033}},objectives={},prereqs={},rewards={}}
D.quests[9339]={id=9339,name="A Thief's Reward",title="A Thief's Reward",level=60,minLevel=50,races=4294967373,classes=0,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=16817}},finish={{kind="npc",id=16817}},objectives={},prereqs={{quest=9324,mode="all",breadcrumb=false},{quest=9325,mode="all",breadcrumb=false},{quest=9326,mode="all",breadcrumb=false},{quest=9330,mode="all",breadcrumb=false},{quest=9331,mode="all",breadcrumb=false},{quest=9332,mode="all",breadcrumb=false}},rewards={{kind="item",id=23323,count=1}}}
D.quests[9365]={id=9365,name="A Thief's Reward",title="A Thief's Reward",level=60,minLevel=50,races=8589934770,classes=0,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=16818}},finish={{kind="npc",id=16818}},objectives={},prereqs={{quest=9324,mode="all",breadcrumb=false},{quest=9325,mode="all",breadcrumb=false},{quest=9326,mode="all",breadcrumb=false},{quest=9330,mode="all",breadcrumb=false},{quest=9331,mode="all",breadcrumb=false},{quest=9332,mode="all",breadcrumb=false}},rewards={{kind="item",id=23323,count=1}}}
D.quests[78093]={id=78093,name="Return to Delgren",title="Return to Delgren",level=30,minLevel=22,races=5,classes=2,side=1,xp=4600,type=0,zone=0,repeatable=false,start={{kind="object",id=409315}},finish={{kind="npc",id=3663}},objectives={},prereqs={{quest=78092,mode="any",breadcrumb=false}},rewards={}}
D.quests[78124]={id=78124,name="Nar'thalas Almanac",title="Nar'thalas Almanac",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209843,count=1}},prereqs={},rewards={}}
D.quests[78127]={id=78127,name="The Dalaran Digest",title="The Dalaran Digest",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209844,count=1}},prereqs={},rewards={}}
D.quests[78142]={id=78142,name="Bewitchments and Glamours",title="Bewitchments and Glamours",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209845,count=1}},prereqs={},rewards={}}
D.quests[78143]={id=78143,name="Secrets of the Dreamers",title="Secrets of the Dreamers",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209846,count=1}},prereqs={},rewards={}}
D.quests[78145]={id=78145,name="Arcanic Systems Manual",title="Arcanic Systems Manual",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209847,count=1}},prereqs={},rewards={}}
D.quests[78146]={id=78146,name="Goaz Scrolls",title="Goaz Scrolls",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209848,count=1}},prereqs={},rewards={}}
D.quests[78147]={id=78147,name="Crimes Against Anatomy",title="Crimes Against Anatomy",level=20,minLevel=1,races=0,classes=0,side=0,xp=164,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209849,count=1}},prereqs={},rewards={}}
D.quests[78148]={id=78148,name="Runes of the Sorcerer-Kings",title="Runes of the Sorcerer-Kings",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209850,count=1}},prereqs={},rewards={}}
D.quests[78149]={id=78149,name="Fury of the Land",title="Fury of the Land",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=209851,count=1}},prereqs={},rewards={}}
D.quests[78307]={id=78307,name="The Horn of Xelthos",title="The Horn of Xelthos",level=23,minLevel=1,races=12884902111,classes=8,side=0,xp=6900,type=0,zone=0,repeatable=false,start={{kind="object",id=410369}},finish={{kind="object",id=410369}},objectives={},prereqs={{quest=78261,mode="any",breadcrumb=false}},rewards={}}
D.quests[78699]={id=78699,name="The Eye of Bhossca",title="The Eye of Bhossca",level=35,minLevel=25,races=12884902111,classes=8,side=0,xp=6900,type=0,zone=0,repeatable=false,start={{kind="object",id=410369}},finish={{kind="object",id=410369}},objectives={},prereqs={{quest=78676,mode="any",breadcrumb=false}},rewards={}}
D.quests[78823]={id=78823,name="Terror of the Desert Skies",title="Terror of the Desert Skies",level=40,minLevel=26,races=0,classes=0,side=0,xp=1550,type=0,zone=3,repeatable=false,start={{kind="item",id=211269}},finish={{kind="npc",id=715}},objectives={{kind="item",target=211269,count=1}},prereqs={},rewards={}}
D.quests[79091]={id=79091,name="Archmage Antonidas: The Unabridged Autobiography",title="Archmage Antonidas: The Unabridged Autobiography",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={},objectives={{kind="item",target=203754,count=1}},prereqs={},rewards={}}
D.quests[79092]={id=79092,name="Archmage Theocritus' Research Journal",title="Archmage Theocritus' Research Journal",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=203755,count=1}},prereqs={},rewards={}}
D.quests[79093]={id=79093,name="Rumi of Gnomeregan: The Collected Works",title="Rumi of Gnomeregan: The Collected Works",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=208860,count=1}},prereqs={},rewards={}}
D.quests[79094]={id=79094,name="The Lessons of Ta'zo",title="The Lessons of Ta'zo",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={},objectives={{kind="item",target=207972,count=1}},prereqs={},rewards={}}
D.quests[79095]={id=79095,name="The Apothecary's Metaphysical Primer",title="The Apothecary's Metaphysical Primer",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=208185,count=1}},prereqs={},rewards={}}
D.quests[79096]={id=79096,name="Ataeric: On Arcane Curiosities",title="Ataeric: On Arcane Curiosities",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=210177,count=1}},prereqs={},rewards={}}
D.quests[79097]={id=79097,name="Baxtan: On Destructive Magics",title="Baxtan: On Destructive Magics",level=20,minLevel=1,races=0,classes=0,side=0,xp=160,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=208800,count=1}},prereqs={},rewards={}}
D.quests[79362]={id=79362,name="Grant's Shield",title="Grant's Shield",level=25,minLevel=18,races=4294967373,classes=0,side=1,xp=2000,type=0,zone=10,repeatable=false,start={{kind="item",id=281147}},finish={{kind="npc",id=268}},objectives={{kind="item",target=281146,count=1}},prereqs={},rewards={}}
D.quests[79363]={id=79363,name="Silvia's Sword",title="Silvia's Sword",level=27,minLevel=18,races=4294967373,classes=0,side=1,xp=2200,type=0,zone=10,repeatable=false,start={{kind="item",id=281145}},finish={{kind="npc",id=268}},objectives={{kind="kill",target=909,count=7},{kind="kill",target=910,count=2}},prereqs={},rewards={}}
D.quests[79535]={id=79535,name="Basilisks: Should Petrification be Feared?",title="Basilisks: Should Petrification be Feared?",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=213165,count=1}},prereqs={},rewards={}}
D.quests[79947]={id=79947,name="Geomancy: The Stone-Cold Truth",title="Geomancy: The Stone-Cold Truth",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215683,count=1}},prereqs={},rewards={}}
D.quests[79948]={id=79948,name="Defensive Magics 101",title="Defensive Magics 101",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215815,count=1}},prereqs={},rewards={}}
D.quests[79949]={id=79949,name="A Web of Lies: Debunking Myths and Legends",title="A Web of Lies: Debunking Myths and Legends",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215816,count=1}},prereqs={},rewards={}}
D.quests[79950]={id=79950,name="Demons and You",title="Demons and You",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215817,count=1}},prereqs={},rewards={}}
D.quests[79951]={id=79951,name="Mummies: A Guide to the Unsavory Undead",title="Mummies: A Guide to the Unsavory Undead",level=35,minLevel=1,races=0,classes=0,side=0,xp=280,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215820,count=1}},prereqs={},rewards={}}
D.quests[79952]={id=79952,name="RwlRwlRwlRwl!",title="RwlRwlRwlRwl!",level=35,minLevel=1,races=0,classes=0,side=0,xp=288,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215822,count=1}},prereqs={},rewards={}}
D.quests[79953]={id=79953,name="A Ludite's Guide to Caring for Your Demonic Pet",title="A Ludite's Guide to Caring for Your Demonic Pet",level=35,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=215824,count=1}},prereqs={},rewards={}}
D.quests[80241]={id=80241,name="The Origins of Smithing",title="The Origins of Smithing",level=40,minLevel=40,races=4294967373,classes=0,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=7798}},finish={{kind="npc",id=7798}},objectives={{kind="item",target=6040,count=6}},prereqs={},rewards={}}
D.quests[80324]={id=80324,name="The Mad King",title="The Mad King",level=40,minLevel=40,races=4294967373,classes=0,side=1,xp=0,type=0,zone=721,repeatable=false,start={},finish={{kind="npc",id=7937}},objectives={},prereqs={},rewards={}}
D.quests[80453]={id=80453,name="Best Laid Plans",title="Best Laid Plans",level=50,minLevel=45,races=12884902111,classes=8,side=0,xp=470,type=0,zone=0,repeatable=false,start={{kind="npc",id=6707}},finish={{kind="npc",id=6777}},objectives={},prereqs={{quest=80411,mode="any",breadcrumb=false}},rewards={}}
D.quests[80454]={id=80454,name="One Last Drop",title="One Last Drop",level=50,minLevel=45,races=12884902111,classes=8,side=0,xp=4700,type=0,zone=0,repeatable=false,start={{kind="npc",id=6777}},finish={{kind="object",id=410369}},objectives={},prereqs={{quest=80453,mode="any",breadcrumb=false}},rewards={}}
D.quests[80455]={id=80455,name="Biding Our Time",title="Biding Our Time",level=50,minLevel=45,races=12884902111,classes=8,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="object",id=410369}},finish={{kind="npc",id=6707}},objectives={},prereqs={{quest=80454,mode="any",breadcrumb=false}},rewards={}}
D.quests[81570]={id=81570,name="Jarl Needs a Blade",title="Jarl Needs a Blade",level=35,minLevel=30,races=0,classes=0,side=0,xp=3450,type=0,zone=15,repeatable=false,start={{kind="npc",id=4792}},finish={{kind="npc",id=4792}},objectives={{kind="item",target=217281,count=1}},prereqs={{quest=1206,mode="any",breadcrumb=false}},rewards={}}
D.quests[81762]={id=81762,name="Some Good News",title="Some Good News",level=50,minLevel=45,races=5,classes=2,side=1,xp=2350,type=0,zone=0,repeatable=false,start={{kind="npc",id=218160}},finish={{kind="npc",id=5492}},objectives={},prereqs={{quest=79970,mode="any",breadcrumb=false}},rewards={}}
D.quests[81764]={id=81764,name="The Mysterious Merchant",title="The Mysterious Merchant",level=50,minLevel=45,races=5,classes=2,side=1,xp=4700,type=0,zone=0,repeatable=false,start={{kind="npc",id=5492}},finish={{kind="npc",id=221575}},objectives={},prereqs={{quest=81762,mode="any",breadcrumb=false}},rewards={}}
D.quests[81765]={id=81765,name="Elrick, Paladin of the Silver Hand",title="Elrick, Paladin of the Silver Hand",level=50,minLevel=45,races=5,classes=2,side=1,xp=5900,type=0,zone=0,repeatable=false,start={{kind="npc",id=221575}},finish={{kind="npc",id=6272}},objectives={},prereqs={{quest=81764,mode="any",breadcrumb=false}},rewards={}}
D.quests[81786]={id=81786,name="Hinterlands Mission I: Defeat Moonkin",title="Hinterlands Mission I: Defeat Moonkin",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221330,count=20}},prereqs={},rewards={}}
D.quests[81787]={id=81787,name="Hinterlands Mission II: Defeat Giant Turtles",title="Hinterlands Mission II: Defeat Giant Turtles",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221328,count=20}},prereqs={},rewards={}}
D.quests[81788]={id=81788,name="Hinterlands Mission III: Defeat Dragonkin",title="Hinterlands Mission III: Defeat Dragonkin",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221326,count=10},{kind="kill",target=221325,count=3}},prereqs={},rewards={}}
D.quests[81789]={id=81789,name="Hinterlands Mission IV: Dragon Intelligence",title="Hinterlands Mission IV: Dragon Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219928,count=1}},prereqs={},rewards={}}
D.quests[81817]={id=81817,name="Hinterlands Mission V: Turtle Intelligence",title="Hinterlands Mission V: Turtle Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219937,count=1}},prereqs={},rewards={}}
D.quests[81820]={id=81820,name="Hinterlands Mission VI: Moonkin Intelligence",title="Hinterlands Mission VI: Moonkin Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219938,count=1}},prereqs={},rewards={}}
D.quests[81826]={id=81826,name="Hinterlands Mission VII: Recover Star-Touched Dragonegg",title="Hinterlands Mission VII: Recover Star-Touched Dragonegg",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219488,count=1}},prereqs={},rewards={}}
D.quests[81830]={id=81830,name="Hinterlands Mission VIII: Recover Elunar Relic",title="Hinterlands Mission VIII: Recover Elunar Relic",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219490,count=1}},prereqs={},rewards={}}
D.quests[81832]={id=81832,name="Hinterlands Mission IX: Recover Dreampearl",title="Hinterlands Mission IX: Recover Dreampearl",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219491,count=1}},prereqs={},rewards={}}
D.quests[81833]={id=81833,name="Hinterlands Mission X: Star Lotus",title="Hinterlands Mission X: Star Lotus",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219454,count=10}},prereqs={},rewards={}}
D.quests[81834]={id=81834,name="Hinterlands Mission XI: Starsilver Ore",title="Hinterlands Mission XI: Starsilver Ore",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219486,count=10}},prereqs={},rewards={}}
D.quests[81835]={id=81835,name="Hinterlands Mission XII: Starshells",title="Hinterlands Mission XII: Starshells",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="item",target=219487,count=10}},prereqs={},rewards={}}
D.quests[81837]={id=81837,name="Hinterlands Mission XIII: Defeat Florius",title="Hinterlands Mission XIII: Defeat Florius",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221331,count=1}},prereqs={},rewards={}}
D.quests[81838]={id=81838,name="Hinterlands Mission XIV: Defeat Doomkin",title="Hinterlands Mission XIV: Defeat Doomkin",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221333,count=1}},prereqs={},rewards={}}
D.quests[81839]={id=81839,name="Hinterlands Mission XV: Defeat Ghamoo-Raja",title="Hinterlands Mission XV: Defeat Ghamoo-Raja",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="kill",target=221334,count=1}},prereqs={},rewards={}}
D.quests[81850]={id=81850,name="Hinterlands Mission XVI: Rescue Elianar Shadowdrinker",title="Hinterlands Mission XVI: Rescue Elianar Shadowdrinker",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="talk",target=221335,count=1}},prereqs={},rewards={}}
D.quests[81851]={id=81851,name="Hinterlands Mission XVII: Rescue Serlina Starbright",title="Hinterlands Mission XVII: Rescue Serlina Starbright",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="talk",target=221336,count=1}},prereqs={},rewards={}}
D.quests[81852]={id=81852,name="Hinterlands Mission XVIII: Rescue Veanna Cloudsleeper",title="Hinterlands Mission XVIII: Rescue Veanna Cloudsleeper",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=47,repeatable=false,start={{kind="npc",id=221479}},finish={{kind="npc",id=221479}},objectives={{kind="talk",target=221337,count=1}},prereqs={},rewards={}}
D.quests[81855]={id=81855,name="Feralas Mission I: Defeat Children of Cenarius",title="Feralas Mission I: Defeat Children of Cenarius",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221375,count=10},{kind="kill",target=221377,count=10}},prereqs={},rewards={}}
D.quests[81856]={id=81856,name="Feralas Mission II: Defeat Harpies",title="Feralas Mission II: Defeat Harpies",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221370,count=10},{kind="kill",target=221371,count=10}},prereqs={},rewards={}}
D.quests[81857]={id=81857,name="Feralas Mission III: Defeat Dragonkin",title="Feralas Mission III: Defeat Dragonkin",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221369,count=10},{kind="kill",target=221367,count=3}},prereqs={},rewards={}}
D.quests[81858]={id=81858,name="Feralas Mission IV: Dragon Intelligence",title="Feralas Mission IV: Dragon Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219957,count=1}},prereqs={},rewards={}}
D.quests[81859]={id=81859,name="Feralas Mission V: Cenarion Intelligence",title="Feralas Mission V: Cenarion Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219958,count=1}},prereqs={},rewards={}}
D.quests[81860]={id=81860,name="Feralas Mission VI: Harpy Intelligence",title="Feralas Mission VI: Harpy Intelligence",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219959,count=1}},prereqs={},rewards={}}
D.quests[81861]={id=81861,name="Feralas Mission VII: Recover Moonglow Dragonegg",title="Feralas Mission VII: Recover Moonglow Dragonegg",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219520,count=1}},prereqs={},rewards={}}
D.quests[81863]={id=81863,name="Feralas Mission VIII: Recover Keeper's Notes",title="Feralas Mission VIII: Recover Keeper's Notes",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219519,count=1}},prereqs={},rewards={}}
D.quests[81864]={id=81864,name="Feralas Mission IX: Recover Harpy Screed",title="Feralas Mission IX: Recover Harpy Screed",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219518,count=1}},prereqs={},rewards={}}
D.quests[81865]={id=81865,name="Feralas Mission X: Moonroot",title="Feralas Mission X: Moonroot",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219514,count=10}},prereqs={},rewards={}}
D.quests[81866]={id=81866,name="Feralas Mission XI: Greater Moonstone",title="Feralas Mission XI: Greater Moonstone",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219515,count=10}},prereqs={},rewards={}}
D.quests[81867]={id=81867,name="Feralas Mission XII: Greater Moondragon Scales",title="Feralas Mission XII: Greater Moondragon Scales",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="item",target=219517,count=10}},prereqs={},rewards={}}
D.quests[81868]={id=81868,name="Feralas Mission XIII: Defeat Tyrannikus",title="Feralas Mission XIII: Defeat Tyrannikus",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221393,count=1}},prereqs={},rewards={}}
D.quests[81870]={id=81870,name="Feralas Mission XIV: Defeat Alondrius",title="Feralas Mission XIV: Defeat Alondrius",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221389,count=1}},prereqs={},rewards={}}
D.quests[81871]={id=81871,name="Feralas Mission XV: Defeat Slirena",title="Feralas Mission XV: Defeat Slirena",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="kill",target=221391,count=1}},prereqs={},rewards={}}
D.quests[81872]={id=81872,name="Feralas Mission XVI: Rescue Mellias Earthtender",title="Feralas Mission XVI: Rescue Mellias Earthtender",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="talk",target=221395,count=1}},prereqs={},rewards={}}
D.quests[81873]={id=81873,name="Feralas Mission XVII: Rescue Nerene Brooksinger",title="Feralas Mission XVII: Rescue Nerene Brooksinger",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="talk",target=221398,count=1}},prereqs={},rewards={}}
D.quests[81874]={id=81874,name="Feralas Mission XVIII: Rescue Jamniss Treemender",title="Feralas Mission XVIII: Rescue Jamniss Treemender",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=357,repeatable=false,start={{kind="npc",id=221480}},finish={{kind="npc",id=221480}},objectives={{kind="talk",target=221399,count=1}},prereqs={},rewards={}}
D.quests[81885]={id=81885,name="The Ritual",title="The Ritual",level=53,minLevel=45,races=5,classes=2,side=1,xp=6550,type=0,zone=0,repeatable=false,start={{kind="npc",id=221587}},finish={{kind="npc",id=221587}},objectives={},prereqs={},rewards={}}
D.quests[81919]={id=81919,name="Brought to Heel",title="Brought to Heel",level=54,minLevel=45,races=12884902063,classes=1028,side=0,xp=6800,type=0,zone=4,repeatable=false,start={{kind="npc",id=7506}},finish={{kind="npc",id=7506}},objectives={{kind="item",target=220213,count=1}},prereqs={{quest=81917,mode="any",breadcrumb=false}},rewards={}}
D.quests[81944]={id=81944,name="A Newly Discovered Purpose...",title="A Newly Discovered Purpose...",level=53,minLevel=45,races=5,classes=2,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=214529}},finish={{kind="npc",id=214529}},objectives={},prereqs={},rewards={}}
D.quests[81947]={id=81947,name="Sanguine Sorcery",title="Sanguine Sorcery",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220345,count=1}},prereqs={},rewards={}}
D.quests[81949]={id=81949,name="Legends of the Tidesages",title="Legends of the Tidesages",level=45,minLevel=1,races=0,classes=0,side=0,xp=401,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220346,count=1}},prereqs={},rewards={}}
D.quests[81951]={id=81951,name="The Liminal and the Arcane",title="The Liminal and the Arcane",level=45,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220347,count=1}},prereqs={},rewards={}}
D.quests[81952]={id=81952,name="Everyday Etiquette",title="Everyday Etiquette",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220348,count=1}},prereqs={},rewards={}}
D.quests[81953]={id=81953,name="Stonewrought Design",title="Stonewrought Design",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220349,count=1}},prereqs={},rewards={}}
D.quests[81954]={id=81954,name="Venomous Journeys",title="Venomous Journeys",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220350,count=1}},prereqs={},rewards={}}
D.quests[81955]={id=81955,name="A Mind of Metal",title="A Mind of Metal",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220352,count=1}},prereqs={},rewards={}}
D.quests[81956]={id=81956,name="Conjurer's Codex",title="Conjurer's Codex",level=45,minLevel=1,races=0,classes=0,side=0,xp=390,type=0,zone=0,repeatable=false,start={{kind="npc",id=211022},{kind="npc",id=211033}},finish={{kind="npc",id=211022},{kind="npc",id=211033}},objectives={{kind="item",target=220353,count=1}},prereqs={},rewards={}}
D.quests[82062]={id=82062,name="Ever After",title="Ever After",level=56,minLevel=48,races=0,classes=0,side=0,xp=0,type=0,zone=1584,repeatable=false,start={},finish={{kind="npc",id=222530}},objectives={},prereqs={},rewards={}}
D.quests[82068]={id=82068,name="Fight the Nightmare Incursions",title="Fight the Nightmare Incursions",level=52,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=221479},{kind="npc",id=221480}},finish={{kind="npc",id=221479},{kind="npc",id=221480}},objectives={{kind="talk",target=221479,count=1}},prereqs={},rewards={}}
D.quests[82135]={id=82135,name="The Price of Hope",title="The Price of Hope",level=53,minLevel=44,races=5,classes=2,side=1,xp=6550,type=0,zone=0,repeatable=false,start={{kind="npc",id=221587}},finish={{kind="npc",id=5492}},objectives={},prereqs={{quest=81885,mode="any",breadcrumb=false}},rewards={}}
D.quests[82656]={id=82656,name="Wild Leather Vest",title="Wild Leather Vest",level=45,minLevel=30,races=8589934770,classes=0,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=7854}},finish={{kind="npc",id=7854}},objectives={},prereqs={{quest=2854,mode="any",breadcrumb=false}},rewards={}}
D.quests[82657]={id=82657,name="Wild Leather Vest",title="Wild Leather Vest",level=45,minLevel=30,races=4294967373,classes=1036,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=7852}},finish={{kind="npc",id=7852}},objectives={},prereqs={},rewards={}}
D.quests[82662]={id=82662,name="The Way of the Weaponsmith",title="The Way of the Weaponsmith",level=40,minLevel=40,races=13,classes=0,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=11146}},finish={{kind="npc",id=11146}},objectives={},prereqs={},rewards={}}
D.quests[84124]={id=84124,name="Legacy of Valor",title="Legacy of Valor",level=60,minLevel=55,races=0,classes=1,side=0,xp=0,type=0,zone=0,repeatable=false,start={},finish={{kind="object",id=410158}},objectives={},prereqs={},rewards={}}
D.quests[84135]={id=84135,name="Beach Bot",title="Beach Bot",level=60,minLevel=55,races=0,classes=1,side=0,xp=1650,type=0,zone=987,repeatable=false,start={{kind="object",id=456682}},finish={{kind="object",id=456685}},objectives={},prereqs={},rewards={}}
D.quests[84137]={id=84137,name="Mechanical Romance",title="Mechanical Romance",level=60,minLevel=55,races=0,classes=0,side=0,xp=4950,type=0,zone=2317,repeatable=false,start={{kind="object",id=456682},{kind="object",id=456685}},finish={{kind="npc",id=228956}},objectives={},prereqs={{quest=84135,mode="any",breadcrumb=false}},rewards={}}
D.quests[84138]={id=84138,name="Frosty Favors",title="Frosty Favors",level=60,minLevel=55,races=0,classes=0,side=0,xp=4950,type=0,zone=2317,repeatable=false,start={{kind="npc",id=228956}},finish={{kind="npc",id=228216}},objectives={},prereqs={{quest=84137,mode="any",breadcrumb=false}},rewards={}}
D.quests[84146]={id=84146,name="Red Bag Blues",title="Red Bag Blues",level=60,minLevel=55,races=0,classes=0,side=0,xp=6600,type=0,zone=618,repeatable=false,start={{kind="npc",id=228216}},finish={{kind="npc",id=218236},{kind="object",id=457056}},objectives={},prereqs={{quest=84138,mode="any",breadcrumb=false}},rewards={}}
D.quests[84147]={id=84147,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4294967304,classes=1024,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16714,count=1}},prereqs={},rewards={}}
D.quests[84148]={id=84148,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4294967309,classes=4,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16681,count=1}},prereqs={},rewards={}}
D.quests[84149]={id=84149,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4294967361,classes=128,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16683,count=1}},prereqs={},rewards={}}
D.quests[84150]={id=84150,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=5,classes=2,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16722,count=1}},prereqs={},rewards={}}
D.quests[84151]={id=84151,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=77,classes=16,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16697,count=1}},prereqs={},rewards={}}
D.quests[84152]={id=84152,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4294967373,classes=8,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16710,count=1}},prereqs={},rewards={}}
D.quests[84153]={id=84153,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=65,classes=256,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16703,count=1}},prereqs={},rewards={}}
D.quests[84154]={id=84154,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4294967373,classes=1,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16735,count=1}},prereqs={},rewards={}}
D.quests[84155]={id=84155,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=8589934624,classes=1024,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16714,count=1}},prereqs={},rewards={}}
D.quests[84156]={id=84156,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=8589934754,classes=4,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16681,count=1}},prereqs={},rewards={}}
D.quests[84157]={id=84157,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=146,classes=128,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16683,count=1}},prereqs={},rewards={}}
D.quests[84158]={id=84158,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=144,classes=16,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16697,count=1}},prereqs={},rewards={}}
D.quests[84159]={id=84159,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=8589934738,classes=8,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16710,count=1}},prereqs={},rewards={}}
D.quests[84160]={id=84160,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=8589934754,classes=64,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16671,count=1}},prereqs={},rewards={}}
D.quests[84161]={id=84161,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=146,classes=256,side=2,xp=6600,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16703,count=1}},prereqs={},rewards={}}
D.quests[84163]={id=84163,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4294967304,classes=1024,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16716,count=1},{kind="item",target=16717,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84164]={id=84164,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4294967309,classes=4,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16680,count=1},{kind="item",target=16676,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84165]={id=84165,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4294967361,classes=128,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16685,count=1},{kind="item",target=16684,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84166]={id=84166,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=5,classes=2,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16723,count=1},{kind="item",target=16724,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84167]={id=84167,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=77,classes=16,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16696,count=1},{kind="item",target=16692,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84168]={id=84168,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4294967373,classes=8,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16713,count=1},{kind="item",target=16712,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84169]={id=84169,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=65,classes=256,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16702,count=1},{kind="item",target=16705,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84170]={id=84170,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4294967373,classes=1,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16736,count=1},{kind="item",target=16737,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[84171]={id=84171,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=8589934624,classes=1024,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16716,count=1},{kind="item",target=16717,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84172]={id=84172,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=8589934754,classes=4,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16680,count=1},{kind="item",target=16676,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84173]={id=84173,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=146,classes=128,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16685,count=1},{kind="item",target=16684,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84174]={id=84174,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=144,classes=16,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16696,count=1},{kind="item",target=16692,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84175]={id=84175,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=8589934738,classes=8,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16713,count=1},{kind="item",target=16712,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84176]={id=84176,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=8589934754,classes=64,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16673,count=1},{kind="item",target=16672,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84177]={id=84177,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=146,classes=256,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16702,count=1},{kind="item",target=16705,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84178]={id=84178,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=8589934770,classes=1,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16736,count=1},{kind="item",target=16737,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[84179]={id=84179,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4294967304,classes=1024,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16715,count=1},{kind="item",target=16719,count=1},{kind="item",target=16718,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84180]={id=84180,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4294967309,classes=4,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16675,count=1},{kind="item",target=16678,count=1},{kind="item",target=16679,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84181]={id=84181,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4294967361,classes=128,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16682,count=1},{kind="item",target=16687,count=1},{kind="item",target=16689,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84182]={id=84182,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=5,classes=2,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16725,count=1},{kind="item",target=16728,count=1},{kind="item",target=16729,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84183]={id=84183,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=77,classes=16,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16691,count=1},{kind="item",target=16694,count=1},{kind="item",target=16695,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84184]={id=84184,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4294967373,classes=8,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16711,count=1},{kind="item",target=16709,count=1},{kind="item",target=16708,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84185]={id=84185,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=65,classes=256,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16704,count=1},{kind="item",target=16699,count=1},{kind="item",target=16701,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84186]={id=84186,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4294967373,classes=1,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16734,count=1},{kind="item",target=16732,count=1},{kind="item",target=16733,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84187]={id=84187,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=8589934624,classes=1024,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16715,count=1},{kind="item",target=16719,count=1},{kind="item",target=16718,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84188]={id=84188,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=8589934754,classes=4,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16675,count=1},{kind="item",target=16678,count=1},{kind="item",target=16679,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84189]={id=84189,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=146,classes=128,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16682,count=1},{kind="item",target=16687,count=1},{kind="item",target=16689,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84190]={id=84190,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=144,classes=16,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16691,count=1},{kind="item",target=16694,count=1},{kind="item",target=16695,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84191]={id=84191,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=8589934738,classes=8,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16711,count=1},{kind="item",target=16709,count=1},{kind="item",target=16708,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84192]={id=84192,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=8589934754,classes=64,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16670,count=1},{kind="item",target=16668,count=1},{kind="item",target=16669,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84193]={id=84193,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=146,classes=256,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16704,count=1},{kind="item",target=16699,count=1},{kind="item",target=16701,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84194]={id=84194,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=8589934770,classes=1,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16734,count=1},{kind="item",target=16732,count=1},{kind="item",target=16733,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[84195]={id=84195,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4294967304,classes=1024,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16720,count=1},{kind="item",target=16706,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84196]={id=84196,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4294967309,classes=4,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16677,count=1},{kind="item",target=16674,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84197]={id=84197,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4294967361,classes=128,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16686,count=1},{kind="item",target=16688,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84198]={id=84198,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=5,classes=2,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16727,count=1},{kind="item",target=16726,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84199]={id=84199,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=77,classes=16,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16693,count=1},{kind="item",target=16690,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84200]={id=84200,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4294967373,classes=8,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16707,count=1},{kind="item",target=16721,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84201]={id=84201,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=65,classes=256,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16698,count=1},{kind="item",target=16700,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84202]={id=84202,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4294967373,classes=1,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16731,count=1},{kind="item",target=16730,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[84203]={id=84203,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=8589934624,classes=1024,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16720,count=1},{kind="item",target=16706,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84204]={id=84204,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=8589934754,classes=4,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16677,count=1},{kind="item",target=16674,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84205]={id=84205,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=146,classes=128,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16686,count=1},{kind="item",target=16688,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84206]={id=84206,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=144,classes=16,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16693,count=1},{kind="item",target=16690,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84207]={id=84207,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=8589934738,classes=8,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16707,count=1},{kind="item",target=16721,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84208]={id=84208,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=8589934754,classes=64,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16667,count=1},{kind="item",target=16666,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84209]={id=84209,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=146,classes=256,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16698,count=1},{kind="item",target=16700,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84210]={id=84210,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=8589934770,classes=1,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16731,count=1},{kind="item",target=16730,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[84211]={id=84211,name="Poacher's Den",title="Poacher's Den",level=60,minLevel=58,races=0,classes=1,side=0,xp=6600,type=0,zone=46,repeatable=false,start={{kind="npc",id=218236},{kind="object",id=457056}},finish={{kind="npc",id=228216}},objectives={{kind="item",target=226698,count=1},{kind="item",target=226699,count=1}},prereqs={{quest=84146,mode="any",breadcrumb=false}},rewards={}}
D.quests[84212]={id=84212,name="Bookin' it Back",title="Bookin' it Back",level=60,minLevel=58,races=0,classes=0,side=0,xp=0,type=0,zone=618,repeatable=false,start={{kind="npc",id=228216}},finish={{kind="npc",id=228956}},objectives={},prereqs={{quest=84211,mode="any",breadcrumb=false}},rewards={}}
D.quests[84213]={id=84213,name="Rift Away",title="Rift Away",level=62,minLevel=58,races=0,classes=1,side=0,xp=0,type=0,zone=2317,repeatable=false,start={{kind="npc",id=228956}},finish={{kind="object",id=459259}},objectives={},prereqs={{quest=84212,mode="any",breadcrumb=false}},rewards={}}
D.quests[84319]={id=84319,name="Oh No Ye Don't!",title="Oh No Ye Don't!",level=58,minLevel=0,races=0,classes=0,side=0,xp=6200,type=0,zone=0,repeatable=false,start={{kind="npc",id=228619}},finish={{kind="npc",id=228619}},objectives={{kind="item",target=227689,count=1}},prereqs={{quest=84318,mode="any",breadcrumb=false}},rewards={}}
D.quests[84330]={id=84330,name="A Wee Bit O' Necromancy",title="A Wee Bit O' Necromancy",level=59,minLevel=54,races=5,classes=2,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=228619}},finish={{kind="npc",id=229018}},objectives={{kind="item",target=227690,count=1}},prereqs={{quest=84319,mode="any",breadcrumb=false}},rewards={}}
D.quests[84332]={id=84332,name="A Thane's Gratitude",title="A Thane's Gratitude",level=59,minLevel=54,races=21,classes=2,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="object",id=462236}},finish={{kind="object",id=462236}},objectives={},prereqs={{quest=84414,mode="any",breadcrumb=false}},rewards={}}
D.quests[84377]={id=84377,name="End of the Dark Horde",title="End of the Dark Horde",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=0,type=0,zone=1519,repeatable=false,start={{kind="item",id=227911}},finish={{kind="npc",id=332},{kind="npc",id=466}},objectives={},prereqs={},rewards={}}
D.quests[84394]={id=84394,name="Greater Friend of the Library",title="Greater Friend of the Library",level=58,minLevel=50,races=4294967373,classes=0,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={},prereqs={},rewards={}}
D.quests[84395]={id=84395,name="Undead Potatoes",title="Undead Potatoes",level=60,minLevel=1,races=0,classes=0,side=0,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228132,count=1}},prereqs={},rewards={}}
D.quests[84396]={id=84396,name="Magma or Lava?",title="Magma or Lava?",level=60,minLevel=1,races=0,classes=0,side=0,xp=669,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228133,count=1}},prereqs={},rewards={}}
D.quests[84397]={id=84397,name="Northern Kalimdor - A Comprehensive Guide",title="Northern Kalimdor - A Comprehensive Guide",level=60,minLevel=1,races=0,classes=0,side=0,xp=669,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228134,count=1}},prereqs={},rewards={}}
D.quests[84398]={id=84398,name="A Study of the Light",title="A Study of the Light",level=60,minLevel=1,races=0,classes=0,side=0,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228135,count=1}},prereqs={},rewards={}}
D.quests[84399]={id=84399,name="Ka-Boom!",title="Ka-Boom!",level=60,minLevel=1,races=0,classes=0,side=0,xp=669,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228136,count=1}},prereqs={},rewards={}}
D.quests[84400]={id=84400,name="The Knight and the Lady",title="The Knight and the Lady",level=60,minLevel=1,races=0,classes=0,side=0,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228138,count=1}},prereqs={},rewards={}}
D.quests[84401]={id=84401,name="Scourge: Undead Menace or Misunderstood?",title="Scourge: Undead Menace or Misunderstood?",level=60,minLevel=1,races=0,classes=0,side=0,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228140,count=1}},prereqs={},rewards={}}
D.quests[84402]={id=84402,name="Necromancy 101",title="Necromancy 101",level=60,minLevel=1,races=0,classes=0,side=0,xp=650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5497},{kind="npc",id=7825}},finish={{kind="npc",id=5497},{kind="npc",id=7825}},objectives={{kind="item",target=228141,count=1}},prereqs={},rewards={}}
D.quests[84414]={id=84414,name="Send Me On Me Way",title="Send Me On Me Way",level=59,minLevel=54,races=21,classes=2,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=229018}},finish={{kind="object",id=462236}},objectives={},prereqs={{quest=84330,mode="any",breadcrumb=false}},rewards={}}
D.quests[84555]={id=84555,name="Nostro's Compendium",title="Nostro's Compendium",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=2557,repeatable=false,start={},finish={{kind="npc",id=14368}},objectives={},prereqs={},rewards={}}
D.quests[85712]={id=85712,name="The Art of the Armorsmith",title="The Art of the Armorsmith",level=40,minLevel=40,races=8589934770,classes=0,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=11177}},finish={{kind="npc",id=11177}},objectives={{kind="item",target=7937,count=4},{kind="item",target=7936,count=2},{kind="item",target=7935,count=1}},prereqs={},rewards={}}
D.quests[85713]={id=85713,name="The Art of the Armorsmith",title="The Art of the Armorsmith",level=40,minLevel=40,races=4294967373,classes=0,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=5164}},finish={{kind="npc",id=5164}},objectives={{kind="item",target=7937,count=4},{kind="item",target=7936,count=2},{kind="item",target=7935,count=1}},prereqs={},rewards={}}
D.quests[86752]={id=86752,name="Report to Rageroar",title="Report to Rageroar",level=53,minLevel=47,races=0,classes=0,side=0,xp=525,type=0,zone=16,repeatable=false,start={{kind="npc",id=235903}},finish={{kind="npc",id=236573}},objectives={},prereqs={{quest=86746,mode="any",breadcrumb=false}},rewards={}}
D.quests[86777]={id=86777,name="Master Feardred",title="Master Feardred",level=53,minLevel=47,races=0,classes=0,side=0,xp=5250,type=0,zone=16,repeatable=false,start={{kind="npc",id=236770}},finish={{kind="npc",id=236770}},objectives={},prereqs={{quest=86791,mode="any",breadcrumb=false}},rewards={}}
D.quests[86791]={id=86791,name="Missing Blackmaw Scouts",title="Missing Blackmaw Scouts",level=53,minLevel=47,races=0,classes=0,side=0,xp=525,type=0,zone=16,repeatable=false,start={{kind="npc",id=236573}},finish={{kind="npc",id=236770}},objectives={},prereqs={{quest=86752,mode="any",breadcrumb=false}},rewards={}}
D.quests[86792]={id=86792,name="Thinning Their Forces",title="Thinning Their Forces",level=54,minLevel=47,races=0,classes=0,side=0,xp=5450,type=0,zone=16,repeatable=false,start={{kind="npc",id=236770}},finish={{kind="npc",id=236770}},objectives={{kind="kill",target=236874,count=6},{kind="kill",target=236867,count=4},{kind="kill",target=236876,count=2}},prereqs={{quest=86791,mode="any",breadcrumb=false}},rewards={}}
D.quests[86796]={id=86796,name="Later, Satyr",title="Later, Satyr",level=54,minLevel=47,races=0,classes=0,side=0,xp=5450,type=0,zone=16,repeatable=false,start={{kind="npc",id=237007}},finish={{kind="npc",id=236770}},objectives={{kind="event",target=0,count=1}},prereqs={},rewards={}}
D.quests[86797]={id=86797,name="Return to Rageroar",title="Return to Rageroar",level=53,minLevel=47,races=0,classes=0,side=0,xp=525,type=0,zone=16,repeatable=false,start={{kind="npc",id=236770}},finish={{kind="npc",id=236573}},objectives={},prereqs={{quest=86777,mode="all",breadcrumb=false},{quest=86792,mode="all",breadcrumb=false}},rewards={}}
D.quests[86798]={id=86798,name="Timbermaw Reinforcements",title="Timbermaw Reinforcements",level=55,minLevel=0,races=0,classes=0,side=0,xp=550,type=0,zone=1216,repeatable=false,start={{kind="npc",id=236573}},finish={{kind="npc",id=11555}},objectives={},prereqs={{quest=86797,mode="any",breadcrumb=false}},rewards={}}
D.quests[86799]={id=86799,name="Encroaching Corruption",title="Encroaching Corruption",level=53,minLevel=47,races=0,classes=0,side=0,xp=525,type=0,zone=16,repeatable=false,start={{kind="npc",id=235909}},finish={{kind="npc",id=235906}},objectives={},prereqs={},rewards={}}
D.quests[86804]={id=86804,name="An Unlikely Source",title="An Unlikely Source",level=53,minLevel=0,races=0,classes=0,side=0,xp=3950,type=0,zone=16,repeatable=false,start={{kind="npc",id=235906}},finish={{kind="object",id=506307}},objectives={},prereqs={{quest=86799,mode="any",breadcrumb=false}},rewards={}}
D.quests[86812]={id=86812,name="Transmuted Tincture",title="Transmuted Tincture",level=53,minLevel=47,races=0,classes=0,side=0,xp=3950,type=0,zone=16,repeatable=false,start={{kind="npc",id=235906}},finish={{kind="npc",id=235906}},objectives={{kind="event",target=0,count=3}},prereqs={{quest=86927,mode="any",breadcrumb=false}},rewards={}}
D.quests[86813]={id=86813,name="Potential Panacea",title="Potential Panacea",level=53,minLevel=47,races=0,classes=0,side=0,xp=2650,type=0,zone=16,repeatable=false,start={{kind="npc",id=235906}},finish={{kind="npc",id=235906}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=86812,mode="any",breadcrumb=false}},rewards={}}
D.quests[86814]={id=86814,name="Blackmaw Counter-Offensive",title="Blackmaw Counter-Offensive",level=55,minLevel=47,races=0,classes=0,side=0,xp=7050,type=0,zone=16,repeatable=false,start={{kind="npc",id=11555}},finish={{kind="npc",id=236573}},objectives={},prereqs={{quest=87346,mode="any",breadcrumb=false}},rewards={}}
D.quests[86925]={id=86925,name="Toil and Trouble",title="Toil and Trouble",level=53,minLevel=47,races=0,classes=0,side=0,xp=5250,type=0,zone=16,repeatable=false,start={{kind="object",id=506307}},finish={{kind="object",id=506307}},objectives={{kind="item",target=235645,count=1}},prereqs={{quest=86804,mode="any",breadcrumb=false}},rewards={}}
D.quests[86926]={id=86926,name="Felfire Burn, Cauldron Bubble",title="Felfire Burn, Cauldron Bubble",level=53,minLevel=47,races=0,classes=0,side=0,xp=5250,type=0,zone=16,repeatable=false,start={{kind="object",id=506307}},finish={{kind="object",id=506307}},objectives={{kind="item",target=235470,count=5},{kind="item",target=235471,count=1}},prereqs={{quest=86925,mode="any",breadcrumb=false}},rewards={}}
D.quests[86927]={id=86927,name="Running Firewater",title="Running Firewater",level=53,minLevel=47,races=0,classes=0,side=0,xp=5250,type=0,zone=16,repeatable=false,start={{kind="object",id=506307}},finish={{kind="npc",id=235906}},objectives={},prereqs={{quest=86926,mode="any",breadcrumb=false}},rewards={}}
D.quests[87346]={id=87346,name="Chieftain Bloodmaw",title="Chieftain Bloodmaw",level=55,minLevel=0,races=0,classes=0,side=0,xp=5650,type=0,zone=16,repeatable=false,start={{kind="npc",id=11555}},finish={{kind="npc",id=11555}},objectives={},prereqs={{quest=86798,mode="any",breadcrumb=false}},rewards={}}
D.quests[87451]={id=87451,name="Memories of Rockard",title="Memories of Rockard",level=55,minLevel=45,races=8589934770,classes=0,side=2,xp=5650,type=0,zone=4,repeatable=false,start={},finish={{kind="npc",id=7623}},objectives={},prereqs={},rewards={}}
D.quests[87494]={id=87494,name="Microcrystal Contamination",title="Microcrystal Contamination",level=55,minLevel=0,races=0,classes=0,side=0,xp=5650,type=0,zone=490,repeatable=false,start={{kind="item",id=280459}},finish={{kind="npc",id=9619}},objectives={{kind="item",target=280459,count=1}},prereqs={},rewards={}}
D.quests[89015]={id=89015,name="Deadliest Catch",title="Deadliest Catch",level=56,minLevel=50,races=4294967373,classes=0,side=1,xp=5800,type=0,zone=16,repeatable=false,start={{kind="npc",id=240482}},finish={{kind="npc",id=240482}},objectives={{kind="item",target=238507,count=1}},prereqs={{quest=89228,mode="any",breadcrumb=false},{quest=91610,mode="any",breadcrumb=false}},rewards={}}
D.quests[90750]={id=90750,name="More Work?",title="More Work?",level=55,minLevel=0,races=4294967373,classes=0,side=1,xp=550,type=0,zone=616,repeatable=false,start={{kind="npc",id=244517}},finish={{kind="npc",id=264521}},objectives={{kind="talk",target=251320,count=1}},prereqs={{quest=92449,mode="any",breadcrumb=false},{quest=95026,mode="any",breadcrumb=false}},rewards={}}
D.quests[90789]={id=90789,name="Scalebeard",title="Scalebeard",level=60,minLevel=0,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=8379}},finish={{kind="npc",id=8379}},objectives={{kind="item",target=23250,count=1}},prereqs={},rewards={}}
D.quests[90813]={id=90813,name="Pay Dirt!",title="Pay Dirt!",level=53,minLevel=50,races=4294967373,classes=0,side=1,xp=6550,type=0,zone=16,repeatable=false,start={},finish={{kind="npc",id=240482}},objectives={{kind="item",target=243203,count=1}},prereqs={},rewards={}}
D.quests[91564]={id=91564,name="Itching for a Fixing",title="Itching for a Fixing",level=57,minLevel=54,races=4294967373,classes=0,side=1,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=249968}},finish={{kind="npc",id=249968}},objectives={{kind="item",target=10561,count=2},{kind="item",target=11590,count=1}},prereqs={},rewards={}}
D.quests[91607]={id=91607,name="Pay Dirt!",title="Pay Dirt!",level=53,minLevel=50,races=8589934770,classes=0,side=2,xp=6550,type=0,zone=16,repeatable=false,start={},finish={{kind="npc",id=247473}},objectives={{kind="item",target=246888,count=1}},prereqs={},rewards={}}
D.quests[91611]={id=91611,name="Deadliest Catch",title="Deadliest Catch",level=56,minLevel=50,races=8589934770,classes=0,side=2,xp=5800,type=0,zone=16,repeatable=false,start={{kind="npc",id=3621}},finish={{kind="npc",id=3621}},objectives={{kind="item",target=238507,count=1}},prereqs={{quest=91610,mode="any",breadcrumb=false}},rewards={}}
D.quests[91696]={id=91696,name="Open Season",title="Open Season",level=58,minLevel=0,races=0,classes=0,side=0,xp=6200,type=0,zone=616,repeatable=false,start={{kind="npc",id=244425}},finish={{kind="npc",id=256978}},objectives={},prereqs={{quest=91698,mode="any",breadcrumb=false}},rewards={}}
D.quests[91877]={id=91877,name="Demon Hunter's Hunter",title="Demon Hunter's Hunter",level=55,minLevel=0,races=0,classes=0,side=0,xp=550,type=0,zone=16,repeatable=false,start={{kind="npc",id=7783}},finish={{kind="npc",id=267097}},objectives={},prereqs={},rewards={}}
D.quests[91903]={id=91903,name="A Sealed Crate",title="A Sealed Crate",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=true,start={{kind="npc",id=256386},{kind="npc",id=256390}},finish={{kind="npc",id=256386},{kind="npc",id=256390}},objectives={},prereqs={},rewards={}}
D.quests[92065]={id=92065,name="Blackmaw Reclamation",title="Blackmaw Reclamation",level=60,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=16554,repeatable=false,start={{kind="npc",id=236573}},finish={{kind="npc",id=236573}},objectives={},prereqs={{quest=86814,mode="any",breadcrumb=false}},rewards={}}
D.quests[92066]={id=92066,name="The Twin Bears",title="The Twin Bears",level=55,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=16554,repeatable=false,start={{kind="npc",id=249853}},finish={{kind="npc",id=249853}},objectives={{kind="item",target=249694,count=1},{kind="item",target=249693,count=1}},prereqs={},rewards={}}
D.quests[92070]={id=92070,name="A Lost Memento",title="A Lost Memento",level=55,minLevel=47,races=0,classes=0,side=0,xp=0,type=0,zone=16554,repeatable=false,start={{kind="item",id=249698}},finish={{kind="npc",id=249855}},objectives={{kind="item",target=249698,count=1}},prereqs={},rewards={}}
D.quests[92102]={id=92102,name="Praise",title="Praise",level=58,minLevel=54,races=0,classes=0,side=0,xp=6200,type=0,zone=616,repeatable=false,start={{kind="npc",id=255191}},finish={{kind="npc",id=265375}},objectives={},prereqs={{quest=92101,mode="any",breadcrumb=false}},rewards={}}
D.quests[92189]={id=92189,name="Back to the Grind",title="Back to the Grind",level=57,minLevel=54,races=4294967373,classes=0,side=1,xp=4500,type=0,zone=616,repeatable=false,start={{kind="npc",id=265866}},finish={{kind="npc",id=265866}},objectives={{kind="item",target=12404,count=2},{kind="item",target=12644,count=2}},prereqs={},rewards={}}
D.quests[92343]={id=92343,name="Get to the Roots of It",title="Get to the Roots of It",level=55,minLevel=45,races=8589934770,classes=0,side=2,xp=11300,type=0,zone=16554,repeatable=false,start={{kind="npc",id=5770}},finish={{kind="npc",id=5770}},objectives={{kind="item",target=250773,count=10}},prereqs={{quest=92345,mode="any",breadcrumb=false},{quest=92346,mode="any",breadcrumb=false}},rewards={}}
D.quests[92467]={id=92467,name="Call of Earth",title="Call of Earth",level=4,minLevel=3,races=8589934754,classes=64,side=2,xp=180,type=0,zone=16593,repeatable=false,start={{kind="npc",id=251374}},finish={{kind="npc",id=251166}},objectives={},prereqs={{quest=1516,mode="any",breadcrumb=false},{quest=1519,mode="any",breadcrumb=false},{quest=92466,mode="any",breadcrumb=false},{quest=94373,mode="any",breadcrumb=false}},rewards={{kind="rep",id=2778,count=1}}}
D.quests[92468]={id=92468,name="Call of Earth",title="Call of Earth",level=4,minLevel=3,races=8589934754,classes=64,side=2,xp=360,type=0,zone=16593,repeatable=false,start={{kind="npc",id=251166}},finish={{kind="npc",id=251374}},objectives={},prereqs={{quest=1517,mode="any",breadcrumb=false},{quest=1520,mode="any",breadcrumb=false},{quest=92467,mode="any",breadcrumb=false},{quest=94374,mode="any",breadcrumb=false}},rewards={{kind="item",id=5175,count=1},{kind="rep",id=2778,count=1}}}
D.quests[92707]={id=92707,name="The Giant in the Den",title="The Giant in the Den",level=33,minLevel=30,races=8589934770,classes=0,side=2,xp=3300,type=0,zone=45,repeatable=false,start={{kind="item",id=253711}},finish={{kind="npc",id=2771}},objectives={{kind="item",target=253711,count=1}},prereqs={},rewards={}}
D.quests[92754]={id=92754,name="A New Need for Shadow Protection",title="A New Need for Shadow Protection",level=35,minLevel=30,races=0,classes=0,side=0,xp=2050,type=0,zone=405,repeatable=false,start={{kind="npc",id=253097}},finish={{kind="npc",id=253097}},objectives={{kind="item",target=13459,count=3},{kind="talk",target=93,count=3000}},prereqs={{quest=1369,mode="any",breadcrumb=false}},rewards={}}
D.quests[93030]={id=93030,name="The Knight of Mourning",title="The Knight of Mourning",level=58,minLevel=50,races=8589934770,classes=0,side=2,xp=625,type=0,zone=85,repeatable=false,start={{kind="npc",id=276110}},finish={{kind="npc",id=276110}},objectives={},prereqs={},rewards={}}
D.quests[93125]={id=93125,name="Going Home",title="Going Home",level=43,minLevel=35,races=0,classes=0,side=0,xp=2700,type=0,zone=16651,repeatable=false,start={{kind="npc",id=254040}},finish={{kind="npc",id=253177}},objectives={{kind="talk",target=92,count=9000}},prereqs={{quest=93058,mode="all",breadcrumb=false},{quest=93062,mode="all",breadcrumb=false}},rewards={}}
D.quests[93444]={id=93444,name="Bait the Beast",title="Bait the Beast",level=60,minLevel=56,races=0,classes=0,side=0,xp=8300,type=0,zone=616,repeatable=false,start={{kind="npc",id=41861}},finish={{kind="npc",id=41861}},objectives={},prereqs={{quest=92329,mode="all",breadcrumb=false},{quest=92533,mode="all",breadcrumb=false},{quest=93407,mode="all",breadcrumb=false}},rewards={}}
D.quests[93521]={id=93521,name="Challenger of the Gods",title="Challenger of the Gods",level=60,minLevel=57,races=0,classes=0,side=0,xp=1650,type=0,zone=616,repeatable=false,start={{kind="object",id=710894}},finish={{kind="npc",id=40833}},objectives={},prereqs={{quest=92169,mode="any",breadcrumb=false}},rewards={}}
D.quests[93551]={id=93551,name="Praise",title="Praise",level=58,minLevel=54,races=0,classes=0,side=0,xp=6200,type=0,zone=616,repeatable=false,start={{kind="npc",id=255305}},finish={{kind="npc",id=265375}},objectives={},prereqs={{quest=93510,mode="any",breadcrumb=false}},rewards={}}
D.quests[93567]={id=93567,name="Ends Meet",title="Ends Meet",level=58,minLevel=0,races=0,classes=0,side=0,xp=3100,type=0,zone=616,repeatable=false,start={{kind="npc",id=265375}},finish={{kind="npc",id=265375}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=92102,mode="any",breadcrumb=false}},rewards={}}
D.quests[93572]={id=93572,name="To Serve The Draenei",title="To Serve The Draenei",level=55,minLevel=0,races=0,classes=0,side=0,xp=5650,type=0,zone=4,repeatable=false,start={{kind="npc",id=7363}},finish={{kind="npc",id=7363}},objectives={},prereqs={{quest=93685,mode="any",breadcrumb=false}},rewards={}}
D.quests[93609]={id=93609,name="Forlorn Necklace",title="Forlorn Necklace",level=45,minLevel=35,races=0,classes=0,side=0,xp=4850,type=0,zone=16651,repeatable=false,start={},finish={{kind="npc",id=254578}},objectives={{kind="item",target=260247,count=1}},prereqs={{quest=93606,mode="any",breadcrumb=false}},rewards={}}
D.quests[93686]={id=93686,name="Kum'isha's Endeavors",title="Kum'isha's Endeavors",level=55,minLevel=0,races=0,classes=0,side=0,xp=5650,type=0,zone=4,repeatable=true,start={},finish={},objectives={{kind="item",target=8244,count=1}},prereqs={{quest=93685,mode="any",breadcrumb=false}},rewards={}}
D.quests[93830]={id=93830,name="Water of Hyjal",title="Water of Hyjal",level=57,minLevel=59,races=0,classes=0,side=0,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=256626}},finish={{kind="npc",id=256626}},objectives={{kind="item",target=263030,count=1}},prereqs={},rewards={}}
D.quests[93832]={id=93832,name="Shatter the Stonewatchers",title="Shatter the Stonewatchers",level=58,minLevel=0,races=0,classes=0,side=0,xp=4650,type=0,zone=616,repeatable=false,start={{kind="npc",id=256627}},finish={{kind="npc",id=256627}},objectives={{kind="kill",target=249237,count=6}},prereqs={},rewards={}}
D.quests[94271]={id=94271,name="Craftsman's Writ: Ornate Mithril Shoulders",title="Craftsman's Writ: Ornate Mithril Shoulders",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264071}},finish={{kind="npc",id=10921}},objectives={{kind="item",target=264071,count=1},{kind="item",target=7928,count=1}},prereqs={},rewards={}}
D.quests[94276]={id=94276,name="Craftsman's Writ: Wicked Mithril Blade",title="Craftsman's Writ: Wicked Mithril Blade",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264076}},finish={{kind="npc",id=262306}},objectives={{kind="item",target=264076,count=1},{kind="item",target=7943,count=1}},prereqs={},rewards={}}
D.quests[94278]={id=94278,name="Craftsman's Writ: Golden Scale Gauntlets",title="Craftsman's Writ: Golden Scale Gauntlets",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264078}},finish={{kind="npc",id=7801}},objectives={{kind="item",target=264078,count=1},{kind="item",target=9366,count=1}},prereqs={},rewards={}}
D.quests[94279]={id=94279,name="Craftsman's Writ: Heavy Mithril Axe",title="Craftsman's Writ: Heavy Mithril Axe",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264079}},finish={{kind="npc",id=9619}},objectives={{kind="item",target=264079,count=1},{kind="item",target=7941,count=1}},prereqs={},rewards={}}
D.quests[94284]={id=94284,name="Craftsman's Writ: Catseye Ultra Goggles",title="Craftsman's Writ: Catseye Ultra Goggles",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264084}},finish={{kind="npc",id=262143}},objectives={{kind="item",target=264084,count=1},{kind="item",target=10501,count=1}},prereqs={},rewards={}}
D.quests[94287]={id=94287,name="Craftsman's Writ: Fire Goggles",title="Craftsman's Writ: Fire Goggles",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264087}},finish={{kind="npc",id=262294}},objectives={{kind="item",target=264087,count=1},{kind="item",target=10500,count=1}},prereqs={},rewards={}}
D.quests[94291]={id=94291,name="Craftsman's Writ: Dark Iron Bomb",title="Craftsman's Writ: Dark Iron Bomb",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264091}},finish={{kind="npc",id=3000}},objectives={{kind="item",target=264091,count=1},{kind="item",target=16005,count=1}},prereqs={},rewards={}}
D.quests[94305]={id=94305,name="Craftsman's Writ: Shadoweave Gloves",title="Craftsman's Writ: Shadoweave Gloves",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264105}},finish={{kind="npc",id=13656}},objectives={{kind="item",target=264105,count=1},{kind="item",target=10023,count=1}},prereqs={},rewards={}}
D.quests[94309]={id=94309,name="Craftsman's Writ: Star Belt",title="Craftsman's Writ: Star Belt",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264109}},finish={{kind="npc",id=11795}},objectives={{kind="item",target=264109,count=1},{kind="item",target=4329,count=1}},prereqs={},rewards={}}
D.quests[94316]={id=94316,name="Craftsman's Writ: Potion of Demonslaying",title="Craftsman's Writ: Potion of Demonslaying",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264116},{kind="npc",id=8379}},finish={{kind="npc",id=8379}},objectives={{kind="item",target=264116,count=1},{kind="item",target=9224,count=1}},prereqs={},rewards={}}
D.quests[94317]={id=94317,name="Craftsman's Writ: Dreamless Sleep Potion",title="Craftsman's Writ: Dreamless Sleep Potion",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264117}},finish={{kind="npc",id=7363}},objectives={{kind="item",target=264117,count=1},{kind="item",target=12190,count=1}},prereqs={},rewards={}}
D.quests[94318]={id=94318,name="Craftsman's Writ: Greater Fire Protection Potion",title="Craftsman's Writ: Greater Fire Protection Potion",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264118}},finish={{kind="npc",id=14437}},objectives={{kind="item",target=264118,count=1},{kind="item",target=13457,count=1}},prereqs={},rewards={}}
D.quests[94319]={id=94319,name="Craftsman's Writ: Draught of Detect Demon",title="Craftsman's Writ: Draught of Detect Demon",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264119}},finish={{kind="npc",id=257743}},objectives={{kind="item",target=264119,count=1},{kind="item",target=9233,count=1}},prereqs={},rewards={}}
D.quests[94320]={id=94320,name="Craftsman's Writ: Gift of Arthas",title="Craftsman's Writ: Gift of Arthas",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264120}},finish={{kind="npc",id=11706}},objectives={{kind="item",target=264120,count=1},{kind="item",target=9088,count=1}},prereqs={},rewards={}}
D.quests[94322]={id=94322,name="Craftsman's Writ: Limited Invulnerability Potion",title="Craftsman's Writ: Limited Invulnerability Potion",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264122}},finish={{kind="npc",id=11805}},objectives={{kind="item",target=264122,count=1},{kind="item",target=3387,count=1}},prereqs={},rewards={}}
D.quests[94323]={id=94323,name="Craftsman's Writ: Major Rejuvenation Potion",title="Craftsman's Writ: Major Rejuvenation Potion",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264123}},finish={{kind="npc",id=262024}},objectives={{kind="item",target=264123,count=1},{kind="item",target=18253,count=1}},prereqs={},rewards={}}
D.quests[94324]={id=94324,name="Craftsman's Writ: Distilled Firewater",title="Craftsman's Writ: Distilled Firewater",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264124}},finish={{kind="npc",id=262041}},objectives={{kind="item",target=264124,count=1},{kind="item",target=246948,count=1}},prereqs={},rewards={}}
D.quests[94326]={id=94326,name="Craftsman's Writ: Radiant Belt",title="Craftsman's Writ: Radiant Belt",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264126}},finish={{kind="npc",id=7363}},objectives={{kind="item",target=264126,count=1},{kind="item",target=12416,count=1}},prereqs={},rewards={}}
D.quests[94328]={id=94328,name="Craftsman's Writ: Mithril Spurs",title="Craftsman's Writ: Mithril Spurs",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264128}},finish={{kind="npc",id=257750}},objectives={{kind="item",target=264128,count=1},{kind="item",target=7969,count=1}},prereqs={},rewards={}}
D.quests[94333]={id=94333,name="Craftsman's Writ: Ebon Shiv",title="Craftsman's Writ: Ebon Shiv",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264133}},finish={{kind="npc",id=11185}},objectives={{kind="item",target=264133,count=1},{kind="item",target=7947,count=1}},prereqs={},rewards={}}
D.quests[94334]={id=94334,name="Craftsman's Writ: Masterwork Target Dummy",title="Craftsman's Writ: Masterwork Target Dummy",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264134}},finish={{kind="npc",id=11705}},objectives={{kind="item",target=264134,count=1},{kind="item",target=16023,count=1}},prereqs={},rewards={}}
D.quests[94335]={id=94335,name="Craftsman's Writ: Green Lens",title="Craftsman's Writ: Green Lens",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264135}},finish={{kind="npc",id=7363}},objectives={{kind="item",target=264135,count=1},{kind="item",target=10504,count=1}},prereqs={},rewards={}}
D.quests[94336]={id=94336,name="Craftsman's Writ: Lifelike Mechanical Toad",title="Craftsman's Writ: Lifelike Mechanical Toad",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264136}},finish={{kind="npc",id=257673}},objectives={{kind="item",target=264136,count=1},{kind="item",target=15996,count=1}},prereqs={},rewards={}}
D.quests[94337]={id=94337,name="Craftsman's Writ: Gnomish Alarm-O-Bot",title="Craftsman's Writ: Gnomish Alarm-O-Bot",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264137}},finish={{kind="npc",id=257743}},objectives={{kind="item",target=264137,count=1},{kind="item",target=18645,count=1}},prereqs={},rewards={}}
D.quests[94340]={id=94340,name="Craftsman's Writ: Truesilver Transformer",title="Craftsman's Writ: Truesilver Transformer",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264140}},finish={{kind="npc",id=15175}},objectives={{kind="item",target=264140,count=1},{kind="item",target=18631,count=1}},prereqs={},rewards={}}
D.quests[94341]={id=94341,name="Craftsman's Writ: Sniper Scope",title="Craftsman's Writ: Sniper Scope",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264141}},finish={{kind="npc",id=262033}},objectives={{kind="item",target=264141,count=1},{kind="item",target=10548,count=1}},prereqs={},rewards={}}
D.quests[94346]={id=94346,name="Craftsman's Writ: Runic Leather Headband",title="Craftsman's Writ: Runic Leather Headband",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264146}},finish={{kind="npc",id=257743}},objectives={{kind="item",target=264146,count=1},{kind="item",target=15094,count=1}},prereqs={},rewards={}}
D.quests[94347]={id=94347,name="Craftsman's Writ: Wicked Leather Bracers",title="Craftsman's Writ: Wicked Leather Bracers",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264147}},finish={{kind="npc",id=11536}},objectives={{kind="item",target=264147,count=1},{kind="item",target=15084,count=1}},prereqs={},rewards={}}
D.quests[94348]={id=94348,name="Craftsman's Writ: Chimeric Vest",title="Craftsman's Writ: Chimeric Vest",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264148}},finish={{kind="npc",id=14348}},objectives={{kind="item",target=264148,count=1},{kind="item",target=15075,count=1}},prereqs={},rewards={}}
D.quests[94350]={id=94350,name="Craftsman's Writ: Runic Leather Bracers",title="Craftsman's Writ: Runic Leather Bracers",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264150}},finish={{kind="npc",id=262016}},objectives={{kind="item",target=264150,count=1},{kind="item",target=15092,count=1}},prereqs={},rewards={}}
D.quests[94351]={id=94351,name="Craftsman's Writ: Frostsaber Boots",title="Craftsman's Writ: Frostsaber Boots",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264151}},finish={{kind="npc",id=11183}},objectives={{kind="item",target=264151,count=1},{kind="item",target=15071,count=1}},prereqs={},rewards={}}
D.quests[94353]={id=94353,name="Craftsman's Writ: Runecloth Bag",title="Craftsman's Writ: Runecloth Bag",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264153}},finish={{kind="npc",id=7363}},objectives={{kind="item",target=264153,count=1},{kind="item",target=14046,count=1}},prereqs={},rewards={}}
D.quests[94354]={id=94354,name="Craftsman's Writ: Runecloth Boots",title="Craftsman's Writ: Runecloth Boots",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264154}},finish={{kind="npc",id=14437}},objectives={{kind="item",target=264154,count=1},{kind="item",target=13864,count=1}},prereqs={},rewards={}}
D.quests[94355]={id=94355,name="Craftsman's Writ: Tuxedo Jacket",title="Craftsman's Writ: Tuxedo Jacket",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264155}},finish={{kind="npc",id=257743}},objectives={{kind="item",target=264155,count=1},{kind="item",target=10036,count=1}},prereqs={},rewards={}}
D.quests[94358]={id=94358,name="Craftsman's Writ: Shadoweave Mask",title="Craftsman's Writ: Shadoweave Mask",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264158}},finish={{kind="npc",id=15194}},objectives={{kind="item",target=264158,count=1},{kind="item",target=10025,count=1}},prereqs={},rewards={}}
D.quests[94359]={id=94359,name="Craftsman's Writ: Ghostweave Vest",title="Craftsman's Writ: Ghostweave Vest",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264159}},finish={{kind="object",id=642497}},objectives={{kind="item",target=264159,count=1},{kind="item",target=14141,count=1}},prereqs={},rewards={}}
D.quests[94360]={id=94360,name="Craftsman's Writ: Soul Pouch",title="Craftsman's Writ: Soul Pouch",level=60,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16941,repeatable=true,start={{kind="item",id=264160}},finish={{kind="npc",id=262044}},objectives={{kind="item",target=264160,count=1},{kind="item",target=21340,count=1}},prereqs={},rewards={}}
D.quests[94374]={id=94374,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=4,classes=64,side=1,xp=270,type=0,zone=0,repeatable=false,start={{kind="npc",id=257446}},finish={{kind="npc",id=5891}},objectives={},prereqs={{quest=1516,mode="any",breadcrumb=false},{quest=1519,mode="any",breadcrumb=false},{quest=92466,mode="any",breadcrumb=false},{quest=94373,mode="any",breadcrumb=false}},rewards={}}
D.quests[94375]={id=94375,name="Call of Earth",title="Call of Earth",level=4,minLevel=4,races=4,classes=64,side=1,xp=450,type=0,zone=0,repeatable=false,start={{kind="npc",id=5891}},finish={{kind="npc",id=257446}},objectives={},prereqs={{quest=1517,mode="any",breadcrumb=false},{quest=1520,mode="any",breadcrumb=false},{quest=92467,mode="any",breadcrumb=false},{quest=94374,mode="any",breadcrumb=false}},rewards={{kind="item",id=5175,count=1}}}
D.quests[94399]={id=94399,name="Ravasaur Provisions",title="Ravasaur Provisions",level=60,minLevel=58,races=8589934770,classes=0,side=2,xp=0,type=0,zone=490,repeatable=false,start={{kind="npc",id=11701}},finish={{kind="npc",id=11701}},objectives={{kind="item",target=264360,count=5},{kind="item",target=264361,count=1}},prereqs={},rewards={}}
D.quests[94504]={id=94504,name="Barkskin Beginnings",title="Barkskin Beginnings",level=57,minLevel=0,races=0,classes=0,side=0,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=256627}},finish={{kind="npc",id=256627}},objectives={},prereqs={{quest=92111,mode="any",breadcrumb=false}},rewards={}}
D.quests[94912]={id=94912,name="Child of Nature",title="Child of Nature",level=10,minLevel=10,races=4294967296,classes=1024,side=1,xp=850,type=0,zone=0,repeatable=false,start={{kind="npc",id=270459}},finish={{kind="npc",id=5504}},objectives={},prereqs={},rewards={{kind="rep",id=2758,count=1}}}
D.quests[94926]={id=94926,name="Drop the Hammer",title="Drop the Hammer",level=45,minLevel=38,races=4294967373,classes=0,side=1,xp=4850,type=0,zone=16591,repeatable=false,start={{kind="item",id=266889}},finish={{kind="npc",id=257558}},objectives={{kind="item",target=266889,count=1}},prereqs={},rewards={}}
D.quests[94973]={id=94973,name="Krol'dok Moulding",title="Krol'dok Moulding",level=41,minLevel=38,races=8589934770,classes=0,side=2,xp=3300,type=0,zone=16842,repeatable=false,start={{kind="item",id=267137}},finish={},objectives={},prereqs={},rewards={}}
D.quests[95056]={id=95056,name="Krol'dok No More!",title="Krol'dok No More!",level=42,minLevel=40,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16842,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[95107]={id=95107,name="Deeproar Down",title="Deeproar Down",level=58,minLevel=0,races=0,classes=0,side=0,xp=4650,type=0,zone=616,repeatable=false,start={{kind="npc",id=256627}},finish={{kind="npc",id=256650}},objectives={{kind="kill",target=259875,count=1},{kind="item",target=268507,count=1}},prereqs={},rewards={}}
D.quests[95108]={id=95108,name="Mystic Mix",title="Mystic Mix",level=58,minLevel=0,races=0,classes=0,side=0,xp=4650,type=0,zone=616,repeatable=false,start={{kind="npc",id=256650}},finish={{kind="npc",id=256627}},objectives={},prereqs={},rewards={}}
D.quests[95196]={id=95196,name="Watch Yer Back",title="Watch Yer Back",level=53,minLevel=48,races=4294967373,classes=0,side=1,xp=1300,type=0,zone=15,repeatable=false,start={{kind="npc",id=260146}},finish={{kind="npc",id=260271}},objectives={{kind="talk",target=260271,count=1}},prereqs={{quest=95194,mode="any",breadcrumb=false}},rewards={}}
D.quests[95198]={id=95198,name="The Return of the King?",title="The Return of the King?",level=53,minLevel=48,races=4294967373,classes=0,side=1,xp=1300,type=0,zone=15,repeatable=false,start={{kind="npc",id=260271}},finish={{kind="npc",id=260271}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=95196,mode="any",breadcrumb=false}},rewards={}}
D.quests[95248]={id=95248,name="To the Summit of Eternity",title="To the Summit of Eternity",level=59,minLevel=54,races=8589934770,classes=0,side=2,xp=650,type=0,zone=616,repeatable=false,start={{kind="npc",id=244511}},finish={{kind="npc",id=254915}},objectives={},prereqs={{quest=92592,mode="all",breadcrumb=false},{quest=94782,mode="all",breadcrumb=false},{quest=95026,mode="all",breadcrumb=false}},rewards={}}
D.quests[95273]={id=95273,name="Water of Hyjal",title="Water of Hyjal",level=59,minLevel=54,races=0,classes=0,side=0,xp=6400,type=0,zone=616,repeatable=false,start={{kind="npc",id=256626}},finish={{kind="npc",id=256626}},objectives={},prereqs={{quest=93830,mode="any",breadcrumb=false}},rewards={}}
D.quests[95285]={id=95285,name="Right Place, Wrong Time",title="Right Place, Wrong Time",level=53,minLevel=48,races=8589934770,classes=0,side=2,xp=1300,type=0,zone=15,repeatable=false,start={{kind="npc",id=260383}},finish={{kind="npc",id=260383}},objectives={{kind="talk",target=260383,count=1}},prereqs={{quest=95284,mode="any",breadcrumb=false}},rewards={}}
D.quests[95288]={id=95288,name="Smuggler's Paradise",title="Smuggler's Paradise",level=43,minLevel=38,races=0,classes=0,side=0,xp=3600,type=0,zone=16591,repeatable=false,start={{kind="npc",id=255897}},finish={{kind="npc",id=255897}},objectives={{kind="item",target=268796,count=8}},prereqs={{quest=93976,mode="any",breadcrumb=false},{quest=94928,mode="any",breadcrumb=false}},rewards={}}
D.quests[95483]={id=95483,name="Thrall Needs to Know",title="Thrall Needs to Know",level=53,minLevel=48,races=8589934770,classes=0,side=2,xp=2400,type=0,zone=16620,repeatable=false,start={},finish={{kind="npc",id=4949}},objectives={},prereqs={{quest=96369,mode="any",breadcrumb=false}},rewards={}}
D.quests[95511]={id=95511,name="Your First Feline Friend",title="Your First Feline Friend",level=40,minLevel=40,races=8,classes=0,side=1,xp=1550,type=0,zone=1657,repeatable=false,start={{kind="npc",id=4730}},finish={{kind="npc",id=4730}},objectives={{kind="talk",target=261529,count=1},{kind="talk",target=261578,count=1},{kind="talk",target=261579,count=1},{kind="talk",target=265472,count=1}},prereqs={{quest=97074,mode="any",breadcrumb=false}},rewards={}}
D.quests[95599]={id=95599,name="The Old Key",title="The Old Key",level=42,minLevel=35,races=0,classes=0,side=0,xp=3450,type=0,zone=357,repeatable=false,start={},finish={{kind="object",id=642451}},objectives={},prereqs={},rewards={}}
D.quests[95647]={id=95647,name="Lost in the Thicket Things",title="Lost in the Thicket Things",level=31,minLevel=24,races=4294967373,classes=0,side=1,xp=4900,type=0,zone=16732,repeatable=false,start={{kind="npc",id=1480}},finish={{kind="npc",id=262681}},objectives={{kind="talk",target=262681,count=1}},prereqs={{quest=95737,mode="any",breadcrumb=true}},rewards={}}
D.quests[95769]={id=95769,name="Threading a Solution",title="Threading a Solution",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=265788}},finish={{kind="npc",id=265788}},objectives={{kind="item",target=14048,count=6}},prereqs={},rewards={}}
D.quests[95790]={id=95790,name="Digestible Research",title="Digestible Research",level=60,minLevel=55,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16985,repeatable=false,start={},finish={{kind="npc",id=8256}},objectives={{kind="item",target=271972,count=15}},prereqs={},rewards={}}
D.quests[95817]={id=95817,name="Rotgath Stonebeard",title="Rotgath Stonebeard",level=60,minLevel=1,races=4294967373,classes=0,side=1,xp=650,type=0,zone=1537,repeatable=false,start={},finish={},objectives={},prereqs={{quest=95816,mode="any",breadcrumb=false}},rewards={}}
D.quests[95924]={id=95924,name="Panic at the Digsite",title="Panic at the Digsite",level=60,minLevel=55,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16985,repeatable=false,start={{kind="npc",id=8256}},finish={{kind="npc",id=8256}},objectives={{kind="kill",target=261813,count=1},{kind="kill",target=253215,count=6},{kind="kill",target=261786,count=9}},prereqs={},rewards={}}
D.quests[95925]={id=95925,name="Mapping the Way Forward",title="Mapping the Way Forward",level=60,minLevel=55,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16985,repeatable=false,start={{kind="npc",id=8256}},finish={{kind="npc",id=8256}},objectives={},prereqs={},rewards={}}
D.quests[95926]={id=95926,name="The Dark Crystal",title="The Dark Crystal",level=60,minLevel=55,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16985,repeatable=false,start={{kind="npc",id=2055}},finish={{kind="npc",id=2055}},objectives={{kind="item",target=271771,count=1}},prereqs={},rewards={}}
D.quests[95928]={id=95928,name="Crystalline Elements",title="Crystalline Elements",level=60,minLevel=55,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16985,repeatable=false,start={{kind="npc",id=263445}},finish={{kind="npc",id=263445}},objectives={{kind="item",target=271894,count=1},{kind="item",target=271898,count=1},{kind="item",target=271902,count=1},{kind="item",target=271912,count=1}},prereqs={},rewards={}}
D.quests[96027]={id=96027,name="Might Over Magic",title="Might Over Magic",level=41,minLevel=38,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16591,repeatable=false,start={},finish={},objectives={{kind="item",target=271892,count=1}},prereqs={},rewards={}}
D.quests[96028]={id=96028,name="Magic Over Might",title="Magic Over Might",level=40,minLevel=38,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16591,repeatable=false,start={},finish={},objectives={{kind="kill",target=268831,count=1}},prereqs={},rewards={}}
D.quests[96075]={id=96075,name="In Demand - Blackrock Legal Records",title="In Demand - Blackrock Legal Records",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=33,repeatable=false,start={{kind="npc",id=227853}},finish={{kind="npc",id=227853}},objectives={{kind="item",target=272017,count=1},{kind="item",target=272018,count=1},{kind="item",target=272019,count=1}},prereqs={},rewards={}}
D.quests[96087]={id=96087,name="In Demand - Plague Records",title="In Demand - Plague Records",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=227853}},finish={{kind="npc",id=227853}},objectives={{kind="item",target=272023,count=1},{kind="item",target=272024,count=1},{kind="item",target=272025,count=1}},prereqs={},rewards={}}
D.quests[96088]={id=96088,name="In Demand - Titan Relics",title="In Demand - Titan Relics",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=33,repeatable=false,start={{kind="npc",id=227853}},finish={{kind="npc",id=227853}},objectives={{kind="item",target=272026,count=1},{kind="item",target=272027,count=1},{kind="item",target=272028,count=1}},prereqs={},rewards={}}
D.quests[96137]={id=96137,name="Ira's Dagger",title="Ira's Dagger",level=25,minLevel=18,races=4294967373,classes=0,side=1,xp=2000,type=0,zone=10,repeatable=false,start={{kind="item",id=281143}},finish={{kind="npc",id=268}},objectives={{kind="kill",target=923,count=10},{kind="kill",target=628,count=7}},prereqs={},rewards={}}
D.quests[96246]={id=96246,name="Blackmaw Pouches",title="Blackmaw Pouches",level=60,minLevel=55,races=0,classes=0,side=0,xp=0,type=0,zone=16554,repeatable=false,start={{kind="npc",id=235903}},finish={{kind="npc",id=235903}},objectives={{kind="item",target=273050,count=1}},prereqs={{quest=97327,mode="any",breadcrumb=false}},rewards={}}
D.quests[96322]={id=96322,name="A Revenge Now Bitter",title="A Revenge Now Bitter",level=58,minLevel=54,races=0,classes=0,side=0,xp=7750,type=0,zone=616,repeatable=false,start={{kind="npc",id=263757}},finish={{kind="npc",id=257753}},objectives={{kind="talk",target=263757,count=1}},prereqs={{quest=95379,mode="all",breadcrumb=false},{quest=96255,mode="all",breadcrumb=false}},rewards={}}
D.quests[96337]={id=96337,name="More Valuable Than Gold",title="More Valuable Than Gold",level=53,minLevel=48,races=0,classes=0,side=0,xp=11550,type=0,zone=16620,repeatable=false,start={{kind="npc",id=264770},{kind="npc",id=264845}},finish={{kind="object",id=611086}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=96335,mode="any",breadcrumb=false}},rewards={}}
D.quests[96376]={id=96376,name="State Secrets",title="State Secrets",level=53,minLevel=48,races=8589934770,classes=0,side=2,xp=6746,type=0,zone=16620,repeatable=false,start={{kind="npc",id=3230}},finish={{kind="npc",id=3230}},objectives={{kind="item",target=274041,count=1}},prereqs={{quest=96337,mode="any",breadcrumb=false}},rewards={}}
D.quests[96377]={id=96377,name="State Secrets",title="State Secrets",level=53,minLevel=48,races=4294967373,classes=0,side=1,xp=6746,type=0,zone=16620,repeatable=false,start={{kind="npc",id=6946}},finish={{kind="npc",id=6946}},objectives={{kind="item",target=274041,count=1}},prereqs={{quest=96337,mode="any",breadcrumb=false}},rewards={}}
D.quests[96379]={id=96379,name="State Secrets",title="State Secrets",level=53,minLevel=48,races=0,classes=0,side=0,xp=0,type=0,zone=16620,repeatable=false,start={{kind="npc",id=214954}},finish={{kind="npc",id=214954}},objectives={},prereqs={{quest=96337,mode="any",breadcrumb=false}},rewards={}}
D.quests[96476]={id=96476,name="In Search of Aeonas",title="In Search of Aeonas",level=53,minLevel=45,races=5,classes=2,side=1,xp=2650,type=0,zone=0,repeatable=false,start={{kind="npc",id=5492}},finish={{kind="npc",id=221587}},objectives={{kind="event",target=0,count=1}},prereqs={{quest=81766,mode="any",breadcrumb=false}},rewards={}}
D.quests[96561]={id=96561,name="Last Wishes",title="Last Wishes",level=60,minLevel=0,races=0,classes=0,side=0,xp=3300,type=0,zone=616,repeatable=false,start={},finish={{kind="object",id=654150}},objectives={{kind="item",target=274800,count=1}},prereqs={{quest=96558,mode="any",breadcrumb=false}},rewards={}}
D.quests[96602]={id=96602,name="More Unstable Magic",title="More Unstable Magic",level=58,minLevel=48,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16560,repeatable=true,start={{kind="npc",id=252085}},finish={{kind="npc",id=252085}},objectives={{kind="item",target=274964,count=1}},prereqs={{quest=96603,mode="any",breadcrumb=false}},rewards={}}
D.quests[96622]={id=96622,name="A Rest Without Pain",title="A Rest Without Pain",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=600,type=0,zone=16848,repeatable=false,start={{kind="npc",id=244512}},finish={{kind="npc",id=244512}},objectives={{kind="talk",target=265862,count=1},{kind="talk",target=265895,count=1}},prereqs={{quest=96616,mode="any",breadcrumb=false}},rewards={}}
D.quests[96676]={id=96676,name="Unsealing Blackthorne Pact",title="Unsealing Blackthorne Pact",level=59,minLevel=54,races=4294967373,classes=0,side=1,xp=8050,type=0,zone=616,repeatable=false,start={{kind="npc",id=332}},finish={{kind="npc",id=249234}},objectives={},prereqs={{quest=96529,mode="any",breadcrumb=false}},rewards={}}
D.quests[96912]={id=96912,name="Field of Honor: Week 1",title="Field of Honor: Week 1",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=976,repeatable=false,start={{kind="npc",id=267525}},finish={{kind="npc",id=267525}},objectives={},prereqs={},rewards={}}
D.quests[96913]={id=96913,name="Field of Honor: Week 2",title="Field of Honor: Week 2",level=60,minLevel=0,races=0,classes=0,side=0,xp=0,type=0,zone=3277,repeatable=false,start={{kind="npc",id=267525}},finish={{kind="npc",id=267525}},objectives={},prereqs={{quest=96912,mode="any",breadcrumb=false}},rewards={}}
D.quests[96914]={id=96914,name="Field of Honor: Week 3",title="Field of Honor: Week 3",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=3277,repeatable=false,start={{kind="npc",id=267525}},finish={{kind="npc",id=267525}},objectives={},prereqs={{quest=96913,mode="any",breadcrumb=false}},rewards={}}
D.quests[96959]={id=96959,name="Blademaster's Bonfires",title="Blademaster's Bonfires",level=59,minLevel=0,races=0,classes=0,side=0,xp=3200,type=0,zone=616,repeatable=false,start={{kind="npc",id=267121}},finish={{kind="npc",id=267121}},objectives={{kind="object",target=656668,count=1},{kind="object",target=656669,count=1}},prereqs={},rewards={}}
D.quests[97000]={id=97000,name="Grain of Memory",title="Grain of Memory",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=4604}},finish={{kind="object",id=656815}},objectives={},prereqs={},rewards={}}
D.quests[97001]={id=97001,name="Sawyer's Legacy",title="Sawyer's Legacy",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=6000,type=0,zone=616,repeatable=false,start={{kind="object",id=656815}},finish={{kind="npc",id=4604}},objectives={},prereqs={{quest=97000,mode="any",breadcrumb=false}},rewards={}}
D.quests[97006]={id=97006,name="Notarized Claim",title="Notarized Claim",level=60,minLevel=54,races=8589934770,classes=0,side=2,xp=650,type=0,zone=616,repeatable=false,start={{kind="npc",id=4604}},finish={{kind="npc",id=10781}},objectives={},prereqs={{quest=97001,mode="any",breadcrumb=false}},rewards={}}
D.quests[97007]={id=97007,name="Wood Remains",title="Wood Remains",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=4500,type=0,zone=616,repeatable=false,start={{kind="npc",id=10781}},finish={{kind="npc",id=4604}},objectives={},prereqs={{quest=97006,mode="any",breadcrumb=false}},rewards={}}
D.quests[97029]={id=97029,name="Eluvi'ana",title="Eluvi'ana",level=0,minLevel=1,races=0,classes=0,side=0,xp=0,type=0,zone=16593,repeatable=false,start={{kind="npc",id=259012}},finish={{kind="npc",id=259012}},objectives={{kind="item",target=264501,count=1}},prereqs={{quest=93161,mode="any",breadcrumb=false}},rewards={}}
D.quests[97045]={id=97045,name="Your First Horse",title="Your First Horse",level=40,minLevel=40,races=1,classes=0,side=1,xp=0,type=0,zone=12,repeatable=false,start={{kind="npc",id=384}},finish={{kind="npc",id=384}},objectives={{kind="talk",target=267678,count=1},{kind="talk",target=267674,count=1},{kind="talk",target=267677,count=1}},prereqs={},rewards={}}
D.quests[97119]={id=97119,name="Now We're Cooking",title="Now We're Cooking",level=57,minLevel=54,races=8589934770,classes=0,side=2,xp=3000,type=0,zone=616,repeatable=false,start={{kind="npc",id=244512}},finish={{kind="npc",id=244512}},objectives={{kind="item",target=250065,count=6}},prereqs={},rewards={}}
D.quests[97168]={id=97168,name="Material Assistance",title="Material Assistance",level=60,minLevel=58,races=4,classes=64,side=1,xp=4950,type=0,zone=0,repeatable=false,start={{kind="npc",id=258098}},finish={{kind="npc",id=258098}},objectives={{kind="item",target=12800,count=1},{kind="item",target=18335,count=1}},prereqs={},rewards={}}
D.quests[97169]={id=97169,name="The Darkreaver Menace",title="The Darkreaver Menace",level=60,minLevel=0,races=4,classes=64,side=1,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=258098}},finish={{kind="npc",id=258098}},objectives={{kind="item",target=18880,count=1}},prereqs={{quest=97168,mode="any",breadcrumb=false}},rewards={}}
D.quests[97171]={id=97171,name="Your First Horse",title="Your First Horse",level=40,minLevel=40,races=1,classes=0,side=1,xp=1550,type=0,zone=11,repeatable=false,start={{kind="npc",id=1460}},finish={{kind="npc",id=1460}},objectives={{kind="talk",target=268318,count=1},{kind="talk",target=268314,count=1},{kind="talk",target=268316,count=1},{kind="talk",target=268313,count=1}},prereqs={},rewards={}}
D.quests[97174]={id=97174,name="A Worthy Endeavor",title="A Worthy Endeavor",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246344},{kind="npc",id=246349},{kind="npc",id=260093}},finish={{kind="npc",id=246378}},objectives={},prereqs={},rewards={}}
D.quests[97175]={id=97175,name="Due Sacrifice",title="Due Sacrifice",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={{kind="npc",id=5994}},objectives={},prereqs={{quest=97174,mode="any",breadcrumb=false}},rewards={}}
D.quests[97176]={id=97176,name="Exorcising Terrordale",title="Exorcising Terrordale",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={{kind="npc",id=246378}},objectives={{kind="kill",target=14564,count=25}},prereqs={{quest=97177,mode="any",breadcrumb=false}},rewards={}}
D.quests[97177]={id=97177,name="Acts of Mercy",title="Acts of Mercy",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=5994}},finish={{kind="npc",id=246378}},objectives={},prereqs={{quest=97175,mode="any",breadcrumb=false}},rewards={}}
D.quests[97178]={id=97178,name="Ott of Tarren Mill",title="Ott of Tarren Mill",level=60,minLevel=0,races=8589934770,classes=0,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={{kind="npc",id=3539}},objectives={},prereqs={},rewards={}}
D.quests[97179]={id=97179,name="Collection of Goods",title="Collection of Goods",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=3539}},finish={{kind="npc",id=3539}},objectives={{kind="item",target=13180,count=5},{kind="item",target=8836,count=10},{kind="item",target=14047,count=40},{kind="item",target=12360,count=6}},prereqs={{quest=97178,mode="any",breadcrumb=false}},rewards={}}
D.quests[97180]={id=97180,name="Ott's Finest Work",title="Ott's Finest Work",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=3539}},finish={{kind="npc",id=246378}},objectives={},prereqs={{quest=7642,mode="any",breadcrumb=false},{quest=97179,mode="any",breadcrumb=false}},rewards={}}
D.quests[97182]={id=97182,name="An Offering of Vengeance",title="An Offering of Vengeance",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={},objectives={{kind="item",target=18775,count=1}},prereqs={{quest=97176,mode="all",breadcrumb=false},{quest=97180,mode="all",breadcrumb=false}},rewards={}}
D.quests[97183]={id=97183,name="Blessed Arcanite Barding",title="Blessed Arcanite Barding",level=60,minLevel=60,races=21,classes=2,side=0,xp=0,type=0,zone=0,repeatable=false,start={},finish={{kind="npc",id=246378}},objectives={},prereqs={},rewards={}}
D.quests[97184]={id=97184,name="The Divination Scryer",title="The Divination Scryer",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={{kind="npc",id=246378}},objectives={{kind="item",target=12800,count=1},{kind="item",target=18335,count=1}},prereqs={{quest=7644,mode="any",breadcrumb=false},{quest=97183,mode="any",breadcrumb=false}},rewards={}}
D.quests[97185]={id=97185,name="Justice and Retribution",title="Justice and Retribution",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=246378}},finish={},objectives={{kind="item",target=276783,count=1},{kind="item",target=18792,count=1}},prereqs={{quest=7646,mode="any",breadcrumb=false},{quest=97184,mode="any",breadcrumb=false}},rewards={}}
D.quests[97186]={id=97186,name="Manna-Enriched Horse Feed",title="Manna-Enriched Horse Feed",level=60,minLevel=60,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=11878}},finish={{kind="npc",id=11878}},objectives={{kind="item",target=13724,count=20}},prereqs={},rewards={}}
D.quests[97264]={id=97264,name="Shardtooth Pulling",title="Shardtooth Pulling",level=58,minLevel=55,races=8589934770,classes=0,side=2,xp=6200,type=0,zone=618,repeatable=false,start={{kind="npc",id=11718}},finish={{kind="npc",id=11718}},objectives={{kind="kill",target=7445,count=12}},prereqs={},rewards={}}
D.quests[97270]={id=97270,name="Brawl at the Maul",title="Brawl at the Maul",level=60,minLevel=0,races=0,classes=0,side=0,xp=650,type=0,zone=3217,repeatable=false,start={},finish={{kind="npc",id=14395}},objectives={},prereqs={},rewards={}}
D.quests[97403]={id=97403,name="Two-Headed Ravagers",title="Two-Headed Ravagers",level=59,minLevel=55,races=8589934770,classes=0,side=2,xp=6400,type=0,zone=618,repeatable=false,start={{kind="npc",id=11751}},finish={{kind="npc",id=11751}},objectives={{kind="kill",target=7449,count=15}},prereqs={},rewards={}}
D.quests[97404]={id=97404,name="Too Bad to Bear",title="Too Bad to Bear",level=59,minLevel=55,races=8589934770,classes=0,side=2,xp=6400,type=0,zone=618,repeatable=false,start={{kind="npc",id=11718}},finish={{kind="npc",id=11718}},objectives={{kind="item",target=278097,count=1},{kind="item",target=278098,count=1}},prereqs={{quest=97264,mode="any",breadcrumb=false}},rewards={}}
D.quests[97411]={id=97411,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=16,classes=2,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=22381,count=15},{kind="item",target=16722,count=1}},prereqs={},rewards={}}
D.quests[97412]={id=97412,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=16,classes=2,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16723,count=1},{kind="item",target=16724,count=1}},prereqs={{quest=8978,mode="any",breadcrumb=false}},rewards={}}
D.quests[97413]={id=97413,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=16,classes=2,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16725,count=1},{kind="item",target=16728,count=1},{kind="item",target=16729,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[97414]={id=97414,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=16,classes=2,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=230317}},finish={{kind="npc",id=230317}},objectives={{kind="item",target=16727,count=1},{kind="item",target=16726,count=1}},prereqs={{quest=8998,mode="any",breadcrumb=false}},rewards={}}
D.quests[97446]={id=97446,name="Your First Riding Kodo",title="Your First Riding Kodo",level=40,minLevel=40,races=32,classes=0,side=2,xp=0,type=0,zone=406,repeatable=false,start={{kind="npc",id=269152}},finish={{kind="npc",id=269152}},objectives={{kind="kill",target=269139,count=1},{kind="kill",target=269140,count=1},{kind="kill",target=269138,count=1},{kind="kill",target=269141,count=1}},prereqs={},rewards={}}
D.quests[97447]={id=97447,name="An Earnest Proposition",title="An Earnest Proposition",level=60,minLevel=58,races=4,classes=64,side=1,xp=6600,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=21928,count=15},{kind="item",target=16671,count=1}},prereqs={},rewards={}}
D.quests[97448]={id=97448,name="Just Compensation",title="Just Compensation",level=60,minLevel=58,races=4,classes=64,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16673,count=1},{kind="item",target=16672,count=1}},prereqs={{quest=8977,mode="any",breadcrumb=false}},rewards={}}
D.quests[97449]={id=97449,name="Anthion's Parting Words",title="Anthion's Parting Words",level=60,minLevel=58,races=4,classes=64,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=16016}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16670,count=1},{kind="item",target=16668,count=1},{kind="item",target=16669,count=1}},prereqs={{quest=9015,mode="any",breadcrumb=false}},rewards={}}
D.quests[97450]={id=97450,name="Saving the Best for Last",title="Saving the Best for Last",level=60,minLevel=58,races=4,classes=64,side=1,xp=0,type=0,zone=1537,repeatable=false,start={{kind="npc",id=230319}},finish={{kind="npc",id=230319}},objectives={{kind="item",target=16667,count=1},{kind="item",target=16666,count=1}},prereqs={{quest=8997,mode="any",breadcrumb=false}},rewards={}}
D.quests[97883]={id=97883,name="End of the Dark Horde",title="End of the Dark Horde",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=0,type=0,zone=1519,repeatable=false,start={{kind="npc",id=332}},finish={{kind="npc",id=14394}},objectives={},prereqs={{quest=84377,mode="any",breadcrumb=false}},rewards={}}
D.quests[97987]={id=97987,name="Stormwind's High Order",title="Stormwind's High Order",level=57,minLevel=53,races=4294967373,classes=0,side=1,xp=6000,type=0,zone=139,repeatable=false,start={{kind="npc",id=11706}},finish={{kind="npc",id=270112}},objectives={},prereqs={{quest=98109,mode="any",breadcrumb=false}},rewards={}}
D.quests[97988]={id=97988,name="Orgrimmar's Windshapers",title="Orgrimmar's Windshapers",level=57,minLevel=53,races=8589934770,classes=0,side=2,xp=6000,type=0,zone=139,repeatable=false,start={{kind="npc",id=11706}},finish={{kind="npc",id=255679}},objectives={},prereqs={{quest=98109,mode="any",breadcrumb=false}},rewards={}}
D.quests[98096]={id=98096,name="Sisters In Duty",title="Sisters In Duty",level=47,minLevel=45,races=4294967373,classes=0,side=1,xp=420,type=0,zone=16,repeatable=false,start={{kind="npc",id=8396}},finish={{kind="npc",id=239822}},objectives={},prereqs={{quest=98067,mode="any",breadcrumb=false}},rewards={}}
D.quests[98166]={id=98166,name="Your First Horse",title="Your First Horse",level=40,minLevel=40,races=1,classes=0,side=1,xp=1550,type=0,zone=11,repeatable=false,start={{kind="npc",id=4885}},finish={},objectives={},prereqs={},rewards={}}
D.quests[98223]={id=98223,name="Old Habits",title="Old Habits",level=31,minLevel=23,races=4294967373,classes=0,side=1,xp=1250,type=0,zone=11,repeatable=false,start={{kind="object",id=671518}},finish={{kind="npc",id=2104}},objectives={},prereqs={{quest=98221,mode="any",breadcrumb=false}},rewards={}}
D.quests[98245]={id=98245,name="Razormaw Needling",title="Razormaw Needling",level=29,minLevel=21,races=4294967373,classes=0,side=1,xp=2350,type=0,zone=11,repeatable=false,start={{kind="npc",id=270637}},finish={{kind="npc",id=270637}},objectives={{kind="item",target=280103,count=10}},prereqs={{quest=98240,mode="any",breadcrumb=true}},rewards={}}
D.quests[98426]={id=98426,name="REUSEME",title="REUSEME",level=38,minLevel=36,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16591,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[98476]={id=98476,name="More Unstable Magic",title="More Unstable Magic",level=58,minLevel=48,races=8589934770,classes=0,side=2,xp=0,type=0,zone=215,repeatable=true,start={{kind="npc",id=272633}},finish={{kind="npc",id=272633}},objectives={{kind="item",target=274964,count=1}},prereqs={{quest=98477,mode="any",breadcrumb=false}},rewards={}}
D.quests[98529]={id=98529,name="Junkboxes Needed",title="Junkboxes Needed",level=60,minLevel=50,races=0,classes=0,side=0,xp=0,type=0,zone=36,repeatable=false,start={{kind="npc",id=6707}},finish={},objectives={},prereqs={},rewards={}}
D.quests[98890]={id=98890,name="Conflict at Darkspear Islands",title="Conflict at Darkspear Islands",level=49,minLevel=40,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15350}},finish={{kind="npc",id=15350}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98887,mode="any",breadcrumb=false},{quest=98889,mode="any",breadcrumb=false},{quest=98891,mode="any",breadcrumb=false},{quest=98893,mode="any",breadcrumb=false}},rewards={}}
D.quests[98891]={id=98891,name="Conflict at Darkspear Islands",title="Conflict at Darkspear Islands",level=59,minLevel=50,races=8589934770,classes=0,side=2,xp=6400,type=0,zone=16606,repeatable=false,start={{kind="npc",id=15350}},finish={{kind="npc",id=15350}},objectives={{kind="item",target=274895,count=3}},prereqs={},rewards={}}
D.quests[98892]={id=98892,name="Conflict at Darkspear Islands",title="Conflict at Darkspear Islands",level=59,minLevel=50,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15350}},finish={{kind="npc",id=15350}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98887,mode="any",breadcrumb=false},{quest=98889,mode="any",breadcrumb=false},{quest=98891,mode="any",breadcrumb=false},{quest=98893,mode="any",breadcrumb=false}},rewards={}}
D.quests[98893]={id=98893,name="Conflict at Darkspear Islands",title="Conflict at Darkspear Islands",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=6600,type=0,zone=16606,repeatable=false,start={{kind="npc",id=15350}},finish={{kind="npc",id=15350}},objectives={{kind="item",target=274895,count=3}},prereqs={},rewards={}}
D.quests[98894]={id=98894,name="Conflict at Darkspear Islands",title="Conflict at Darkspear Islands",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15350}},finish={{kind="npc",id=15350}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98887,mode="any",breadcrumb=false},{quest=98889,mode="any",breadcrumb=false},{quest=98891,mode="any",breadcrumb=false},{quest=98893,mode="any",breadcrumb=false}},rewards={}}
D.quests[98898]={id=98898,name="Darkspear Islands Clash",title="Darkspear Islands Clash",level=49,minLevel=40,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15351}},finish={{kind="npc",id=15351}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98895,mode="any",breadcrumb=false},{quest=98897,mode="any",breadcrumb=false},{quest=98899,mode="any",breadcrumb=false},{quest=98901,mode="any",breadcrumb=false}},rewards={}}
D.quests[98900]={id=98900,name="Darkspear Islands Clash",title="Darkspear Islands Clash",level=59,minLevel=50,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15351}},finish={{kind="npc",id=15351}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98895,mode="any",breadcrumb=false},{quest=98897,mode="any",breadcrumb=false},{quest=98899,mode="any",breadcrumb=false},{quest=98901,mode="any",breadcrumb=false}},rewards={}}
D.quests[98901]={id=98901,name="Darkspear Islands Clash",title="Darkspear Islands Clash",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=6600,type=0,zone=16606,repeatable=false,start={{kind="npc",id=15351}},finish={{kind="npc",id=15351}},objectives={{kind="item",target=274895,count=3}},prereqs={},rewards={}}
D.quests[98902]={id=98902,name="Darkspear Islands Clash",title="Darkspear Islands Clash",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=0,type=0,zone=16606,repeatable=true,start={{kind="npc",id=15351}},finish={{kind="npc",id=15351}},objectives={{kind="item",target=274895,count=1}},prereqs={{quest=98895,mode="any",breadcrumb=false},{quest=98897,mode="any",breadcrumb=false},{quest=98899,mode="any",breadcrumb=false},{quest=98901,mode="any",breadcrumb=false}},rewards={}}
D.quests[98904]={id=98904,name="The Battle for Darkspear Islands!",title="The Battle for Darkspear Islands!",level=49,minLevel=40,races=4294967373,classes=0,side=1,xp=4550,type=0,zone=16606,repeatable=false,start={{kind="npc",id=275273}},finish={{kind="npc",id=275273}},objectives={{kind="event",target=0,count=1}},prereqs={},rewards={}}
D.quests[98905]={id=98905,name="The Battle for Darkspear Islands!",title="The Battle for Darkspear Islands!",level=60,minLevel=50,races=4294967373,classes=0,side=1,xp=6600,type=0,zone=16606,repeatable=false,start={{kind="npc",id=275273}},finish={{kind="npc",id=275273}},objectives={{kind="event",target=0,count=1}},prereqs={},rewards={}}
D.quests[98907]={id=98907,name="The Battle for Darkspear Islands!",title="The Battle for Darkspear Islands!",level=49,minLevel=40,races=8589934770,classes=0,side=2,xp=4550,type=0,zone=16606,repeatable=false,start={{kind="npc",id=275276}},finish={{kind="npc",id=275276}},objectives={{kind="event",target=0,count=1}},prereqs={},rewards={}}
D.quests[98908]={id=98908,name="The Battle for Darkspear Islands!",title="The Battle for Darkspear Islands!",level=60,minLevel=50,races=8589934770,classes=0,side=2,xp=6600,type=0,zone=16606,repeatable=false,start={{kind="npc",id=275276}},finish={{kind="npc",id=275276}},objectives={{kind="event",target=0,count=1}},prereqs={},rewards={}}
D.quests[98911]={id=98911,name="Darkspear's Standard Care Package",title="Darkspear's Standard Care Package",level=49,minLevel=40,races=8589934770,classes=0,side=2,xp=460,type=0,zone=16606,repeatable=false,start={},finish={},objectives={{kind="talk",target=2798,count=3000}},prereqs={},rewards={}}
D.quests[98912]={id=98912,name="Darkspear's Advanced Care Package",title="Darkspear's Advanced Care Package",level=60,minLevel=50,races=8589934770,classes=0,side=2,xp=650,type=0,zone=16606,repeatable=false,start={},finish={},objectives={{kind="talk",target=2798,count=3000}},prereqs={},rewards={}}
D.quests[98914]={id=98914,name="Darkspear's Standard Care Package",title="Darkspear's Standard Care Package",level=49,minLevel=40,races=4294967373,classes=0,side=1,xp=460,type=0,zone=16606,repeatable=false,start={},finish={},objectives={{kind="talk",target=2799,count=3000}},prereqs={},rewards={}}
D.quests[98915]={id=98915,name="Darkspear's Advanced Care Package",title="Darkspear's Advanced Care Package",level=60,minLevel=50,races=4294967373,classes=0,side=1,xp=650,type=0,zone=16606,repeatable=false,start={},finish={},objectives={{kind="talk",target=2799,count=3000}},prereqs={},rewards={}}
D.quests[98919]={id=98919,name="Conquering the Island",title="Conquering the Island",level=60,minLevel=0,races=0,classes=0,side=0,xp=9950,type=0,zone=16606,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[99187]={id=99187,name="The Reliquary of Tyr",title="The Reliquary of Tyr",level=58,minLevel=50,races=16,classes=2,side=2,xp=0,type=0,zone=0,repeatable=false,start={{kind="npc",id=276110}},finish={{kind="npc",id=276110}},objectives={{kind="item",target=286415,count=1}},prereqs={},rewards={}}
D.quests[99201]={id=99201,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=7953}},finish={},objectives={},prereqs={},rewards={}}
D.quests[99202]={id=99202,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=0,type=0,zone=215,repeatable=false,start={{kind="npc",id=3690}},finish={{kind="npc",id=3685}},objectives={},prereqs={},rewards={}}
D.quests[99203]={id=99203,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=16593,repeatable=false,start={{kind="npc",id=265756}},finish={{kind="npc",id=265756}},objectives={},prereqs={},rewards={}}
D.quests[99204]={id=99204,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=4752}},finish={{kind="npc",id=3362}},objectives={},prereqs={},rewards={}}
D.quests[99205]={id=99205,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=8,classes=0,side=1,xp=0,type=0,zone=1657,repeatable=false,start={{kind="npc",id=4753}},finish={{kind="npc",id=4730}},objectives={},prereqs={},rewards={}}
D.quests[99206]={id=99206,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=12,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[99208]={id=99208,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=16,classes=0,side=2,xp=0,type=0,zone=85,repeatable=false,start={{kind="npc",id=4773}},finish={{kind="npc",id=4731}},objectives={},prereqs={},rewards={}}
D.quests[99209]={id=99209,name="Swift as the Wind",title="Swift as the Wind",level=60,minLevel=60,races=4,classes=0,side=1,xp=0,type=0,zone=1,repeatable=false,start={{kind="npc",id=4772}},finish={{kind="npc",id=1261}},objectives={},prereqs={},rewards={}}
D.quests[99210]={id=99210,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=4,classes=0,side=1,xp=0,type=0,zone=1,repeatable=false,start={{kind="npc",id=1261}},finish={{kind="npc",id=1261}},objectives={{kind="talk",target=276737,count=1},{kind="talk",target=276779,count=1},{kind="talk",target=276783,count=1}},prereqs={},rewards={}}
D.quests[99211]={id=99211,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=16,classes=0,side=2,xp=0,type=0,zone=85,repeatable=false,start={},finish={},objectives={{kind="talk",target=276793,count=1},{kind="talk",target=276797,count=1},{kind="talk",target=276796,count=1}},prereqs={},rewards={}}
D.quests[99212]={id=99212,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=64,classes=0,side=1,xp=0,type=0,zone=1,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[99213]={id=99213,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=12,repeatable=false,start={},finish={},objectives={{kind="talk",target=276785,count=1},{kind="talk",target=276786,count=1},{kind="talk",target=276787,count=1}},prereqs={},rewards={}}
D.quests[99214]={id=99214,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=4294967373,classes=0,side=1,xp=0,type=0,zone=1657,repeatable=false,start={{kind="npc",id=4730}},finish={{kind="npc",id=4730}},objectives={{kind="talk",target=276730,count=1},{kind="talk",target=276731,count=1},{kind="talk",target=276732,count=1}},prereqs={},rewards={}}
D.quests[99215]={id=99215,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=8589934770,classes=0,side=2,xp=0,type=0,zone=1637,repeatable=false,start={{kind="npc",id=3362}},finish={{kind="npc",id=3362}},objectives={{kind="talk",target=276833,count=1},{kind="talk",target=276805,count=1},{kind="talk",target=276832,count=1}},prereqs={},rewards={}}
D.quests[99216]={id=99216,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=0,classes=0,side=0,xp=0,type=0,zone=16593,repeatable=false,start={},finish={},objectives={{kind="talk",target=265762,count=1},{kind="talk",target=265761,count=1},{kind="talk",target=265760,count=1}},prereqs={},rewards={}}
D.quests[99217]={id=99217,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=32,classes=0,side=2,xp=0,type=0,zone=215,repeatable=false,start={{kind="npc",id=3685}},finish={{kind="npc",id=3685}},objectives={{kind="talk",target=276877,count=1},{kind="talk",target=276876,count=1},{kind="talk",target=276879,count=1}},prereqs={},rewards={}}
D.quests[99218]={id=99218,name="An Epic Ride",title="An Epic Ride",level=60,minLevel=60,races=128,classes=0,side=2,xp=0,type=0,zone=14,repeatable=false,start={},finish={},objectives={{kind="talk",target=276803,count=1},{kind="talk",target=276800,count=1},{kind="talk",target=276801,count=1}},prereqs={},rewards={}}
D.quests[99233]={id=99233,name="Brawl at the Maul",title="Brawl at the Maul",level=60,minLevel=0,races=0,classes=0,side=0,xp=0,type=0,zone=3217,repeatable=false,start={},finish={{kind="npc",id=14395}},objectives={},prereqs={},rewards={}}
D.quests[99234]={id=99234,name="Brawl at the Maul",title="Brawl at the Maul",level=60,minLevel=0,races=0,classes=0,side=0,xp=0,type=0,zone=3217,repeatable=false,start={},finish={},objectives={},prereqs={},rewards={}}
D.quests[99435]={id=99435,name="The Great Masquerade",title="The Great Masquerade",level=60,minLevel=0,races=4294967373,classes=0,side=1,xp=9950,type=0,zone=1519,repeatable=false,start={{kind="npc",id=17804}},finish={{kind="npc",id=1748}},objectives={},prereqs={{quest=6402,mode="any",breadcrumb=false}},rewards={}}
D.npcRanks={[43]=1,[471]=1,[639]=1,[1748]=1,[1756]=1,[2041]=1,[2753]=4,[3083]=1,[3468]=1,[3469]=1,[3736]=4,[4438]=1,[7846]=2,[9024]=1,[9025]=1,[9041]=1,[9042]=1,[10819]=2,[10820]=2,[11383]=2,[14454]=2,[14457]=2,[14461]=2,[14464]=2,[15467]=1,[184383]=1,[185320]=1,[185631]=1,[185658]=1,[186348]=3,[187162]=3,[187309]=3,[187346]=1,[187724]=1,[187725]=1,[187728]=1,[187729]=1,[187798]=1,[187801]=1,[187993]=1,[188018]=1,[201722]=1,[202699]=1,[202838]=1,[202839]=1,[202840]=1,[203079]=4,[204068]=1,[204070]=4,[204091]=1,[204253]=1,[204645]=1,[204675]=1,[204921]=1,[204940]=1,[204960]=1,[204961]=1,[204962]=1,[205382]=4,[205733]=1,[205765]=1,[206217]=1,[207356]=1,[207358]=1,[207359]=1,[207367]=1,[207515]=1,[208124]=4,[208196]=1,[208638]=1,[208812]=4,[208841]=2,[208842]=2,[208843]=4,[208844]=4,[208845]=4,[208846]=4,[208847]=4,[209209]=1,[209213]=1,[209214]=1,[209678]=1,[209742]=4,[209928]=4,[210451]=1,[210482]=1,[210537]=1,[210549]=1,[210697]=1,[211146]=1,[211736]=1,[211764]=2,[211765]=2,[211875]=1,[211951]=2,[211952]=1,[211953]=1,[211954]=1,[211955]=1,[211956]=3,[212159]=3,[212209]=1,[212261]=1,[212458]=1,[212461]=1,[212463]=1,[212692]=1,[212694]=1,[212699]=1,[212703]=1,[212706]=1,[212707]=3,[212727]=1,[212728]=1,[212729]=1,[212730]=3,[212763]=1,[212801]=3,[212802]=3,[212803]=3,[212804]=3,[212809]=1,[212837]=1,[212934]=3,[212953]=3,[212969]=3,[212970]=3,[213334]=1,[213451]=1,[213711]=1,[213994]=1,[214190]=1,[214528]=1,[214603]=1,[214612]=1,[214914]=1,[215108]=1,[215728]=1,[215890]=1,[215974]=1,[216659]=1,[216660]=1,[216661]=1,[216662]=1,[216666]=1,[216668]=1,[216669]=1,[216670]=2,[216671]=1,[216810]=1,[216931]=1,[216937]=1,[217049]=3,[217280]=1,[217302]=1,[217392]=1,[217580]=1,[217582]=1,[217605]=1,[217706]=3,[217707]=3,[217733]=1,[217942]=1,[217943]=1,[217956]=1,[217969]=1,[218057]=1,[218115]=1,[218231]=3,[218233]=1,[218234]=1,[218242]=1,[218243]=1,[218244]=1,[218245]=1,[218273]=4,[218343]=1,[218537]=1,[218538]=1,[218571]=1,[218606]=1,[218616]=1,[218624]=1,[218631]=1,[218673]=1,[218690]=3,[218718]=1,[218721]=1,[218726]=1,[218748]=1,[218819]=1,[218868]=1,[218922]=1,[218931]=1,[218969]=1,[218970]=1,[218971]=1,[218972]=1,[218973]=1,[218974]=1,[218975]=1,[219177]=3,[220007]=1,[220072]=1,[220076]=1,[220142]=1,[220170]=1,[220174]=1,[220178]=1,[220179]=1,[220833]=1,[220864]=1,[220942]=1,[221173]=1,[221204]=1,[221206]=1,[221207]=1,[221259]=1,[221263]=1,[221264]=1,[221265]=1,[221266]=1,[221267]=1,[221325]=1,[221329]=1,[221331]=1,[221333]=4,[221334]=1,[221367]=1,[221373]=1,[221389]=1,[221391]=1,[221393]=1,[221394]=1,[221396]=1,[221426]=1,[221637]=1,[221638]=1,[221639]=1,[221640]=1,[221759]=1,[221761]=1,[221762]=1,[221833]=1,[221834]=1,[221835]=1,[221836]=1,[221837]=1,[221924]=1,[221942]=1,[221943]=1,[222044]=1,[222198]=1,[222407]=1,[222409]=1,[222413]=1,[222415]=1,[222522]=1,[222525]=1,[222530]=1,[222531]=1,[222546]=1,[222573]=1,[222726]=2,[222789]=1,[222897]=1,[222968]=1,[222977]=1,[223264]=1,[223265]=1,[223581]=1,[223586]=1,[223587]=1,[223588]=1,[224242]=1,[224243]=1,[224250]=1,[224253]=1,[224254]=1,[224255]=1,[224258]=1,[224259]=1,[224260]=1,[224262]=1,[224263]=1,[224328]=1,[224386]=1,[224743]=1,[224965]=2,[226921]=1,[226922]=1,[226923]=1,[226982]=1,[227019]=1,[227028]=1,[227140]=1,[227206]=1,[227493]=1,[227819]=1,[227866]=3,[227939]=3,[227985]=1,[227996]=1,[228022]=1,[228287]=1,[228353]=3,[228414]=1,[228429]=3,[228430]=3,[228431]=3,[228432]=3,[228433]=3,[228434]=3,[228435]=3,[228436]=3,[228437]=3,[228438]=3,[228441]=1,[228442]=1,[228611]=2,[228673]=2,[228720]=1,[228721]=4,[228722]=1,[228725]=1,[228726]=1,[228727]=1,[228728]=2,[228729]=1,[228747]=1,[228771]=1,[228814]=2,[228816]=1,[228820]=1,[228833]=1,[228834]=1,[228835]=1,[228836]=1,[228837]=1,[228838]=1,[228906]=1,[228907]=1,[228908]=1,[228909]=1,[228910]=1,[228911]=1,[228912]=1,[228913]=1,[228914]=1,[228915]=1,[228916]=1,[228917]=1,[228918]=1,[228919]=1,[228920]=1,[228934]=3,[228944]=1,[228956]=1,[228969]=4,[228970]=4,[229057]=1,[229732]=1,[229733]=1,[229840]=1,[230302]=3,[230775]=1,[231178]=1,[231430]=1,[231485]=3,[231494]=3,[231500]=1,[231661]=2,[231858]=1,[231868]=1,[231871]=1,[231872]=1,[231887]=1,[231980]=1,[231982]=1,[231990]=1,[231991]=1,[231992]=1,[231996]=1,[232075]=1,[232215]=2,[232216]=2,[232309]=1,[232424]=1,[232479]=3,[232529]=1,[232556]=2,[232557]=2,[232587]=3,[232625]=3,[232627]=1,[232632]=1,[232638]=1,[232670]=3,[232694]=1,[232729]=1,[232744]=1,[232752]=1,[232855]=1,[232886]=1,[232929]=1,[232932]=1,[232939]=1,[232942]=1,[232945]=1,[233033]=1,[233158]=1,[233165]=1,[233178]=1,[233382]=3,[233414]=1,[233776]=1,[234539]=1,[234755]=1,[234762]=1,[234798]=1,[234800]=1,[234814]=1,[234830]=1,[234880]=3,[235180]=3,[235197]=3,[235207]=3,[235208]=3,[235209]=3,[235232]=3,[235325]=1,[235843]=1,[235844]=1,[235892]=1,[236869]=1,[237439]=1,[237810]=3,[237957]=1,[237964]=1,[238024]=1,[238055]=1,[238093]=3,[238126]=1,[238191]=1,[238192]=1,[238193]=1,[238206]=1,[238208]=1,[238211]=1,[238213]=1,[238233]=1,[238234]=1,[238245]=1,[238252]=1,[238321]=3,[238322]=3,[238365]=1,[238377]=3,[238415]=1,[238416]=1,[238417]=1,[238418]=1,[238419]=1,[238420]=1,[238422]=1,[238423]=1,[238428]=1,[238461]=1,[238499]=1,[238509]=1,[238511]=1,[238526]=1,[238527]=1,[238528]=1,[238556]=1,[238558]=1,[238559]=1,[238560]=1,[238562]=1,[238598]=1,[238627]=1,[238628]=1,[238637]=1,[238638]=1,[238639]=1,[238640]=1,[238641]=1,[238642]=1,[238644]=1,[238645]=1,[238646]=1,[238648]=1,[238656]=1,[238657]=1,[238678]=1,[238679]=1,[238725]=1,[238737]=1,[238745]=1,[238954]=1,[238992]=1,[239031]=1,[239032]=1,[239036]=1,[239046]=1,[239047]=1,[239328]=1,[239329]=1,[239365]=1,[239382]=1,[239817]=3,[239820]=3,[239855]=3,[240247]=1,[240310]=1,[240352]=1,[240779]=1,[240780]=1,[240781]=1,[240782]=1,[240783]=1,[240784]=1,[240785]=1,[240786]=1,[240787]=1,[240788]=1,[240789]=1,[240793]=1,[240794]=1,[240795]=1,[240796]=1,[240797]=2,[240798]=1,[240799]=1,[240800]=1,[240801]=1,[240802]=1,[240803]=1,[240804]=1,[240805]=1,[240806]=1,[240807]=1,[240808]=1,[240809]=1,[240810]=1,[240811]=1,[240812]=1,[241006]=1,[241021]=1,[241048]=1,[241119]=1,[241120]=1,[241121]=1,[241122]=1,[241123]=1,[241334]=3,[241406]=1,[241407]=1,[241409]=1,[241411]=1,[241434]=1,[241492]=1,[241493]=1,[241518]=1,[241519]=1,[241665]=1,[241768]=1,[241769]=1,[241770]=1,[241772]=1,[241778]=1,[241838]=1,[241895]=1,[241904]=1,[241906]=1,[241921]=1,[241940]=3,[242062]=1,[242092]=1,[242098]=1,[242106]=1,[242109]=1,[242111]=1,[242112]=1,[242114]=1,[242115]=1,[242125]=1,[242135]=1,[242145]=3,[242148]=1,[242160]=1,[242214]=1,[242216]=1,[242218]=1,[242224]=1,[242250]=1,[242271]=1,[242272]=1,[242275]=1,[242279]=1,[242282]=1,[242283]=1,[242290]=1,[242296]=1,[242298]=1,[242301]=1,[242304]=1,[242308]=1,[242310]=1,[242371]=1,[242466]=1,[242477]=1,[242499]=3,[242501]=3,[242510]=1,[242547]=1,[242554]=1,[242555]=1,[242556]=1,[242557]=1,[242558]=1,[242559]=1,[242560]=1,[242561]=1,[242562]=1,[242563]=1,[242564]=1,[242565]=1,[242572]=1,[242575]=1,[242576]=1,[242577]=2,[242605]=1,[242757]=1,[242782]=1,[242788]=1,[242789]=1,[242790]=1,[242791]=1,[242792]=1,[242793]=1,[242827]=2,[242853]=1,[242867]=3,[242870]=1,[242872]=3,[242874]=3,[242877]=3,[242878]=3,[242908]=1,[242922]=1,[242926]=1,[242927]=1,[242957]=1,[242958]=1,[243001]=1,[243005]=1,[243007]=1,[243011]=1,[243021]=1,[243027]=1,[243046]=2,[243056]=1,[243057]=1,[243060]=1,[243076]=1,[243094]=1,[243100]=1,[243139]=1,[243158]=1,[243159]=1,[243191]=1,[243192]=1,[243194]=1,[243195]=1,[243250]=1,[243251]=1,[243269]=1,[243337]=1,[243627]=1,[243628]=1,[243632]=1,[243647]=1,[243702]=1,[243737]=1,[243893]=2,[243904]=1,[243911]=1,[243914]=1,[243946]=1,[244005]=1,[244006]=1,[244007]=1,[244008]=1,[244009]=1,[244010]=1,[244013]=1,[244014]=1,[244015]=1,[244016]=1,[244017]=1,[244018]=1,[244019]=1,[244020]=1,[244021]=1,[244022]=1,[244023]=1,[244024]=1,[244064]=1,[244065]=1,[244066]=1,[244067]=1,[244068]=1,[244069]=1,[244102]=1,[244103]=1,[244104]=1,[244105]=1,[244106]=1,[244107]=1,[244122]=1,[244131]=1,[244132]=1,[244133]=1,[244134]=1,[244135]=1,[244136]=1,[244147]=1,[244172]=1,[244477]=1,[244480]=1,[244481]=1,[244482]=1,[245999]=1,[246003]=1,[246008]=1,[246016]=1,[246017]=1,[246020]=1,[246600]=1,[246664]=1,[246690]=1,[246799]=1,[246888]=1,[246893]=1,[246900]=1,[246931]=1,[246990]=1,[246992]=1,[246993]=1,[247001]=1,[247003]=1,[247016]=1,[247017]=1,[247032]=2,[247126]=1,[247195]=1,[247198]=1,[247206]=1,[247207]=1,[247209]=1,[247231]=1,[247234]=1,[247235]=1,[247248]=1,[247249]=1,[247412]=2,[247996]=1,[248216]=1,[248217]=1,[248218]=1,[248219]=1,[248561]=1,[248641]=1,[248764]=1,[248765]=1,[248781]=1,[249065]=1,[249231]=2,[249232]=2,[249233]=2,[249239]=1,[249240]=1,[249473]=4,[250034]=2,[250036]=1,[250063]=1,[250072]=1,[250089]=1,[250106]=1,[250159]=1,[250187]=1,[250352]=4,[250355]=4,[250621]=1,[250628]=1,[250783]=1,[250812]=1,[250819]=1,[250856]=1,[250924]=1,[251103]=1,[251494]=4,[251566]=1,[251615]=1,[251618]=1,[251620]=1,[251734]=1,[251735]=1,[251736]=1,[251737]=1,[251971]=1,[252169]=1,[252758]=1,[253201]=1,[253214]=1,[253215]=1,[253277]=1,[253574]=1,[254085]=1,[255065]=1,[255066]=1,[255068]=1,[255070]=1,[255072]=1,[255262]=1,[255267]=1,[255271]=1,[255276]=1,[255277]=1,[255279]=1,[255281]=1,[255309]=1,[255364]=1,[255366]=1,[255367]=1,[255369]=1,[255373]=1,[255377]=1,[255391]=1,[255669]=1,[255699]=2,[255702]=1,[255707]=1,[255965]=1,[255995]=1,[255997]=1,[256035]=1,[256236]=1,[256259]=1,[256529]=1,[257016]=1,[257074]=1,[257075]=1,[257300]=1,[257615]=1,[257885]=1,[257888]=1,[258038]=1,[258040]=1,[258042]=1,[258100]=1,[258102]=1,[258104]=1,[258152]=1,[258264]=1,[258322]=1,[258329]=1,[258508]=1,[258516]=1,[258668]=1,[258687]=1,[258792]=1,[258794]=1,[258797]=1,[258799]=1,[258804]=1,[258805]=1,[258818]=1,[258819]=1,[258821]=1,[258822]=1,[258856]=1,[258873]=1,[258897]=1,[258905]=1,[258924]=1,[258964]=1,[258966]=1,[258968]=1,[258972]=1,[259021]=1,[259093]=1,[259094]=1,[259256]=1,[259281]=1,[259283]=1,[259285]=1,[259595]=1,[259979]=1,[259981]=1,[259987]=1,[260042]=1,[260096]=1,[260150]=1,[260202]=1,[260205]=1,[260213]=1,[260214]=1,[260243]=1,[260322]=1,[260325]=1,[260326]=1,[260353]=1,[260354]=1,[260386]=1,[260438]=1,[260468]=2,[260478]=1,[260800]=1,[260801]=1,[260802]=1,[260807]=1,[260810]=1,[261026]=1,[261160]=1,[261363]=1,[261385]=1,[261603]=1,[261662]=4,[261749]=1,[261750]=1,[261752]=1,[261770]=1,[261771]=1,[261773]=1,[261774]=1,[261777]=1,[261778]=1,[261779]=1,[261780]=1,[261781]=1,[261782]=1,[261783]=1,[261784]=1,[261785]=1,[261786]=1,[261809]=1,[261812]=1,[261813]=1,[261934]=1,[261944]=1,[261955]=1,[261968]=1,[261974]=1,[261993]=2,[262032]=1,[262065]=1,[262081]=1,[262114]=1,[262115]=1,[262117]=1,[262127]=1,[262164]=1,[262166]=1,[262168]=1,[262188]=1,[262190]=1,[262191]=1,[262197]=1,[262200]=1,[262297]=1,[262299]=1,[262300]=1,[262301]=1,[262465]=1,[262681]=1,[262682]=1,[262684]=1,[262685]=1,[262686]=1,[262687]=1,[262688]=1,[262697]=1,[262716]=2,[263196]=1,[263229]=1,[263394]=1,[263742]=1,[263854]=1,[263886]=1,[263899]=1,[263911]=3,[263935]=2,[264172]=2,[264177]=2,[264235]=1,[264236]=1,[264238]=1,[264239]=1,[264773]=1,[265026]=1,[265804]=1,[267081]=1,[267197]=1,[267745]=1,[267852]=1,[268220]=1,[268321]=1,[268389]=1,[268401]=3,[268423]=1,[268439]=1,[268462]=1,[268473]=1,[268476]=1,[268477]=1,[268478]=1,[268515]=1,[268516]=1,[268517]=1,[268519]=1,[268787]=1,[268834]=1,[268864]=1,[269004]=1,[269005]=1,[269104]=2,[269111]=2,[269134]=1,[269151]=2,[269281]=1,[269586]=1,[270451]=1,[270882]=1,[270883]=1,[270884]=1,[270885]=1,[270886]=1,[270904]=1,[270905]=1,[270910]=1,[270912]=1,[270913]=1,[271481]=1,[271732]=1,[271749]=1,[271750]=1,[271751]=1,[271780]=1,[271784]=1,[271904]=1,[272199]=1,[272279]=1,[272317]=1,[272318]=1,[272319]=1,[272320]=1,[272321]=1,[272525]=1,[272561]=1,[273057]=1,[273738]=1,[273822]=1,[274257]=1,[274298]=1,[274715]=1,[274985]=1,[275044]=1,[275045]=1,[275046]=1,[275049]=1,[275087]=1,[275107]=1,[275116]=1,[275847]=1,[275929]=1,[276178]=1,[276530]=1,[276781]=1,[276784]=1,[276806]=1,[276807]=1,[277185]=1,[277186]=1,[277601]=1,[277690]=1,[277691]=1,[277860]=1,[277865]=1,[277981]=4,[278025]=1,[278184]=1,[278185]=1,[278209]=1,[278210]=1,[278222]=1,[278308]=1,[278310]=1,[278644]=1,[278779]=1,[278796]=1,[278798]=1,[278799]=1,[278857]=1,[278858]=1}
D.objects[412759]={id=412759,name="Personal Letterbox",type=0}
D.objects[442685]={id=442685,name="Old Chest",type=0}
D.objects[457056]={id=457056,name="Red Bag",type=0}
D.objects[461155]={id=461155,name="Console",type=0}
D.objects[507731]={id=507731,name="Fel Mote",type=0}
D.objects[507746]={id=507746,name="Satyrweed Bramble",type=0}
D.objects[524260]={id=524260,name="Highborne Tablet",type=0}
D.objects[524284]={id=524284,name="Highborne Tablet",type=0}
D.objects[524298]={id=524298,name="Highborne Tablet",type=0}
D.objects[524759]={id=524759,name="Sesspira's Hoard",type=0}
D.objects[525677]={id=525677,name="Mark of the Queen",type=0}
D.objects[553757]={id=553757,name="Fel Plant",type=0}
D.objects[556367]={id=556367,name="Loose Sand",type=0}
D.objects[556653]={id=556653,name="Weathered Bookcase",type=0}
D.objects[562377]={id=562377,name="Untainted Soil",type=0}
D.objects[566779]={id=566779,name="Heavy Thorium Vein",type=0}
D.objects[566786]={id=566786,name="Demonsage",type=0}
D.objects[566788]={id=566788,name="Marefoil",type=0}
D.objects[570888]={id=570888,name="Totem of Ursol",type=0}
D.objects[570890]={id=570890,name="Totem of Ursoc",type=0}
D.objects[571511]={id=571511,name="Nordrassil Root Cap",type=0}
D.objects[571603]={id=571603,name="Tangle of Wire",type=0}
D.objects[572022]={id=572022,name="Tarnished Shield Dome",type=0}
D.objects[572028]={id=572028,name="Calcified Excrement",type=0}
D.objects[572897]={id=572897,name="Lift Lever",type=0}
D.objects[572898]={id=572898,name="Lift Lever",type=0}
D.objects[577731]={id=577731,name="Horde Flag",type=0}
D.objects[577746]={id=577746,name="Hyjal Owl Nest",type=0}
D.objects[580100]={id=580100,name="Conqueror's Helm",type=0}
D.objects[581734]={id=581734,name="Valley Bone",type=0}
D.objects[581737]={id=581737,name="Valley Bone",type=0}
D.objects[581738]={id=581738,name="Valley Bones",type=0}
D.objects[581739]={id=581739,name="Valley Bones",type=0}
D.objects[582187]={id=582187,name="Petrified Tree",type=0}
D.objects[584729]={id=584729,name="Mana Sieve",type=0}
D.objects[587276]={id=587276,name="Accursed Skull",type=0}
D.objects[587299]={id=587299,name="Tear of Theradras",type=0}
D.objects[607122]={id=607122,name="Pylon Shard",type=0}
D.objects[607123]={id=607123,name="Pylon Shard",type=0}
D.objects[612082]={id=612082,name="Trapper's Workbench",type=0}
D.objects[612092]={id=612092,name="Fishing Hut",type=0}
D.objects[612110]={id=612110,name="Plague Doctor's Laboratory",type=0}
D.objects[612179]={id=612179,name="Earth Song Splash",type=0}
D.objects[613223]={id=613223,name="Unfinished Masterwork Sword",type=0}
D.objects[613761]={id=613761,name="Spectral Iron Deposit",type=0}
D.objects[613764]={id=613764,name="Spectral Iron Deposit",type=0}
D.objects[613836]={id=613836,name="Burning Keystone",type=0}
D.objects[616031]={id=616031,name="Journal Page",type=0}
D.objects[616740]={id=616740,name="Feed Satchel",type=0}
D.objects[617262]={id=617262,name="Moonveil Moss",type=0}
D.objects[617265]={id=617265,name="Bear Berries",type=0}
D.objects[617435]={id=617435,name="Thorn Bush",type=0}
D.objects[620422]={id=620422,name="Riverweed",type=0}
D.objects[620424]={id=620424,name="Freshly Picked Berries",type=0}
D.objects[620625]={id=620625,name="Twilight Cage",type=0}
D.objects[622001]={id=622001,name="Discarded Doll",type=0}
D.objects[623246]={id=623246,name="Twilight Page",type=0}
D.objects[624202]={id=624202,name="Hollow Clam Shell",type=0}
D.objects[624265]={id=624265,name="Stolen Tools",type=0}
D.objects[625779]={id=625779,name="Track",type=0}
D.objects[626594]={id=626594,name="Fresh Manure",type=0}
D.objects[626685]={id=626685,name="Scarlet Dart Tuber",type=0}
D.objects[628863]={id=628863,name="Lavaforgotten Crucible",type=0}
D.objects[629065]={id=629065,name="Enchanted Silver Ingot",type=0}
D.objects[629451]={id=629451,name="Powder Keg",type=0}
D.objects[629472]={id=629472,name="Admiral's Treasure Chest",type=0}
D.objects[629484]={id=629484,name="Hay Bale",type=0}
D.objects[630588]={id=630588,name="Rotflesh Mushroom",type=0}
D.objects[631229]={id=631229,name="Tent",type=0}
D.objects[631234]={id=631234,name="Tool Rack",type=0}
D.objects[637622]={id=637622,name="Crystallized Fel-Slime",type=0}
D.objects[638767]={id=638767,name="Rusting Metal Chunk",type=0}
D.objects[642051]={id=642051,name="Yellow Power Crystal",type=0}
D.objects[642052]={id=642052,name="Red Power Crystal",type=0}
D.objects[642053]={id=642053,name="Green Power Crystal",type=0}
D.objects[642054]={id=642054,name="Blue Power Crystal",type=0}
D.objects[642129]={id=642129,name="Untainted Flower",type=0}
D.objects[642130]={id=642130,name="Untainted Flower",type=0}
D.objects[642131]={id=642131,name="Untainted Flower",type=0}
D.objects[642497]={id=642497,name="An Old Tombstone",type=0}
D.objects[642943]={id=642943,name="The First Tablet of I'lalai",type=0}
D.objects[642944]={id=642944,name="The Second Tablet of I'lalai",type=0}
D.objects[642945]={id=642945,name="The Third Tablet of I'lalai",type=0}
D.objects[642946]={id=642946,name="The Fourth Tablet of I'lalai",type=0}
D.objects[644820]={id=644820,name="Hyjal Owl Egg",type=0}
D.objects[645233]={id=645233,name="Fresh Apple",type=0}
D.objects[645449]={id=645449,name="Foreman's Crate",type=0}
D.objects[645516]={id=645516,name="Bundle of Wood",type=0}
D.objects[648590]={id=648590,name="Cubic Draconia",type=0}
D.objects[648994]={id=648994,name="Wildflower",type=0}
D.objects[649097]={id=649097,name="Charged Crystal Fragment",type=0}
D.objects[649099]={id=649099,name="Fiery Crystal Fragment",type=0}
D.objects[649100]={id=649100,name="Noxious Crystal Fragment",type=0}
D.objects[649103]={id=649103,name="Moist Crystal Fragment",type=0}
D.objects[649232]={id=649232,name="Marsh Gas Vent",type=0}
D.objects[649374]={id=649374,name="Vibrant Flower",type=0}
D.objects[650219]={id=650219,name="The Jewel of the Horizon",type=0}
D.objects[650227]={id=650227,name="Azgalor's Remains",type=0}
D.objects[650902]={id=650902,name="Tarnished Highfeather Bangle",type=0}
D.objects[650929]={id=650929,name="The Lost Magic of the Runemasters",type=0}
D.objects[651048]={id=651048,name="Prickly Pinecone",type=0}
D.objects[652442]={id=652442,name="Pristine Crystallized Fel-Slime",type=0}
D.objects[653120]={id=653120,name="Sturdy Tree Branch",type=0}
D.objects[654507]={id=654507,name="Document Chest",type=0}
D.objects[654508]={id=654508,name="Document Chest",type=0}
D.objects[654509]={id=654509,name="Especially Delicious Berry Bush",type=0}
D.objects[654618]={id=654618,name="Rog'mar Supply Crate",type=0}
D.objects[654624]={id=654624,name="Hyjal Silphium",type=0}
D.objects[656100]={id=656100,name="Blade of House Perenolde",type=0}
D.objects[656101]={id=656101,name="Royal Aegis of Perenolde",type=0}
D.objects[656398]={id=656398,name="Secret Shipment",type=0}
D.objects[656405]={id=656405,name="Anastasia's Stash",type=0}
D.objects[656518]={id=656518,name="Sun-Bleached Bonepile",type=0}
D.objects[656604]={id=656604,name="Abandoned Supplies",type=0}
D.objects[656681]={id=656681,name="Dalaran Tome",type=0}
D.objects[656809]={id=656809,name="Pile of Nails",type=0}
D.objects[656812]={id=656812,name="Bracket",type=0}
D.objects[657384]={id=657384,name="Mageroyal",type=0}
D.objects[657388]={id=657388,name="Kingsblood",type=0}
D.objects[657391]={id=657391,name="Fadeleaf",type=0}
D.objects[657392]={id=657392,name="Khadgar's Whisker",type=0}
D.objects[657393]={id=657393,name="Wintersbite",type=0}
D.objects[657395]={id=657395,name="Firebloom",type=0}
D.objects[657396]={id=657396,name="Purple Lotus",type=0}
D.objects[657397]={id=657397,name="Goldthorn",type=0}
D.objects[657398]={id=657398,name="Arthas' Tears",type=0}
D.objects[657399]={id=657399,name="Sungrass",type=0}
D.objects[657400]={id=657400,name="Blindweed",type=0}
D.objects[657401]={id=657401,name="Ghost Mushroom",type=0}
D.objects[657402]={id=657402,name="Gromsblood",type=0}
D.objects[657403]={id=657403,name="Golden Sansam",type=0}
D.objects[657404]={id=657404,name="Dreamfoil",type=0}
D.objects[657405]={id=657405,name="Mountain Silversage",type=0}
D.objects[657406]={id=657406,name="Icecap",type=0}
D.objects[657408]={id=657408,name="Plaguebloom",type=0}
D.objects[657409]={id=657409,name="Black Lotus",type=0}
D.objects[657410]={id=657410,name="Demonsage",type=0}
D.objects[657411]={id=657411,name="Marefoil",type=0}
D.objects[657462]={id=657462,name="Sungrass",type=0}
D.objects[657463]={id=657463,name="Gromsblood",type=0}
D.objects[657464]={id=657464,name="Golden Sansam",type=0}
D.objects[657465]={id=657465,name="Dreamfoil",type=0}
D.objects[657466]={id=657466,name="Mountain Silversage",type=0}
D.objects[657467]={id=657467,name="Plaguebloom",type=0}
D.objects[657468]={id=657468,name="Arthas' Tears",type=0}
D.objects[657729]={id=657729,name="Fellari Swiftarrow",type=0}
D.objects[657731]={id=657731,name="Harthal Truesight",type=0}
D.objects[657734]={id=657734,name="Orman of Stromgarde",type=0}
D.objects[659376]={id=659376,name="Black Tome",type=0}
D.objects[659742]={id=659742,name="Corrupted Tree",type=0}
D.objects[660408]={id=660408,name="Lonely Lantern",type=0}
D.objects[660432]={id=660432,name="Corrupted Cat Figurine",type=0}
D.objects[660624]={id=660624,name="The Coldbringer's Eye",type=0}
D.objects[660652]={id=660652,name="Shard of Pure Light",type=0}
D.objects[660991]={id=660991,name="Research from the Master of Vessels",type=0}
D.objects[660996]={id=660996,name="Note from the Master of Vessels",type=0}
D.objects[661518]={id=661518,name="Stolen Shipment",type=0}
D.objects[665153]={id=665153,name="Drum of Crude Oil",type=0}
D.objects[666694]={id=666694,name="Gnomish Garbage",type=0}
D.objects[667674]={id=667674,name="Explorers' League Supplies",type=0}
D.objects[667676]={id=667676,name="Pristine Mattock",type=0}
D.objects[667686]={id=667686,name="Packaged Tonics",type=0}
D.objects[668295]={id=668295,name="Tremayne Family Blacksmithing Techniques",type=0}
D.objects[668515]={id=668515,name="Diplomatic Satchel",type=0}
D.objects[669105]={id=669105,name="Vilebranch Totem",type=0}
D.objects[669115]={id=669115,name="Lost Gryphon Egg",type=0}
D.objects[670338]={id=670338,name="Stolen Freewind Supplies",type=0}
D.objects[670348]={id=670348,name="Homebrew Hops",type=0}
D.objects[670427]={id=670427,name="Warden's Footlocker",type=0}
D.objects[670962]={id=670962,name="Nord'el",type=0}
D.objects[671148]={id=671148,name="Shed Dark Dragonscale",type=0}
D.objects[671644]={id=671644,name="Wyrmtail",type=0}
D.objects[671892]={id=671892,name="Razormaw Eggs",type=0}
D.objects[671931]={id=671931,name="Razormaw Egg",type=0}
D.objects[672334]={id=672334,name="Dragonmaw Armaments",type=0}
D.objects[672336]={id=672336,name="Dragonmaw Armaments",type=0}
D.objects[672337]={id=672337,name="Dragonmaw Armaments",type=0}
D.objects[673206]={id=673206,name="Stolen Explosives",type=0}
D.objects[676819]={id=676819,name="Abyssal Chest",type=0}
D.objects[676838]={id=676838,name="Shen'dralar Vault",type=0}
D.objects[676839]={id=676839,name="Star of Elune",type=0}
D.objects[678585]={id=678585,name="Essene's Waterskin",type=0}
D.objects[678590]={id=678590,name="Essene's Spellbook",type=0}
D.objects[687845]={id=687845,name="Essene's Necklace",type=0}
D.items[217716]={id=217716,name="Vile Concoction",questItem=false,sources={}}
D.items[217727]={id=217727,name="Ward of the Dead",questItem=false,sources={}}
D.items[219343]={id=219343,name="Filcher's Cowl",questItem=false,sources={}}
D.items[226697]={id=226697,name="Red Bag",questItem=false,sources={}}
D.items[226815]={id=226815,name="Feralheart Wrists",questItem=false,sources={}}
D.items[226816]={id=226816,name="Feralheart Waist",questItem=false,sources={}}
D.items[226817]={id=226817,name="Feralheart Shoulders",questItem=false,sources={}}
D.items[226818]={id=226818,name="Feralheart Legs",questItem=false,sources={}}
D.items[226819]={id=226819,name="Feralheart Helm",questItem=false,sources={}}
D.items[226820]={id=226820,name="Feralheart Gloves",questItem=false,sources={}}
D.items[226821]={id=226821,name="Feralheart Boots",questItem=false,sources={}}
D.items[226822]={id=226822,name="Feralheart Chest",questItem=false,sources={}}
D.items[226845]={id=226845,name="Darkmantle Wrists",questItem=false,sources={}}
D.items[226846]={id=226846,name="Darkmantle Waist",questItem=false,sources={}}
D.items[226847]={id=226847,name="Darkmantle Shoulders",questItem=false,sources={}}
D.items[226848]={id=226848,name="Darkmantle Legs",questItem=false,sources={}}
D.items[226849]={id=226849,name="Darkmantle Helm",questItem=false,sources={}}
D.items[226850]={id=226850,name="Darkmantle Gloves",questItem=false,sources={}}
D.items[226851]={id=226851,name="Darkmantle Boots",questItem=false,sources={}}
D.items[226852]={id=226852,name="Darkmantle Chest",questItem=false,sources={}}
D.items[226873]={id=226873,name="Wrists of Heroism",questItem=false,sources={}}
D.items[226874]={id=226874,name="Waist of Heroism",questItem=false,sources={}}
D.items[226875]={id=226875,name="Shoulders of Heroism",questItem=false,sources={}}
D.items[226876]={id=226876,name="Legs of Heroism",questItem=false,sources={}}
D.items[226877]={id=226877,name="Helm of Heroism",questItem=false,sources={}}
D.items[226878]={id=226878,name="Gloves of Heroism",questItem=false,sources={}}
D.items[226879]={id=226879,name="Boots of Heroism",questItem=false,sources={}}
D.items[226880]={id=226880,name="Chest of Heroism",questItem=false,sources={}}
D.items[226897]={id=226897,name="Beastmaster's Wrists",questItem=false,sources={}}
D.items[226898]={id=226898,name="Beastmaster's Waist",questItem=false,sources={}}
D.items[226899]={id=226899,name="Beastmaster's Shoulders",questItem=false,sources={}}
D.items[226900]={id=226900,name="Beastmaster's Legs",questItem=false,sources={}}
D.items[226901]={id=226901,name="Beastmaster's Helm",questItem=false,sources={}}
D.items[226902]={id=226902,name="Beastmaster's Gloves",questItem=false,sources={}}
D.items[226903]={id=226903,name="Beastmaster's Boots",questItem=false,sources={}}
D.items[226904]={id=226904,name="Beastmaster's Chest",questItem=false,sources={}}
D.items[226921]={id=226921,name="Deathmist Wrists",questItem=false,sources={}}
D.items[226922]={id=226922,name="Deathmist Waist",questItem=false,sources={}}
D.items[226923]={id=226923,name="Deathmist Shoulders",questItem=false,sources={}}
D.items[226924]={id=226924,name="Deathmist Legs",questItem=false,sources={}}
D.items[226925]={id=226925,name="Deathmist Helm",questItem=false,sources={}}
D.items[226926]={id=226926,name="Deathmist Gloves",questItem=false,sources={}}
D.items[226927]={id=226927,name="Deathmist Boots",questItem=false,sources={}}
D.items[226928]={id=226928,name="Deathmist Chest",questItem=false,sources={}}
D.items[226937]={id=226937,name="Sorcerer's Wrists",questItem=false,sources={}}
D.items[226938]={id=226938,name="Sorcerer's Waist",questItem=false,sources={}}
D.items[226939]={id=226939,name="Sorcerer's Shoulders",questItem=false,sources={}}
D.items[226940]={id=226940,name="Sorcerer's Legs",questItem=false,sources={}}
D.items[226941]={id=226941,name="Sorcerer's Helm",questItem=false,sources={}}
D.items[226942]={id=226942,name="Sorcerer's Gloves",questItem=false,sources={}}
D.items[226943]={id=226943,name="Sorcerer's Boots",questItem=false,sources={}}
D.items[226944]={id=226944,name="Sorcerer's Chest",questItem=false,sources={}}
D.items[226961]={id=226961,name="Virtuous Wrists",questItem=false,sources={}}
D.items[226962]={id=226962,name="Virtuous Waist",questItem=false,sources={}}
D.items[226963]={id=226963,name="Virtuous Shoulders",questItem=false,sources={}}
D.items[226964]={id=226964,name="Virtuous Legs",questItem=false,sources={}}
D.items[226965]={id=226965,name="Virtuous Helm",questItem=false,sources={}}
D.items[226966]={id=226966,name="Virtuous Gloves",questItem=false,sources={}}
D.items[226967]={id=226967,name="Virtuous Boots",questItem=false,sources={}}
D.items[226968]={id=226968,name="Virtuous Chest",questItem=false,sources={}}
D.items[226993]={id=226993,name="Soulforge Wrists",questItem=false,sources={}}
D.items[226994]={id=226994,name="Soulforge Waist",questItem=false,sources={}}
D.items[226995]={id=226995,name="Soulforge Shoulders",questItem=false,sources={}}
D.items[226996]={id=226996,name="Soulforge Legs",questItem=false,sources={}}
D.items[226997]={id=226997,name="Soulforge Helm",questItem=false,sources={}}
D.items[226998]={id=226998,name="Soulforge Gloves",questItem=false,sources={}}
D.items[226999]={id=226999,name="Soulforge Boots",questItem=false,sources={}}
D.items[227000]={id=227000,name="Soulforge Chest",questItem=false,sources={}}
D.items[227033]={id=227033,name="Wrists of The Five Thunders",questItem=false,sources={}}
D.items[227034]={id=227034,name="Waist of The Five Thunders",questItem=false,sources={}}
D.items[227035]={id=227035,name="Shoulders of The Five Thunders",questItem=false,sources={}}
D.items[227036]={id=227036,name="Legs of The Five Thunders",questItem=false,sources={}}
D.items[227037]={id=227037,name="Helm of The Five Thunders",questItem=false,sources={}}
D.items[227038]={id=227038,name="Gloves of The Five Thunders",questItem=false,sources={}}
D.items[227039]={id=227039,name="Boots of The Five Thunders",questItem=false,sources={}}
D.items[227040]={id=227040,name="Chest of The Five Thunders",questItem=false,sources={}}
D.items[270126]={id=270126,name="Conqueror's Pendant",questItem=false,sources={}}
D.items[276069]={id=276069,name="Gravetoll Gavel",questItem=false,sources={}}
D.items[276071]={id=276071,name="The Black Helm",questItem=false,sources={}}
D.items[276072]={id=276072,name="Soulwoven Drape",questItem=false,sources={}}
D.items[276073]={id=276073,name="Band of the Damned",questItem=false,sources={}}
D.items[276632]={id=276632,name="Wit's Edge",questItem=false,sources={}}
D.items[280081]={id=280081,name="Sad-Sack Sandals",questItem=false,sources={}}
D.items[280082]={id=280082,name="Staff of Sorrow",questItem=false,sources={}}
D.items[281599]={id=281599,name="Ragged Colors",questItem=false,sources={}}
D.items[282027]={id=282027,name="Scales of the Devourer",questItem=false,sources={}}
D.items[282085]={id=282085,name="Dragonblood Greatsword",questItem=false,sources={}}
D.items[282700]={id=282700,name="Shadow Scalper",questItem=false,sources={}}
D.items[282707]={id=282707,name="Arcanum of Binding",questItem=false,sources={}}
D.items[283387]={id=283387,name="Scrawled Note",questItem=false,sources={}}
D.items[284163]={id=284163,name="Scarlet Hearthstone",questItem=false,sources={}}
D.items[284164]={id=284164,name="Scarlet Hearthstone",questItem=false,sources={}}
D.items[284231]={id=284231,name="Sayaad Charm",questItem=false,sources={}}
D.items[284270]={id=284270,name="Ancient Giant's Gaze",questItem=false,sources={}}
D.items[285066]={id=285066,name="Ooze Rummagers",questItem=false,sources={}}
D.items[286573]={id=286573,name="Unleashed Swarm",questItem=false,sources={}}
D.items[286590]={id=286590,name="Silithid Queen's Husk",questItem=false,sources={}}
D.items[286641]={id=286641,name="Cannibal's Cleaver",questItem=false,sources={}}
D.items[286644]={id=286644,name="Shattered Atal'ai Spear",questItem=false,sources={}}
D.items[286645]={id=286645,name="Reforged Atal'ai Spear",questItem=false,sources={}}
D.items[287038]={id=287038,name="Naturopathy Footpads",questItem=false,sources={}}
D.items[287039]={id=287039,name="Tattered Explorer's Cuffs",questItem=false,sources={}}
D.items[287040]={id=287040,name="Dinosaur Hide Belt",questItem=false,sources={}}
D.items[287041]={id=287041,name="Time-Forgotten Bindings",questItem=false,sources={}}
D.items[287042]={id=287042,name="Pauldrons of the Stone Guardian",questItem=false,sources={}}
D.items[287043]={id=287043,name="Predaceous Band",questItem=false,sources={}}
D.items[287044]={id=287044,name="Predator's Shroud",questItem=false,sources={}}
D.items[287045]={id=287045,name="Ancient Mattock",questItem=false,sources={}}
D.items[287960]={id=287960,name="Portable Wormhole Generator",questItem=false,sources={}}
D.items[287961]={id=287961,name="Portable Repair Bot",questItem=false,sources={}}
D.items[287962]={id=287962,name="Enchanted Silk Bag",questItem=false,sources={}}
D.items[287965]={id=287965,name="Adventurer's Supply Bundle",questItem=false,sources={}}
D.items[287970]={id=287970,name="Adventurer's Field Kit",questItem=false,sources={}}
D.items[288206]={id=288206,name="Recipe: Draught of Water Walking",questItem=false,sources={}}
D.items[291005]={id=291005,name="Camper's Lure",questItem=false,sources={}}
D.npcSpawns[92]={[1418]={42.8,88.2,43.0,86.3,44.2,85.8,43.3,84.2,43.0,84.1,41.8,83.7,41.3,82.2,43.0,82.0,42.9,82.0,41.6,81.9,45.4,81.4,41.0,79.3,42.6,78.4,39.0,77.8,38.9,77.7,46.1,77.6,41.8,77.1,37.4,75.9,40.4,75.8,35.1,75.4,36.6,74.1,38.5,73.5},[1427]={94.2,26.3,97.2,26.2,95.5,25.2,92.1,24.1,95.2,23.6,93.7,23.1,96.0,21.7}}
D.npcSpawns[268]={[1430]={11.8,42.4}}
D.npcSpawns[332]={[1453]={78.3,70.7}}
D.npcSpawns[384]={[1429]={84.2,65.5}}
D.npcSpawns[466]={[1453]={69.2,82.7}}
D.npcSpawns[628]={[1430]={8.9,29.2,7.2,27.0,6.1,25.3,4.7,22.0,2.2,21.0,2.6,18.7},[1431]={52.7,63.2,48.5,61.5,59.3,58.9,59.7,57.8}}
D.npcSpawns[715]={[1436]={87.7,95.5}}
D.npcSpawns[716]={[1436]={87.7,95.0}}
D.npcSpawns[909]={[1431]={48.8,77.5,49.9,77.3,50.5,77.0,47.8,76.9,48.1,75.5,23.0,73.9,21.6,73.3,23.4,73.3,21.6,73.0,20.5,72.7,24.0,72.1,21.8,71.9,22.6,71.6,23.9,71.4,19.9,70.8}}
D.npcSpawns[910]={[1431]={48.8,77.5,50.4,77.4,21.3,73.4,21.5,73.0,23.6,72.0,21.3,72.0}}
D.npcSpawns[923]={[1430]={8.4,24.3,5.9,21.3,4.7,16.9},[1431]={24.4,78.0,20.1,77.7,43.5,77.4,27.6,74.4,54.1,74.1,47.8,73.9,18.2,72.0,42.9,70.8,47.8,70.3,22.1,68.8,26.7,67.6,55.5,65.7,17.8,65.0,40.4,65.0,51.2,64.1,24.8,64.0,46.8,63.3,28.3,62.9,32.5,62.4,56.5,62.1,61.0,59.3}}
D.npcSpawns[928]={[1453]={48.4,50.2}}
D.npcSpawns[1071]={[1437]={49.8,18.3}}
D.npcSpawns[1076]={[1437]={38.9,52.3}}
D.npcSpawns[1261]={[1426]={63.5,50.6}}
D.npcSpawns[1416]={[1453]={59.7,33.8}}
D.npcSpawns[1460]={[1437]={8.6,54.3}}
D.npcSpawns[1480]={[1437]={11.9,58.8}}
D.npcSpawns[1748]={[1453]={80.2,38.3}}
D.npcSpawns[1855]={[1422]={67.3,24.2}}
D.npcSpawns[2043]={[1438]={50.6,79.0,50.9,77.1,49.7,77.1,50.3,76.1,45.8,75.7,47.0,75.1,45.0,74.6,43.2,74.3,56.9,73.9,61.5,73.3,53.9,72.5,55.8,72.3,62.2,72.1,45.2,72.1,63.5,71.3,47.1,70.9,63.4,70.2,41.2,70.2,39.9,69.3,40.7,59.5,38.2,58.6,40.8,57.0,38.5,56.2,40.5,55.6}}
D.npcSpawns[2055]={[1458]={48.8,69.3}}
D.npcSpawns[2094]={[1437]={8.5,55.7}}
D.npcSpawns[2096]={[1437]={11.5,52.2}}
D.npcSpawns[2104]={[1437]={9.9,57.5}}
D.npcSpawns[2228]={[1424]={51.5,58.4}}
D.npcSpawns[2271]={[1416]={20.7,94.4,20.1,92.6,20.3,91.6,21.3,91.5,17.6,91.2,16.4,91.1,19.4,90.6,20.5,90.5,17.6,89.5,21.1,89.3,19.9,89.3,16.0,88.8,19.2,88.4,14.2,88.4,17.7,88.2,18.5,88.0,16.8,87.9,20.9,87.8,21.0,87.5,20.6,87.4,21.7,87.4,20.6,85.8,20.4,84.8,18.6,84.4,19.0,84.3,18.0,84.2,21.6,84.0,17.8,84.0,21.0,83.8,18.1,83.7,17.7,83.6,18.5,83.5,17.9,83.0,20.4,83.0,18.0,83.0,20.4,82.2}}
D.npcSpawns[2376]={[1424]={38.0,72.8,40.4,71.2,44.1,71.1,36.5,69.4,42.7,69.2,40.7,69.2,46.1,69.1,37.2,69.1,40.9,68.8,36.1,68.7,43.9,68.6,47.1,68.3,44.3,67.9,45.1,67.4,46.0,66.8,44.4,66.5,35.7,66.4,48.3,66.4,37.4,66.2,46.3,63.0}}
D.npcSpawns[2377]={[1424]={39.9,72.8,42.5,72.6,38.6,71.1,42.7,70.7,37.3,70.3,36.2,70.2,40.7,69.9,36.4,69.6,41.0,69.5,40.3,68.8,45.0,68.6,43.4,68.2,41.1,67.9,49.4,67.6,43.9,67.1,44.6,67.0,46.4,66.5,47.4,64.7,48.6,64.4,46.0,64.0}}
D.npcSpawns[2411]={[1416]={19.3,90.2,20.2,84.3}}
D.npcSpawns[2412]={[1416]={19.3,91.8,20.3,86.4,20.4,86.4}}
D.npcSpawns[2413]={[1416]={18.8,91.4,19.9,86.0,19.9,85.9}}
D.npcSpawns[2414]={[1416]={16.6,89.0,17.8,83.2}}
D.npcSpawns[2427]={[1424]={79.6,41.8,75.3,41.7}}
D.npcSpawns[2428]={[1424]={79.5,40.6,78.0,40.1}}
D.npcSpawns[2498]={[1434]={27.1,77.2}}
D.npcSpawns[2771]={[1417]={74.2,33.9}}
D.npcSpawns[2798]={[1456]={29.7,21.2}}
D.npcSpawns[2799]={[1458]={76.8,75.2}}
D.npcSpawns[3000]={[1449]={44.1,7.2}}
D.npcSpawns[3230]={[1454]={32.3,35.7}}
D.npcSpawns[3362]={[1454]={69.4,12.2}}
D.npcSpawns[3428]={[1411]={11.1,62.3}}
D.npcSpawns[3539]={[1416]={58.9,88.8}}
D.npcSpawns[3601]={[1438]={56.7,59.5}}
D.npcSpawns[3621]={[1447]={21.8,52.1}}
D.npcSpawns[3663]={[1440]={26.2,38.7}}
D.npcSpawns[3685]={[1412]={46.7,62.1}}
D.npcSpawns[3690]={[1412]={46.8,62.0}}
D.npcSpawns[4202]={[1442]={64.5,40.3,62.7,40.2,63.4,39.7}}
D.npcSpawns[4389]={[1441]={83.2,15.0,86.3,12.1,80.6,11.2,84.1,10.5,87.0,8.8,80.6,8.6,78.2,8.1,82.7,7.6,87.5,6.4,85.1,6.2,82.5,5.0,88.9,3.8,84.4,2.8,93.9,2.1,87.0,1.4,91.3,0.2},[1445]={61.2,54.6,58.4,54.6,63.8,53.0,60.8,51.4,57.4,51.0,62.2,49.4,60.0,48.4,62.6,46.6}}
D.npcSpawns[4390]={[1441]={85.8,16.9,91.1,13.6,83.9,12.8,99.4,11.2,90.6,8.6,85.1,8.3,97.3,5.9,82.0,3.8,88.9,3.5},[1445]={61.4,55.2,65.8,54.4,70.4,45.2,68.2,39.6,71.8,35.8,64.8,34.8,69.4,30.4,65.2,29.2,70.6,25.0,66.4,21.8,70.6,18.0,66.2,17.4,67.0,13.0,69.8,8.2,66.8,3.8}}
D.npcSpawns[4452]={[1441]={77.8,77.3}}
D.npcSpawns[4604]={[1458]={54.7,38.7}}
D.npcSpawns[4730]={[1457]={38.3,15.3}}
D.npcSpawns[4731]={[1422]={2.1,38.9}}
D.npcSpawns[4752]={[1454]={69.4,13.1}}
D.npcSpawns[4753]={[1457]={38.7,15.8}}
D.npcSpawns[4772]={[1426]={63.7,50.1,63.9,50.1}}
D.npcSpawns[4773]={[1422]={2.3,38.8}}
D.npcSpawns[4792]={[1445]={55.4,26.3}}
D.npcSpawns[4885]={[1445]={65.2,51.5}}
D.npcSpawns[4949]={[1454]={31.7,37.8}}
D.npcSpawns[5164]={[1455]={49.9,42.8}}
D.npcSpawns[5492]={[1453]={48.5,49.1}}
D.npcSpawns[5497]={[1453]={49.5,85.8}}
D.npcSpawns[5504]={[1453]={35.9,67.4}}
D.npcSpawns[5770]={[1456]={75.7,31.6}}
D.npcSpawns[5887]={[1411]={42.4,69.2}}
D.npcSpawns[5888]={[1412]={44.3,76.8}}
D.npcSpawns[5891]={[1411]={44.0,76.3,44.0,76.2},[1412]={52.0,80.4},[1426]={24.8,61.9}}
D.npcSpawns[5900]={[1411]={38.6,59.0}}
D.npcSpawns[5994]={[1454]={35.7,86.9}}
D.npcSpawns[6089]={[1453]={77.1,53.3}}
D.npcSpawns[6090]={[1453]={76.8,52.5}}
D.npcSpawns[6171]={[1453]={50.5,47.5}}
D.npcSpawns[6272]={[1445]={66.6,45.2}}
D.npcSpawns[6707]={[1416]={84.5,80.3,84.4,80.3}}
D.npcSpawns[6777]={[1416]={86.0,80.0}}
D.npcSpawns[6946]={[1453]={78.3,71.2}}
D.npcSpawns[7363]={[1430]={86.0,89.8}}
D.npcSpawns[7445]={[1452]={60.8,64.0,58.3,60.5,61.2,58.7,63.4,55.0,62.3,29.5,61.5,27.3,56.7,26.4,62.7,26.2,59.3,25.9,56.9,24.9,59.9,24.2,55.8,23.6,61.6,21.5,58.4,20.8,54.7,20.2,57.6,19.5,56.1,19.4,60.4,18.1,59.2,16.5,57.9,15.3,60.5,14.4,58.7,13.8,57.8,12.6,59.1,12.1}}
D.npcSpawns[7449]={[1452]={63.3,62.1,62.8,54.5,62.0,30.0,61.9,25.9,56.5,25.5,58.6,25.0,56.3,24.2,59.5,23.1,55.4,22.9,57.2,22.8,54.4,21.8,58.6,21.5,55.9,21.5,61.0,21.1,57.1,20.6,58.2,19.9,54.8,19.8,59.9,17.4,58.4,16.0,61.0,15.8,59.0,14.3,61.6,13.9,57.9,13.5,60.1,11.5}}
D.npcSpawns[7506]={[1435]={31.2,82.7}}
D.npcSpawns[7623]={[1435]={47.8,54.9}}
D.npcSpawns[7783]={[1447]={60.8,66.4}}
D.npcSpawns[7798]={[1453]={62.8,36.8}}
D.npcSpawns[7801]={[1425]={26.7,48.6}}
D.npcSpawns[7825]={[1458]={73.0,32.9}}
D.npcSpawns[7852]={[1444]={30.6,42.7}}
D.npcSpawns[7854]={[1444]={74.4,42.9}}
D.npcSpawns[7937]={[1455]={68.7,48.9}}
D.npcSpawns[7953]={[1411]={55.3,75.5}}
D.npcSpawns[8256]={[1455]={71.5,15.8}}
D.npcSpawns[8379]={[1447]={29.3,40.2}}
D.npcSpawns[8396]={[1457]={39.7,89.5}}
D.npcSpawns[8596]={[1422]={83.1,64.7,82.9,64.1,93.0,59.1,88.2,59.0,78.6,57.1,74.0,56.9,81.6,56.9,72.0,56.5,75.4,55.8,76.9,54.8,73.4,52.6,78.1,50.0,83.0,49.2,98.9,43.8,74.1,43.4,81.2,42.6,76.5,42.6,75.8,40.9,88.9,40.2,70.2,37.5,68.0,34.2,68.5,30.6,66.1,23.8},[1423]={38.9,74.2,62.7,69.8,50.1,68.6,38.2,68.5,46.4,64.6,39.1,63.5,55.2,62.8,38.0,59.3}}
D.npcSpawns[8597]={[1423]={61.8,61.6,70.5,61.0,66.6,60.7,57.1,59.4,65.5,58.7,58.1,57.2,61.3,56.5,68.2,56.3,59.5,53.9,66.5,53.1,40.1,52.7,45.4,52.2,62.3,51.3,47.1,51.3,56.3,51.0,50.8,50.9,49.5,49.3,57.7,49.2,59.7,49.1,47.3,48.1,56.0,46.8,42.7,46.7,64.3,45.0,47.6,44.7}}
D.npcSpawns[8598]={[1422]={88.6,22.6,92.4,21.4,88.5,18.1,81.1,16.7,78.9,9.1,78.5,5.3},[1423]={61.2,40.8,55.2,39.4,49.1,37.7,61.7,36.5,57.3,36.4,43.8,33.7,63.9,32.7,38.8,31.7,55.9,30.3,60.3,28.8,44.4,28.3,50.7,27.5,54.5,23.4,41.6,23.1,49.5,22.4,59.3,19.9,54.6,18.2,50.5,14.4}}
D.npcSpawns[8600]={[1422]={83.1,64.7,89.9,61.7,82.8,61.6,94.2,60.7,98.4,59.3,77.4,58.6,76.0,57.4,78.6,57.1,75.6,56.1,75.4,55.8,78.0,55.3,73.0,54.8,92.2,52.9,73.4,52.6,75.9,52.4,86.0,49.2,77.4,48.4,76.2,47.9,90.5,47.1,96.5,46.2,82.3,44.9,75.2,44.8,88.6,42.7,74.8,42.2,80.2,40.8},[1423]={38.5,76.3,53.4,74.8,65.0,71.8,48.5,69.0,43.6,68.8,38.2,65.7,57.2,65.5,47.8,64.4,40.1,59.3},[1425]={42.2,3.0,40.4,2.5,40.3,2.5}}
D.npcSpawns[9619]={[1449]={71.6,76.0,71.6,75.9}}
D.npcSpawns[10781]={[1458]={69.8,43.2}}
D.npcSpawns[10921]={[2482]={10.4,99.4}}
D.npcSpawns[10929]={[2482]={94.1,8.4}}
D.npcSpawns[11146]={[1455]={50.3,43.5}}
D.npcSpawns[11177]={[1454]={79.8,24.0}}
D.npcSpawns[11183]={[1452]={61.7,37.8}}
D.npcSpawns[11185]={[1452]={60.8,38.6}}
D.npcSpawns[11536]={[1423]={71.8,50.3}}
D.npcSpawns[11555]={[1450]={31.4,94.9}}
D.npcSpawns[11701]={[1449]={71.6,73.9}}
D.npcSpawns[11705]={[1447]={30.0,40.2}}
D.npcSpawns[11706]={[1423]={50.9,11.5}}
D.npcSpawns[11718]={[1452]={58.3,12.8}}
D.npcSpawns[11751]={[1452]={58.3,12.9}}
D.npcSpawns[11795]={[1450]={51.8,32.6}}
D.npcSpawns[11805]={[1451]={82.1,18.1}}
D.npcSpawns[11878]={[1422]={84.4,52.2}}
D.npcSpawns[11896]={[1423]={47.7,24.9}}
D.npcSpawns[12736]={[1448]={10.6,98.6}}
D.npcSpawns[13656]={[1443]={62.2,39.6}}
D.npcSpawns[14348]={[2482]={92.9,88.5}}
D.npcSpawns[14394]={[1453]={67.2,85.5}}
D.npcSpawns[14395]={[1412]={21.9,98.2}}
D.npcSpawns[14437]={[1428]={12.4,31.6}}
D.npcSpawns[14564]={[1422]={76.8,14.3,75.3,13.5,77.5,13.0,74.2,12.9,77.0,11.6,73.1,11.3,74.3,11.3,71.3,11.3,71.5,10.6,76.0,10.4,70.7,10.2,77.0,10.0,73.7,9.9,77.6,9.6,75.2,9.5,71.0,9.5,70.3,9.5,71.6,9.1,73.6,8.5,72.5,8.5,70.8,8.5,73.9,6.8,73.3,6.1,72.4,4.6}}
D.npcSpawns[14983]={[1417]={45.8,45.5}}
D.npcSpawns[15175]={[1451]={48.7,37.0}}
D.npcSpawns[15194]={[1451]={67.2,69.8}}
D.npcSpawns[15350]={[1411]={37.4,72.8,2.8,22.2},[1416]={63.1,59.9,63.1,59.8},[1417]={73.5,29.1},[1454]={80.7,30.5},[1456]={57.8,76.4},[1458]={58.3,97.9}}
D.npcSpawns[15351]={[1416]={39.2,82.4,39.3,82.3},[1417]={45.6,45.8},[1440]={61.9,83.8},[1453]={81.2,38.3},[1455]={70.4,91.1},[1457]={58.0,34.5}}
D.npcSpawns[16012]={[1454]={34.9,38.3}}
D.npcSpawns[16013]={[1455]={43.5,52.6}}
D.npcSpawns[16014]={[1446]={52.5,27.2}}
D.npcSpawns[16016]={[1423]={26.1,11.3}}
D.npcSpawns[16033]={[1427]={39.8,96.5}}
D.npcSpawns[16817]={[1438]={56.5,92.2},[1453]={50.0,72.0},[1455]={63.8,25.4}}
D.npcSpawns[16818]={[1454]={42.8,34.9},[1456]={21.6,27.2},[1458]={66.5,37.8}}
D.npcSpawns[17804]={[1453]={74.2,90.3}}
D.npcSpawns[30028]={[1426]={48.6,42.0,50.1,40.7,50.8,40.4,51.2,39.8,51.6,37.7},[1455]={11.0,89.1}}
D.npcSpawns[30104]={[1416]={22.0,68.5,21.2,68.1,20.5,67.9,19.5,67.5,18.7,67.2}}
D.npcSpawns[32451]={[1416]={14.9,67.8,18.9,67.8,20.0,66.4,18.4,65.9,14.9,65.5,21.6,65.3,20.7,65.2,22.4,64.9,19.7,64.7,18.7,64.7,14.1,64.6,17.8,64.2,12.9,64.2,16.4,63.7,15.1,63.5,11.5,63.5,21.0,63.3,10.8,62.7,17.2,62.7,10.0,62.5,21.0,62.1,14.7,61.6,15.5,61.5}}
D.npcSpawns[32453]={[1416]={16.5,69.7,16.8,68.0,18.4,68.0,18.9,67.1,17.0,66.8,14.6,66.2,19.5,66.1,18.4,66.1,17.2,65.4,20.2,64.7,22.5,64.7,14.9,64.7,18.6,64.6,13.7,64.5,17.6,64.2,12.8,64.2,11.7,63.7,16.5,63.7,15.4,63.4,19.3,63.4,10.2,62.6,17.4,62.5,14.9,62.2,18.7,61.3}}
D.npcSpawns[32668]={[1416]={17.4,70.9,16.1,70.8,14.7,69.1,14.5,67.0,18.5,66.6,18.3,64.7,17.5,63.3}}
D.npcSpawns[32669]={[1416]={17.5,71.1,16.4,70.9,14.7,69.9,20.6,69.7,19.3,68.8,18.9,67.2,14.4,66.5,20.0,65.3,17.4,64.0,18.2,61.8}}
D.npcSpawns[32688]={[1416]={19.6,73.0,17.7,71.0,16.6,70.8,17.7,69.7,17.0,67.9}}
D.npcSpawns[32735]={[1416]={18.7,66.4,17.9,66.1}}
D.npcSpawns[40833]={[2482]={68.8,50.6}}
D.npcSpawns[41861]={[2482]={68.7,46.8}}
D.npcSpawns[43408]={[1411]={38.5,73.2},[1447]={8.4,84.6,8.5,84.3},[2482]={70.5,49.9}}
D.npcSpawns[185333]={[1416]={0.0,89.1},[1424]={6.7,28.9,6.2,27.5,8.1,26.2,7.2,24.9,6.0,24.9,8.6,24.6}}
D.npcSpawns[185334]={[1411]={32.4,80.4,32.3,79.7,31.4,79.3,32.7,79.1,31.8,78.7,30.8,78.5,32.4,78.4}}
D.npcSpawns[211022]={[1458]={73.4,33.0}}
D.npcSpawns[211033]={[1453]={48.9,86.6}}
D.npcSpawns[211954]={[1420]={53.2,58.7,54.1,58.2,53.6,57.3,53.5,55.7},[1436]={53.5,40.1}}
D.npcSpawns[211965]={[1437]={49.0,68.0,47.0,65.6,47.8,65.5,47.3,64.7,46.6,64.7,47.8,64.4,46.4,64.0,47.5,63.5,46.9,63.4,47.1,62.7,46.6,62.3,46.1,61.3,45.8,60.4}}
D.npcSpawns[212252]={[1420]={53.3,60.0,54.5,59.0,53.5,58.9,56.2,58.3,54.0,58.2,52.8,57.7,54.5,57.4,53.6,57.2,55.8,56.4,51.1,56.3,53.6,56.2,52.2,56.1,54.4,55.9,53.8,55.3,51.9,54.9,53.7,53.3,55.6,53.1,54.6,52.7},[1422]={3.9,49.5,3.4,47.7,3.1,38.8,4.1,38.8,2.0,38.0,0.2,37.6},[1429]={9.8,99.9,12.3,99.0,10.4,97.9,14.1,95.9},[1431]={1.0,3.5,2.9,2.0,4.0,1.9},[1436]={56.2,55.5,54.0,54.6,53.6,52.7,56.8,51.7,55.4,50.7,51.3,50.0,54.1,48.9,56.4,48.6,52.4,48.5,54.0,46.8,55.4,44.5,53.8,43.1,50.7,42.1,52.5,41.9,56.0,41.4,54.2,40.8,52.9,39.2,56.2,38.3,54.2,37.5,49.5,37.3}}
D.npcSpawns[214529]={[1416]={67.0,75.8}}
D.npcSpawns[214954]={[1434]={28.5,75.8}}
D.npcSpawns[218160]={[1453]={48.7,49.1}}
D.npcSpawns[218236]={[1427]={67.1,94.6}}
D.npcSpawns[221325]={[1425]={46.6,44.4,47.8,43.4,46.0,42.6,45.0,42.6,49.2,41.4,47.0,41.4,48.0,41.0,46.4,40.6,53.0,40.0,51.2,40.0,52.4,39.4,49.8,39.4,45.8,39.4,52.8,38.8,45.4,38.8,47.0,37.6,47.0,37.2}}
D.npcSpawns[221326]={[1425]={45.0,42.8,46.6,42.6,46.0,42.6,48.8,41.6,48.4,41.6,47.0,41.4,47.6,41.0,45.0,41.0,48.6,40.6,46.4,40.4,45.4,40.4,48.4,40.2,45.8,39.4,49.8,39.2,45.4,38.8,49.4,38.0,46.8,36.6,46.8,35.6,46.8,35.0,46.8,34.4}}
D.npcSpawns[221328]={[1425]={72.2,54.0,71.6,51.8,70.4,51.0,71.4,50.2,69.8,49.0,71.4,47.4,68.2,47.4,65.0,47.0,66.8,46.0,65.4,45.8,68.8,45.4,65.4,44.4,67.2,43.8,68.0,42.4,65.8,42.4,64.4,42.2,62.2,40.8,68.0,40.6,65.4,40.4,67.2,39.4,62.4,39.2,60.4,38.8,57.4,38.4,59.2,37.4}}
D.npcSpawns[221330]={[1425]={59.8,46.8,58.0,46.8,57.2,46.2,50.0,46.2,59.2,45.4,57.6,44.8,56.4,44.6,60.6,44.2,55.8,44.0,57.0,43.6,60.4,43.0,57.8,42.6,56.2,42.4,58.2,41.2,57.4,41.2,55.8,41.2,53.8,40.8,58.6,40.2,56.2,40.2,57.6,39.8,54.8,39.6,54.0,39.0,57.4,38.8,58.6,38.2}}
D.npcSpawns[221331]={[1425]={46.4,40.6,46.6,40.2,46.0,39.8,45.8,39.4,45.4,38.6,46.4,38.0,46.4,37.4,46.4,36.0}}
D.npcSpawns[221333]={[1425]={56.6,44.6,56.2,44.6,56.4,43.6,56.4,43.2,57.6,42.6,56.4,42.4,58.0,42.2,58.0,40.8,57.4,39.2}}
D.npcSpawns[221334]={[1425]={72.4,53.6,71.2,53.6,72.8,53.4,72.0,53.4,71.8,52.4,73.0,52.0,73.0,51.4,63.2,27.6,63.0,26.0}}
D.npcSpawns[221335]={[1425]={53.4,39.0,63.2,27.4}}
D.npcSpawns[221336]={[1425]={71.0,48.0,63.2,27.4}}
D.npcSpawns[221337]={[1425]={57.4,42.8,63.2,27.4}}
D.npcSpawns[221367]={[1412]={5.2,83.2,6.5,77.1},[2652]={4.9,92.5,12.3,89.1,11.0,88.4,6.9,87.7,15.0,87.0,1.5,87.0,6.2,86.3,15.0,85.7,0.8,85.0,8.3,84.3,2.9,83.0,15.0,79.6,14.4,75.5,9.0,54.5,4.9,53.1}}
D.npcSpawns[221369]={[1412]={9.0,92.2,8.8,89.5,9.0,87.9,10.1,86.3,9.2,86.3,5.2,80.7,3.6,80.2,6.3,79.3,4.3,78.6,7.0,76.4},[2652]={6.2,97.9,6.2,96.5,4.2,91.8,13.0,90.4,7.6,89.7,12.3,89.1,3.5,89.1,8.3,88.4,9.0,86.3,14.4,83.0,6.2,72.8}}
D.npcSpawns[221370]={[1444]={38.4,16.6,39.6,15.8,38.4,15.8,39.8,15.2,40.6,15.0,39.2,14.8,38.4,14.4,41.4,14.2,39.4,13.6,41.0,13.2,38.4,13.0,39.8,12.6,41.4,12.4,39.0,12.0,41.4,11.4,38.4,11.4,40.4,10.8,38.2,10.4,39.8,10.2,39.2,10.0,40.8,9.8,40.0,9.2,41.4,8.6,40.6,8.2}}
D.npcSpawns[221371]={[1412]={0.6,76.6,2.7,76.2,1.3,75.5,2.7,74.8,0.2,74.8},[1444]={39.2,16.4,37.6,15.4,38.0,14.4,36.8,13.8,40.2,13.6,39.0,13.4,41.2,13.0,39.6,12.8,37.2,12.6,40.2,12.4,38.0,11.4,42.2,11.2,41.0,10.8,39.4,10.8,39.0,10.0,40.6,9.6,39.4,9.2,42.0,9.0,40.2,8.0}}
D.npcSpawns[221375]={[1412]={2.7,92.4,3.8,91.8,1.8,90.2,2.7,89.5,3.4,89.3,2.9,88.4,1.6,88.4,4.3,87.9,3.1,86.6,4.0,85.4,4.3,84.1,3.6,82.9,4.3,80.9,0.6,79.3,2.7,78.2},[1444]={42.2,20.8,42.4,19.8,41.6,18.4,41.4,15.6,41.4,15.0},[2652]={4.2,91.8,3.5,89.1,1.5,85.0,5.6,72.8}}
D.npcSpawns[221377]={[1412]={3.8,92.9,2.9,92.7,0.9,92.4,4.5,92.2,3.6,90.8,3.1,89.7,2.0,89.3,3.8,89.0,4.5,88.6,3.1,87.5,3.4,86.6,2.7,86.6,3.1,85.9,4.9,84.1,4.0,84.1,3.8,82.9,4.0,81.6,4.3,80.5,0.4,79.1,2.0,78.2},[1444]={42.4,19.8,41.8,17.2,41.6,15.8,41.4,15.4}}
D.npcSpawns[221389]={[1412]={4.7,92.0,6.3,91.3,6.1,89.9,4.9,88.8,4.3,87.5,3.1,86.6,4.5,85.4,3.1,83.9,4.5,82.9,5.6,81.8,4.0,81.6,3.1,80.2,6.7,80.0,4.5,79.3,2.7,78.4,6.3,78.2,1.3,78.0,4.7,77.5,3.4,76.2},[1444]={42.6,13.2},[2652]={4.2,81.6,11.7,80.9,6.2,72.8,0.1,72.1}}
D.npcSpawns[221391]={[1444]={38.8,14.6,39.6,13.8,39.0,13.4,38.4,13.0}}
D.npcSpawns[221393]={[2652]={15.0,91.8,13.0,89.7,11.0,89.1,11.0,84.3,11.0,83.0,6.2,72.8}}
D.npcSpawns[221395]={[2652]={1.5,86.3,2.9,79.6,4.9,77.5,6.2,72.8}}
D.npcSpawns[221398]={[1412]={3.6,82.7},[2652]={6.2,73.5}}
D.npcSpawns[221399]={[1444]={40.4,8.0},[2652]={2.2,75.5,0.8,75.5,6.2,73.5}}
D.npcSpawns[221479]={[1425]={61.4,34.4}}
D.npcSpawns[221480]={[1412]={6.5,78.2}}
D.npcSpawns[221575]={[1445]={66.5,45.4}}
D.npcSpawns[221587]={[2482]={0.8,50.4}}
D.npcSpawns[221656]={[1445]={66.6,45.3,66.0,45.2}}
D.npcSpawns[221740]={[1419]={44.8,55.1,47.6,54.0,50.2,53.6,45.2,51.4,49.9,50.9,47.4,50.3,52.1,49.2,49.2,49.0,47.5,47.5,45.2,45.9},[1430]={76.4,97.9,85.7,96.6,89.7,94.8,81.7,94.4,75.4,94.2,84.6,93.7,78.2,92.0,74.7,90.5,87.3,90.4,82.8,90.4,80.6,87.7,76.3,87.4,86.7,85.7,76.1,84.0},[1435]={45.5,54.9}}
D.npcSpawns[221935]={[1444]={58.8,52.6,58.6,52.2,58.2,51.9}}
D.npcSpawns[222233]={[1412]={36.5,96.0,36.3,95.4,36.0,94.7,36.2,94.1,36.4,93.3,36.8,93.1,36.5,92.7,36.4,92.3}}
D.npcSpawns[222286]={[1444]={66.7,39.3,68.3,39.2,67.5,39.2,67.9,39.1,66.4,39.0,67.1,38.9,66.7,38.7,66.5,38.3,66.9,38.2}}
D.npcSpawns[222530]={[1427]={44.5,88.6,44.7,87.8}}
D.npcSpawns[222580]={[1447]={42.3,36.8,42.4,36.2,42.9,35.9,42.5,35.5,43.1,35.2,41.8,35.1,43.6,34.7,42.7,34.6,44.0,34.0,42.4,33.9,43.4,33.7,42.2,32.7,43.9,32.5,43.1,32.5,42.7,32.2,43.2,31.8,42.3,31.2,43.3,31.0,44.3,31.0,43.9,30.3,43.4,30.2,43.9,29.2,43.1,28.4,43.6,27.4}}
D.npcSpawns[222703]={[1447]={34.6,48.9,34.2,48.4}}
D.npcSpawns[222705]={[1444]={59.0,53.1,58.5,52.2,58.3,51.8}}
D.npcSpawns[222799]={[1444]={79.0,49.8,79.2,49.4,79.0,48.9,79.5,48.8}}
D.npcSpawns[227853]={[1434]={28.5,75.9}}
D.npcSpawns[228216]={[1452]={61.3,36.9},[2482]={60.1,61.2}}
D.npcSpawns[228619]={[1423]={53.4,58.5},[1455]={28.6,66.7}}
D.npcSpawns[228771]={[1436]={53.4,40.9,53.5,40.0,54.0,39.3}}
D.npcSpawns[228934]={[1422]={85.2,62.1,85.9,62.0}}
D.npcSpawns[228935]={[1422]={85.2,62.2}}
D.npcSpawns[228944]={[1420]={53.4,58.1,53.6,57.2,53.1,57.1}}
D.npcSpawns[228956]={[1446]={59.2,99.6}}
D.npcSpawns[229016]={[1422]={85.9,62.6,85.2,62.0,84.7,61.3}}
D.npcSpawns[229018]={[1422]={85.2,62.2}}
D.npcSpawns[230317]={[1454]={35.0,38.3}}
D.npcSpawns[230319]={[1455]={43.6,52.6}}
D.npcSpawns[230834]={[1416]={9.3,60.3}}
D.npcSpawns[235843]={[1423]={76.7,73.1}}
D.npcSpawns[235844]={[1423]={77.3,73.7,76.7,73.1}}
D.npcSpawns[235892]={[1447]={66.9,19.6,67.8,19.0,66.3,19.0,66.8,18.9,67.2,18.6,67.1,17.9}}
D.npcSpawns[235903]={[1447]={42.0,38.9}}
D.npcSpawns[235906]={[1447]={41.7,19.5}}
D.npcSpawns[235909]={[1447]={45.3,22.3}}
D.npcSpawns[236496]={[1447]={61.9,26.7,61.5,26.5,62.3,26.2,63.0,26.1,61.2,25.9,61.9,25.6,62.7,25.6,60.7,25.3,61.4,24.8,62.5,24.7,60.3,24.7,61.9,24.5,60.8,24.4,61.4,23.9,60.4,23.9,61.0,23.5,61.5,23.2}}
D.npcSpawns[236573]={[1447]={42.3,20.1}}
D.npcSpawns[236770]={[1447]={63.0,21.4}}
D.npcSpawns[236867]={[1447]={66.7,24.2,67.5,23.0,65.0,22.8,65.6,21.3,64.2,20.9,66.8,20.9,62.4,20.8,65.8,19.5,64.4,19.2,60.8,18.9,67.5,18.8,63.0,18.4,69.0,18.4,65.4,18.0,67.2,17.6,62.1,17.2,64.5,16.9,68.1,16.1,65.6,16.0,63.4,15.8,67.1,15.1,64.5,15.1,68.2,15.0,66.4,13.8}}
D.npcSpawns[236874]={[1447]={66.7,24.3,64.3,22.9,66.9,22.7,66.5,21.2,62.2,20.8,64.3,20.6,66.0,19.9,63.5,18.8,67.4,18.8,62.2,18.7,60.7,18.6,65.3,18.4,69.5,18.3,68.2,17.6,66.2,17.4,61.3,17.2,62.8,17.1,64.9,16.6,67.1,16.4,63.9,15.7,67.0,15.0,64.9,14.7,69.3,14.5,66.6,13.6}}
D.npcSpawns[236876]={[1447]={66.4,21.5,65.6,20.4,64.3,19.9,65.2,19.6,66.8,19.6,65.8,18.8,64.1,18.5,68.5,18.5,67.1,18.5,62.7,17.9,65.7,17.9,68.7,17.5,64.8,17.3,63.9,17.1,67.4,17.0,66.3,16.8,65.2,16.4,63.9,15.8,67.5,15.7,66.5,15.5,68.5,15.2,65.4,15.0,67.5,14.8,65.1,14.0}}
D.npcSpawns[236991]={[1447]={66.8,19.7,66.3,19.3,67.2,18.9,66.8,18.9}}
D.npcSpawns[237007]={[1447]={66.6,14.6}}
D.npcSpawns[237614]={[1447]={57.7,23.0,58.2,22.6,57.5,21.9,58.0,21.7,58.4,21.1,57.3,21.1,57.8,21.0,58.2,20.5,56.9,20.5,57.7,20.3}}
D.npcSpawns[237733]={[1447]={49.2,32.2,47.8,32.0,49.4,31.2,47.7,31.2,46.9,31.2,49.0,30.6,47.5,30.0,48.6,29.9,48.8,29.2,48.6,28.4,44.8,27.9,43.8,27.9,42.9,27.8,44.3,27.2,43.3,26.5,45.2,26.4,44.2,25.9,43.7,24.6,42.5,21.4,41.5,20.4,42.2,19.6,43.8,19.5,40.8,19.3,43.5,18.2}}
D.npcSpawns[237734]={[1447]={33.5,47.5,32.9,47.0,32.2,46.6,32.9,46.1,31.2,46.0,32.3,45.7,33.4,45.5,32.7,45.2,31.6,44.6,33.3,44.5,34.7,43.4,35.4,43.0,34.1,42.7,35.9,42.2,34.7,42.0,34.1,41.6,33.6,41.4,35.2,41.3,34.5,41.2,34.9,40.5,34.6,39.6,36.6,36.5,35.5,36.2,35.9,35.9}}
D.npcSpawns[238134]={[1447]={66.3,19.1,66.8,18.9,67.1,18.2}}
D.npcSpawns[239822]={[1447]={11.8,78.4}}
D.npcSpawns[239971]={[1447]={88.8,34.8,89.5,34.4,88.6,34.1,90.5,33.7,89.1,33.5,88.3,33.4,90.1,33.1,89.5,32.7,88.4,32.6,90.4,32.1,88.0,32.0,89.8,31.8,89.1,31.8,87.5,31.6,89.2,31.0,89.9,30.9,88.2,30.6,88.8,30.4,89.5,30.1,87.9,29.7,89.0,29.7,90.2,29.5,89.5,29.2,90.0,28.6}}
D.npcSpawns[240482]={[1447]={12.6,77.4}}
D.npcSpawns[243089]={[2482]={65.3,82.6,67.8,81.6,66.6,80.6,56.6,80.3,36.0,79.4,71.3,79.0,72.8,75.6,71.3,72.5,60.8,70.9,68.4,70.1,60.0,66.5,15.2,56.1}}
D.npcSpawns[243090]={[2482]={54.0,88.7,44.1,88.2,65.1,83.1,72.1,81.5,35.0,80.9,58.0,78.6,76.4,76.8,85.1,73.4,71.3,73.1,59.1,72.6,36.6,71.4,77.2,69.6,64.6,68.9,14.7,55.5,72.3,49.8,58.3,46.2,76.0,44.2,49.7,43.0,62.8,40.5,77.8,37.4,71.9,37.0,48.7,34.8,56.0,29.2,73.7,27.5}}
D.npcSpawns[244188]={[1447]={52.3,51.2,51.7,49.5,53.0,49.4,54.5,49.2,54.0,49.2,52.3,49.1,49.7,48.9,54.3,48.4,54.9,48.4,53.7,48.3,53.0,47.8,52.4,47.1,53.5,46.6,55.4,45.6}}
D.npcSpawns[244425]={[2482]={31.5,58.6}}
D.npcSpawns[244511]={[2482]={13.8,54.7}}
D.npcSpawns[244512]={[2482]={12.9,52.8}}
D.npcSpawns[244517]={[2482]={15.7,54.7}}
D.npcSpawns[246344]={[1456]={25.4,14.7}}
D.npcSpawns[246349]={[1420]={21.8,45.2}}
D.npcSpawns[246378]={[1420]={22.1,44.7}}
D.npcSpawns[246991]={[1447]={56.6,29.8,56.1,29.4,55.4,29.1,57.9,29.1,56.9,29.0,56.5,29.0,57.0,28.3,56.5,28.3,55.3,27.9,57.6,27.8,56.4,27.7,56.8,27.6,57.3,27.1,56.5,26.9,55.9,26.7,57.2,26.2,56.5,25.7}}
D.npcSpawns[247006]={[1447]={68.3,30.5,67.2,30.0,67.9,29.9,66.7,29.7,66.1,29.3,67.3,29.2,67.9,29.0,66.3,28.7,67.3,28.4,66.9,28.1,66.2,28.1,68.0,28.1,67.5,27.7,65.8,27.7,66.4,27.4,67.0,27.4,65.7,26.9,67.5,26.8,66.5,26.5,65.3,26.5,66.0,26.3,67.1,26.2,66.5,25.9,67.2,25.5}}
D.npcSpawns[247013]={[1447]={70.4,31.8,69.9,31.7,71.6,31.4,69.7,31.1,70.7,31.1,70.2,31.0,69.1,30.9,71.2,30.9,69.8,30.2,69.2,30.1,71.0,30.1,70.4,30.0,69.6,29.6,70.1,29.4,68.8,29.3,72.3,29.3,71.3,29.2,70.8,29.1,69.8,28.8,68.8,28.5,70.7,28.4,70.1,28.0,69.5,27.9,68.9,27.2}}
D.npcSpawns[247015]={[1430]={71.2,93.5,70.2,91.7,69.3,90.1,68.9,88.1,69.9,87.8,69.6,86.2,68.7,86.0,69.4,84.8,68.4,84.3,67.5,84.3,68.7,83.1}}
D.npcSpawns[247032]={[1416]={21.7,68.5,21.5,68.2,21.2,68.1}}
D.npcSpawns[247033]={[1447]={70.7,31.8,72.7,31.7,69.9,31.6,70.7,31.1,70.1,31.0,71.3,30.9,69.1,30.5,70.4,30.4,69.8,30.2,71.6,30.1,68.5,30.1,70.3,29.8,69.9,29.4,72.3,29.4,71.4,29.4,68.9,29.4,70.9,29.2,69.2,28.7,70.3,28.6,68.6,28.3,69.9,28.0,70.5,27.5,69.2,27.4,69.1,26.5}}
D.npcSpawns[247237]={[1447]={35.9,26.5,35.3,24.5,34.9,24.2,34.9,23.6}}
D.npcSpawns[247473]={[1447]={22.5,51.9}}
D.npcSpawns[247984]={[1447]={41.1,83.1,39.4,82.8,42.2,82.8,40.0,82.4,40.7,81.9,39.9,81.5,38.1,81.5,42.4,81.2,39.4,80.9,41.8,80.7,40.6,80.0,39.6,80.0,41.6,79.7,42.6,79.6,39.5,79.2,41.2,78.8,39.6,78.3,42.8,78.2,38.6,78.2,41.0,77.7,39.7,77.3,40.7,76.8,39.6,76.2,40.5,76.0}}
D.npcSpawns[248709]={[2482]={60.5,83.2,61.7,81.8,62.3,80.6,60.1,79.1,62.2,79.0,65.4,78.7,58.1,78.6,64.0,78.5,62.8,77.9,61.3,77.3,66.3,76.5,62.9,75.9,64.4,75.8,61.6,75.2,63.5,74.1,62.2,73.9,65.0,73.7,60.1,73.1,65.7,72.6,63.4,72.6,60.9,71.4,65.4,71.0,64.9,70.0,63.0,69.9}}
D.npcSpawns[248779]={[1424]={4.7,27.8,4.0,26.6}}
D.npcSpawns[249216]={[2482]={21.3,79.9,21.7,79.3,21.2,78.6,21.8,77.4,20.6,77.2,21.0,75.3,21.0,74.2,20.9,72.7,20.8,71.6,21.9,71.1,20.6,70.6,21.3,70.6,20.3,69.7,20.8,68.8,18.1,68.7,18.9,68.7,20.0,68.6,20.3,67.7,19.5,67.2,19.9,66.5,19.5,65.2}}
D.npcSpawns[249217]={[2482]={21.2,79.0,21.7,78.6,22.7,78.2,20.8,77.8,22.5,77.1,20.5,76.9,20.8,76.1,21.0,74.7,21.0,73.8,20.9,73.0,20.7,71.7,21.6,71.0,20.3,69.8,18.6,69.1,19.3,68.9,20.6,68.7,20.0,68.7,19.8,67.4,19.5,66.0}}
D.npcSpawns[249218]={[2482]={21.3,79.9,20.7,79.5,21.2,78.9,22.0,78.7,21.0,78.0,20.6,77.3,20.7,76.2,21.0,74.7,21.0,73.5,20.9,72.5,20.7,71.5,21.5,70.5,20.0,69.9,20.7,69.4,18.6,69.0,19.9,68.8,19.2,68.1,20.3,67.8,19.4,67.1,19.6,66.3}}
D.npcSpawns[249219]={[2482]={21.4,79.9,21.4,78.9,20.8,78.9,21.5,78.0,20.6,77.3,22.0,77.2,21.0,75.7,21.0,74.6,21.0,73.6,20.9,72.7,20.7,71.6,21.4,70.8,20.8,70.1,19.7,69.7,20.4,69.2,18.9,68.8,19.9,68.2,20.6,67.9,19.6,66.4}}
D.npcSpawns[249225]={[2482]={28.3,44.8,27.2,43.6,26.5,42.8,25.8,42.0,25.2,41.8}}
D.npcSpawns[249226]={[2482]={23.2,74.2,22.2,71.6,20.2,67.8,19.7,65.5,18.6,63.6,20.0,61.8,17.7,60.1,26.4,59.8,21.0,58.9,23.7,57.8,22.0,56.9,26.0,56.9,15.2,56.2,23.5,55.5,36.9,53.6,27.1,53.4,24.9,53.4,23.0,52.7,24.8,51.1,21.5,50.6,29.1,49.7,31.4,49.2,23.4,48.3,22.5,45.4}}
D.npcSpawns[249234]={[2482]={43.9,37.8}}
D.npcSpawns[249237]={[2482]={22.9,46.0}}
D.npcSpawns[249518]={[2482]={86.1,74.0,86.1,73.9}}
D.npcSpawns[249746]={[2482]={43.8,38.9,43.8,37.9,43.6,37.0,42.8,37.0,41.7,36.3,43.2,36.1,42.5,35.3,43.2,34.9,42.6,33.6}}
D.npcSpawns[249779]={[2482]={23.9,63.9,23.3,63.7,24.4,62.7,28.1,62.5,27.3,61.7,24.9,61.6,28.7,61.4,27.9,61.4,26.4,61.3,28.7,60.3,27.7,59.2,28.6,59.1,29.1,58.4,29.7,58.1,31.5,58.0,30.7,57.3,31.5,56.9}}
D.npcSpawns[249853]={[1447]={41.3,20.1}}
D.npcSpawns[249855]={[1447]={43.2,18.1}}
D.npcSpawns[249968]={[2482]={15.6,50.0}}
D.npcSpawns[250384]={[2482]={20.8,79.8,21.3,79.0,20.7,79.0,20.2,78.2,20.9,78.1}}
D.npcSpawns[250448]={[1420]={22.5,45.1,21.5,45.0,22.1,44.9,21.7,44.3}}
D.npcSpawns[250541]={[1420]={21.8,48.8,22.0,48.1,21.6,47.6,22.0,47.2,22.5,46.6,21.6,46.6,21.0,46.2}}
D.npcSpawns[251166]={[2665]={49.7,23.8}}
D.npcSpawns[251199]={[2482]={31.2,78.1,28.9,77.9,26.1,77.5,32.2,77.2,34.1,76.8,35.8,76.5,36.5,74.6,35.1,74.6,34.1,73.5,36.8,73.0,35.3,72.4,36.8,71.8,33.4,71.2,36.1,70.9,34.7,70.6,37.9,70.2,32.8,70.0,35.6,69.2,38.5,69.0,37.0,68.3,33.6,68.2,37.6,67.3,34.1,67.2,35.4,66.9}}
D.npcSpawns[251320]={[2482]={15.4,52.1}}
D.npcSpawns[251321]={[2482]={15.2,55.4,14.4,55.2,13.1,54.9,13.8,54.3,13.1,54.0,13.4,53.1,12.7,52.1,13.4,51.8,14.5,51.7,12.7,51.1,14.1,50.9,13.3,50.3}}
D.npcSpawns[251374]={[2665]={42.8,23.6}}
D.npcSpawns[251402]={[2665]={47.7,29.7,46.3,29.4,46.8,29.3,47.3,29.3,47.9,29.2,48.4,29.1,48.9,28.8,47.5,28.6,47.1,28.6,46.1,28.4,48.3,28.3,48.8,28.1,47.9,28.1,47.3,27.7,48.3,27.7,46.7,27.7,46.3,27.6,48.0,27.3,47.1,27.0,46.5,26.8,47.6,26.8,48.2,26.8,46.9,26.4,47.8,26.2}}
D.npcSpawns[251461]={[2665]={58.8,32.5,58.5,31.8,58.3,30.8,57.9,30.7,58.5,30.0,58.5,29.4,57.8,29.4,58.2,28.9,58.6,28.6,57.2,28.6,57.8,28.5,58.2,28.2,58.3,27.2,57.9,26.9,58.3,26.2,58.3,25.5,58.9,25.4,58.4,24.8,59.2,24.8,58.0,24.7,58.5,24.0,57.4,23.7,59.0,23.5,58.0,23.3}}
D.npcSpawns[251783]={[1416]={22.1,75.0,21.8,73.7,22.4,73.4,21.1,73.2,21.4,72.1}}
D.npcSpawns[251979]={[1416]={16.5,65.0,16.4,63.9}}
D.npcSpawns[252077]={[2665]={48.7,54.7,48.9,54.0}}
D.npcSpawns[252085]={[1416]={14.2,60.1}}
D.npcSpawns[252088]={[1416]={19.6,72.7,19.7,70.3}}
D.npcSpawns[252089]={[1416]={19.7,70.2,18.9,69.8}}
D.npcSpawns[252090]={[1416]={19.8,70.1,18.8,70.0}}
D.npcSpawns[252092]={[1416]={18.8,70.2,19.7,70.1}}
D.npcSpawns[252457]={[2482]={50.8,39.9,50.1,39.3,49.4,39.0,50.6,38.4,50.6,36.6,51.6,36.2}}
D.npcSpawns[252534]={[1416]={16.5,67.2}}
D.npcSpawns[252869]={[2665]={46.6,82.3,46.8,81.8}}
D.npcSpawns[252875]={[2665]={49.4,79.4,48.5,79.4,47.4,79.2,49.1,79.0,48.6,78.8,48.1,78.6,47.5,78.5,48.9,78.4,48.4,78.2,49.3,78.1,47.4,77.9,48.8,77.7,47.9,77.7,48.4,77.2,47.5,77.2,48.0,76.8,48.7,76.6,49.6,76.5,49.1,76.3,48.2,76.2,47.3,76.2,48.6,75.9,48.0,75.6,47.4,75.5}}
D.npcSpawns[252957]={[2665]={74.7,53.9,75.3,53.8,74.3,53.5,75.2,53.3,74.8,52.9,75.1,52.5}}
D.npcSpawns[253097]={[1443]={70.5,70.4}}
D.npcSpawns[253177]={[2652]={20.9,22.7}}
D.npcSpawns[253281]={[2665]={52.0,69.4,51.5,69.1,51.3,68.2,51.1,67.3,51.8,67.1,52.2,66.7,49.8,66.7,51.6,66.5,50.9,66.4,50.3,66.4,52.9,66.2,49.8,66.0,50.2,65.5,50.6,65.5}}
D.npcSpawns[253282]={[2665]={52.0,69.5,51.5,69.4,51.4,68.7,51.4,68.0,51.7,67.7,51.1,67.4,51.9,67.3,51.6,67.1,51.0,66.7,49.8,66.6,52.1,66.6,50.3,66.5,50.7,66.3,51.6,66.2,52.6,66.2,49.6,66.1,51.2,66.1,49.9,65.7,52.1,65.7,53.1,65.6,52.6,65.6,50.4,65.5,51.9,65.1,52.8,65.0}}
D.npcSpawns[253283]={[2665]={52.0,66.7,52.4,66.5,51.5,66.2,52.8,66.0,52.2,65.9,51.9,65.6,53.1,65.5,52.5,65.5,52.2,65.1,52.7,64.9}}
D.npcSpawns[253310]={[2665]={48.3,69.9,47.6,69.5,48.0,69.0}}
D.npcSpawns[253360]={[2652]={42.9,14.9,42.2,13.4,40.9,13.1,41.6,11.6,40.4,9.4,39.4,8.0,41.0,6.4}}
D.npcSpawns[253781]={[2665]={68.2,69.0,67.7,68.6,68.4,68.4,68.8,68.1,66.9,68.1,67.3,68.1,67.9,68.0,68.3,67.8,68.9,67.5,69.3,67.4,67.8,67.3,68.2,67.2,69.6,67.1,68.6,66.9}}
D.npcSpawns[253812]={[2665]={61.2,72.4,61.9,71.9,60.6,71.8,61.3,71.5,60.8,71.3,61.7,70.9,61.2,70.8,62.4,70.2,61.1,70.2}}
D.npcSpawns[253813]={[2665]={62.1,72.1,61.5,71.4,60.9,71.3,60.6,70.9,61.2,70.9,61.8,70.6}}
D.npcSpawns[254040]={[2652]={34.1,77.9}}
D.npcSpawns[254287]={[2665]={61.7,73.7,61.6,72.9,61.1,72.7,60.5,72.4,62.2,72.2,61.3,72.0,60.8,71.9,61.7,71.4,61.1,71.2,60.8,70.7,63.5,50.4,63.1,50.4,64.0,50.4,65.0,50.4,65.5,50.3}}
D.npcSpawns[254296]={[2665]={61.5,73.9,61.6,73.2,60.8,72.9,61.4,72.5,62.5,72.5,60.6,72.2,61.7,71.5,61.1,71.0,64.0,54.5,62.6,53.3,61.4,53.0,62.3,52.6,61.4,51.9,62.1,51.8,66.1,51.4,62.0,51.1,60.9,50.5,62.9,50.4,65.1,50.4,66.9,50.2,61.9,50.1,62.3,49.4,66.2,49.2,62.2,48.5}}
D.npcSpawns[254501]={[2482]={25.3,76.3,25.5,74.6}}
D.npcSpawns[254508]={[2482]={25.3,76.2,26.1,74.1,25.2,73.8,24.7,72.7}}
D.npcSpawns[254578]={[2652]={53.3,76.0}}
D.npcSpawns[254777]={[2482]={25.5,74.6}}
D.npcSpawns[254915]={[2482]={69.0,50.0}}
D.npcSpawns[255002]={[2665]={42.3,24.6,42.7,24.2,42.5,23.6,42.1,23.5,42.8,23.2}}
D.npcSpawns[255113]={[1441]={32.5,24.8,31.9,24.0,31.4,24.0}}
D.npcSpawns[255115]={[1441]={32.2,24.6,31.9,24.1}}
D.npcSpawns[255165]={[1441]={32.8,25.0,32.2,24.9}}
D.npcSpawns[255166]={[1441]={32.7,24.9,32.1,24.8,32.0,24.1}}
D.npcSpawns[255183]={[2482]={49.9,33.7,47.0,33.2,46.3,32.5,47.8,32.5,48.8,32.1,47.1,32.0,49.9,31.7,48.0,31.4,49.3,31.0,46.5,30.9,49.9,30.6,48.8,30.4}}
D.npcSpawns[255191]={[1441]={31.9,24.5}}
D.npcSpawns[255272]={[1433]={29.4,60.6,30.5,58.5,29.3,58.2,30.1,57.0,31.2,56.4,28.9,55.7,30.3,55.4,32.5,55.3,28.2,54.5,30.7,53.5,29.9,50.7}}
D.npcSpawns[255273]={[1433]={29.3,60.4,30.6,58.6,29.3,58.1,28.2,57.4,30.1,57.0,31.4,56.6,29.4,55.4,30.7,55.4,28.1,54.7,31.8,54.6,30.6,53.5,30.1,50.9}}
D.npcSpawns[255305]={[1433]={30.5,57.0}}
D.npcSpawns[255347]={[1447]={39.3,34.0,37.4,30.6,38.0,30.5,36.9,30.0,36.6,29.4,36.5,28.1,36.1,27.6,35.9,26.7,36.1,25.8,34.3,25.5,35.7,25.1,34.5,24.8,35.2,24.4,34.8,23.8}}
D.npcSpawns[255426]={[1430]={86.1,91.5,85.8,89.5,84.6,89.2,85.8,87.1}}
D.npcSpawns[255429]={[1430]={85.7,89.5,90.8,88.9}}
D.npcSpawns[255561]={[1443]={35.4,88.4,35.2,87.7,34.7,86.8,35.9,86.5,35.1,86.4,34.7,85.7,36.4,85.6,35.8,85.5,35.2,85.4,34.8,84.8,35.7,84.6,35.2,84.2,36.0,83.7,34.8,83.4,35.5,83.0,36.4,83.0,35.7,82.3}}
D.npcSpawns[255669]={[1441]={43.7,25.1}}
D.npcSpawns[255679]={[1454]={38.1,39.0}}
D.npcSpawns[255691]={[2482]={26.6,58.6,26.0,56.9,27.2,56.9,22.2,56.1,26.8,55.6,24.7,55.1,25.6,54.9,27.0,54.4,28.9,53.5,26.7,53.5,29.0,52.6,26.9,52.2,29.2,51.7,27.7,51.2,25.4,50.9,32.1,50.9,27.5,50.3,28.7,50.2,24.4,50.0,29.0,48.6,23.7,48.6,29.7,47.6,28.9,46.7,28.8,45.4}}
D.npcSpawns[255771]={[2482]={27.1,62.0,26.5,61.9}}
D.npcSpawns[255775]={[2482]={42.4,37.0,41.8,36.6,41.2,35.7,42.6,35.5,41.7,35.2}}
D.npcSpawns[255830]={[2665]={75.2,53.8,74.8,53.5,75.2,53.3,75.5,53.0,74.6,52.9,75.0,52.7}}
D.npcSpawns[255831]={[1435]={30.0,54.3}}
D.npcSpawns[255833]={[2665]={74.8,53.4,75.2,53.2,74.6,52.8,75.0,52.6}}
D.npcSpawns[255864]={[1435]={24.0,31.8,25.7,31.7,24.8,31.7,24.6,29.6}}
D.npcSpawns[255887]={[2665]={50.6,53.9,51.8,53.1,50.6,53.1,49.7,53.0,51.1,52.4,49.9,52.3,50.6,52.2,52.0,52.1,49.2,51.8,50.3,51.8,52.2,51.5,51.6,51.3,49.8,51.3,50.7,51.3,51.1,50.7,52.0,50.7,50.4,50.6,49.7,50.4,52.2,50.1,50.5,50.0,51.5,49.9,49.6,49.5,51.5,49.2,50.6,49.1}}
D.npcSpawns[255897]={[2548]={77.1,52.9}}
D.npcSpawns[255979]={[2665]={44.3,26.6,42.4,26.4,43.5,25.9,42.5,25.8,43.1,25.5,43.5,25.3,42.6,25.3,43.1,24.8,42.8,24.4,43.7,24.3,44.2,24.1,43.4,23.7,41.7,23.5,42.9,23.4,44.0,23.2,43.5,23.0,42.8,22.9}}
D.npcSpawns[256249]={[2665]={59.8,57.6,59.9,57.0,59.0,55.9}}
D.npcSpawns[256250]={[2665]={59.0,58.7,59.3,58.2,59.7,57.6,59.1,57.5,60.2,57.5,59.9,57.0,59.4,57.0,59.0,55.9}}
D.npcSpawns[256362]={[1416]={13.5,64.4,12.4,64.0,11.6,63.7,10.7,63.7}}
D.npcSpawns[256386]={[1411]={9.4,61.9}}
D.npcSpawns[256390]={[1433]={9.7,70.9}}
D.npcSpawns[256392]={[1411]={8.3,64.2,7.6,64.2,7.5,63.1,7.7,62.4,7.0,62.4,9.1,61.8,7.8,61.7,7.2,61.3,10.2,61.3,9.4,61.2,6.6,60.9,7.7,60.8,5.2,60.5,7.1,60.4,8.2,60.1,7.6,59.9,6.0,59.6,5.2,59.5,7.0,59.5,8.4,59.2,7.4,58.8,6.3,58.7,5.9,58.2,6.7,57.5}}
D.npcSpawns[256398]={[1411]={8.5,63.6,11.1,62.8,10.3,62.1,11.3,61.8,9.1,61.8,7.1,61.8,8.1,61.6,10.2,61.2,9.3,61.1,8.0,60.8,8.7,60.3,10.2,60.2,7.1,59.9,6.3,59.8,7.8,59.7,10.2,59.2,11.4,59.2,9.0,59.2,6.5,59.1,7.8,58.7,10.7,58.7,11.5,58.1,10.2,58.1,6.6,57.7}}
D.npcSpawns[256410]={[2548]={46.6,82.8,45.4,82.2,46.1,82.2,46.8,82.1,46.4,81.4,45.9,81.3,46.3,80.6}}
D.npcSpawns[256518]={[2665]={59.7,73.7,59.7,72.6}}
D.npcSpawns[256617]={[2665]={74.6,53.9,75.2,53.9,74.8,53.4,75.2,53.3,74.5,52.8,75.0,52.7}}
D.npcSpawns[256618]={[2665]={75.0,53.9,74.5,53.9,74.2,53.4,75.2,53.3,74.8,53.0,74.4,52.7,74.0,52.5,74.6,52.1,73.5,52.1,73.1,51.9}}
D.npcSpawns[256619]={[2665]={75.0,54.0,74.6,53.7,74.2,53.4,75.2,53.3,74.8,52.9,74.1,52.5,74.6,52.1,73.5,52.1}}
D.npcSpawns[256620]={[2665]={74.8,53.5,75.2,53.3}}
D.npcSpawns[256621]={[2665]={74.8,53.3,75.2,53.3}}
D.npcSpawns[256626]={[2482]={20.2,78.0}}
D.npcSpawns[256627]={[2482]={21.8,79.0}}
D.npcSpawns[256650]={[2482]={21.8,79.4}}
D.npcSpawns[256673]={[1431]={46.7,86.9},[1434]={27.9,76.6},[1458]={40.4,58.3},[2548]={58.2,44.9}}
D.npcSpawns[256714]={[2482]={21.1,80.1,21.7,79.7,20.6,79.7,21.1,78.9,21.7,78.8,23.0,78.4,22.2,78.4,20.3,78.3,21.3,77.9,23.0,77.4,21.9,77.4,20.7,77.4}}
D.npcSpawns[256830]={[2482]={33.5,71.9,60.3,45.7,40.1,43.6,70.1,41.8,41.0,37.9,56.5,37.7,41.4,35.6,57.7,35.0,42.5,33.5,53.8,33.0}}
D.npcSpawns[256840]={[2548]={62.5,81.8,61.9,81.1,61.0,81.1,61.4,80.5,61.8,79.9,61.0,79.8,62.5,79.6,60.6,79.1,62.0,79.1,62.5,78.8,60.1,78.6}}
D.npcSpawns[256978]={[2482]={20.6,71.7}}
D.npcSpawns[256996]={[2665]={41.0,64.2,41.1,63.7,40.8,63.2,41.4,63.0,41.8,62.5,41.2,62.4,42.3,62.2}}
D.npcSpawns[257034]={[2548]={45.4,58.0,46.7,57.6,46.4,56.6,44.5,56.2,47.2,55.9,45.3,55.8,45.7,55.8,45.3,55.2,46.5,55.1,44.1,55.0,45.8,54.8,45.9,53.8,45.0,53.5}}
D.npcSpawns[257446]={[1426]={28.8,66.2}}
D.npcSpawns[257480]={[1412]={20.1,98.3},[1422]={2.9,45.1},[1423]={41.4,16.9},[1427]={40.5,95.8,34.5,83.7,83.1,39.4},[1434]={26.1,73.2},[1451]={51.1,37.7},[1453]={61.8,74.5},[1454]={49.7,97.9,53.2,67.6},[1455]={27.6,70.1},[2548]={80.3,54.4}}
D.npcSpawns[257558]={[2548]={66.7,81.0}}
D.npcSpawns[257673]={[1428]={38.4,35.4}}
D.npcSpawns[257699]={[2548]={63.6,85.0,63.1,84.7,62.2,84.7,63.9,84.3,63.4,83.9,64.2,83.6,63.5,82.8}}
D.npcSpawns[257743]={[1430]={47.0,75.3}}
D.npcSpawns[257750]={[1430]={48.3,68.7}}
D.npcSpawns[257753]={[2482]={48.3,85.7}}
D.npcSpawns[257862]={[2665]={74.8,53.5,75.2,53.2}}
D.npcSpawns[258098]={[1455]={47.1,13.8}}
D.npcSpawns[258136]={[2665]={63.5,38.3,62.3,37.9,62.7,37.6,63.1,37.6,63.6,37.4,64.4,37.3,64.0,37.0,62.6,37.0,63.3,36.8,62.9,36.5,63.7,36.4,63.8,35.7}}
D.npcSpawns[258253]={[2665]={64.8,34.8,65.1,34.5,64.0,34.4,64.5,34.3,64.7,33.5,65.4,33.3,65.0,32.8,64.8,32.0,65.6,32.0,65.2,31.5,64.6,31.2,65.2,30.7,64.8,30.3}}
D.npcSpawns[258272]={[2665]={63.8,32.4,64.1,32.0,65.0,31.9}}
D.npcSpawns[258279]={[2665]={63.8,35.9,63.8,35.2,63.9,34.6,64.8,34.5,64.4,34.3,64.0,34.0,63.8,33.5,63.7,32.9,64.0,32.2,64.4,31.9,65.0,31.7}}
D.npcSpawns[258282]={[2665]={63.2,38.2,62.5,37.9,64.0,37.7,62.8,37.4,64.6,37.3,63.5,37.3,62.3,37.1,64.1,36.9,63.2,36.7,62.8,36.4,63.6,36.4,63.2,36.1,62.3,36.0,63.8,35.9}}
D.npcSpawns[258294]={[2665]={63.9,32.2,65.5,31.9,64.6,31.9,65.2,31.4,65.1,30.8}}
D.npcSpawns[258458]={[2665]={54.3,65.8,53.5,65.6,53.9,65.3,53.5,65.0,53.1,64.8}}
D.npcSpawns[258934]={[1429]={43.8,68.0,41.3,67.9,42.1,67.3,43.1,67.2,40.7,67.0,40.0,66.8,41.3,66.5,41.9,66.5,42.6,65.8,43.4,65.5}}
D.npcSpawns[259006]={[2665]={52.6,72.5,51.1,72.4,51.5,72.2,51.8,71.7,51.8,70.8}}
D.npcSpawns[259012]={[2665]={66.0,74.3}}
D.npcSpawns[259060]={[2665]={65.0,81.4,64.8,80.8,64.2,80.6,66.0,80.3,65.1,80.2,64.4,80.2,66.5,79.8,63.6,79.6,64.6,79.6,66.2,79.5,65.0,79.5,64.1,79.4,65.5,79.3,66.4,78.9,64.7,78.9,65.3,78.7,64.2,78.6,65.0,77.8}}
D.npcSpawns[259175]={[2665]={62.2,77.4,61.7,77.0,62.2,76.8,61.8,76.4,63.4,76.3,62.9,76.2,61.3,76.1,63.2,75.7,62.1,75.5,62.5,75.5,63.5,75.3,63.0,75.2,63.9,75.1,62.4,74.9,64.3,74.8,63.0,74.6,64.0,74.3,64.7,74.1,65.6,73.9,63.7,73.9,64.6,73.6,65.2,73.4,64.2,73.3,65.4,72.7}}
D.npcSpawns[259235]={[1450]={70.4,48.3}}
D.npcSpawns[259258]={[2548]={53.1,45.6,53.9,45.1,53.5,45.0,52.3,44.8,53.0,44.8,53.5,44.1,52.6,44.1,52.5,43.1}}
D.npcSpawns[259358]={[2482]={55.5,88.4,55.1,86.7,53.1,86.7,56.7,86.2,54.8,85.1,54.1,84.0,54.8,84.0,55.6,83.8,55.0,82.9,55.7,82.2}}
D.npcSpawns[259385]={[2665]={65.0,55.8,65.6,54.9,64.7,54.5,65.6,54.1,66.1,53.7,66.5,53.5,65.7,53.2,64.9,53.1,66.1,52.9,66.9,52.5,65.4,52.4,66.2,52.3,65.5,51.9,64.9,51.5,59.1,51.1,64.4,50.7,59.2,50.3,60.1,34.2}}
D.npcSpawns[259390]={[2548]={65.3,81.8,63.6,81.4,62.9,81.2,65.1,81.1,64.5,81.0,63.3,80.7,63.7,80.1,64.3,80.1,65.0,80.0,65.4,79.9,64.2,79.4,64.6,79.3,65.1,79.2}}
D.npcSpawns[259398]={[2665]={62.4,64.6,64.2,64.2,63.0,64.0,62.4,63.7,63.8,63.3,63.2,63.3,65.1,63.1,61.8,63.0,64.0,62.7,64.7,62.6,62.9,62.5,65.5,62.1,61.7,61.8,64.5,61.7,62.8,61.7,63.6,61.6,63.2,60.9,62.4,60.7,63.6,60.4,62.5,59.7,63.5,59.3,63.4,55.1,65.6,54.9,62.6,54.8}}
D.npcSpawns[259801]={[2548]={62.6,38.3,62.2,37.6,63.9,37.3,62.9,37.2,62.3,37.0,61.3,36.9,60.6,36.9,62.9,36.4,61.8,36.3,62.3,36.1,63.3,36.1,62.9,35.6,61.9,35.4,63.5,35.3,61.4,35.2,60.9,35.1,62.3,35.1,64.0,34.9,62.9,34.8,64.5,34.5,61.5,34.4}}
D.npcSpawns[259818]={[2665]={58.9,75.1,58.4,75.0,58.1,74.5,58.7,74.4,59.2,74.3,58.3,73.9,57.8,73.8,59.2,73.6,58.7,73.4,58.1,73.2,58.7,72.9,58.3,72.4,58.5,71.7,58.1,71.0}}
D.npcSpawns[259874]={[2482]={30.3,60.2,27.8,59.1,28.7,58.7,30.7,58.5,29.4,58.4,31.5,58.0,30.1,57.8,30.9,57.3,31.4,56.5,30.6,56.3}}
D.npcSpawns[259875]={[2482]={29.2,62.2,24.8,61.9,28.5,61.5,27.5,61.3,26.6,61.1,26.8,60.1,28.6,59.8,26.1,59.8,26.6,59.2,27.4,59.1,28.2,59.1,29.0,58.5,29.8,58.4,30.9,57.6}}
D.npcSpawns[259876]={[2482]={24.7,61.9,31.7,61.7,28.2,61.3,27.6,61.2,26.2,61.1,30.4,61.1,31.4,60.6,26.8,60.3,30.1,60.3,28.9,60.2,30.8,60.2,26.1,59.8,26.6,59.2,31.3,59.2,28.0,59.1,27.4,59.1,30.5,59.1,28.6,58.9,29.3,58.4,31.4,58.2,28.9,57.7,30.2,57.6,31.0,57.2,30.4,56.4}}
D.npcSpawns[259908]={[1452]={65.5,19.5}}
D.npcSpawns[259944]={[2482]={73.4,40.2,74.7,40.1,76.5,39.2,73.7,38.9,77.3,38.2,76.3,38.2,72.7,38.1,72.0,37.4,74.2,37.1,72.3,36.6,77.2,36.6,75.0,36.4,76.4,36.1,74.3,35.2,76.7,35.1,76.0,34.1,72.5,33.5,74.7,33.3,76.6,33.1,76.5,32.3,77.2,31.9,77.6,31.0,76.7,30.9,77.4,30.0}}
D.npcSpawns[260045]={[2548]={63.5,84.6,62.7,84.2,63.1,83.7,64.3,83.5,63.8,83.0,64.8,82.9,63.2,82.9,64.3,82.8,62.8,82.3,62.4,81.8,64.4,81.0}}
D.npcSpawns[260046]={[2548]={61.1,80.0,60.8,79.4,61.9,79.3,60.3,78.8,59.0,78.5,59.9,78.3,59.4,77.7,60.0,76.5,60.4,75.8}}
D.npcSpawns[260047]={[2548]={62.7,82.3,62.2,81.4,61.7,80.9,61.3,80.3,60.9,79.6}}
D.npcSpawns[260050]={[2548]={64.8,82.3,65.3,81.6,66.1,81.0,65.6,80.9,65.1,80.6,64.1,80.1,65.7,80.1}}
D.npcSpawns[260051]={[2548]={64.4,87.0,63.9,86.6,63.7,85.9,63.6,85.2,63.8,84.4,63.4,83.5,64.3,83.5}}
D.npcSpawns[260052]={[2548]={61.4,80.4,61.0,79.9,60.6,79.4,60.2,78.7,59.6,78.0,58.6,77.8,59.2,77.3,58.4,76.2,59.4,76.1}}
D.npcSpawns[260053]={[2548]={66.9,81.2,66.5,80.9}}
D.npcSpawns[260054]={[2548]={64.7,82.5,65.7,82.0,65.2,81.9,65.5,81.3,65.9,81.0,65.0,80.5,65.6,80.5}}
D.npcSpawns[260055]={[2548]={63.1,83.8,64.7,83.4,64.4,83.3,63.4,83.2,63.8,82.8,65.7,82.6,64.4,82.5,64.9,82.2}}
D.npcSpawns[260057]={[2548]={63.2,80.8,64.6,80.1,64.1,80.0,63.6,80.0,63.1,79.5}}
D.npcSpawns[260058]={[2548]={63.1,82.3,63.4,81.8,63.9,81.2}}
D.npcSpawns[260060]={[2548]={61.7,85.8,61.6,85.3,61.0,84.9,61.5,84.6,62.0,84.6,62.7,84.3,61.5,83.9,61.0,83.9}}
D.npcSpawns[260061]={[2548]={61.5,85.5,62.0,85.5,61.2,84.9,61.7,84.8,62.4,84.6,63.0,84.1,61.6,83.9,64.3,83.6,63.0,83.1,63.5,83.0,64.8,82.9,64.0,82.4,65.0,82.3,65.6,82.3,62.8,82.2,62.8,81.4,65.4,81.3,65.9,81.0,63.1,80.9,65.3,80.6,64.8,80.4,63.5,80.2,64.0,80.1,65.6,80.0}}
D.npcSpawns[260062]={[2548]={62.7,82.1,62.2,81.4,61.0,81.2,61.7,80.9,61.2,80.5,61.7,80.0,60.9,79.8,62.2,79.2,60.5,79.1,60.1,78.6}}
D.npcSpawns[260066]={[2548]={60.5,79.0,58.9,78.5,60.0,78.4,59.5,77.9,58.0,77.9,57.2,77.9,58.5,77.8,59.0,77.5,58.2,77.1,57.2,76.9,60.0,76.8,59.4,76.8,58.6,76.6,57.5,76.0,58.2,75.9,59.0,75.8,59.6,75.8,58.0,75.2,59.8,75.2}}
D.npcSpawns[260067]={[2548]={60.5,79.1,60.1,78.5,58.9,78.5,58.2,78.0,59.6,77.7,58.7,77.6,59.2,77.1,58.4,77.0,59.9,76.8,58.6,76.5,59.4,76.3,58.1,75.8,59.0,75.7,57.7,75.4,59.6,75.3,58.3,74.8}}
D.npcSpawns[260068]={[2548]={63.7,83.1,63.3,82.8,62.8,82.3,62.3,81.6,62.9,81.3,61.8,81.0,61.4,80.4,61.0,79.8}}
D.npcSpawns[260075]={[2548]={65.6,80.0,66.8,79.6,66.0,79.6,66.5,78.9,66.4,78.1,66.7,77.1}}
D.npcSpawns[260079]={[2548]={65.6,84.8,66.1,84.3,66.6,83.5,66.9,82.8}}
D.npcSpawns[260093]={[1458]={47.6,15.0}}
D.npcSpawns[260146]={[1445]={66.2,45.1}}
D.npcSpawns[260148]={[2482]={26.9,58.6,27.4,57.7,28.0,57.4,26.9,56.9,25.9,56.7,25.3,55.8,26.6,55.3,24.3,54.7,26.7,54.1,25.5,53.9,27.0,53.1,25.2,51.8,27.0,50.6}}
D.npcSpawns[260271]={[1445]={63.4,42.3}}
D.npcSpawns[260383]={[1445]={70.3,18.8}}
D.npcSpawns[260419]={[1446]={67.1,24.4,66.8,24.2,67.4,23.9,67.0,23.8,66.5,23.4,67.5,23.3,67.0,23.2,68.5,23.1,68.2,23.0,67.8,23.0,67.4,22.7}}
D.npcSpawns[260425]={[1434]={29.7,72.3,30.3,72.2,30.0,71.6,29.6,71.4,30.3,71.2,29.9,71.1,29.7,70.7}}
D.npcSpawns[260440]={[2482]={49.4,72.9,50.8,72.7,49.9,72.5,49.4,71.9,50.4,71.7,48.5,71.6,49.8,70.7,49.1,70.5,50.5,70.3,48.1,70.2,47.2,69.8,49.6,69.6,50.2,69.5,48.9,69.4,48.1,68.7,49.5,68.6,47.4,68.5,46.5,68.4}}
D.npcSpawns[260443]={[2482]={43.1,71.6,46.4,71.1,44.5,70.9,43.8,70.8,45.4,70.4,44.3,69.8,46.2,69.4,45.2,69.3,43.6,69.2,47.7,68.7,44.5,68.7,46.8,68.6,46.0,68.4,43.8,68.2,45.2,67.8,46.5,67.6,44.5,67.2,45.5,66.9}}
D.npcSpawns[260444]={[2482]={43.9,70.9,47.6,70.5,44.5,70.0,45.6,70.0,47.9,69.7,47.2,69.5,45.1,69.1,46.4,69.0,48.5,68.9,47.7,68.6,45.8,68.6,46.9,68.1,45.1,68.1,46.3,67.7,47.6,67.6,45.6,67.4,46.9,67.1,46.1,66.5}}
D.npcSpawns[260445]={[2482]={40.7,80.5,40.2,78.7,39.3,77.9,46.7,77.0,40.3,76.8,47.5,76.5,40.9,75.5,41.1,74.0,49.3,73.6,43.0,73.2,41.6,73.0,42.5,72.3,49.2,72.3,49.9,71.6,42.6,71.4,43.7,71.1,48.0,70.9,46.5,69.7,44.5,69.3,45.8,68.7,47.7,68.1,45.2,67.6,46.2,67.6,47.0,66.8}}
D.npcSpawns[260466]={[1428]={55.1,54.9,57.2,54.6,55.6,54.4,56.4,54.1,55.5,52.9,59.0,52.2}}
D.npcSpawns[260471]={[2548]={78.3,53.9,78.1,53.4,77.6,53.1,78.6,52.8,78.1,52.6,77.1,52.6,77.6,52.4}}
D.npcSpawns[260525]={[1431]={7.0,46.7,2.7,18.4},[2548]={78.4,54.0}}
D.npcSpawns[260563]={[2548]={78.0,52.7,77.5,51.4,77.8,50.9}}
D.npcSpawns[260569]={[2548]={79.2,55.8,79.2,55.0,78.4,54.6,77.9,54.3,78.7,54.0,76.6,53.1,77.3,52.9,79.3,52.7,76.3,52.4,76.8,52.4,79.7,51.9,77.3,51.9,79.0,51.8,77.0,51.3,80.0,51.2,78.7,51.1,78.7,50.3,80.3,50.2,78.8,49.0}}
D.npcSpawns[260797]={[1437]={47.5,65.4,46.9,65.0,47.6,64.6,45.9,64.5,48.3,63.2,47.8,63.2,46.8,62.9,46.0,62.9,45.1,62.8,48.2,62.2,45.6,62.2,47.5,62.1,49.2,62.0,44.2,61.6,48.3,61.4,49.6,60.0}}
D.npcSpawns[260818]={[2482]={40.8,75.8,41.2,74.0,43.1,73.0,41.8,72.9,42.4,72.6,43.7,72.2,42.1,71.7,42.9,71.7,44.5,71.3,43.7,70.9,42.6,70.7,44.2,70.2,44.8,69.2}}
D.npcSpawns[260823]={[2482]={50.6,74.3,49.3,73.7,50.9,73.4,51.4,72.5,50.3,72.2,51.7,71.6,49.2,71.1,50.0,70.9}}
D.npcSpawns[260860]={[1433]={98.6,23.0,96.9,22.8,99.5,21.9,98.0,20.8,96.9,20.8,99.7,20.3,97.8,19.4,94.6,19.1,99.4,18.4,96.8,17.2},[2548]={40.8,75.6,40.6,73.1}}
D.npcSpawns[260862]={[1433]={95.4,28.2,97.3,27.9,98.4,27.5,97.7,26.3,93.4,26.0,96.1,25.1,94.7,24.3,99.7,24.0,97.9,23.6,95.6,22.9,94.1,22.7,96.9,22.2,98.1,21.7,94.1,21.1,95.9,21.0,93.0,20.0,92.0,19.5,96.4,19.3,93.3,18.4,96.6,17.1,95.9,16.0},[2548]={40.6,77.2}}
D.npcSpawns[260863]={[1433]={97.8,23.2,96.8,21.1,94.4,20.4,93.0,20.3,95.3,19.9,96.5,19.2,93.8,19.0,92.5,18.3,95.8,17.7,94.2,17.6,95.0,16.0,96.3,15.5,94.3,14.6,96.1,14.0}}
D.npcSpawns[260864]={[1433]={97.7,25.3,97.7,23.3,96.3,22.4,96.7,21.0,94.7,20.8,95.9,19.6,94.1,19.1,96.9,18.3,93.0,18.2,95.9,17.8,94.7,17.2,95.3,15.6,96.4,15.5,94.4,15.1,95.0,14.0,96.7,13.9}}
D.npcSpawns[261208]={[2548]={47.0,52.2,45.8,52.0,45.3,51.7,47.7,51.5,45.8,50.4,45.0,50.3,48.6,49.7,47.2,49.2,47.9,48.0,48.1,47.7,47.4,47.7,47.6,47.4,47.9,47.3,49.2,46.8}}
D.npcSpawns[261529]={[1457]={38.7,15.6}}
D.npcSpawns[261578]={[1457]={38.8,15.6}}
D.npcSpawns[261579]={[1457]={38.9,15.8}}
D.npcSpawns[262006]={[2548]={47.0,52.2,45.8,52.0,45.3,51.7,47.7,51.5,45.8,50.4,45.0,50.3,48.2,49.9,48.6,49.7,50.2,49.3,47.2,49.2,47.7,47.8,49.2,46.8}}
D.npcSpawns[262016]={[1416]={71.8,11.2}}
D.npcSpawns[262024]={[1422]={59.6,53.2}}
D.npcSpawns[262033]={[1425]={21.7,11.0}}
D.npcSpawns[262041]={[1452]={64.8,33.2}}
D.npcSpawns[262044]={[1447]={22.3,28.9}}
D.npcSpawns[262143]={[1444]={72.4,52.5}}
D.npcSpawns[262294]={[1427]={41.1,58.3}}
D.npcSpawns[262306]={[1435]={62.4,52.9}}
D.npcSpawns[262523]={[1443]={85.5,40.5,85.1,40.0,84.7,39.3,85.3,39.1,83.8,39.0,86.2,38.6,85.1,38.2,85.8,38.1,84.2,37.6,86.3,37.6,83.6,37.5,85.1,37.5,85.5,37.0}}
D.npcSpawns[262727]={[1423]={41.5,18.5}}
D.npcSpawns[263394]={[2482]={57.7,36.1,58.4,35.1,58.3,33.5,58.8,32.9,58.1,32.5,58.7,31.9}}
D.npcSpawns[263445]={[1443]={86.9,36.4}}
D.npcSpawns[263455]={[2548]={63.6,21.6,64.1,21.1,62.9,20.6,64.1,20.4,63.5,20.4,63.9,19.7,63.2,19.7,62.6,18.9,63.9,18.5,63.3,18.5,61.1,18.5,61.9,18.4,64.9,18.3,64.4,18.2,62.9,18.1,62.3,18.0,63.6,17.8,61.4,17.7,65.5,17.6,64.0,17.4,62.6,17.3,64.5,17.3,64.9,16.7,65.5,16.7}}
D.npcSpawns[263757]={[2482]={48.6,73.5}}
D.npcSpawns[263935]={[2482]={52.8,71.2,54.1,70.3,54.0,68.9,55.0,68.5,55.8,68.1,54.2,67.8,53.7,67.3,54.8,66.9}}
D.npcSpawns[264287]={[1443]={85.5,40.4,85.0,40.1,84.2,39.6,84.7,39.4,85.3,39.1,86.1,38.6,85.7,38.2,84.6,38.1,85.0,38.0,83.8,37.6,85.8,37.6}}
D.npcSpawns[264521]={[2482]={15.6,52.1}}
D.npcSpawns[264867]={[2482]={69.1,29.3,70.1,27.9,71.5,25.8,72.7,25.7,70.2,25.7,68.6,25.6,68.9,24.2,72.5,23.4,68.5,23.1,69.2,22.9,69.9,22.5,70.6,22.3,69.3,21.8,69.2,20.9}}
D.npcSpawns[264937]={[1426]={65.7,59.6,64.7,59.5,65.1,59.1,64.3,58.5,64.8,58.5,65.3,58.3,65.5,57.3}}
D.npcSpawns[265026]={[2482]={25.8,61.2,31.7,60.8,32.5,60.6,31.0,60.3,29.7,60.2,33.0,59.7,31.5,59.5}}
D.npcSpawns[265375]={[2482]={27.5,50.9}}
D.npcSpawns[265472]={[1457]={38.9,15.7}}
D.npcSpawns[265696]={[2482]={36.3,47.5,34.1,47.4,35.6,46.1,34.1,45.7,35.7,45.1,35.1,44.9,36.4,44.9,34.3,44.3,35.9,43.9,36.6,42.8}}
D.npcSpawns[265697]={[2482]={36.6,47.4,34.4,46.8,37.3,46.7,36.1,46.0,33.9,45.7,35.0,45.1,35.7,45.1,36.3,44.5,34.3,44.3,35.5,44.1,36.1,43.4,35.2,42.8}}
D.npcSpawns[265756]={[2665]={53.8,81.3}}
D.npcSpawns[265760]={[2665]={54.1,80.5}}
D.npcSpawns[265761]={[2665]={54.0,80.7}}
D.npcSpawns[265762]={[2665]={54.1,80.6}}
D.npcSpawns[265788]={[2482]={13.8,53.1}}
D.npcSpawns[265796]={[2482]={14.4,47.3}}
D.npcSpawns[265862]={[2482]={12.9,53.7}}
D.npcSpawns[265866]={[2482]={15.8,50.7}}
D.npcSpawns[265892]={[2482]={12.2,49.9,11.9,49.2,11.2,49.0,12.9,48.3,12.2,48.3}}
D.npcSpawns[265893]={[2482]={12.7,50.9,12.3,49.9,11.2,49.0,11.9,49.0,12.7,48.9,12.2,48.2}}
D.npcSpawns[265895]={[2482]={11.9,48.6}}
D.npcSpawns[265896]={[2482]={12.6,50.2,11.9,49.5,11.0,48.7,13.3,48.3,12.2,48.3,10.2,47.9}}
D.npcSpawns[266860]={[2665]={61.6,77.0,62.1,76.9,62.9,76.8,61.7,76.4,62.4,76.3,61.3,76.2,62.8,76.0,62.0,75.7,62.5,75.6,62.3,75.0}}
D.npcSpawns[266878]={[1448]={98.4,15.9,97.8,15.7,98.9,15.6,97.8,15.0,97.1,14.9,99.3,14.8,98.7,14.7,98.2,14.5,99.6,14.2,98.5,14.1,99.1,14.0,98.2,13.7,98.9,13.5,99.2,13.3,97.2,13.2,98.7,12.6,99.4,12.3}}
D.npcSpawns[266880]={[1448]={98.6,16.4,97.7,15.7,98.9,15.6,98.1,15.5,97.3,15.0,97.9,14.9,98.8,14.8,98.4,14.8,96.9,14.5,98.8,14.2,98.3,13.9,97.8,13.4}}
D.npcSpawns[266892]={[1452]={51.6,7.3}}
D.npcSpawns[267072]={[1421]={36.3,82.2},[1424]={11.6,81.4,10.7,76.6}}
D.npcSpawns[267097]={[2482]={63.4,26.1}}
D.npcSpawns[267121]={[2482]={49.3,32.6}}
D.npcSpawns[267125]={[2482]={27.0,53.7,27.5,53.3,27.3,51.8,27.0,50.3,28.1,50.1,29.5,48.7}}
D.npcSpawns[267182]={[2482]={76.8,37.6,75.4,36.9,76.9,36.3,75.1,36.1,75.7,35.0,76.6,35.0,74.7,34.3,76.0,34.1,77.2,33.9,73.7,33.7,75.3,33.6,76.6,33.2,74.7,33.1,74.0,32.6,76.0,32.4,77.2,32.1,77.7,31.5}}
D.npcSpawns[267525]={[1446]={51.9,27.2}}
D.npcSpawns[267674]={[1429]={84.2,64.6}}
D.npcSpawns[267677]={[1429]={84.8,64.9}}
D.npcSpawns[267678]={[1429]={84.0,64.9}}
D.npcSpawns[267936]={[2665]={65.9,74.9,65.9,74.4}}
D.npcSpawns[268231]={[2482]={26.5,65.1}}
D.npcSpawns[268313]={[1437]={8.1,54.1}}
D.npcSpawns[268314]={[1437]={8.0,54.1}}
D.npcSpawns[268316]={[1437]={8.0,54.2}}
D.npcSpawns[268318]={[1437]={8.2,54.4}}
D.npcSpawns[268744]={[1412]={89.7,51.3,91.0,49.2},[1416]={60.2,80.8,9.3,60.2},[1421]={44.8,67.8},[1422]={1.0,5.4},[1424]={32.3,46.3},[1434]={21.6,88.0},[1436]={37.3,50.7},[1437]={47.9,56.3,37.0,44.9},[1441]={73.4,73.0},[1442]={58.1,67.0,39.6,50.0},[1445]={20.4,40.4},[1448]={34.9,10.5},[1458]={72.8,11.4}}
D.npcSpawns[268763]={[2665]={51.2,86.0,51.0,85.1,50.3,85.0}}
D.npcSpawns[268765]={[2665]={64.9,66.0,64.7,65.1,62.7,64.5,64.5,64.4,64.0,64.4,64.4,63.8,64.0,63.8,64.9,63.6,63.5,63.4,64.2,63.2,64.1,62.6}}
D.npcSpawns[268831]={[2548]={74.2,42.2,79.1,41.9,76.2,41.5,70.8,41.4,72.3,41.2,77.9,40.3,73.8,40.2,71.9,39.6,79.6,39.3,76.6,39.1,78.2,38.2,71.4,38.0,73.1,37.9,68.0,37.5,76.9,37.4,70.0,37.1,66.4,36.7,74.4,36.6,72.1,36.1,77.6,36.0,70.5,35.4,68.6,35.2,73.3,34.5,70.2,33.6}}
D.npcSpawns[268907]={[1452]={51.3,9.1,51.3,7.4,51.6,7.3,51.8,7.0}}
D.npcSpawns[269138]={[1442]={46.1,59.8}}
D.npcSpawns[269139]={[1442]={46.2,59.8}}
D.npcSpawns[269140]={[1442]={46.3,59.8}}
D.npcSpawns[269141]={[1442]={46.4,59.8}}
D.npcSpawns[269152]={[1442]={46.1,59.9}}
D.npcSpawns[269275]={[1452]={60.7,14.0,60.9,13.1,60.4,12.9,59.0,12.8,58.6,12.7,59.8,12.2,59.3,12.1,60.4,12.0,58.8,12.0,59.6,11.7,60.0,11.7,59.2,11.6,60.4,11.4,60.1,11.2,59.0,10.9,60.1,10.7,59.4,10.4,59.0,10.3,59.7,10.1,59.3,9.9,59.5,9.7}}
D.npcSpawns[269276]={[1452]={60.4,12.7,58.6,12.5,59.6,12.4,59.9,12.1,60.4,12.1,58.9,12.0,59.2,11.9,58.6,11.9,59.5,11.8,59.8,11.6,60.1,11.5,60.4,11.5,59.1,11.5,59.0,10.7,60.1,10.7,59.4,10.4,59.0,10.1,59.7,10.1,59.3,9.9}}
D.npcSpawns[269453]={[1445]={54.5,12.0,53.4,11.8,55.4,11.7,54.0,11.7,54.9,11.3,53.5,11.0,54.0,10.7,53.1,10.7,55.4,10.6,55.9,10.6,54.6,10.6,52.5,10.5,53.0,10.3,55.1,9.9,53.5,9.8,55.6,9.6,54.6,9.6,52.6,9.6,55.2,9.3,54.1,9.2,55.8,9.1,52.8,9.0,55.1,8.7,53.7,8.4,52.5,8.3,55.9,8.0,54.4,7.9,55.2,7.6,55.4,7.0}}
D.npcSpawns[269454]={[1411]={38.4,75.0,38.4,74.3,39.0,74.1,35.7,73.9,37.7,73.6,38.6,73.5,36.8,73.3,38.1,73.0,36.1,72.8,38.6,72.4,37.7,72.4,36.9,72.4,36.8,71.7,37.4,71.7,38.3,71.5,37.3,71.0,38.1,70.8,36.3,70.8,37.6,70.1,36.9,70.0}}
D.npcSpawns[269683]={[2548]={60.0,88.2,60.7,87.1,60.0,86.6,62.4,86.1,61.5,86.1,62.0,85.6,59.4,85.5,61.5,85.3,62.3,84.7,62.7,84.6,61.7,84.5,63.4,84.4,64.0,84.2,61.2,84.0,62.9,83.9,59.9,83.5,64.3,83.4,64.6,83.3,60.7,83.2,65.1,83.2,63.7,83.1,64.9,82.5,65.3,81.4}}
D.npcSpawns[269685]={[2548]={61.6,86.9,61.0,86.4,61.5,86.1,62.3,86.0,62.6,85.5,61.8,85.4,61.6,84.5,62.6,84.5}}
D.npcSpawns[269687]={[2548]={62.3,86.0,61.9,85.6}}
D.npcSpawns[269689]={[2548]={59.6,85.5,59.4,84.7,61.6,84.6,61.1,84.0,59.8,83.6,60.5,83.2}}
D.npcSpawns[269691]={[2548]={65.5,84.1,66.1,83.5,66.6,83.3,65.6,83.2,65.1,82.8,65.8,82.4,66.4,82.3,65.1,81.7,65.2,80.8}}
D.npcSpawns[269692]={[2548]={62.2,86.8,61.9,85.9}}
D.npcSpawns[269698]={[2548]={66.0,82.8,66.5,82.6,65.7,82.2,66.9,82.2}}
D.npcSpawns[269699]={[2548]={64.6,84.3,64.8,83.7,64.1,83.3,63.5,82.9}}
D.npcSpawns[270112]={[1453]={78.6,48.1}}
D.npcSpawns[270196]={[1448]={27.7,38.2,27.8,37.6,28.3,37.5,27.2,37.5,27.5,36.8,28.4,36.7,27.0,36.4,28.9,36.2,27.8,36.1,27.3,35.6,28.2,35.5,29.1,35.3,27.8,35.1,27.2,34.9,26.7,34.9,28.9,34.6,28.0,34.4,29.2,34.2,27.1,33.9,28.8,33.8,28.8,33.0,29.2,32.6,28.4,32.5,28.9,32.2}}
D.npcSpawns[270214]={[2665]={69.1,68.7,68.2,68.6,68.7,68.3,67.6,68.1,68.0,68.0,68.5,67.8,69.1,67.4,67.8,67.3,69.5,67.2,68.2,67.1,68.6,66.9,69.0,66.6,68.3,66.2}}
D.npcSpawns[270294]={[1439]={59.2,23.2,58.7,23.2,59.5,22.9,59.1,22.8,58.6,22.5,59.5,22.3,59.0,22.3}}
D.npcSpawns[270451]={[1428]={72.2,69.7,72.7,68.8,73.1,67.8,73.9,66.1}}
D.npcSpawns[270459]={[1416]={11.8,56.6}}
D.npcSpawns[270573]={[1416]={38.6,95.1}}
D.npcSpawns[270574]={[1416]={71.6,93.6}}
D.npcSpawns[270637]={[1437]={49.4,42.1}}
D.npcSpawns[270728]={[1441]={61.9,27.0,62.5,26.7,62.1,25.8,63.8,25.2,63.2,25.0,61.6,25.0,62.4,24.6,61.2,24.5,62.0,23.9,60.8,23.9,61.7,23.3,60.0,23.3,62.4,22.7,60.7,22.6,59.1,22.2,61.3,21.9,59.7,21.8,60.9,21.6,62.2,21.5,60.2,21.4,61.0,20.7,62.6,19.8}}
D.npcSpawns[270807]={[1417]={48.2,6.0,47.3,6.0,46.5,5.5,47.0,4.9,47.8,4.6,49.3,4.1,47.0,4.0,48.7,3.9,47.7,3.6,46.0,3.4,47.3,2.7,47.9,2.5,48.5,2.4,47.9,1.3}}
D.npcSpawns[270846]={[2548]={45.6,56.3,45.3,55.7,45.7,55.6}}
D.npcSpawns[270847]={[2548]={45.6,56.3,45.3,55.7,45.7,55.6}}
D.npcSpawns[271007]={[2548]={66.8,81.1,66.2,81.1}}
D.npcSpawns[271008]={[2548]={55.5,38.3,56.0,37.7,55.4,37.6,54.7,37.3,56.2,37.2,55.3,36.7,57.1,36.6,54.7,36.6,56.3,36.5,55.7,36.1,56.6,35.8,55.3,35.5,55.7,35.1,56.3,35.1,56.9,35.0,55.3,34.6,55.7,34.3,56.6,34.1,56.1,33.7,55.6,32.9}}
D.npcSpawns[271035]={[1454]={56.8,44.0,57.9,38.2,56.7,34.9}}
D.npcSpawns[271636]={[1411]={63.9,10.1},[1430]={7.9,18.7},[1431]={36.0,80.9},[1435]={41.3,31.8}}
D.npcSpawns[271742]={[2548]={60.9,85.4,61.2,84.8,60.6,84.6}}
D.npcSpawns[271961]={[1420]={24.1,60.7,23.7,60.5,26.2,60.3,25.2,60.3,24.7,60.3,23.3,60.1,25.4,59.7,24.3,59.6,26.3,59.6,25.8,59.4,27.4,59.4,26.9,59.4,24.7,59.4,24.0,59.0,23.5,58.9,24.0,58.2}}
D.npcSpawns[271968]={[1420]={24.3,60.8,23.8,60.6,24.9,60.4,26.2,60.3,23.3,60.1,25.5,59.7,26.0,59.6,26.5,59.5,24.7,59.4,27.0,59.4,25.1,59.3,23.8,59.0,23.5,58.3,24.0,58.1}}
D.npcSpawns[271972]={[1434]={21.7,87.3},[1437]={47.8,56.3}}
D.npcSpawns[272012]={[1416]={9.3,60.2},[1454]={49.5,68.8},[2548]={65.3,80.1,85.5,72.4}}
D.npcSpawns[272112]={[1440]={74.6,49.4,80.1,47.6,73.3,47.6,78.5,46.1,79.4,45.7,78.0,43.0}}
D.npcSpawns[272282]={[1416]={98.6,63.5,97.8,62.8}}
D.npcSpawns[272307]={[1447]={42.3,42.7,39.4,34.3,36.5,29.4,36.4,28.1,36.1,27.5,35.9,26.7,36.0,25.8,35.7,25.1,35.2,24.4,34.9,23.6}}
D.npcSpawns[272374]={[1447]={79.0,89.7,61.9,88.7,78.9,88.3,60.6,88.3,64.1,84.9,65.0,84.5,63.2,83.1,74.3,82.5,63.0,82.0,62.8,81.0,72.6,80.8,72.4,79.7,62.9,79.7,63.0,78.5,72.6,78.5,74.9,78.1,73.9,78.1,72.9,77.3,63.4,77.3,75.3,77.1,56.8,74.1,59.3,73.9,58.0,73.7,56.0,72.2}}
D.npcSpawns[272420]={[2548]={63.0,19.0,63.8,18.6,61.8,18.4,62.3,18.4,63.1,18.0,63.6,17.6,61.8,17.6,61.2,17.6,62.3,17.1,61.8,16.9,62.9,16.7}}
D.npcSpawns[272610]={[1437]={53.2,80.1}}
D.npcSpawns[272633]={[1443]={84.8,37.2}}
D.npcSpawns[272641]={[2548]={55.0,72.9,55.0,72.1}}
D.npcSpawns[272957]={[1421]={99.5,1.5,98.8,0.5,98.0,0.4,99.3,0.3},[1422]={26.3,58.9,25.9,58.2}}
D.npcSpawns[272958]={[1421]={98.2,0.7,98.8,0.4,99.4,0.3},[1422]={26.3,58.8,26.9,58.7,25.0,58.4,25.9,58.3}}
D.npcSpawns[273002]={[1437]={53.0,80.8,52.9,79.7}}
D.npcSpawns[273286]={[1424]={50.3,62.2,50.4,60.8,51.6,60.2,50.7,59.8,49.1,59.1,50.1,59.1}}
D.npcSpawns[273287]={[1452]={62.3,37.1,63.0,37.0,62.3,36.6,62.0,36.5,61.5,36.1,62.5,36.0,62.0,36.0,62.7,35.5,62.2,35.2}}
D.npcSpawns[273956]={[1453]={50.4,66.1,4.0,41.4}}
D.npcSpawns[273967]={[2665]={59.5,82.8,58.1,80.1,59.0,79.5,60.3,79.4,58.3,79.3,59.4,79.2,58.7,79.0,59.2,78.4,58.6,78.1,59.6,77.8,59.6,77.5,58.4,77.3,59.6,77.0}}
D.npcSpawns[273968]={[2665]={66.4,79.8,65.9,79.4,65.5,79.1,64.7,79.0,63.0,78.9,64.0,78.7}}
D.npcSpawns[274257]={[2482]={82.0,5.4,82.1,4.4,82.3,2.8,83.6,1.7}}
D.npcSpawns[274258]={[1448]={95.6,21.2},[2482]={82.0,9.2,81.2,6.5,82.6,2.8,83.5,1.9,84.1,0.5}}
D.npcSpawns[274259]={[2482]={85.4,12.5,81.7,9.0,82.5,3.9,83.4,1.6,84.2,0.1}}
D.npcSpawns[274334]={[1434]={21.6,88.2},[1448]={20.1,75.0,7.9,29.4,1.1,18.0}}
D.npcSpawns[274405]={[2482]={69.0,50.3,70.8,50.0,70.8,48.9,71.6,48.6,70.2,48.2,69.2,48.0,72.8,47.9,70.9,47.8,69.8,47.1,68.9,46.6,69.5,45.9,69.4,44.7,68.8,44.4,69.8,43.2,70.1,41.9}}
D.npcSpawns[274677]={[1416]={18.1,66.6,18.0,65.4}}
D.npcSpawns[274776]={[1445]={65.4,47.3,66.9,47.2,66.5,46.6,66.0,45.7,66.4,45.5}}
D.npcSpawns[274795]={[1449]={43.1,15.1,44.1,13.4,43.2,13.2,43.9,12.4,44.6,12.3,44.2,11.3,45.0,10.7,44.3,10.3}}
D.npcSpawns[274838]={[1429]={24.6,75.7,23.8,75.7,23.2,74.9,24.3,74.5,23.0,73.9,23.8,73.7,24.6,73.7,21.2,73.7,22.0,72.1},[1431]={5.3,0.8}}
D.npcSpawns[274844]={[2665]={66.6,79.9,66.7,79.0,66.8,78.3,66.2,78.2,65.5,78.0,66.9,77.3,66.5,77.2}}
D.npcSpawns[274845]={[1411]={12.7,64.8,12.1,64.0,12.5,63.6,11.9,63.4,11.1,63.0,11.6,62.7,11.3,62.0}}
D.npcSpawns[274868]={[2665]={51.8,75.6,51.2,75.3,51.6,75.0,53.3,74.9,52.2,74.6,51.2,74.5,52.8,74.3,53.3,74.0,53.0,73.2}}
D.npcSpawns[274872]={[1424]={50.4,63.7,52.2,63.4,51.4,63.3,51.5,62.1,50.7,62.1,51.2,61.0,50.3,60.7,51.9,60.6}}
D.npcSpawns[274902]={[1429]={41.6,70.9,41.7,69.7,40.9,69.6,41.9,68.7,43.8,68.5,42.3,67.0,42.5,65.8,44.8,63.4,47.2,62.3},[1453]={73.4,90.7,70.0,84.1,68.7,83.5,63.8,72.7,62.0,71.2,73.0,46.9,74.3,45.2,75.8,43.5,76.8,42.2,80.0,41.1,77.9,41.0,75.2,40.8,79.0,39.5,65.6,39.2,74.2,38.7,80.1,38.1,78.6,37.9,81.4,36.8,73.0,35.3,74.7,33.5,73.3,32.9}}
D.npcSpawns[274903]={[1453]={24.5,54.6,34.8,50.9,31.8,44.9,41.6,43.7,36.3,34.8}}
D.npcSpawns[274907]={[2665]={58.9,74.6,59.7,73.5,59.6,73.0}}
D.npcSpawns[274911]={[1434]={30.5,30.2,31.0,29.9,30.3,29.4,29.9,29.3,30.8,29.3,30.5,28.9,29.4,28.8,31.4,28.7,30.9,28.7,30.3,28.4,29.8,28.4,30.7,28.3,30.5,27.7,29.6,27.5,30.8,27.5,30.2,27.0,30.6,26.6,30.1,26.3,29.6,26.0}}
D.npcSpawns[274921]={[1453]={34.2,65.4,38.8,64.5,36.5,63.7,33.3,63.6,34.8,62.9}}
D.npcSpawns[274930]={[2665]={59.2,82.3,58.7,81.7,59.5,81.6,58.3,81.3,59.3,81.2,60.1,81.1,59.7,81.0,60.8,81.0,58.0,80.6,60.3,80.5,60.9,80.2,58.2,79.9,60.4,79.8,59.1,79.7,58.8,79.2}}
D.npcSpawns[274934]={[2665]={58.4,79.0,59.1,78.7,59.7,78.5,59.4,78.0,60.0,77.8,59.2,77.5,60.4,77.5,59.6,77.4,58.8,77.0,58.5,76.6,59.8,76.6}}
D.npcSpawns[274944]={[1434]={28.0,77.2,28.4,76.9,28.0,76.3}}
D.npcSpawns[274965]={[2482]={19.4,62.6,16.9,59.7,15.9,58.9,15.5,57.4,15.1,56.0,15.3,54.9,14.3,54.9,13.5,53.9,16.3,53.9,15.4,53.7,16.0,53.6,13.2,52.8,15.3,52.6,15.0,51.6,15.4,50.6}}
D.npcSpawns[274974]={[1411]={52.4,44.6,52.2,43.2},[1454]={38.3,78.4,35.7,71.6,50.4,50.5,33.6,39.9,33.0,37.8,34.6,37.6,36.6,37.3}}
D.npcSpawns[274978]={[1411]={12.9,68.2,11.7,67.4,13.1,66.7,14.3,66.5,12.7,65.7,14.3,65.5,12.6,64.5,11.8,63.5,13.5,63.4,10.6,63.0,13.6,62.3,15.0,62.1,11.5,61.9,9.5,61.8,13.6,61.3,9.7,60.7,15.1,60.4,10.7,60.2,12.9,60.0,10.7,59.0,13.9,57.3},[1445]={17.5,10.0,16.6,9.3,19.0,8.8}}
D.npcSpawns[274990]={[1416]={11.5,63.4,9.8,62.9,10.5,62.6}}
D.npcSpawns[274992]={[1416]={14.8,64.6,10.2,63.8,9.7,62.7,10.4,62.6}}
D.npcSpawns[275023]={[1448]={19.7,20.3,18.8,19.8,18.4,19.8,19.3,19.7,19.7,19.5,19.4,18.9,17.8,18.8,19.0,18.7,18.6,18.6,20.2,18.5,18.1,18.3,14.4,18.2,19.5,18.2,17.9,17.9,17.2,17.8,16.6,17.5,14.6,17.3,16.0,16.9,15.3,16.9,14.8,16.5,14.0,16.2,13.0,15.9,15.0,15.8,15.2,14.6}}
D.npcSpawns[275033]={[1456]={43.4,55.5,40.7,53.2,38.8,50.4,47.2,49.7}}
D.npcSpawns[275035]={[1434]={27.2,77.5,27.4,77.0,28.8,75.0}}
D.npcSpawns[275042]={[1444]={73.9,45.4,74.2,44.5,75.8,44.2,74.9,43.9,75.4,43.7,74.4,43.6,76.0,43.5,74.8,43.1}}
D.npcSpawns[275047]={[1438]={57.4,63.5,56.1,62.6,56.8,61.3,58.3,58.4,56.1,58.2,57.2,57.8}}
D.npcSpawns[275048]={[1444]={32.6,44.0,31.0,43.2,30.0,42.4,32.9,42.3,33.5,42.2,30.7,41.8,32.5,41.6,29.3,39.7,32.2,39.3,31.8,39.3,32.8,38.9,32.3,38.6,33.0,38.1,33.8,37.5,35.9,35.8}}
D.npcSpawns[275055]={[1452]={60.8,39.2,60.3,39.0,61.0,38.5,60.4,37.6,60.3,37.0,60.7,36.7,62.3,36.5,60.4,36.4}}
D.npcSpawns[275062]={[1441]={45.7,50.0}}
D.npcSpawns[275067]={[1446]={52.2,28.7,52.4,28.4,52.1,27.7,50.2,27.4,52.0,27.0,51.2,27.0,51.6,26.8,51.2,26.2,66.9,23.9}}
D.npcSpawns[275073]={[1434]={31.3,32.6,31.2,30.9,31.9,30.6,31.5,30.4,30.9,30.2,31.5,29.8,30.6,29.4,32.6,29.2,31.6,28.8,31.1,28.4,30.3,28.3,30.8,28.1,30.4,27.2,31.7,27.0,31.1,26.4,30.0,26.3,30.5,25.7}}
D.npcSpawns[275074]={[1427]={84.7,47.8,84.2,45.8,84.5,42.8,82.4,41.5,84.9,41.0,85.8,40.1,85.2,38.5,87.2,37.4,85.0,35.7}}
D.npcSpawns[275077]={[1411]={32.1,81.1,32.0,80.3}}
D.npcSpawns[275078]={[1417]={44.8,48.0,45.6,47.4,46.4,46.9}}
D.npcSpawns[275079]={[1425]={79.9,83.2,79.3,80.7,77.2,79.8,78.4,78.9,77.1,77.4}}
D.npcSpawns[275080]={[2548]={59.4,49.5,58.7,49.0,59.2,48.8,59.7,48.3,59.6,47.2,60.8,46.7,57.9,46.3,59.8,46.0,61.6,46.0,59.2,45.6,58.0,45.0,59.0,44.5,58.9,42.8}}
D.npcSpawns[275087]={[1411]={50.9,13.4},[1454]={68.8,97.6}}
D.npcSpawns[275090]={[1441]={97.9,1.5,97.4,1.1,96.8,0.3},[1445]={69.3,50.0,64.7,46.7}}
D.npcSpawns[275095]={[1437]={53.2,80.1}}
D.npcSpawns[275100]={[1416]={98.5,63.4},[1424]={96.7,6.6}}
D.npcSpawns[275102]={[2652]={99.3,88.0,94.5,87.3,97.7,87.0,96.5,86.3,95.4,85.6,94.4,85.1,90.2,84.2,93.1,83.8,94.0,82.9,91.5,82.4,90.6,80.8,93.1,80.7,89.3,80.5,90.0,78.7,89.3,77.2,89.5,74.5}}
D.npcSpawns[275273]={[1445]={53.7,9.2}}
D.npcSpawns[275276]={[1411]={37.9,72.5}}
D.npcSpawns[275283]={[1416]={18.6,70.2,19.5,70.0}}
D.npcSpawns[275767]={[1445]={4.7,7.0,4.9,6.4,4.2,6.3,5.7,6.1,4.6,5.8,4.1,5.4,5.3,5.4,4.9,5.2,4.5,5.2,5.1,4.5,5.3,3.7,4.7,2.7}}
D.npcSpawns[275980]={[2548]={63.0,70.4,63.6,70.2,63.1,69.7,63.5,69.3,62.6,69.2,61.9,69.1,61.4,68.5}}
D.npcSpawns[276105]={[1445]={5.0,5.7,4.3,5.3,5.0,4.9,3.2,4.4,5.2,4.0,4.2,4.0,3.7,3.4,3.0,3.4,5.2,3.2,3.1,2.7,4.6,2.5,4.1,2.5,3.6,2.3,4.0,1.6,3.3,1.5,3.8,0.8,3.7,0.1}}
D.npcSpawns[276108]={[1412]={57.7,33.1,58.3,33.1,59.3,33.0,58.8,33.0,59.3,32.4,58.8,32.4,59.1,31.9,58.6,31.8,58.2,31.7,59.2,31.3,58.9,31.2,58.3,31.2,59.6,30.9,58.0,30.7,59.1,30.6,59.8,30.4,58.4,30.4,59.1,30.1,58.8,29.7}}
D.npcSpawns[276109]={[2652]={76.7,40.3,77.1,38.9,74.7,38.6,75.8,37.9,77.3,36.3,76.1,35.4,75.0,34.4,81.3,34.1,77.3,34.1,79.7,32.7,76.6,32.7,75.0,32.6,77.9,32.3,73.2,32.2,78.8,31.4,74.8,31.0}}
D.npcSpawns[276110]={[1420]={17.6,67.6}}
D.npcSpawns[276194]={[1411]={53.1,24.7,52.7,24.3,52.2,24.0,51.7,23.8,51.2,23.6,53.3,21.9,52.2,21.8,52.7,21.4,51.6,21.3,52.3,21.2,51.3,20.7,51.7,20.6,52.1,20.5,51.9,20.0,51.4,20.0,51.5,19.2,51.9,19.2,51.1,18.9}}
D.npcSpawns[276215]={[1416]={23.2,91.5,25.7,91.5,24.5,91.1,23.0,90.0,24.1,89.8,23.0,88.8,20.0,88.5,25.5,88.1,20.8,86.6,25.9,85.9,23.5,85.6,18.3,85.5,15.3,85.5,24.9,84.1,20.5,84.1,26.8,83.7,23.4,82.7,25.4,82.1,27.2,80.6,20.2,80.0,23.1,79.1,20.1,77.9,24.0,76.4,27.3,75.9,20.0,75.5,19.0,72.2,17.8,67.8,14.9,64.3,12.4,56.9,12.9,53.5,12.3,51.0}}
D.npcSpawns[276595]={[1452]={60.5,37.4,60.3,36.8,60.7,36.6,60.0,36.4,60.4,36.3,61.0,36.0,60.2,35.9,59.8,35.4}}
D.npcSpawns[276730]={[1457]={38.2,15.7}}
D.npcSpawns[276731]={[1457]={38.3,16.0}}
D.npcSpawns[276732]={[1457]={38.1,15.6}}
D.npcSpawns[276737]={[1426]={64.2,50.4}}
D.npcSpawns[276779]={[1426]={64.4,50.3}}
D.npcSpawns[276783]={[1426]={63.7,50.6}}
D.npcSpawns[276785]={[1429]={84.8,65.0}}
D.npcSpawns[276786]={[1429]={84.2,65.4}}
D.npcSpawns[276787]={[1429]={84.8,64.8}}
D.npcSpawns[276793]={[1422]={2.1,39.0}}
D.npcSpawns[276796]={[1422]={2.0,38.9}}
D.npcSpawns[276797]={[1422]={2.0,38.9}}
D.npcSpawns[276799]={[1437]={7.4,62.3,8.0,61.8,8.6,61.2,9.0,60.5,8.7,59.8,9.5,59.7,8.3,58.6}}
D.npcSpawns[276800]={[1411]={55.2,75.4}}
D.npcSpawns[276801]={[1411]={55.2,75.5}}
D.npcSpawns[276803]={[1411]={55.2,75.4}}
D.npcSpawns[276805]={[1454]={69.3,12.5}}
D.npcSpawns[276832]={[1454]={69.3,12.0}}
D.npcSpawns[276833]={[1454]={69.1,12.2}}
D.npcSpawns[276876]={[1412]={46.7,62.1}}
D.npcSpawns[276877]={[1412]={46.6,62.1}}
D.npcSpawns[276879]={[1412]={46.6,62.2}}
D.npcSpawns[277059]={[1443]={25.2,71.9,25.3,71.1,24.9,70.4,25.5,70.3,25.4,69.4,24.7,68.9,25.4,68.4,25.4,67.7}}
D.npcSpawns[277067]={[2665]={62.4,78.0,62.3,77.3,61.5,77.0,61.9,76.9,62.7,76.6,62.3,76.4,61.8,76.3,61.3,76.2,62.6,76.0,62.0,75.8,62.2,75.2,61.8,75.0,62.2,74.5}}
D.npcSpawns[277185]={[1420]={53.7,57.3,54.0,57.2}}
D.npcSpawns[277186]={[1420]={53.2,58.3,53.6,57.3}}
D.npcSpawns[277187]={[1436]={55.6,48.0,53.6,40.1}}
D.npcSpawns[277188]={[1436]={55.5,47.4,53.6,40.1}}
D.npcSpawns[277287]={[1437]={8.3,58.5,7.2,57.9,7.9,57.8,8.4,57.7,7.6,56.9,7.2,56.0}}
D.npcSpawns[277369]={[1452]={61.3,40.3,61.0,39.8,60.6,39.7,60.1,39.4,60.8,39.3,60.5,39.0,60.1,38.5}}
D.npcSpawns[277402]={[2665]={60.9,81.1,60.7,80.3,61.1,80.0,61.5,79.7,61.9,79.5,62.3,79.2,62.3,78.6,62.4,78.0}}
D.npcSpawns[277723]={[2665]={63.6,78.4,64.1,77.9,63.7,77.7,64.3,77.2,63.8,77.0,63.5,76.7,64.1,76.5,63.3,76.3,64.7,76.1,62.9,76.1,64.1,75.8,64.7,75.5}}
D.npcSpawns[277724]={[1417]={72.7,38.4,73.2,36.9,73.8,35.8}}
D.npcSpawns[277727]={[1422]={3.1,48.8,2.6,47.9,1.7,47.8,3.4,47.7,2.7,47.1,3.2,46.8,1.7,46.7,2.1,46.2,3.0,45.9,1.6,45.5,2.2,45.2,2.8,45.0,1.9,44.5,2.4,44.2,3.0,44.0}}
D.npcSpawns[277818]={[1416]={38.8,83.4},[1434]={26.9,73.8,37.9,56.4},[1447]={77.9,91.5},[1449]={62.0,22.7},[1453]={67.3,81.0},[2482]={10.9,99.9}}
D.npcSpawns[277864]={[1441]={77.9,77.4,79.3,76.7,80.0,76.6,79.7,75.9,80.1,75.8,79.5,75.1,79.9,74.0}}
D.npcSpawns[278116]={[2665]={64.2,74.9,61.9,74.6,62.5,74.4,62.1,73.9,62.6,73.7,63.0,73.4,61.7,73.4,63.4,73.1}}
D.npcSpawns[278137]={[2482]={66.6,77.6,67.7,76.8,66.7,76.1,66.5,75.0,58.0,75.0,63.8,74.7,65.6,74.1,68.4,73.9,64.3,73.9,66.7,73.5,59.3,73.1,65.8,72.7,70.3,71.7,67.3,71.6,65.8,71.4,64.9,70.5,69.9,70.4,67.3,70.3,63.8,69.8,66.4,69.7,64.7,68.8,62.2,68.7,65.9,68.5,61.6,67.9}}
D.npcSpawns[278146]={[1437]={53.0,79.6}}
D.npcSpawns[279414]={[2482]={68.6,51.0,71.3,50.1,68.9,49.9,70.7,49.8,69.7,49.6,71.4,49.0,70.4,48.9,69.1,48.5,72.1,48.4,68.9,47.6,70.1,47.5,68.3,46.8,69.5,46.6,69.1,44.9,68.8,44.0,69.5,43.3,70.0,42.1}}
D.objSpawns[175760]={[1417]={74.1,32.3},[1429]={64.6,69.4},[1457]={49.0,18.7,49.0,17.7,49.7,16.9,49.2,16.8,49.2,15.8}}
D.objSpawns[177274]={[1448]={20.4,18.8},[1457]={39.6,86.8,38.4,86.8,38.5,86.7,40.4,85.6,40.4,85.4,38.4,84.9,38.3,84.9,39.3,84.0}}
D.objSpawns[181597]={[1451]={49.8,71.3}}
D.objSpawns[409315]={[1411]={28.2,2.7}}
D.objSpawns[410158]={[1427]={49.4,99.1}}
D.objSpawns[410369]={[1421]={47.1,71.0}}
D.objSpawns[442685]={[1444]={79.2,49.4}}
D.objSpawns[456682]={[1446]={59.2,91.5}}
D.objSpawns[456685]={[1446]={59.3,91.6}}
D.objSpawns[457056]={[1427]={67.1,94.4}}
D.objSpawns[459259]={[1420]={53.6,57.2}}
D.objSpawns[461639]={[1423]={53.5,58.6}}
D.objSpawns[462236]={[1422]={85.2,62.2}}
D.objSpawns[506307]={[1447]={57.7,21.0}}
D.objSpawns[507731]={[1447]={61.5,25.1}}
D.objSpawns[507746]={[1447]={61.9,27.1,62.5,26.1,61.3,25.7,63.0,25.5,60.8,24.9,61.5,24.4,59.8,24.4,59.0,24.3,60.9,23.9,58.4,23.8,63.0,23.8,62.2,23.7,59.6,22.8,61.6,22.6,60.5,22.4,57.9,22.1,58.8,22.0,59.9,22.0,56.6,21.9,60.4,21.4,56.1,21.1,58.9,20.3,56.2,20.1,56.9,19.7}}
D.objSpawns[524260]={[1447]={49.2,49.6}}
D.objSpawns[524284]={[1447]={48.8,55.2}}
D.objSpawns[524298]={[1447]={50.0,63.8}}
D.objSpawns[524759]={[1447]={41.0,50.6}}
D.objSpawns[525677]={[1447]={71.2,89.5}}
D.objSpawns[554626]={[1420]={10.0,68.1,9.1,67.8,8.5,67.1,10.4,67.0,9.9,66.4,11.2,66.4,12.4,66.3,11.7,66.3,9.4,66.0,8.8,65.9,11.2,65.7,10.6,65.3,10.0,64.6,9.3,64.5,9.6,63.5}}
D.objSpawns[556367]={[1447]={49.3,64.8,47.4,64.8,46.0,63.0,44.8,61.9,48.7,59.9,46.2,59.7,47.5,58.9,44.2,58.0,47.6,56.8,44.2,56.3,46.8,53.9,48.6,53.9,44.3,52.9,47.5,52.1,45.8,50.7,47.5,50.3,46.3,49.1,44.8,48.8,47.3,47.9,44.9,47.3,45.6,45.4,47.4,44.7,49.0,44.7,46.7,42.4}}
D.objSpawns[556653]={[1416]={38.5,46.5}}
D.objSpawns[560886]={[1416]={18.2,71.5,17.1,71.4,15.0,69.5}}
D.objSpawns[562111]={[1411]={45.5,73.8,41.4,72.6,45.2,71.7,43.0,71.6,40.4,70.7,47.2,69.7,44.6,69.5,40.2,68.6,46.9,67.0,41.6,66.2,45.4,66.1,40.0,65.4,47.3,63.2,39.2,63.1,46.2,61.6,43.5,61.6,40.2,60.6,46.3,59.6,42.8,59.2,42.2,57.1,46.5,57.0,44.4,54.5,42.2,53.7,43.4,51.8},[1412]={54.8,92.0,44.5,91.0,46.7,90.8,42.7,90.8,50.4,90.7,52.1,90.2,54.5,89.6,41.4,88.3,48.1,86.5,41.6,84.8,54.9,82.8,41.4,81.6,54.9,79.8,42.1,79.2,53.9,76.7},[1420]={29.4,71.7,37.9,70.7,35.4,70.5,33.4,69.6,29.0,68.8,38.4,67.8,30.4,67.3,29.1,66.0,38.4,64.9,29.3,63.8,37.3,62.1,28.8,60.8,24.3,60.7,27.4,59.9,23.1,59.7,25.2,59.4,24.0,58.0,27.7,57.7,38.0,57.2,32.2,55.9,34.3,55.8,35.8,55.7},[1421]={42.5,1.0,44.5,0.1},[1426]={28.7,82.9,30.0,82.2,28.2,81.5,26.9,81.0,30.5,80.9,23.6,80.4,26.9,79.5,22.0,79.3,30.3,79.2,28.8,78.9,20.3,77.5,29.6,75.6,19.7,75.4,19.8,73.4,24.0,71.9,20.7,71.2,21.6,69.2,22.9,68.7,26.4,67.8,26.7,66.0,27.5,64.3,28.0,63.0,27.2,62.3,25.7,61.6},[1428]={6.0,99.6,6.3,93.7,4.3,92.0,2.6,90.4,4.6,88.8,2.6,86.1},[1429]={54.1,53.2,51.2,52.2,56.6,50.8,58.1,50.0,49.0,49.7,48.8,47.8,45.1,36.3,45.1,33.8,49.1,33.3,47.5,32.0,50.2,31.5,47.5,30.1,48.9,28.1,50.4,27.0,49.4,25.8},[1445]={0.7,37.3,0.7,31.4,3.2,31.2,0.7,29.1,4.5,27.6,1.4,26.1,6.3,25.5,3.6,25.4,1.1,23.1},[1453]={99.2,81.1,99.9,78.0,98.6,71.9},[2665]={37.7,35.3,36.7,34.3,34.9,33.3,46.6,32.1,39.4,31.6,38.3,30.4,36.4,30.4,45.9,30.3,44.6,29.1,38.4,29.0,48.9,28.8,40.8,27.6,39.6,26.7,37.2,26.6,48.8,26.1,44.1,25.7,37.8,23.9,50.1,23.7,44.7,23.7,35.5,22.7,43.9,20.7,48.7,20.4,45.4,20.4,46.5,17.6}}
D.objSpawns[562377]={[2482]={57.2,90.4,54.3,89.5,56.8,88.7,51.6,88.5,59.1,88.5,60.9,86.8,57.1,86.3,53.0,85.9,55.8,85.3,61.3,84.5,66.2,84.1,64.2,83.2,69.1,82.5,58.8,82.4,56.3,82.2,72.1,82.0,66.0,81.8,61.7,81.8,64.0,80.8,70.7,80.0,69.0,80.0,60.3,79.5,62.1,79.3,66.1,78.4}}
D.objSpawns[566779]={[2482]={47.6,90.9,66.2,85.2,32.4,85.0,51.1,82.0,75.4,81.0,84.2,75.5,33.7,73.3,52.7,72.6,68.4,66.8,39.8,65.7,26.4,65.6,16.1,61.9,53.9,57.0,41.0,54.2,21.3,51.0,72.8,50.4,49.3,46.3,31.4,45.9,61.6,43.1,82.3,41.5,64.0,29.2,53.8,29.1,43.9,29.0,83.1,26.8}}
D.objSpawns[566786]={[2482]={44.5,89.4,41.2,86.2,45.6,83.6,50.7,81.3,51.0,76.3,41.5,74.0,46.4,71.9,51.5,69.4,44.2,67.2,24.1,57.8,21.7,53.5,51.5,48.1,60.0,47.1,55.7,47.1,47.2,45.9,22.1,45.1,64.1,41.1,55.9,40.4,65.0,36.8,61.1,33.3,64.4,30.8,51.9,29.7,58.0,28.1,64.0,26.2}}
D.objSpawns[566788]={[2482]={46.7,88.5,45.8,84.8,42.2,84.5,48.3,81.7,40.3,80.2,50.1,80.0,44.9,79.6,40.7,76.1,49.7,75.4,45.7,73.6,42.2,73.0,25.0,55.2,23.6,54.7,25.7,51.6,22.7,51.6,24.7,50.1,23.0,49.0,22.5,46.9,23.5,46.7,61.4,32.9,62.0,31.4,61.3,29.8,60.7,27.4,62.1,26.8}}
D.objSpawns[571603]={[2482]={60.3,45.6,61.9,44.8,56.8,44.2,53.5,43.5,61.8,41.2,51.0,39.8,62.7,39.6,64.3,38.6,51.5,38.0,50.1,37.2,48.6,36.4,57.5,34.4,53.1,34.1,53.8,33.5,53.3,33.0,49.4,32.3,58.1,32.0,52.6,31.5,54.5,31.0,49.9,30.4,53.9,29.3}}
D.objSpawns[572022]={[2482]={55.9,43.7,55.5,41.8,57.8,41.5,58.3,40.8,60.2,40.0,53.7,38.2,57.6,37.9,58.9,37.9,49.4,35.8,53.1,34.1,61.3,32.9,49.8,32.6,49.6,31.7,58.6,30.9,51.7,30.6,58.7,28.2}}
D.objSpawns[572028]={[2482]={52.0,47.6,61.8,47.5,60.2,46.5,53.0,46.3,56.5,46.3,59.8,44.0,48.9,43.9,61.2,42.2,61.9,40.4,63.7,40.2,60.6,39.6,47.6,35.4,46.6,34.4,61.8,31.6,56.0,28.9,55.7,28.1,59.1,27.6,59.3,26.5,59.1,26.0}}
D.objSpawns[572897]={[2482]={60.2,61.4}}
D.objSpawns[572898]={[2482]={60.2,61.4}}
D.objSpawns[577731]={[2482]={59.3,40.9,49.7,37.1,53.1,33.8,49.7,31.7}}
D.objSpawns[577746]={[2482]={31.7,82.9,34.5,82.8,32.8,81.1,29.0,81.0,33.9,80.0,36.2,79.9,30.7,78.8,34.0,77.9,21.9,73.0,33.2,70.5}}
D.objSpawns[580100]={[1418]={57.2,40.1}}
D.objSpawns[581734]={[2652]={32.0,31.2,30.6,30.5,33.7,30.1,31.8,29.2,29.5,28.5,33.6,27.5,28.0,27.0,31.3,26.6,26.0,26.4,33.9,25.7,30.1,25.0,35.6,24.3,34.5,23.5,32.4,23.2,35.0,21.7,32.6,21.5,32.9,19.8,35.3,19.4,33.7,18.4,35.9,17.6,32.5,17.4,33.5,16.2,32.6,13.9,33.3,12.5}}
D.objSpawns[581737]={[2652]={31.5,31.1,33.6,30.1,29.4,29.3,31.2,28.6,30.1,27.9,33.6,27.5,28.0,27.0,31.3,26.6,26.0,26.4,30.0,25.9,33.6,25.5,30.7,24.5,35.7,24.4,32.4,23.2,33.9,22.4,32.6,21.5,35.0,20.7,32.9,20.0,33.7,18.4,35.9,17.6,32.5,17.4,34.1,16.4,32.5,13.9,33.4,12.4}}
D.objSpawns[581738]={[2652]={32.0,31.3,30.6,30.4,33.6,30.1,31.8,29.0,29.5,28.4,33.6,27.4,28.0,27.0,31.3,26.5,26.0,26.4,33.7,25.5,30.0,25.2,35.6,24.4,34.4,23.5,32.4,23.2,35.0,21.6,32.6,21.4,33.7,20.5,35.1,19.6,33.8,18.5,35.9,17.7,32.5,17.3,34.1,16.4,32.5,13.9,33.3,12.5}}
D.objSpawns[581739]={[2652]={32.0,31.2,30.6,30.5,33.6,30.1,31.8,29.0,29.5,28.4,33.6,27.3,28.1,27.0,31.3,26.6,26.0,26.4,33.6,25.5,30.1,25.0,35.6,24.3,34.5,23.3,32.4,23.2,35.0,21.7,32.6,21.5,33.6,20.5,35.0,19.8,33.7,18.5,36.0,18.4,32.5,17.3,34.2,15.9,32.6,14.0,33.3,12.6}}
D.objSpawns[582187]={[2652]={50.9,48.8,50.2,48.1,48.1,39.4,48.8,39.3,48.4,38.9,45.4,38.5,45.7,37.9,45.1,37.7,53.0,37.4,50.5,32.5,42.2,28.9,44.6,28.7,43.9,28.6,41.7,28.5,46.7,27.8,50.5,27.5,51.8,25.1,52.2,24.5,48.1,22.6}}
D.objSpawns[584729]={[2652]={46.0,78.1}}
D.objSpawns[587276]={[2652]={31.3,24.3}}
D.objSpawns[587299]={[1443]={38.9,95.3}}
D.objSpawns[602101]={[2652]={34.0,79.0,34.9,77.9,33.3,77.7,33.2,77.0,32.4,76.6,33.9,76.4,33.0,76.1,32.1,76.0,29.9,74.5,29.5,74.1,30.1,73.5,30.3,73.0,29.3,72.5,29.3,71.9,29.9,71.6,29.2,71.3,30.2,70.7,28.7,70.4,30.6,70.3,29.4,69.9,28.9,69.7,29.1,69.2,29.9,69.1}}
D.objSpawns[602735]={[1411]={12.4,98.5,26.5,81.5,7.0,75.1,20.2,71.1,10.8,33.5,4.8,5.0},[1416]={41.2,99.6,41.7,86.5,19.9,86.1,52.5,73.9,58.8,71.2,41.0,63.5,8.9,59.7,12.7,52.4,59.7,41.4},[1417]={91.9,6.9,70.8,4.4},[1418]={44.2,81.1,26.9,68.4,67.8,44.4,56.8,24.1,53.8,21.4,35.4,20.2,39.2,19.2,53.9,16.5,35.7,13.8},[1420]={54.4,62.6},[1421]={49.3,74.4,52.6,70.4,45.0,67.9},[1422]={13.1,50.2},[1424]={89.7,92.3,72.9,63.8,64.4,61.1,48.2,59.5,50.1,58.3,98.1,56.3,51.9,53.1,85.3,52.5,44.4,50.3,87.2,49.8,88.5,47.8,63.4,46.3,5.8,44.7,45.1,41.1,7.4,40.0,8.1,24.6},[1425]={23.3,57.6,43.9,57.1,18.0,51.0,14.5,50.8,15.6,49.6,19.0,49.3,26.9,48.3,25.5,47.4,31.2,45.7,57.8,42.9},[1426]={67.7,59.5,76.8,51.8,63.8,50.7,56.6,45.5,45.9,44.2,54.4,39.2,38.4,38.8},[1427]={87.5,54.4},[1429]={2.6,99.5,17.5,95.0,8.9,85.1,3.6,83.2,64.9,67.4,37.2,56.1},[1430]={17.9,29.3,11.6,24.1},[1431]={34.0,70.8,18.6,57.1,25.8,34.6,4.3,25.8,10.9,25.3,57.5,10.2,54.9,8.6},[1432]={66.9,65.1,80.2,64.4,28.3,42.0,59.0,36.5,49.3,25.1,30.2,21.9},[1434]={44.1,23.9,38.0,18.1,32.8,16.0,41.5,15.9,13.4,15.1,44.1,10.5},[1436]={69.4,93.5,77.8,92.9,35.0,73.3,51.1,67.4,62.2,59.6,46.3,59.0,42.3,25.1},[1437]={61.8,68.3,53.8,64.4,56.2,63.9,47.6,48.6,49.5,41.4,40.2,38.4,14.7,37.2,69.0,36.4,55.0,29.7,46.3,25.2},[1439]={57.0,26.1,44.5,21.6,53.4,20.5,60.2,19.3},[1440]={75.4,65.7,20.3,42.7},[1441]={77.0,77.5,13.8,26.7,22.9,24.4,33.3,18.0},[1442]={73.7,86.5,58.7,65.9,34.9,60.3,69.7,52.0,48.5,46.8,70.9,25.3,36.4,12.5,74.2,10.5,57.8,8.5,75.3,4.3,63.3,4.1},[1443]={52.8,75.7,48.2,75.6,50.4,75.0,40.1,65.6,39.7,61.4,54.5,60.9,68.5,60.8,53.0,58.2,56.5,57.1,58.4,55.2,59.5,51.4,64.3,48.3,67.1,41.4,45.6,32.4,71.5,31.3,56.6,30.7,56.6,28.5,69.9,21.6,66.0,10.8,64.8,10.3,54.1,3.3},[1445]={33.0,48.0,60.0,37.7,45.8,24.4},[1446]={46.7,65.9,60.3,64.7,60.5,50.9,53.6,47.6,58.4,25.5,60.5,25.0,46.6,24.6},[1447]={3.5,76.3},[1448]={12.6,95.2,28.1,93.8,12.1,89.1,6.4,78.5,18.5,66.8,26.4,36.4,28.9,26.0,30.0,12.3,25.6,2.9},[1449]={96.6,97.4,93.6,50.7,99.0,42.7,92.5,33.8},[1450]={56.2,32.4,56.3,32.4},[1455]={11.9,91.6,25.5,8.7},[1457]={39.1,75.2,59.5,55.9,38.4,53.7,40.4,43.0,31.7,18.5,39.7,12.0,34.9,7.5},[1458]={36.1,63.2},[2548]={56.9,76.3,38.1,41.6},[2652]={20.3,21.1},[2665]={46.6,82.3,45.7,80.8,66.6,79.9,66.2,76.6,63.9,74.2,62.2,72.7,53.8,66.3,52.5,66.1,69.1,62.0,48.3,58.5,33.8,55.5,55.1,50.6,38.8,47.5,64.0,46.2,45.6,45.5,41.7,44.7,43.1,43.5,35.5,33.8,58.8,33.6,50.5,33.5,42.4,25.1,43.7,24.2,41.8,23.5,46.4,18.0}}
D.objSpawns[607122]={[2652]={41.5,1.0}}
D.objSpawns[607123]={[1443]={36.2,85.6}}
D.objSpawns[611086]={[1436]={43.4,67.9}}
D.objSpawns[612082]={[1411]={45.7,15.1},[1416]={79.3,28.5,80.4,27.6},[1422]={4.2,51.3,4.1,50.2},[1425]={23.7,21.1,26.6,9.3},[1427]={82.9,38.9,36.8,38.4},[1429]={34.7,54.1},[1435]={45.8,53.9},[1437]={5.1,63.5},[1438]={58.4,93.9,57.7,93.2,56.2,91.8,56.1,90.6},[1443]={30.1,62.8},[1444]={75.2,43.6},[1447]={39.6,33.9},[1449]={45.3,6.1},[1452]={61.0,38.0},[1453]={76.1,94.8},[1454]={49.4,98.8,50.1,95.7},[1455]={12.6,88.5},[2482]={73.2,80.1,29.6,3.3}}
D.objSpawns[612092]={[1416]={76.7,19.3},[1434]={27.4,76.8,26.2,73.3},[1442]={63.5,45.0},[1446]={73.7,49.6,74.1,49.2,68.0,34.3,67.9,22.9},[1447]={62.4,64.5,50.3,63.7,52.1,49.3,53.6,42.5},[2482]={69.2,48.7,35.6,45.2,76.5,36.2,76.4,35.8}}
D.objSpawns[612110]={[1412]={36.7,96.3},[1422]={4.2,50.0},[1427]={36.9,70.9,83.4,38.8},[1454]={47.9,99.9}}
D.objSpawns[613223]={[2652]={42.1,78.8}}
D.objSpawns[613761]={[2652]={37.0,90.4,48.5,89.0,42.7,87.9,31.5,86.2,29.5,82.6,32.3,81.4,65.7,80.5,72.6,75.9,28.6,68.1,72.3,67.7,62.4,67.4,60.5,63.1,31.2,62.6,69.3,61.7,63.5,60.4,32.7,58.9,30.0,54.0,65.9,52.5,52.0,50.2,63.2,49.7,34.0,48.0,40.1,45.7,44.4,45.1,50.8,34.9}}
D.objSpawns[613764]={[2652]={40.2,86.5,45.2,84.6,54.3,84.3,50.4,84.3,51.8,82.2,53.8,78.8,54.9,77.7,54.0,76.8,41.7,75.3,53.7,75.1,54.9,74.2,40.0,73.8,55.3,72.9,42.0,72.3,52.8,71.0,54.2,68.5,42.9,67.6,40.2,67.4,50.8,67.0,49.8,65.3,44.5,65.3,52.9,65.0,48.1,64.2,45.9,63.9}}
D.objSpawns[613836]={[2652]={73.1,5.5}}
D.objSpawns[616031]={[2652]={63.7,81.8,41.7,80.9,69.7,79.8,48.2,79.8,32.7,75.6,53.2,75.1,58.8,74.0,65.3,73.1,70.0,68.7,46.6,68.1,43.8,61.4,38.2,55.8,60.0,53.1,41.7,51.0,52.4,47.5,33.6,46.2,49.3,42.4,61.1,39.4,70.0,38.0,43.5,33.8,72.7,25.9,65.4,23.6,50.0,22.3,57.8,14.7}}
D.objSpawns[616740]={[2548]={48.3,83.5,46.6,83.4,46.2,82.8,43.1,82.5,46.3,82.2,45.4,81.9,46.8,80.7,45.0,80.5,44.6,79.7,46.1,79.7,45.9,79.2}}
D.objSpawns[617262]={[2482]={31.9,83.2,29.1,81.2,36.6,80.0,34.1,79.9,25.5,79.3,30.8,79.0,33.4,76.6,29.0,74.3,37.1,74.1,22.0,73.1,33.2,70.4,20.0,69.8,24.5,69.4,18.4,67.9,33.6,67.3,36.4,66.8,18.1,65.4,23.1,63.4,15.9,60.7,13.4,57.2,14.1,53.5,16.0,51.8,16.9,48.1,14.5,46.1}}
D.objSpawns[617265]={[2482]={35.8,83.7,30.0,81.4,23.5,78.9,29.4,77.9,34.0,77.7,26.3,76.8,28.8,74.3,37.2,73.6,33.6,73.2,24.7,73.0,20.3,71.1,24.3,69.3,38.9,68.9,32.3,68.4,36.3,66.8,40.0,65.7,19.4,64.5,24.1,64.5,15.2,58.6,13.0,54.8,11.2,51.3,12.1,47.9,16.5,47.7,16.3,44.1}}
D.objSpawns[617435]={[2482]={74.3,45.3,72.6,44.6,74.5,44.2,72.3,43.9,73.8,43.6,72.1,42.3,75.7,42.1,77.2,41.3,72.7,41.0,75.7,40.8,78.0,40.7,73.6,40.5,76.3,39.8,74.6,39.8,76.3,39.1,71.8,38.6,75.4,38.1,72.9,37.2,72.0,37.2,77.3,36.9,76.1,36.9,79.5,36.4,74.8,36.2,73.7,35.2}}
D.objSpawns[618329]={[2665]={55.2,69.7,42.4,25.5}}
D.objSpawns[618822]={[2665]={59.9,82.2,48.9,72.7,47.6,71.9,50.5,44.4,66.2,43.2}}
D.objSpawns[619450]={[2665]={59.8,40.6,58.7,40.2,60.1,40.1,59.5,39.6,62.7,39.4,59.9,39.3,64.2,39.2,61.8,38.9,60.9,38.8,59.1,38.5,60.3,37.5,60.9,37.4,62.1,36.4,61.2,35.3}}
D.objSpawns[620422]={[2548]={53.9,81.7,49.9,81.3,50.0,76.9,51.8,74.3,52.7,72.0,54.0,69.7,45.6,69.5,48.1,68.1,42.4,67.0,52.1,66.3,43.5,61.5,43.7,57.7,51.6,52.8,54.0,51.5,40.2,49.6,55.0,48.7,55.4,45.2,56.6,43.1,59.2,41.7,61.8,40.6,62.9,37.6,60.4,37.0,64.8,35.9,57.6,34.7}}
D.objSpawns[620424]={[2548]={78.9,38.1,80.0,37.4,79.2,37.3,78.6,37.1,78.8,36.3,78.8,31.0}}
D.objSpawns[620625]={[1428]={99.7,50.2},[2548]={29.0,45.4,29.0,42.0,27.6,38.7}}
D.objSpawns[622001]={[2548]={53.7,44.8}}
D.objSpawns[623246]={[2548]={45.6,55.9,46.5,52.8,46.3,52.2,45.1,51.8,47.3,51.3,44.2,50.4,45.1,50.3,45.8,50.1,49.4,49.8,45.1,49.5,50.9,49.3,48.4,48.8,47.9,48.1,46.2,48.0,43.3,47.7,48.8,47.3,43.9,47.2,48.2,46.6,47.9,46.0,45.3,46.0,47.6,45.1}}
D.objSpawns[623295]={[2665]={59.1,34.8,56.8,34.0,59.3,33.9,57.0,33.4,58.3,32.7,59.1,32.2,57.6,32.0,59.0,31.7,58.3,31.6,58.8,31.1,57.6,31.0,58.2,30.6,56.9,29.3,57.9,26.9}}
D.objSpawns[624202]={[2548]={49.3,78.6}}
D.objSpawns[624265]={[1428]={91.2,78.9,90.0,78.4,92.2,76.9},[1433]={54.9,15.0,48.1,15.0,49.8,13.2,51.2,12.4,54.3,12.2,55.9,11.9,49.3,11.9,51.0,9.8,55.4,9.4,54.6,1.8,56.2,0.3,54.6,0.1}}
D.objSpawns[625779]={[2548]={54.5,78.1}}
D.objSpawns[626594]={[2548]={45.5,82.2,46.7,81.9,45.1,81.8,45.7,81.6,46.6,81.2,45.3,81.1,45.9,80.6,46.6,80.3,45.2,80.1,46.1,79.8,45.5,79.7,44.7,79.6,46.2,79.2,45.6,79.0,44.5,78.8}}
D.objSpawns[626685]={[2482]={59.2,82.6,67.4,82.3,71.6,81.6,73.7,79.4,64.6,79.2,74.5,78.5,58.2,78.4,67.6,77.8,74.5,76.4,73.5,75.5,57.0,74.9,71.6,73.8,59.8,73.3,70.8,73.1,72.5,72.7,69.9,72.2,71.2,71.1,67.1,71.0,64.0,70.3,59.3,70.0,69.3,69.3,66.0,68.5,64.6,68.1}}
D.objSpawns[626752]={[2665]={55.2,77.6,43.8,75.5,43.5,74.9,51.8,72.8,41.9,66.9,66.0,65.3,45.0,64.5,49.6,64.5,56.0,58.7,49.9,57.2,42.8,57.1,49.5,56.2,35.1,54.1,37.4,53.7,49.0,53.5,50.5,44.2,50.2,36.0,50.0,35.1,50.7,34.5,50.4,33.1}}
D.objSpawns[628863]={[1427]={43.8,43.0}}
D.objSpawns[629451]={[2548]={79.6,37.4,78.3,37.4,79.5,36.5,78.5,36.0,78.3,34.8,77.6,33.7,80.1,33.0,78.9,31.8,77.7,31.8,79.5,30.8}}
D.objSpawns[629472]={[2548]={90.5,29.3}}
D.objSpawns[629484]={[2548]={53.9,77.0,54.7,76.6,55.9,76.5,54.9,75.5,53.7,75.4,55.0,74.5}}
D.objSpawns[629596]={[1426]={24.6,44.2,25.7,44.0,26.2,43.9,26.2,43.2,27.6,42.9,25.3,42.7,26.8,42.1,26.1,42.0,27.1,41.2,26.3,41.2,25.4,40.5,26.3,40.5,27.6,40.1,25.6,39.7,24.9,39.6,27.5,37.4,27.8,36.8,26.7,36.1}}
D.objSpawns[630588]={[2548]={75.5,27.2,74.7,27.1,73.8,26.7,75.6,26.1,74.8,25.7,74.1,25.4,75.2,25.0,73.3,24.7,74.1,24.6}}
D.objSpawns[630861]={[1458]={66.6,45.3,65.4,45.1,65.2,44.1,66.8,43.7,65.7,43.0}}
D.objSpawns[630863]={[1411]={33.4,77.4},[1434]={26.6,76.5},[1446]={52.3,28.8},[1452]={61.2,37.1},[2548]={76.8,54.3}}
D.objSpawns[631229]={[2482]={15.0,53.8}}
D.objSpawns[631234]={[2482]={15.8,50.6}}
D.objSpawns[637622]={[2482]={44.4,85.5,44.9,84.9,43.4,84.1,43.9,83.2,48.0,82.6,44.0,81.9,44.7,81.9,42.6,81.1,40.8,80.5,41.7,80.4,48.4,79.5,47.5,77.1,48.0,76.9,43.8,76.0,44.5,75.5,47.7,75.4,43.1,74.9,46.3,74.1,47.2,74.0,42.5,72.7}}
D.objSpawns[638767]={[2482]={49.1,41.5,55.1,41.2,57.3,40.5,50.1,40.1,49.2,39.9,51.6,39.6,49.4,38.7,49.2,35.4,57.9,34.5,48.3,33.4,54.0,33.4,48.2,31.3,51.2,30.3}}
D.objSpawns[640104]={[1411]={0.4,34.9,0.2,32.4,0.2,30.8,3.3,30.6,2.1,30.5,5.7,30.4,9.5,29.9,4.6,29.7,3.3,29.2,5.2,26.8},[1412]={68.2,1.9},[1413]={44.7,16.8,43.1,16.4,42.6,15.7,42.9,15.0,43.6,14.4,42.7,13.9,43.9,13.9,42.1,13.8,44.7,13.4,44.2,13.0}}
D.objSpawns[642129]={[2482]={73.6,80.5,72.6,78.3,78.0,75.8,76.2,74.7,79.7,72.9,77.3,72.4,78.0,71.7,66.4,71.3,78.9,71.3,77.9,69.6}}
D.objSpawns[642130]={[2482]={84.9,74.0,79.8,72.8,85.8,72.6,82.3,72.4,86.1,71.3,80.4,71.1,82.1,70.1,80.8,68.5,82.0,68.2}}
D.objSpawns[642131]={[2482]={72.2,80.8,77.2,77.0,72.8,75.9,76.9,75.6,77.0,74.0,78.7,71.6,79.0,70.1,78.5,69.6,77.6,69.5,79.0,68.7}}
D.objSpawns[642451]={[1444]={79.2,49.4}}
D.objSpawns[642497]={[1416]={89.7,19.0}}
D.objSpawns[644437]={[1458]={68.7,54.3,69.8,51.6,71.2,47.5}}
D.objSpawns[644439]={[1458]={63.0,39.4,62.2,36.5,63.3,34.4}}
D.objSpawns[644488]={[1458]={64.9,49.0,63.1,48.7,68.6,48.3,63.0,39.5,67.9,38.5}}
D.objSpawns[644820]={[2482]={67.2,85.0,71.6,83.5,69.3,82.6,72.2,81.1,64.3,80.5,69.0,79.8,60.5,79.5,71.3,79.0,74.1,78.9,76.5,78.1,75.4,75.7,79.9,75.4,58.8,75.3,71.8,74.5,84.9,74.1,76.8,73.7,82.7,72.7,77.4,71.6,79.8,71.3,66.8,71.0,82.3,70.0,85.1,69.7,78.0,69.3,82.1,66.9}}
D.objSpawns[645233]={[2548]={61.9,86.2,61.1,86.1,63.0,83.8,65.3,83.5,61.1,83.2,64.7,83.2,61.4,82.8,65.6,81.5,62.2,81.2}}
D.objSpawns[645449]={[2548]={51.1,57.2}}
D.objSpawns[645516]={[1433]={93.4,1.2,96.0,0.8},[2548]={41.3,64.9,38.3,63.5,37.3,63.3,39.8,62.8,38.7,62.5,39.6,62.2,41.5,62.2,37.5,61.3,41.5,61.1,40.3,60.6,37.7,60.0,38.8,59.9,40.0,59.1,37.8,58.4,40.4,57.8}}
D.objSpawns[648590]={[1433]={77.0,18.2}}
D.objSpawns[648994]={[2548]={62.8,78.6,56.7,77.9,52.6,77.1,57.6,73.1,64.8,69.6,57.9,67.0,62.2,64.6,66.4,62.3,59.6,60.9,56.2,59.9,67.5,58.6,63.1,58.4,70.5,57.9,55.4,56.8,69.5,54.0,65.4,53.7,57.0,53.4,62.6,52.8,75.2,52.3,70.3,50.5,67.0,50.1,67.9,47.3,62.6,44.9,65.5,44.4}}
D.objSpawns[649232]={[2548]={61.0,61.1,60.2,60.9,61.8,60.8,60.7,59.5,59.5,59.2,62.3,59.0,63.4,58.9,60.2,58.6,60.9,57.7,63.2,57.5,62.4,57.1,64.2,56.6,62.3,55.2,63.6,54.9}}
D.objSpawns[649374]={[2652]={63.7,79.0,63.2,78.5,65.9,78.0,64.2,77.6,63.2,76.7,63.4,74.6,64.4,74.5,73.4,73.7,69.4,73.2,70.8,72.5,68.2,71.6,64.0,70.4,63.7,69.8,65.0,69.1,67.6,66.8,65.4,64.4,67.9,63.2,66.7,61.6,66.6,61.1,67.2,60.6,67.0,59.9,65.9,58.8}}
D.objSpawns[650219]={[2482]={47.7,59.5}}
D.objSpawns[650227]={[2482]={49.4,34.5}}
D.objSpawns[650577]={[1455]={21.2,52.9,21.2,51.9,21.0,48.3}}
D.objSpawns[650593]={[1455]={26.2,72.2,33.2,68.3,31.4,67.2,33.9,67.1,33.4,65.7,32.9,64.7,33.4,63.7,28.9,63.5,34.1,62.3}}
D.objSpawns[650666]={[1455]={72.1,49.1,71.3,44.1}}
D.objSpawns[650902]={[2482]={52.9,60.5,52.4,59.8,50.1,59.7,45.1,59.5,47.7,59.4,48.6,57.0,44.8,55.2}}
D.objSpawns[651048]={[2482]={45.4,89.7,48.3,89.1,50.6,88.3,48.1,88.0,42.8,87.8,50.7,86.8,41.5,86.7,51.9,84.6,40.2,84.5,51.0,83.9,40.0,83.2,50.0,81.6}}
D.objSpawns[652442]={[2482]={48.1,82.6}}
D.objSpawns[653120]={[2482]={24.8,77.7}}
D.objSpawns[654150]={[2482]={35.7,45.2}}
D.objSpawns[654507]={[1441]={33.8,39.9}}
D.objSpawns[654508]={[1441]={39.3,41.5}}
D.objSpawns[654509]={[2482]={13.5,44.3}}
D.objSpawns[654618]={[2548]={60.2,40.7,60.6,40.3,60.7,39.7,59.7,38.9,59.6,37.9,57.3,37.0,57.3,36.4,61.1,35.9,60.4,34.9,61.8,34.8,62.4,34.8,60.6,33.3,60.3,32.1}}
D.objSpawns[654624]={[2482]={34.8,50.1,33.6,50.0,38.7,48.3,37.3,46.0,31.4,45.2,34.2,44.2,27.4,43.8,29.5,43.8,29.8,42.7,32.6,41.0}}
D.objSpawns[656100]={[1416]={38.5,57.9}}
D.objSpawns[656101]={[1416]={41.4,40.2}}
D.objSpawns[656160]={[1411]={41.5,73.0,44.6,72.7,44.2,70.3,48.0,69.6,45.4,69.1,40.0,68.2,44.7,67.1,46.9,66.3,44.0,65.2,45.7,64.5,41.9,63.2,46.1,62.9,43.6,62.9,40.6,62.3,39.0,62.0,44.8,61.7,40.6,60.4,47.0,60.3,46.4,58.8,41.5,58.7,44.6,58.2,42.6,57.7,47.1,57.5,42.8,56.2},[1412]={54.8,92.3,42.5,91.3,51.6,90.2,48.3,89.9,45.4,89.9,42.9,88.7,55.2,87.5,48.2,87.3,45.5,86.6,42.7,85.3,49.7,84.1,46.8,84.0,44.0,81.9,52.5,81.8,47.7,81.0,52.2,78.3,48.5,78.2,41.8,78.1,55.8,78.0,49.7,74.3,45.5,74.3},[1420]={29.8,72.0,33.0,71.7,37.5,71.2,38.2,69.5,34.8,69.2,28.9,69.2,32.5,69.0,30.8,68.3,38.9,66.7,35.9,66.6,34.0,66.1,33.1,64.1,29.2,62.9,35.9,62.7,33.7,61.7,30.9,61.6,38.0,61.5,35.2,59.4,32.2,59.2,29.4,59.0,37.3,58.6,35.0,56.1,33.1,56.1,37.1,56.0},[1426]={25.3,80.5,24.1,78.1,26.9,78.0,20.9,77.6,28.4,77.6,23.0,77.1,29.8,76.9,25.5,76.7,30.8,75.7,23.6,75.7,20.1,74.8,29.8,73.2,26.7,73.2,32.2,73.1,20.6,72.8,22.2,72.7,27.8,72.3,31.1,72.1,34.1,71.9,29.3,71.9,24.5,70.8,28.0,70.6,23.4,69.5,31.5,69.5},[1428]={6.9,99.5,2.5,96.8,5.0,95.4,4.5,92.8,1.4,91.8,3.5,90.5,1.0,87.7},[1429]={53.2,52.2,56.8,50.3,52.0,49.5,49.0,48.4,55.8,47.7,46.2,46.7,52.3,46.4,48.9,44.6,46.9,42.8,51.2,41.7,45.4,38.8,51.0,38.6,49.9,36.8,46.7,33.0,50.4,31.1,45.3,31.0},[1438]={61.2,47.3,55.6,47.2,58.4,46.4,54.7,45.2,63.2,44.2,57.5,43.7,61.1,43.6,54.7,43.1,65.1,42.8,58.8,41.6,60.8,41.3,55.2,40.4,62.3,39.9,53.3,38.7,61.4,38.2,58.1,36.7,63.0,36.6,60.4,36.3,55.5,36.3,59.1,34.1,57.1,33.4,61.0,33.4,54.5,33.0,60.8,30.3},[1445]={2.0,31.8,5.3,28.2,5.2,24.4},[1453]={99.0,65.8}}
D.objSpawns[656161]={[1411]={41.5,73.0,44.7,72.7,44.2,70.3,48.0,69.6,45.4,69.1,40.0,68.2,44.7,67.1,46.9,66.3,44.0,65.2,45.7,64.5,41.9,63.2,46.1,62.9,43.5,62.9,40.6,62.3,39.0,62.0,44.9,61.7,40.6,60.4,47.0,60.3,46.4,58.8,41.4,58.7,44.6,58.2,42.6,57.7,47.1,57.5,42.9,56.2},[1412]={54.8,92.3,42.5,91.3,51.6,90.2,48.3,89.9,45.4,89.9,42.9,88.7,55.2,87.5,48.2,87.3,45.5,86.6,42.7,85.3,49.7,84.1,46.8,84.0,44.0,81.9,52.5,81.8,47.7,81.0,52.2,78.3,48.5,78.2,41.8,78.2,55.8,77.9,49.7,74.4,45.4,74.3},[1420]={29.8,72.0,33.0,71.7,37.5,71.2,38.2,69.5,34.8,69.2,28.9,69.1,32.5,69.0,30.8,68.3,38.9,66.7,35.9,66.6,34.0,66.1,33.1,64.2,29.2,62.9,35.9,62.7,33.7,61.7,31.0,61.6,38.0,61.5,35.3,59.4,32.2,59.2,29.4,59.0,37.3,58.6,35.0,56.1,33.1,56.1,37.1,56.0},[1426]={25.3,80.5,24.1,78.1,26.9,78.0,20.9,77.6,28.4,77.6,23.0,77.1,29.7,76.9,25.5,76.7,23.6,75.7,30.7,75.7,20.1,74.8,29.8,73.2,26.7,73.2,32.2,73.1,20.6,72.8,22.2,72.7,27.8,72.3,31.1,72.1,34.1,71.9,29.3,71.9,24.5,70.8,28.0,70.6,23.4,69.5,31.5,69.5},[1428]={6.9,99.5,2.5,96.8,5.0,95.4,4.5,92.8,1.4,91.8,3.5,90.5,1.0,87.7},[1429]={53.2,52.2,56.9,50.3,52.0,49.5,49.0,48.4,55.8,47.7,46.2,46.7,52.3,46.4,48.9,44.6,46.9,42.8,51.2,41.7,45.4,38.8,51.0,38.6,49.9,36.8,46.7,33.0,50.4,31.1,45.3,31.0},[1438]={61.2,47.3,55.6,47.2,58.4,46.5,63.2,44.2,57.5,43.7,61.1,43.6,54.4,43.5,65.1,42.8,57.4,40.5,55.2,40.4,60.0,40.2,62.3,39.9,53.3,38.7,58.0,38.4,61.4,38.2,63.0,36.6,60.4,36.3,55.5,36.3,58.0,35.9,59.1,34.1,61.0,33.4,57.1,33.4,54.5,33.0,60.8,30.3},[1445]={2.0,31.8,5.3,28.2,5.2,24.4},[1453]={99.0,65.8}}
D.objSpawns[656177]={[1411]={43.6,50.6,44.9,50.5,44.4,50.4,43.9,50.0,47.5,50.0,44.7,50.0,47.1,49.9,47.7,49.5,44.7,49.5,49.0,49.1,46.7,49.0,47.8,48.8,49.4,48.5,47.7,48.2,49.4,47.9}}
D.objSpawns[656332]={[1438]={56.7,31.8,56.4,30.5,57.3,29.9,56.3,29.6,57.7,29.3,56.7,29.3,57.2,28.9,55.9,28.8,58.2,28.5,57.9,27.8,56.9,27.8,55.5,27.8,57.5,27.3,55.7,27.2,58.2,27.1,58.0,26.7,56.6,26.5,55.9,26.3,57.4,26.2,57.8,25.8,57.1,25.7,56.6,25.3,55.7,25.3,56.3,24.6}}
D.objSpawns[656366]={[1422]={11.9,53.0,9.1,51.9,11.1,51.5,9.4,51.3,10.6,51.0,9.1,50.4,10.1,49.9,11.3,49.8,9.8,49.3},[1458]={94.8,8.3,96.6,3.0,93.0,2.8,99.5,0.5}}
D.objSpawns[656398]={[1424]={77.9,73.2}}
D.objSpawns[656405]={[1424]={93.6,98.2}}
D.objSpawns[656518]={[2482]={25.6,57.2,23.4,57.1,22.5,56.9,24.4,56.6,27.3,56.1,26.2,56.1,23.1,54.7,23.6,54.0,25.8,53.4,24.3,52.3,23.6,52.3,26.4,52.2,25.0,52.0,25.7,51.1,23.3,50.9,24.6,50.9,22.6,50.3,24.9,50.0,23.9,49.8,23.3,49.0,24.7,48.8,22.7,48.4,23.7,47.5,22.8,46.5}}
D.objSpawns[656604]={[2482]={56.8,44.1,56.1,43.5,58.1,42.5,58.0,41.1,59.5,39.0,58.8,38.1,51.5,38.0,51.2,37.3,50.0,37.3,49.5,37.0,50.5,36.7,49.2,35.8,58.7,34.9,56.7,34.7,53.8,33.9,53.1,33.9,53.2,33.2,49.5,31.7,54.5,31.2}}
D.objSpawns[656809]={[2482]={34.1,48.7,34.4,48.2,33.9,48.2,31.7,44.8,31.4,44.3}}
D.objSpawns[656812]={[2482]={33.7,48.8,33.8,48.3,31.4,44.7,31.4,44.1,35.8,42.6,33.3,42.3,36.1,42.0,33.6,41.2}}
D.objSpawns[656815]={[2482]={33.3,41.0}}
D.objSpawns[657384]={[1421]={53.1,70.0},[1440]={16.9,36.1}}
D.objSpawns[657393]={[1416]={39.2,68.9,40.4,63.6,44.1,63.1,45.7,59.7,36.6,56.6,32.9,52.1,35.2,51.4,52.0,40.0,49.0,39.9,46.2,36.7,45.1,33.1}}
D.objSpawns[657395]={[1418]={43.6,84.6,45.8,73.8,27.1,71.9,37.9,69.9,59.2,69.6,26.9,57.8,83.0,57.7,20.3,49.9,60.3,49.7,33.6,47.8,63.2,36.0},[1427]={24.8,71.1,29.3,68.2,61.8,66.2,32.9,65.8,63.6,62.8,49.7,62.1,29.1,61.1,95.6,56.9,48.1,56.2,36.8,50.2,64.9,47.5,47.4,43.5,32.1,42.6,32.1,42.2,68.0,40.5,44.2,38.7,56.4,33.0},[1446]={56.9,90.0,33.8,66.8,36.7,60.2,55.9,58.7,63.8,58.3,49.3,56.3,70.0,53.4,59.8,50.9,49.6,50.0,72.0,45.1,59.9,43.6,47.7,42.3,66.6,40.9,54.6,40.7,44.1,36.5,63.2,35.0,56.5,32.7,65.6,29.2,46.9,27.0,61.7,24.1},[1449]={82.4,99.8,96.8,84.9,97.5,54.5,92.3,42.5}}
D.objSpawns[657398]={[1416]={81.7,12.3,73.6,6.6},[1422]={46.8,59.2}}
D.objSpawns[657399]={[1412]={37.4,97.5,4.7,91.4},[1417]={66.2,4.8,73.8,3.8,96.7,2.4,60.1,1.3},[1425]={68.4,61.8,71.2,60.2,36.8,58.7,66.1,57.9,45.6,57.5,21.8,56.0,61.0,54.9,37.7,54.5,18.4,54.4,44.3,54.1,28.4,54.0,54.0,51.9,37.6,51.3,75.7,51.1,72.8,50.1,61.8,48.7,69.9,48.2,34.4,46.8,62.4,45.0,53.9,41.1},[1444]={55.7,74.0,55.4,70.3,57.0,65.0,71.8,63.1,56.0,62.6,73.8,60.6,72.0,60.3,60.6,60.2,69.0,60.1,72.3,55.8,58.4,55.6,58.4,51.9,60.4,50.8,55.4,49.6,56.7,47.0,71.5,43.4,70.4,38.3,72.7,38.1,82.1,35.6,40.7,19.1}}
D.objSpawns[657400]={[1435]={72.7,67.4,57.0,57.1,34.0,49.8,44.2,44.8},[1449]={48.1,33.2,60.2,30.1,43.0,18.7,48.1,18.6,45.6,15.6}}
D.objSpawns[657401]={[1417]={81.1,24.8,78.7,24.2,80.3,24.1,77.9,23.1,81.1,22.7,79.7,22.6,82.5,20.5,80.6,20.0,79.7,19.9,81.5,19.6,81.6,18.5,80.1,6.5,78.9,5.5},[1425]={55.3,44.4,59.3,42.6,59.3,42.0,56.7,41.7,57.6,39.8}}
D.objSpawns[657402]={[1419]={53.9,55.6,63.8,32.0},[1430]={80.8,97.6,87.6,93.6,69.9,86.9,84.5,80.9},[1435]={22.9,91.1,29.2,84.5},[1443]={54.6,77.6,50.3,73.8,51.1,71.2},[2652]={7.9,10.4}}
D.objSpawns[657403]={[1447]={48.0,36.2},[1449]={56.3,90.2,51.8,17.4},[1451]={84.7,60.6,98.4,59.5,55.7,30.8}}
D.objSpawns[657404]={[1422]={34.8,64.5,56.5,63.4,33.2,57.4,40.9,55.3,47.9,44.9},[1428]={38.0,47.6},[1447]={27.2,53.7,32.9,45.7,36.9,40.9,40.0,38.5,49.5,27.7,66.2,22.9},[1449]={55.9,62.0,74.3,38.5,69.8,31.7,56.8,8.0},[1451]={95.2,58.2,85.0,57.3,95.0,31.8},[2482]={50.3,85.0,50.1,80.0,68.3,76.5,24.1,76.3,33.9,75.2,34.1,73.4,20.7,72.8,35.9,71.9,37.3,70.7,37.4,68.5,55.1,57.6,25.7,51.6,23.1,48.7}}
D.objSpawns[657405]={[1428]={38.2,39.7},[1448]={85.2,19.5,72.8,6.6},[1452]={63.6,24.8,53.4,17.5},[2482]={59.4,85.7,71.1,84.0,47.3,84.0,29.3,77.2,78.0,77.1,51.3,77.1,78.9,76.7,22.3,73.0,85.1,72.0,63.6,70.4,23.4,46.2,82.7,40.3}}
D.objSpawns[657406]={[1448]={74.1,17.7,72.7,9.3,92.7,7.3},[1452]={65.1,63.5,56.7,41.2,64.9,28.8}}
D.objSpawns[657408]={[1416]={94.5,3.2},[1422]={56.5,52.3,49.5,44.5},[1425]={24.9,12.1,25.3,10.2,27.0,8.9}}
D.objSpawns[657409]={[1428]={85.1,52.0},[2482]={48.0,69.0,53.0,56.9,23.6,53.4}}
D.objSpawns[657410]={[2482]={62.2,46.2,61.1,32.3}}
D.objSpawns[657411]={[2482]={61.9,31.4}}
D.objSpawns[657462]={[1448]={37.7,39.2}}
D.objSpawns[657463]={[1448]={56.6,90.7,46.3,86.1,42.4,81.7,55.7,21.1},[2482]={0.2,99.3,3.3,92.2,1.5,81.1,4.6,29.4,1.3,23.8}}
D.objSpawns[657464]={[1448]={56.7,20.4}}
D.objSpawns[657465]={[1448]={42.3,81.2,40.1,68.1,42.7,63.1,37.3,61.2,39.8,56.9,38.9,50.7,58.0,18.1,62.6,11.6},[2482]={0.2,79.3}}
D.objSpawns[657467]={[2482]={6.8,5.3}}
D.objSpawns[657468]={[1448]={44.6,83.3,38.0,44.4,43.7,43.6,46.2,15.9},[2482]={5.3,91.2,1.5,26.4}}
D.objSpawns[658840]={[2665]={62.1,72.6,64.6,35.1}}
D.objSpawns[658923]={[1454]={51.1,74.5,52.3,73.4,51.6,59.1,52.8,57.7}}
D.objSpawns[659159]={[1454]={54.5,83.6,51.6,72.8,50.8,70.4,52.3,69.8,54.0,68.7,52.1,66.9,53.4,66.1,53.5,64.7,52.4,63.4,52.7,57.7}}
D.objSpawns[659742]={[2482]={63.4,74.5,63.5,73.9,63.0,73.6}}
D.objSpawns[660408]={[2482]={26.4,64.9}}
D.objSpawns[660432]={[2482]={44.0,83.2,48.3,82.7,44.0,82.0,48.3,78.1,47.5,77.3,44.4,75.8,43.2,75.0,47.5,74.4}}
D.objSpawns[660930]={[1411]={31.2,99.4,31.3,97.4,32.5,96.5,32.6,94.1,32.0,93.3,32.0,92.1,30.9,90.3,32.3,89.9}}
D.objSpawns[660991]={[2482]={49.6,69.7}}
D.objSpawns[660996]={[2482]={49.7,69.0}}
D.objSpawns[661518]={[1431]={3.9,99.7},[1436]={65.0,99.5,67.9,99.2,69.8,98.8,64.6,98.0,66.8,97.9,65.3,97.4,70.2,97.4,64.2,96.1,68.0,95.4,66.9,94.3,65.3,94.1,69.8,94.0,68.6,93.6,69.9,92.9,68.1,92.3,66.5,92.1,70.1,91.9,70.1,90.8}}
D.objSpawns[665153]={[1434]={42.3,18.5}}
D.objSpawns[665282]={[1432]={71.2,68.3,69.4,67.7,66.9,67.5,67.0,66.7,66.2,66.6,67.4,66.5,70.6,64.9,70.8,63.7,70.3,63.3,69.5,62.7,68.5,62.5,72.4,61.7,68.6,59.6,67.8,58.3}}
D.objSpawns[666694]={[1441]={75.9,99.4},[1446]={54.0,93.6,28.1,65.3,60.2,64.6,44.2,63.1,53.4,57.2,36.1,56.9,44.2,55.4,48.3,48.2,60.9,47.7,76.4,45.7,69.5,42.2,60.9,39.6,53.6,35.9,67.9,34.9,60.6,27.7,45.0,27.2,67.5,20.0},[1449]={86.4,84.2,99.4,74.8,81.7,69.1,94.8,60.1,87.8,48.3,92.6,34.4}}
D.objSpawns[667362]={[1442]={48.1,42.8,48.8,42.5,48.0,42.3,49.0,42.0,49.7,41.8,47.2,41.7,49.3,41.5,49.8,41.2,47.4,41.0,47.0,40.6,49.8,40.4,47.5,40.1,49.6,39.8,47.1,39.4,49.6,38.9,48.9,38.5,48.3,38.3,47.5,38.2,49.3,38.1,48.4,37.8,48.9,37.4}}
D.objSpawns[667364]={[1442]={50.0,42.1,47.1,40.3,49.2,39.9,47.8,38.9,48.9,37.2}}
D.objSpawns[667674]={[1418]={53.1,34.5}}
D.objSpawns[667676]={[1418]={49.3,68.3}}
D.objSpawns[667686]={[1417]={60.2,58.9}}
D.objSpawns[668183]={[1422]={70.1,44.1,66.2,21.7}}
D.objSpawns[668295]={[2548]={46.9,49.9}}
D.objSpawns[668493]={[1438]={55.6,45.3,54.8,44.3,54.5,43.7,54.3,39.4,54.0,38.2,55.5,37.5}}
D.objSpawns[668515]={[1424]={98.8,1.2}}
D.objSpawns[669105]={[1417]={71.1,6.5,70.1,6.0,71.9,5.4,69.7,4.2,71.5,3.8,70.6,3.3,69.1,3.2,69.8,2.0},[1424]={99.8,5.2}}
D.objSpawns[669115]={[1424]={97.4,13.7,99.6,12.0,97.2,11.7,100.0,9.6},[1425]={17.2,56.4,16.6,55.4,15.2,54.7,16.6,54.4,21.4,53.7,17.2,52.4,21.9,51.7,17.0,51.3,15.0,50.4,16.0,49.7,18.4,49.1,15.2,49.0,22.3,48.2,21.0,47.6,18.3,47.2,19.1,47.2,22.3,47.1}}
D.objSpawns[670338]={[1441]={26.6,56.3,26.1,56.1,26.1,55.6,27.0,55.4,26.1,54.8,27.3,54.4,26.7,53.7,26.5,53.2,26.2,52.4,26.8,52.2,27.3,51.0,27.9,50.4,27.7,49.5,28.3,49.5,27.4,48.6,26.9,47.1}}
D.objSpawns[670348]={[1424]={71.8,81.8,72.0,80.4,72.9,80.3,72.6,79.8}}
D.objSpawns[670427]={[1416]={16.3,89.3}}
D.objSpawns[670774]={[1437]={8.0,64.3,7.1,62.8,3.1,62.1,15.3,60.6,3.4,58.7,17.4,58.4,19.1,58.1,6.0,58.1,17.1,57.0,2.7,56.5,5.2,56.1,14.7,56.1,16.2,54.3,11.3,53.0,14.1,52.7,16.0,52.6,5.0,52.5,6.9,51.5,9.8,50.8,6.3,47.5,9.3,46.7}}
D.objSpawns[670962]={[1437]={12.2,63.8}}
D.objSpawns[671148]={[1441]={70.5,31.9,66.0,31.4,63.3,30.5,67.9,30.3,65.2,29.9,62.9,28.6,70.5,27.8,64.8,27.4,62.9,27.1,68.0,26.5,66.9,24.5,65.1,24.1,62.2,24.0,62.6,21.9,70.7,20.4,66.2,19.7,60.3,19.6,64.4,19.5,67.9,19.4,62.4,18.4,70.9,17.8,65.1,17.5,67.1,16.2,62.9,15.7}}
D.objSpawns[671518]={[1437]={53.5,54.6}}
D.objSpawns[671644]={[1441]={68.2,34.6,67.0,33.4,71.4,33.2,68.6,31.7,67.2,31.3,67.5,29.6,67.3,27.8,69.2,27.5,65.1,26.6,67.1,25.9,69.1,25.4,64.4,24.2,68.0,23.8,64.3,21.5,69.5,21.4,66.0,21.3,67.7,21.0,61.9,20.2,74.2,19.9,63.3,19.6,70.8,19.4,69.2,19.0,66.3,18.9,71.5,16.6}}
D.objSpawns[671892]={[1417]={26.2,97.7},[1437]={73.4,44.7,66.7,37.8,71.8,37.4,66.0,33.9,64.6,31.8,69.0,31.5,70.0,29.2,39.1,24.9,37.5,23.1,35.5,20.0,35.0,18.4}}
D.objSpawns[671931]={[1417]={26.2,97.8},[1437]={74.1,44.3,72.9,42.2,70.9,40.7,73.4,40.3,69.3,40.3,72.6,38.5,67.3,37.1,69.5,36.6,68.3,35.3,65.9,33.2,67.9,32.7,69.6,32.6,64.9,31.5,67.9,30.9,69.9,29.3,68.1,27.4,39.0,24.8,37.6,23.0,35.4,22.4,35.5,20.1,37.8,20.0,34.9,18.2,36.1,15.9}}
D.objSpawns[672334]={[1437]={70.2,48.0,71.5,47.4,72.8,47.2,67.4,47.0,68.9,47.0,71.8,46.3,75.9,46.1,60.8,45.1,63.1,44.8,62.1,44.1}}
D.objSpawns[672336]={[1437]={71.1,48.6,68.4,47.9,74.2,47.7,66.0,46.8,64.9,46.1,59.2,45.1,61.1,44.9,62.3,44.7}}
D.objSpawns[672337]={[1437]={69.8,48.1,73.1,47.9,75.2,47.7,70.8,47.4,69.4,47.2,74.8,46.9,70.1,46.7,76.3,46.7,65.1,46.1,63.0,44.8,60.2,44.8,59.3,44.7}}
D.objSpawns[672508]={[1426]={41.8,52.8,42.9,51.7,41.0,50.8,42.5,50.6,43.5,49.4,42.0,49.4,40.8,49.1,42.2,48.5,40.2,47.8,38.8,47.6,42.4,47.4,41.0,47.1,39.9,47.1,38.8,47.0,40.4,46.6,39.1,46.5,42.0,46.5,41.5,45.5,40.7,45.3,42.0,45.1}}
D.objSpawns[673206]={[1437]={62.5,28.7,62.5,28.0,62.3,27.1,62.1,26.5,62.0,26.0,59.8,24.7,60.2,24.2}}
D.objSpawns[673376]={[1433]={72.9,86.0,67.3,81.8,70.8,75.3,72.6,67.7}}
D.objSpawns[673384]={[1433]={72.9,86.0,67.2,80.1,68.6,79.7,66.3,73.8,70.8,69.2,72.7,66.4,74.5,64.9}}
D.objSpawns[676819]={[1447]={65.9,54.1}}
D.objSpawns[676838]={[1444]={58.4,71.6}}
D.objSpawns[676839]={[1444]={58.5,71.6}}
D.objSpawns[678585]={[1417]={45.5,93.2}}
D.objSpawns[678590]={[1417]={45.1,93.3}}
D.objSpawns[687845]={[1417]={45.8,93.4}}
D.objSpawns[694732]={[1422]={19.0,49.8,20.1,49.5,19.4,49.4,17.9,49.1,18.9,49.0,17.5,48.6,19.5,48.5,18.4,48.5,20.9,48.2,18.0,47.9,18.8,47.8,19.7,47.5,17.9,47.4,18.5,47.0,17.2,46.9,18.7,46.4,21.0,46.4,19.4,46.4,17.9,46.2,18.4,45.6,18.9,45.5,20.2,45.4}}
D.objSpawns[694785]={[1429]={57.4,67.6,56.1,67.6,56.6,67.0,55.7,67.0,54.2,66.8,54.5,66.3,55.6,66.3,56.7,66.3,57.8,66.1,55.0,66.0}}
D.objSpawns[694855]={[1431]={28.3,16.2,27.6,14.4,26.8,14.0,28.5,13.7,26.3,13.2,29.6,13.2,27.0,13.0,29.0,12.9,16.6,12.7,25.5,12.4,15.3,12.2,15.9,11.9,27.0,11.9,17.8,11.6,15.0,11.3,27.6,11.1,16.9,11.1,16.2,10.7,15.0,10.0,27.4,9.7,16.2,9.4}}
D.objSpawns[694934]={[1426]={59.8,58.7,58.4,58.6,58.6,57.1,58.4,56.2,56.4,55.6,57.3,54.9,58.3,54.4,57.0,53.6,55.9,53.5,60.1,53.0,56.0,52.3,51.3,52.1,58.2,52.0,49.8,51.6,51.6,51.1,56.5,50.9,52.4,50.5,50.8,49.9,55.9,48.7,57.6,48.6,54.0,46.8,57.4,46.4,55.5,45.8,54.2,45.3}}
D.objSpawns[696265]={[1453]={62.4,74.8,61.1,74.7,61.7,70.2}}
D.objSpawns[696266]={[1453]={65.9,64.0,72.7,48.6,73.2,46.6}}
D.objSpawns[696279]={[1453]={65.6,50.5,67.4,50.0,60.1,48.0,61.9,45.0}}
D.objSpawns[696281]={[1453]={66.8,65.2,69.8,62.3}}
D.objSpawns[696751]={[1453]={62.5,77.2,61.8,75.9,68.2,74.4,60.3,72.3}}
D.objSpawns[703896]={[1457]={59.0,55.9,54.1,55.2,57.4,54.2,61.6,52.8}}
D.objSpawns[710894]={[2482]={76.9,35.4}}
