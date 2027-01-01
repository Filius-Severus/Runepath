-- =============================================================================
-- Runepath // ArmoryLens 2.0
-- 100% original class/spec-aware gear evaluator, tooltip comparator & reward scorer.
--   * 21 tailored Classic/Forever spec profiles with real % conversion weights
--   * Built-in EN/ES Equip: tooltip scanner (captures Crit%, Hit%, MP5, Healing, Schools, Speed)
--   * Live tooltip "+X%" line + green bag upgrade arrows + quest reward badge + 1-click Equip
--   * Role override ("auto" | "dps" | "tank" | "heal") & /rp armory test suite
-- =============================================================================

local _, WF = ...

local AL = {}
WF.ArmoryLens = AL

-- Classic / Forever percentage-to-value multipliers (1% Crit/Hit is worth far more than 1 Str!)
local CRIT_PER_PCT   = 9.0
local HIT_PER_PCT    = 10.0
local SCRIT_PER_PCT  = 8.5
local SHIT_PER_PCT   = 9.5
local DODGE_PER_PCT  = 9.0
local PARRY_PER_PCT  = 9.0
local BLOCK_PER_PCT  = 7.0

-- Original Runepath stat weights per class & specialization (Classic/Forever tuned)
local PROFILES = {
    WARRIOR_ARMS = {
        ITEM_MOD_STRENGTH_SHORT = 2.4, ITEM_MOD_AGILITY_SHORT = 1.4, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.8, ITEM_MOD_HIT_RATING_SHORT = 2.0,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.8, RESISTANCE0_NAME = 0.06,
        RP_CRIT_PCT = CRIT_PER_PCT * 1.9, RP_HIT_PCT = HIT_PER_PCT * 2.1, RP_2H_SPEED = 4.5,
    },
    WARRIOR_FURY = {
        ITEM_MOD_STRENGTH_SHORT = 2.2, ITEM_MOD_AGILITY_SHORT = 1.7, ITEM_MOD_STAMINA_SHORT = 1.0,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 2.0, ITEM_MOD_HIT_RATING_SHORT = 2.2,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.6, RESISTANCE0_NAME = 0.06,
        RP_CRIT_PCT = CRIT_PER_PCT * 2.1, RP_HIT_PCT = HIT_PER_PCT * 2.3,
    },
    WARRIOR_TANK = {
        ITEM_MOD_STAMINA_SHORT = 2.6, ITEM_MOD_STRENGTH_SHORT = 1.4, ITEM_MOD_AGILITY_SHORT = 1.5,
        ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 2.4, ITEM_MOD_DODGE_RATING_SHORT = 2.0,
        ITEM_MOD_PARRY_RATING_SHORT = 2.0, ITEM_MOD_BLOCK_RATING_SHORT = 1.8,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 3.8, RESISTANCE0_NAME = 0.24,
        RP_DEF = 2.4, RP_DODGE_PCT = DODGE_PER_PCT * 1.9, RP_PARRY_PCT = PARRY_PER_PCT * 1.8,
        RP_BLOCK_PCT = BLOCK_PER_PCT * 1.6, RP_BLOCK_VAL = 0.65, RP_HIT_PCT = HIT_PER_PCT * 1.2,
    },
    PALADIN_RET = {
        ITEM_MOD_STRENGTH_SHORT = 2.3, ITEM_MOD_STAMINA_SHORT = 1.2, ITEM_MOD_AGILITY_SHORT = 1.2,
        ITEM_MOD_INTELLECT_SHORT = 0.7, ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.7,
        ITEM_MOD_SPELL_POWER_SHORT = 0.7, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.5, RESISTANCE0_NAME = 0.07,
        RP_CRIT_PCT = CRIT_PER_PCT * 1.7, RP_HIT_PCT = HIT_PER_PCT * 1.8, RP_SP = 0.7, RP_2H_SPEED = 4.0,
    },
    PALADIN_TANK = {
        ITEM_MOD_STAMINA_SHORT = 2.5, ITEM_MOD_INTELLECT_SHORT = 1.3, ITEM_MOD_STRENGTH_SHORT = 1.2,
        ITEM_MOD_SPELL_POWER_SHORT = 1.6, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 2.2,
        ITEM_MOD_DODGE_RATING_SHORT = 1.8, ITEM_MOD_BLOCK_RATING_SHORT = 1.9,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 3.6, RESISTANCE0_NAME = 0.24,
        RP_DEF = 2.3, RP_DODGE_PCT = DODGE_PER_PCT * 1.8, RP_PARRY_PCT = PARRY_PER_PCT * 1.7,
        RP_BLOCK_PCT = BLOCK_PER_PCT * 1.9, RP_BLOCK_VAL = 0.75, RP_SP = 1.6, RP_MP5 = 1.4,
    },
    PALADIN_HEAL = {
        ITEM_MOD_INTELLECT_SHORT = 2.2, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.3, ITEM_MOD_SPELL_POWER_SHORT = 1.8,
        ITEM_MOD_MANA_REGENERATION_SHORT = 2.6, ITEM_MOD_CRIT_RATING_SHORT = 1.6,
        ITEM_MOD_STAMINA_SHORT = 0.9, ITEM_MOD_SPIRIT_SHORT = 0.6, RESISTANCE0_NAME = 0.05,
        RP_HEAL = 1.15, RP_SP = 0.8, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.8, RP_MP5 = 2.6,
    },
    HUNTER = {
        ITEM_MOD_AGILITY_SHORT = 2.6, ITEM_MOD_RANGED_ATTACK_POWER_SHORT = 1.15, ITEM_MOD_ATTACK_POWER_SHORT = 1.0,
        ITEM_MOD_STAMINA_SHORT = 1.0, ITEM_MOD_INTELLECT_SHORT = 0.8, ITEM_MOD_CRIT_RATING_SHORT = 1.9,
        ITEM_MOD_HIT_RATING_SHORT = 2.0, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.8, RESISTANCE0_NAME = 0.05,
        RP_AP = 0.9, RP_RAP = 1.15, RP_CRIT_PCT = CRIT_PER_PCT * 2.0, RP_HIT_PCT = HIT_PER_PCT * 2.1,
    },
    ROGUE = {
        ITEM_MOD_AGILITY_SHORT = 2.5, ITEM_MOD_STRENGTH_SHORT = 1.1, ITEM_MOD_STAMINA_SHORT = 1.0,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.8, ITEM_MOD_HIT_RATING_SHORT = 2.1,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.6, RESISTANCE0_NAME = 0.05,
        RP_AP = 1.0, RP_CRIT_PCT = CRIT_PER_PCT * 1.9, RP_HIT_PCT = HIT_PER_PCT * 2.2,
    },
    PRIEST_SHADOW = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.2, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.2,
        ITEM_MOD_INTELLECT_SHORT = 1.7, ITEM_MOD_SPIRIT_SHORT = 1.5, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_CRIT_RATING_SHORT = 1.3, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 0.4, RESISTANCE0_NAME = 0.03,
        RP_SP = 1.4, RP_SCHOOL_SHADOW = 1.15, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.2,
        RP_SHIT_PCT = SHIT_PER_PCT * 1.9, RP_MP5 = 1.4,
    },
    PRIEST_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.3, ITEM_MOD_SPELL_POWER_SHORT = 1.8,
        ITEM_MOD_SPIRIT_SHORT = 2.0, ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_MANA_REGENERATION_SHORT = 2.5,
        ITEM_MOD_STAMINA_SHORT = 0.9, RESISTANCE0_NAME = 0.03,
        RP_HEAL = 1.2, RP_SP = 0.75, RP_MP5 = 2.5, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.1,
    },
    SHAMAN_ENH = {
        ITEM_MOD_STRENGTH_SHORT = 2.2, ITEM_MOD_AGILITY_SHORT = 1.7, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.6,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.2, RESISTANCE0_NAME = 0.06,
        RP_AP = 1.0, RP_CRIT_PCT = CRIT_PER_PCT * 1.8, RP_HIT_PCT = HIT_PER_PCT * 1.8, RP_2H_SPEED = 4.0,
    },
    SHAMAN_ELE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.2, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.2,
        ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_STAMINA_SHORT = 1.1, ITEM_MOD_CRIT_RATING_SHORT = 1.7,
        ITEM_MOD_MANA_REGENERATION_SHORT = 1.5, RESISTANCE0_NAME = 0.05,
        RP_SP = 1.4, RP_SCHOOL_NATURE = 1.15, RP_SCHOOL_FIRE = 0.85,
        RP_SCRIT_PCT = SCRIT_PER_PCT * 1.7, RP_SHIT_PCT = SHIT_PER_PCT * 1.9, RP_MP5 = 1.6,
    },
    SHAMAN_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.3, ITEM_MOD_SPELL_POWER_SHORT = 1.9,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_MANA_REGENERATION_SHORT = 2.6,
        ITEM_MOD_STAMINA_SHORT = 0.9, ITEM_MOD_SPIRIT_SHORT = 0.8, RESISTANCE0_NAME = 0.05,
        RP_HEAL = 1.2, RP_SP = 0.8, RP_MP5 = 2.7, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.3,
    },
    MAGE_FIRE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.3, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.3,
        ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_STAMINA_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.8,
        ITEM_MOD_CRIT_RATING_SHORT = 1.8, ITEM_MOD_HIT_RATING_SHORT = 1.8, RESISTANCE0_NAME = 0.03,
        RP_SP = 1.45, RP_SCHOOL_FIRE = 1.2, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.9,
        RP_SHIT_PCT = SHIT_PER_PCT * 2.0, RP_MP5 = 1.1,
    },
    MAGE_FROST = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.3, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.3,
        ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_STAMINA_SHORT = 1.1, ITEM_MOD_SPIRIT_SHORT = 0.9,
        ITEM_MOD_CRIT_RATING_SHORT = 1.6, ITEM_MOD_HIT_RATING_SHORT = 1.8, RESISTANCE0_NAME = 0.03,
        RP_SP = 1.45, RP_SCHOOL_FROST = 1.2, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.6,
        RP_SHIT_PCT = SHIT_PER_PCT * 2.0, RP_MP5 = 1.1,
    },
    MAGE_ARCANE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.2, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.2,
        ITEM_MOD_INTELLECT_SHORT = 2.1, ITEM_MOD_STAMINA_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 1.1,
        ITEM_MOD_CRIT_RATING_SHORT = 1.5, ITEM_MOD_HIT_RATING_SHORT = 1.8, RESISTANCE0_NAME = 0.03,
        RP_SP = 1.4, RP_SCHOOL_ARCANE = 1.15, RP_SCRIT_PCT = SCRIT_PER_PCT * 1.5,
        RP_SHIT_PCT = SHIT_PER_PCT * 1.9, RP_MP5 = 1.5,
    },
    WARLOCK = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.3, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.3,
        ITEM_MOD_STAMINA_SHORT = 1.8, ITEM_MOD_INTELLECT_SHORT = 1.6, ITEM_MOD_SPIRIT_SHORT = 0.8,
        ITEM_MOD_CRIT_RATING_SHORT = 1.5, RESISTANCE0_NAME = 0.03,
        RP_SP = 1.45, RP_SCHOOL_SHADOW = 1.2, RP_SCHOOL_FIRE = 0.85,
        RP_SCRIT_PCT = SCRIT_PER_PCT * 1.4, RP_SHIT_PCT = SHIT_PER_PCT * 1.9,
    },
    DRUID_CAT = {
        ITEM_MOD_AGILITY_SHORT = 2.5, ITEM_MOD_STRENGTH_SHORT = 2.2, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.8,
        ITEM_MOD_INTELLECT_SHORT = 0.4, RESISTANCE0_NAME = 0.06,
        RP_AP = 1.0, RP_CRIT_PCT = CRIT_PER_PCT * 1.9, RP_HIT_PCT = HIT_PER_PCT * 2.0,
    },
    DRUID_BEAR = {
        ITEM_MOD_STAMINA_SHORT = 2.6, ITEM_MOD_AGILITY_SHORT = 2.1, ITEM_MOD_STRENGTH_SHORT = 1.3,
        ITEM_MOD_ATTACK_POWER_SHORT = 0.7, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 1.8,
        RESISTANCE0_NAME = 0.28, RP_DEF = 1.8, RP_DODGE_PCT = DODGE_PER_PCT * 2.1, RP_HIT_PCT = HIT_PER_PCT * 1.3,
    },
    DRUID_BALANCE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.2, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.2,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_SPIRIT_SHORT = 1.3, ITEM_MOD_STAMINA_SHORT = 1.0,
        ITEM_MOD_CRIT_RATING_SHORT = 1.6, RESISTANCE0_NAME = 0.04,
        RP_SP = 1.4, RP_SCHOOL_ARCANE = 1.1, RP_SCHOOL_NATURE = 1.05,
        RP_SCRIT_PCT = SCRIT_PER_PCT * 1.6, RP_SHIT_PCT = SHIT_PER_PCT * 1.9, RP_MP5 = 1.5,
    },
    DRUID_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.3, ITEM_MOD_SPELL_POWER_SHORT = 1.9,
        ITEM_MOD_SPIRIT_SHORT = 2.1, ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_MANA_REGENERATION_SHORT = 2.4,
        ITEM_MOD_STAMINA_SHORT = 0.9, RESISTANCE0_NAME = 0.04,
        RP_HEAL = 1.2, RP_SP = 0.75, RP_MP5 = 2.4,
    },
}

local PROFILE_LABELS = {
    WARRIOR_ARMS  = { "Warrior · Arms",    "Guerrero · Armas" },
    WARRIOR_FURY  = { "Warrior · Fury",    "Guerrero · Furia" },
    WARRIOR_TANK  = { "Warrior · Tank",    "Guerrero · Tanque" },
    PALADIN_RET   = { "Paladin · Ret",     "Paladín · Repre." },
    PALADIN_TANK  = { "Paladin · Tank",    "Paladín · Tanque" },
    PALADIN_HEAL  = { "Paladin · Heal",    "Paladín · Healer" },
    HUNTER        = { "Hunter",            "Cazador" },
    ROGUE         = { "Rogue",             "Pícaro" },
    PRIEST_SHADOW = { "Priest · Shadow",   "Sacerdote · Sombra" },
    PRIEST_HEAL   = { "Priest · Heal",     "Sacerdote · Healer" },
    SHAMAN_ENH    = { "Shaman · Enh",      "Chamán · Mejora" },
    SHAMAN_ELE    = { "Shaman · Ele",      "Chamán · Elemental" },
    SHAMAN_HEAL   = { "Shaman · Heal",     "Chamán · Healer" },
    MAGE_FIRE     = { "Mage · Fire",       "Mago · Fuego" },
    MAGE_FROST    = { "Mage · Frost",      "Mago · Escarcha" },
    MAGE_ARCANE   = { "Mage · Arcane",     "Mago · Arcano" },
    WARLOCK       = { "Warlock",           "Brujo" },
    DRUID_CAT     = { "Druid · Cat",       "Druida · Gato" },
    DRUID_BEAR    = { "Druid · Bear",      "Druida · Oso" },
    DRUID_BALANCE = { "Druid · Balance",   "Druida · Equilibrio" },
    DRUID_HEAL    = { "Druid · Heal",      "Druida · Healer" },
}

-- Weapon subclass IDs allowed per class (0=1HAxe,1=2HAxe,2=Bow,3=Gun,4=1HMace,5=2HMace,
-- 6=Polearm,7=1HSword,8=2HSword,10=Staff,13=Fist,15=Dagger,16=Thrown,18=Crossbow,19=Wand)
local CLASS_WEAPONS = {
    WARRIOR = { [0]=1,[1]=1,[2]=1,[3]=1,[4]=1,[5]=1,[6]=1,[7]=1,[8]=1,[10]=1,[13]=1,[15]=1,[16]=1,[18]=1 },
    PALADIN = { [0]=1,[1]=1,[4]=1,[5]=1,[6]=1,[7]=1,[8]=1 },
    HUNTER  = { [0]=1,[1]=1,[2]=1,[3]=1,[6]=1,[7]=1,[8]=1,[10]=1,[13]=1,[15]=1,[16]=1,[18]=1 },
    ROGUE   = { [2]=1,[3]=1,[4]=1,[7]=1,[13]=1,[15]=1,[16]=1,[18]=1 },
    PRIEST  = { [4]=1,[10]=1,[15]=1,[19]=1 },
    SHAMAN  = { [0]=1,[1]=1,[4]=1,[5]=1,[10]=1,[13]=1,[15]=1 },
    MAGE    = { [7]=1,[10]=1,[15]=1,[19]=1 },
    WARLOCK = { [7]=1,[10]=1,[15]=1,[19]=1 },
    DRUID   = { [4]=1,[5]=1,[6]=1,[10]=1,[13]=1,[15]=1 },
}

-- EquipLoc -> inventory slots
local EQUIP_SLOTS = {
    INVTYPE_HEAD           = { 1 },
    INVTYPE_NECK           = { 2 },
    INVTYPE_SHOULDER       = { 3 },
    INVTYPE_CHEST          = { 5 },
    INVTYPE_ROBE           = { 5 },
    INVTYPE_WAIST          = { 6 },
    INVTYPE_LEGS           = { 7 },
    INVTYPE_FEET           = { 8 },
    INVTYPE_WRIST          = { 9 },
    INVTYPE_HAND           = { 10 },
    INVTYPE_FINGER         = { 11, 12 },
    INVTYPE_TRINKET        = { 13, 14 },
    INVTYPE_CLOAK          = { 15 },
    INVTYPE_WEAPON         = { 16 },
    INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_2HWEAPON       = { 16 },
    INVTYPE_WEAPONOFFHAND  = { 17 },
    INVTYPE_HOLDABLE       = { 17 },
    INVTYPE_SHIELD         = { 17 },
    INVTYPE_RANGED         = { 18 },
    INVTYPE_RANGEDRIGHT    = { 18 },
    INVTYPE_THROWN         = { 18 },
    INVTYPE_RELIC          = { 18 },
}

local function GetItemInfoCompat(link)
    if C_Item and C_Item.GetItemInfo then return C_Item.GetItemInfo(link) end
    if GetItemInfo then return GetItemInfo(link) end
    return nil
end

local function GetItemStatsCompat(link)
    if C_Item and C_Item.GetItemStats then return C_Item.GetItemStats(link) end
    if GetItemStats then return GetItemStats(link) end
    return nil
end

local function IsEquippableCompat(link)
    if C_Item and C_Item.IsEquippableItem then return C_Item.IsEquippableItem(link) end
    if IsEquippableItem then return IsEquippableItem(link) end
    return false
end

local function GetBagNumSlots(bag)
    if C_Container and C_Container.GetContainerNumSlots then return C_Container.GetContainerNumSlots(bag) or 0 end
    if GetContainerNumSlots then return GetContainerNumSlots(bag) or 0 end
    return 0
end

local function GetBagItemLink(bag, slot)
    if C_Container and C_Container.GetContainerItemLink then return C_Container.GetContainerItemLink(bag, slot) end
    if GetContainerItemLink then return GetContainerItemLink(bag, slot) end
    return nil
end

local talentCachePts = nil
local talentCacheSrc = "none"

local function ReadTalentPoints()
    -- 1. Classic / Forever reliable method: sum actual talent ranks per tab via GetTalentInfo(tab, i)
    if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
        local okN, numTabs = pcall(GetNumTalentTabs)
        if okN and tonumber(numTabs) and tonumber(numTabs) >= 3 then
            local pts = { 0, 0, 0 }
            local total = 0
            for tab = 1, 3 do
                local okT, n = pcall(GetNumTalents, tab)
                if okT and tonumber(n) then
                    for i = 1, tonumber(n) do
                        local okI, _, _, _, _, rank = pcall(GetTalentInfo, tab, i)
                        if okI and type(rank) == "number" then
                            pts[tab] = pts[tab] + rank
                            total = total + rank
                        end
                    end
                end
            end
            if total > 0 then
                talentCachePts = pts
                talentCacheSrc = "GetTalentInfo"
                return pts[1], pts[2], pts[3], talentCacheSrc
            end
        end
    end

    -- 2. Modern / Forever GetSpecialization() fallback (returns active spec index 1..3/4)
    if GetSpecialization then
        local okS, specIdx = pcall(GetSpecialization)
        if okS and type(specIdx) == "number" and specIdx >= 1 and specIdx <= 3 then
            local pts = { 0, 0, 0 }
            pts[specIdx] = 51
            talentCachePts = pts
            talentCacheSrc = "GetSpecialization"
            return pts[1], pts[2], pts[3], talentCacheSrc
        end
    end

    -- 3. Classic GetTalentTabInfo(tab) fallback (strictly validate r5 before r3 to avoid iconID confusion!)
    if GetTalentTabInfo then
        local pts = { 0, 0, 0 }
        local total = 0
        for tab = 1, 3 do
            local ok, _, r2, r3, _, r5 = pcall(GetTalentTabInfo, tab)
            if ok then
                local val = 0
                if type(r5) == "number" and r5 >= 0 and r5 <= 61 then
                    val = r5
                elseif type(r3) == "number" and type(r2) ~= "string" and r3 >= 0 and r3 <= 61 then
                    val = r3
                end
                pts[tab] = val
                total = total + val
            end
        end
        if total > 0 then
            talentCachePts = pts
            talentCacheSrc = "GetTalentTabInfo"
            return pts[1], pts[2], pts[3], talentCacheSrc
        end
    end

    -- 4. C_Traits (Forever / modern tree API): support 3 separate trees OR 1 tree with 3 columns (using FULL tree bounds!)
    if C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits and C_Traits.GetConfigInfo and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo then
        local okC, cfgID = pcall(C_ClassTalents.GetActiveConfigID)
        if okC and cfgID then
            local okI, cfgInfo = pcall(C_Traits.GetConfigInfo, cfgID)
            local treeIDs = okI and cfgInfo and cfgInfo.treeIDs
            if type(treeIDs) == "table" and #treeIDs >= 3 then
                local pts = { 0, 0, 0 }
                local total = 0
                for tab = 1, 3 do
                    local okNodes, nodeIDs = pcall(C_Traits.GetTreeNodes, treeIDs[tab])
                    if okNodes and type(nodeIDs) == "table" then
                        for _, nid in ipairs(nodeIDs) do
                            local okN, ni = pcall(C_Traits.GetNodeInfo, cfgID, nid)
                            local rk = okN and ni and (tonumber(ni.currentRank) or tonumber(ni.ranksPurchased) or 0) or 0
                            if rk > 0 then
                                pts[tab] = pts[tab] + rk
                                total = total + rk
                            end
                        end
                    end
                end
                if total > 0 then
                    talentCachePts = pts
                    talentCacheSrc = "C_Traits:3t"
                    return pts[1], pts[2], pts[3], talentCacheSrc
                end
            elseif type(treeIDs) == "table" and treeIDs[1] then
                local okNodes, nodeIDs = pcall(C_Traits.GetTreeNodes, treeIDs[1])
                if okNodes and type(nodeIDs) == "table" and #nodeIDs > 0 then
                    -- IMPORTANT: compute full-tree posX bounds over ALL nodes (not just ranked ones!)
                    -- so having 0 points in tab 3 never shifts tab 2 into tab 3!
                    local minX, maxX = math.huge, -math.huge
                    local ranked = {}
                    for _, nid in ipairs(nodeIDs) do
                        local okN, ni = pcall(C_Traits.GetNodeInfo, cfgID, nid)
                        if okN and ni and ni.posX then
                            if ni.posX < minX then minX = ni.posX end
                            if ni.posX > maxX then maxX = ni.posX end
                            local rk = tonumber(ni.currentRank) or tonumber(ni.ranksPurchased) or 0
                            if rk > 0 then
                                ranked[#ranked + 1] = { posX = ni.posX, rk = rk }
                            end
                        end
                    end
                    if #ranked > 0 then
                        local pts = { 0, 0, 0 }
                        local span = math.max(1, maxX - minX)
                        for _, item in ipairs(ranked) do
                            local frac = (item.posX - minX) / span
                            local tab = (frac < 0.34) and 1 or ((frac < 0.67) and 2 or 3)
                            pts[tab] = pts[tab] + item.rk
                        end
                        talentCachePts = pts
                        talentCacheSrc = "C_Traits:1t"
                        return pts[1], pts[2], pts[3], talentCacheSrc
                    end
                end
            end
        end
    end

    talentCacheSrc = "default"
    return 0, 0, 0, "default"
end

local function GetTalentPointsSpent(tab)
    if not talentCachePts then ReadTalentPoints() end
    return (talentCachePts and talentCachePts[tab]) or 0
end

local function InvalidateTalentCache()
    talentCachePts = nil
end

function AL.GetProfileKey()
    local cls = select(2, UnitClass("player")) or "WARRIOR"
    local role = (WF.db and WF.db.armoryRole) or "auto"

    -- Explicit player role override (set via /rp armory role or clicking role pill on popup)
    if role == "tank" then
        if cls == "WARRIOR" then return "WARRIOR_TANK"
        elseif cls == "PALADIN" then return "PALADIN_TANK"
        elseif cls == "DRUID" then return "DRUID_BEAR" end
    elseif role == "heal" then
        if cls == "PALADIN" then return "PALADIN_HEAL"
        elseif cls == "PRIEST" then return "PRIEST_HEAL"
        elseif cls == "SHAMAN" then return "SHAMAN_HEAL"
        elseif cls == "DRUID" then return "DRUID_HEAL" end
    elseif role == "dps" then
        if cls == "WARRIOR" then return (GetTalentPointsSpent(2) > GetTalentPointsSpent(1)) and "WARRIOR_FURY" or "WARRIOR_ARMS"
        elseif cls == "PALADIN" then return "PALADIN_RET"
        elseif cls == "PRIEST" then return "PRIEST_SHADOW"
        elseif cls == "SHAMAN" then return (GetTalentPointsSpent(1) > GetTalentPointsSpent(2)) and "SHAMAN_ELE" or "SHAMAN_ENH"
        elseif cls == "DRUID" then return (GetTalentPointsSpent(1) > GetTalentPointsSpent(2)) and "DRUID_BALANCE" or "DRUID_CAT" end
    end

    local t1 = GetTalentPointsSpent(1)
    local t2 = GetTalentPointsSpent(2)
    local t3 = GetTalentPointsSpent(3)
    local topTab = 1
    if t2 > t1 and t2 >= t3 then topTab = 2
    elseif t3 > t1 and t3 > t2 then topTab = 3 end
    local hasPts = (t1 + t2 + t3) >= 5

    if cls == "WARRIOR" then
        if hasPts and topTab == 3 then return "WARRIOR_TANK" end
        if hasPts and topTab == 2 then return "WARRIOR_FURY" end
        return "WARRIOR_ARMS"
    elseif cls == "PALADIN" then
        if hasPts and topTab == 1 then return "PALADIN_HEAL"
        elseif hasPts and topTab == 2 then return "PALADIN_TANK" end
        return "PALADIN_RET"
    elseif cls == "PRIEST" then
        return (hasPts and topTab == 3) and "PRIEST_SHADOW" or "PRIEST_HEAL"
    elseif cls == "SHAMAN" then
        if hasPts and topTab == 1 then return "SHAMAN_ELE"
        elseif hasPts and topTab == 3 then return "SHAMAN_HEAL" end
        return "SHAMAN_ENH"
    elseif cls == "DRUID" then
        if hasPts and topTab == 1 then return "DRUID_BALANCE"
        elseif hasPts and topTab == 3 then return "DRUID_HEAL" end
        return "DRUID_CAT"
    elseif cls == "MAGE" then
        if hasPts and topTab == 1 then return "MAGE_ARCANE"
        elseif hasPts and topTab == 2 then return "MAGE_FIRE" end
        return "MAGE_FROST"
    elseif PROFILES[cls] then
        return cls
    end
    return "WARRIOR_ARMS"
end

function AL.GetProfileLabel(key)
    key = key or AL.GetProfileKey()
    local lbl = PROFILE_LABELS[key]
    if lbl then
        return WF.L(lbl[1], lbl[2])
    end
    return tostring(key)
end

-- =============================================================================
-- Original Classic / Forever Tooltip Stat Scanner (EN + ES, cached per link)
-- Captures Equip: %, MP5, Healing, Spell Schools, Block Value, Weapon DPS/Speed
-- =============================================================================
local tipStatCache = {}
local scanTip = nil

local function EnsureScanTip()
    if scanTip then return scanTip end
    if not CreateFrame then return nil end
    scanTip = CreateFrame("GameTooltip", "RunepathArmoryScanTip", nil, "GameTooltipTemplate")
    if scanTip and scanTip.SetOwner and _G.WorldFrame then
        scanTip:SetOwner(_G.WorldFrame, "ANCHOR_NONE")
    end
    return scanTip
end

local function AddNum(tbl, key, val)
    val = tonumber(val)
    if val and val > 0 then
        tbl[key] = (tbl[key] or 0) + val
    end
end

local function ParseTooltipLine(raw, out)
    if type(raw) ~= "string" or raw == "" then return end
    local s = raw:lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    local n

    -- Weapon speed & DPS
    n = s:match("^speed%s+(%d+[%.%,]%d+)") or s:match("^velocidad%s+(%d+[%.%,]%d+)")
    if n then out.RP_SPEED = tonumber((n:gsub(",", "."))); return end
    n = s:match("%((%d+[%.%,]?%d*)%s+damage per second%)") or s:match("%((%d+[%.%,]?%d*)%s+p%.?%s*de da.- por segundo%)")
    if n then out.ITEM_MOD_DAMAGE_PER_SECOND_SHORT = tonumber((n:gsub(",", "."))); return end

    -- Equip: classic % bonuses
    n = s:match("critical strike with spells by (%d+)%%") or s:match("golpe cr.-tico con hechizos.-(%d+)%%")
    if n then AddNum(out, "RP_SCRIT_PCT", n); return end
    n = s:match("chance to get a critical strike by (%d+)%%") or s:match("golpe cr.-tico.-(%d+)%%")
    if n then AddNum(out, "RP_CRIT_PCT", n); return end
    n = s:match("chance to hit with spells by (%d+)%%") or s:match("golpe con hechizos.-(%d+)%%")
    if n then AddNum(out, "RP_SHIT_PCT", n); return end
    n = s:match("chance to hit by (%d+)%%") or s:match("probabilidad de golpe.-(%d+)%%")
    if n then AddNum(out, "RP_HIT_PCT", n); return end
    n = s:match("chance to dodge an attack by (%d+)%%") or s:match("esquivar.-(%d+)%%")
    if n then AddNum(out, "RP_DODGE_PCT", n); return end
    n = s:match("chance to parry an attack by (%d+)%%") or s:match("parar.-(%d+)%%")
    if n then AddNum(out, "RP_PARRY_PCT", n); return end
    n = s:match("chance to block attacks with a shield by (%d+)%%") or s:match("bloquear.-(%d+)%%")
    if n then AddNum(out, "RP_BLOCK_PCT", n); return end
    n = s:match("block value of your shield by (%d+)") or s:match("valor de bloqueo.-(%d+)")
    if n then AddNum(out, "RP_BLOCK_VAL", n); return end
    n = s:match("increased defense %+(%d+)") or s:match("defensa aumentada %+(%d+)")
    if n then AddNum(out, "RP_DEF", n); return end

    -- MP5
    n = s:match("restores (%d+) mana per 5 sec") or s:match("restaura (%d+) p%.? de man.- cada 5")
    if n then AddNum(out, "RP_MP5", n); return end

    -- Attack Power / Ranged AP
    n = s:match("ranged attack power by (%d+)") or s:match("poder de ataque a distancia.-(%d+)")
    if n then AddNum(out, "RP_RAP", n); return end
    n = s:match("attack power by (%d+)") or s:match("(%d+) attack power") or s:match("poder de ataque.-(%d+)")
    if n then AddNum(out, "RP_AP", n); return end

    -- School spell damage
    n = s:match("fire spells and effects by up to (%d+)") or s:match("hechizos y efectos de fuego.-(%d+)")
    if n then AddNum(out, "RP_SCHOOL_FIRE", n); return end
    n = s:match("frost spells and effects by up to (%d+)") or s:match("hechizos y efectos de escarcha.-(%d+)")
    if n then AddNum(out, "RP_SCHOOL_FROST", n); return end
    n = s:match("shadow spells and effects by up to (%d+)") or s:match("hechizos y efectos de sombras?.-(%d+)")
    if n then AddNum(out, "RP_SCHOOL_SHADOW", n); return end
    n = s:match("nature spells and effects by up to (%d+)") or s:match("hechizos y efectos de naturaleza.-(%d+)")
    if n then AddNum(out, "RP_SCHOOL_NATURE", n); return end
    n = s:match("arcane spells and effects by up to (%d+)") or s:match("hechizos y efectos arcanos?.-(%d+)")
    if n then AddNum(out, "RP_SCHOOL_ARCANE", n); return end

    -- Combined spell power & healing
    n = s:match("damage and healing done by magical spells and effects by up to (%d+)")
        or s:match("da.-o y la sanaci.-n.-(%d+)")
    if n then AddNum(out, "RP_SP", n); return end
    n = s:match("healing done by spells and effects by up to (%d+)") or s:match("sanaci.-n.-(%d+)")
    if n then AddNum(out, "RP_HEAL", n); return end
end

local function ScanTooltipStats(itemLink)
    if not itemLink then return {} end
    local cached = tipStatCache[itemLink]
    if cached then return cached end
    local out = {}
    if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, itemLink)
        if ok and data and type(data.lines) == "table" then
            for i = 1, #data.lines do
                local ln = data.lines[i]
                if ln then
                    if ln.leftText then ParseTooltipLine(ln.leftText, out) end
                    if ln.rightText then ParseTooltipLine(ln.rightText, out) end
                end
            end
        end
    else
        local tip = EnsureScanTip()
        if tip and tip.SetHyperlink and tip.ClearLines then
            pcall(tip.ClearLines, tip)
            pcall(tip.SetHyperlink, tip, itemLink)
            local name = tip:GetName()
            local num = (tip.NumLines and tip:NumLines()) or 0
            for i = 1, num do
                local lf = _G[name .. "TextLeft" .. i]
                local rf = _G[name .. "TextRight" .. i]
                if lf and lf.GetText then ParseTooltipLine(lf:GetText(), out) end
                if rf and rf.GetText then ParseTooltipLine(rf:GetText(), out) end
            end
        end
    end
    tipStatCache[itemLink] = out
    return out
end

function AL.ParseTooltipStats(itemLink)
    return ScanTooltipStats(itemLink)
end

function AL.CanUseItem(itemLink)
    if not itemLink or not IsEquippableCompat(itemLink) then return false end
    local _, _, _, _, minLvl, _, _, _, equipLoc, _, _, classID, subClassID = GetItemInfoCompat(itemLink)
    if not equipLoc or not EQUIP_SLOTS[equipLoc] then return false end

    local pLvl = UnitLevel("player") or 1
    if minLvl and minLvl > pLvl then return false end

    local cls = select(2, UnitClass("player")) or "WARRIOR"

    -- Armor usability (1=Cloth, 2=Leather, 3=Mail, 4=Plate, 6=Shield, 7=Libram, 8=Idol, 9=Totem)
    if classID == 4 then
        if subClassID == 2 then
            if cls == "MAGE" or cls == "PRIEST" or cls == "WARLOCK" then return false end
        elseif subClassID == 3 then
            local canMail = (cls == "WARRIOR" or cls == "PALADIN")
                or ((cls == "HUNTER" or cls == "SHAMAN") and pLvl >= 40)
            if not canMail then return false end
        elseif subClassID == 4 then
            if not ((cls == "WARRIOR" or cls == "PALADIN") and pLvl >= 40) then return false end
        elseif subClassID == 6 then
            if cls ~= "WARRIOR" and cls ~= "PALADIN" and cls ~= "SHAMAN" then return false end
        elseif subClassID == 7 then
            if cls ~= "PALADIN" then return false end
        elseif subClassID == 8 then
            if cls ~= "DRUID" then return false end
        elseif subClassID == 9 then
            if cls ~= "SHAMAN" then return false end
        end
    elseif classID == 2 then
        local allowed = CLASS_WEAPONS[cls]
        if allowed and not allowed[subClassID] then return false end
    end

    return true
end

function AL.ScoreItem(itemLink)
    if not itemLink then return 0 end
    local _, _, quality, itemLevel, _, _, _, _, equipLoc, _, _, classID, subClassID = GetItemInfoCompat(itemLink)
    if not equipLoc then return 0 end

    local pKey = AL.GetProfileKey()
    local weights = PROFILES[pKey] or PROFILES.WARRIOR_ARMS
    local stats = GetItemStatsCompat(itemLink)
    local tipStats = ScanTooltipStats(itemLink)
    local score = 0

    if type(stats) == "table" then
        for statKey, val in pairs(stats) do
            local w = weights[statKey]
            if w and type(val) == "number" then
                score = score + (val * w)
            end
        end
    end

    -- Add parsed Classic/Forever Equip: & weapon DPS/speed bonuses (avoid double-counting DPS)
    if type(tipStats) == "table" then
        for statKey, val in pairs(tipStats) do
            if statKey == "RP_SPEED" then
                if equipLoc == "INVTYPE_2HWEAPON" and weights.RP_2H_SPEED and val > 2.8 then
                    score = score + ((val - 2.8) * weights.RP_2H_SPEED)
                end
            elseif statKey == "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" then
                if not (type(stats) == "table" and stats[statKey]) then
                    local w = weights[statKey]
                    if w then score = score + (val * w) end
                end
            else
                local w = weights[statKey]
                if w and type(val) == "number" then
                    score = score + (val * w)
                end
            end
        end
    end

    -- Fallback tiny score from itemLevel + quality so low-level white/green armor with zero stats still evaluates sanely
    if score <= 0 and itemLevel and itemLevel > 0 then
        score = itemLevel * 0.15 + ((quality or 1) * 0.5)
    end

    -- Gentle penalty if a plate/mail/leather melee/tank wears cloth (unless it's a healer/caster spec)
    local isPhysical = (pKey == "WARRIOR_ARMS" or pKey == "WARRIOR_FURY" or pKey == "WARRIOR_TANK"
        or pKey == "PALADIN_RET" or pKey == "PALADIN_TANK" or pKey == "ROGUE" or pKey == "HUNTER"
        or pKey == "DRUID_CAT" or pKey == "DRUID_BEAR" or pKey == "SHAMAN_ENH")
    if isPhysical and classID == 4 and subClassID == 1 and equipLoc ~= "INVTYPE_CLOAK" then
        score = score * 0.60
    end

    return score
end

-- Returns: isUpgrade, pctGain, targetSlot, curLink, newScore, curScore
function AL.EvaluateUpgrade(itemLink)
    if not AL.CanUseItem(itemLink) then return false end
    local _, _, _, _, _, _, _, _, equipLoc = GetItemInfoCompat(itemLink)
    local slots = EQUIP_SLOTS[equipLoc]
    if not slots then return false end

    local newScore = AL.ScoreItem(itemLink)
    if newScore <= 0 then return false end

    -- Avoid suggesting off-hands/shields if player currently wields a 2H weapon (unless it beats the 2H)
    if equipLoc == "INVTYPE_SHIELD" or equipLoc == "INVTYPE_HOLDABLE" or equipLoc == "INVTYPE_WEAPONOFFHAND" then
        local mhLink = GetInventoryItemLink("player", 16)
        if mhLink then
            local mhLoc = select(9, GetItemInfoCompat(mhLink))
            if mhLoc == "INVTYPE_2HWEAPON" then
                return false
            end
        end
    end

    -- 2H weapon compares against combined MainHand + OffHand
    if equipLoc == "INVTYPE_2HWEAPON" then
        local mhLink = GetInventoryItemLink("player", 16)
        local ohLink = GetInventoryItemLink("player", 17)
        local curScore = (mhLink and AL.ScoreItem(mhLink) or 0) + (ohLink and AL.ScoreItem(ohLink) or 0)
        if curScore <= 0 then
            return true, 100, 16, mhLink, newScore, 0
        end
        local pct = math.floor(((newScore - curScore) / curScore) * 100 + 0.5)
        return (pct >= 3), pct, 16, mhLink, newScore, curScore
    end

    -- Standard 1-slot or 2-slot (Rings / Trinkets): pick the weaker equipped slot
    local bestSlot, worstCurScore, worstCurLink = slots[1], math.huge, nil
    for _, slotID in ipairs(slots) do
        local eqLink = GetInventoryItemLink("player", slotID)
        if not eqLink then
            return true, 100, slotID, nil, newScore, 0
        end
        local eqScore = AL.ScoreItem(eqLink)
        if eqScore < worstCurScore then
            worstCurScore = eqScore
            worstCurLink = eqLink
            bestSlot = slotID
        end
    end

    if worstCurScore <= 0 then
        return true, 100, bestSlot, worstCurLink, newScore, 0
    end
    local pct = math.floor(((newScore - worstCurScore) / worstCurScore) * 100 + 0.5)
    return (pct >= 3), pct, bestSlot, worstCurLink, newScore, worstCurScore
end

-- =============================================================================
-- Bag Upgrade Watcher (detects newly acquired upgrades; combat-safe queue)
-- =============================================================================
local knownBagCounts = {}
local baselineReady = false
local dismissedItems = {}
local pendingQueue = {}
local queuedSet = {}

local function ExtractItemID(link)
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("item:(%d+)"))
end

local function SnapshotBags()
    local counts = {}
    for bag = 0, 4 do
        local n = GetBagNumSlots(bag)
        for slot = 1, n do
            local link = GetBagItemLink(bag, slot)
            local id = ExtractItemID(link)
            if id then
                counts[id] = (counts[id] or 0) + 1
            end
        end
    end
    return counts
end

function AL.FindItemInBags(itemID)
    for bag = 0, 4 do
        local n = GetBagNumSlots(bag)
        for slot = 1, n do
            local link = GetBagItemLink(bag, slot)
            if ExtractItemID(link) == itemID then
                return bag, slot, link
            end
        end
    end
    return nil, nil, nil
end

function AL.DismissItem(itemID)
    WF.Log("ARMORY", "DISMISS itemID=" .. tostring(itemID))
    if itemID then
        dismissedItems[itemID] = true
        queuedSet[itemID] = nil
    end
    if #pendingQueue > 0 and pendingQueue[1].itemID == itemID then
        table.remove(pendingQueue, 1)
    end
    AL.ProcessQueue()
end

function AL.EquipCurrent()
    local entry = pendingQueue[1]
    if not entry then return end
    WF.Log("ARMORY", string.format("EQUIP itemID=%s '%s' +%s%%", tostring(entry.itemID), tostring(entry.name), tostring(entry.pct)))
    if InCombatLockdown and InCombatLockdown() then
        WF.Print(WF.L("Cannot swap gear in combat — try again right after combat.", "No puedes cambiar equipo en combate — inténtalo justo al salir."))
        return
    end
    local bag, slot, link = AL.FindItemInBags(entry.itemID)
    if bag and slot then
        local tgtSlot = entry.equipSlot
        local equippedExact = false
        local cursorBusy = (CursorHasItem and CursorHasItem()) and true or false
        if (not cursorBusy) and tgtSlot and EquipCursorItem and ((C_Container and C_Container.PickupContainerItem) or PickupContainerItem) then
            local okP = pcall((C_Container and C_Container.PickupContainerItem) or PickupContainerItem, bag, slot)
            if okP and (not CursorHasItem or CursorHasItem()) then
                local okE = pcall(EquipCursorItem, tgtSlot)
                if okE and not (CursorHasItem and CursorHasItem()) then
                    equippedExact = true
                elseif ClearCursor then
                    pcall(ClearCursor)
                end
            elseif ClearCursor then
                pcall(ClearCursor)
            end
        end
        if not equippedExact then
            if C_Container and C_Container.UseContainerItem then
                pcall(C_Container.UseContainerItem, bag, slot)
            elseif UseContainerItem then
                pcall(UseContainerItem, bag, slot)
            elseif EquipItemByName and link then
                pcall(EquipItemByName, link)
            end
        end
    end
    queuedSet[entry.itemID] = nil
    table.remove(pendingQueue, 1)
    C_Timer.After(0.25, function() AL.ProcessQueue() end)
end

function AL.ProcessQueue()
    if not (WF.db and WF.db.armoryLens) then
        if WF.ArmoryPopup then WF.ArmoryPopup.Hide() end
        return
    end
    if InCombatLockdown and InCombatLockdown() then return end

    -- Prune entries no longer in bags or no longer upgrades
    while #pendingQueue > 0 do
        local top = pendingQueue[1]
        local bag, slot, liveLink = AL.FindItemInBags(top.itemID)
        if not (bag and slot and liveLink) or dismissedItems[top.itemID] then
            queuedSet[top.itemID] = nil
            table.remove(pendingQueue, 1)
        else
            local isUpg, pct, slotID = AL.EvaluateUpgrade(liveLink)
            if not isUpg then
                queuedSet[top.itemID] = nil
                table.remove(pendingQueue, 1)
            else
                top.bag = bag
                top.slot = slot
                top.link = liveLink
                top.pct = pct
                top.equipSlot = slotID
                break
            end
        end
    end

    if #pendingQueue > 0 then
        if WF.ArmoryPopup then WF.ArmoryPopup.ShowEntry(pendingQueue[1], #pendingQueue) end
    else
        if WF.ArmoryPopup then WF.ArmoryPopup.Hide() end
    end
end

local function ScanNewBagItems()
    if not baselineReady then return end
    local cur = SnapshotBags()
    if WF.db and WF.db.armoryLens then
        for bag = 0, 4 do
            local n = GetBagNumSlots(bag)
            for slot = 1, n do
                local link = GetBagItemLink(bag, slot)
                local id = ExtractItemID(link)
                if id and (cur[id] or 0) > (knownBagCounts[id] or 0) then
                    if not dismissedItems[id] and not queuedSet[id] then
                        local isUpg, pct, slotID, _, newSc, curSc = AL.EvaluateUpgrade(link)
                        if isUpg then
                            local name, _, quality, _, _, _, _, _, equipLoc, icon, _, _, _, bindType = GetItemInfoCompat(link)
                            WF.Log("ARMORY", string.format("UPGRADE profile=%s item=%d '%s' +%d%% (%.1f vs %.1f) slot=%s",
                                AL.GetProfileKey(), id, tostring(name), tonumber(pct) or 0,
                                tonumber(newSc) or 0, tonumber(curSc) or 0, tostring(slotID)))
                            queuedSet[id] = true
                            pendingQueue[#pendingQueue + 1] = {
                                itemID    = id,
                                link      = link,
                                name      = name or link,
                                quality   = quality or 1,
                                icon      = icon,
                                equipLoc  = equipLoc,
                                equipSlot = slotID,
                                isBoE     = (bindType == 2),
                                pct       = pct,
                                bag       = bag,
                                slot      = slot,
                            }
                        end
                    end
                end
            end
        end
    end
    knownBagCounts = cur
    AL.ProcessQueue()
end

local bagScanPending = false
local bagWatcher = CreateFrame("Frame")
bagWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
bagWatcher:RegisterEvent("BAG_UPDATE_DELAYED")
bagWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
bagWatcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        if not baselineReady then
            C_Timer.After(1.6, function()
                knownBagCounts = SnapshotBags()
                baselineReady = true
            end)
        end
    elseif event == "BAG_UPDATE_DELAYED" then
        if not bagScanPending then
            bagScanPending = true
            C_Timer.After(0.30, function()
                bagScanPending = false
                ScanNewBagItems()
            end)
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if #pendingQueue > 0 then
            C_Timer.After(0.35, function() AL.ProcessQueue() end)
        end
    end
end)

WF.On("OPTIONS_CHANGED", function()
    if not (WF.db and WF.db.armoryLens) then
        if WF.ArmoryPopup then WF.ArmoryPopup.Hide() end
    end
end)

-- =============================================================================
-- Quest Reward Upgrade Badge (pairs with Automation.lua's +Gold badge!)
-- =============================================================================
local bestUpgBadge = nil

function AL.HighlightQuestRewards(numChoices)
    if bestUpgBadge then bestUpgBadge:Hide() end
    if not (WF.db and WF.db.armoryLens) then return end
    if not numChoices or numChoices <= 1 then return end

    local bestIdx, bestPct = nil, 0
    for i = 1, numChoices do
        local link = GetQuestItemLink and GetQuestItemLink("choice", i)
        if link then
            local isUpg, pct = AL.EvaluateUpgrade(link)
            if isUpg and pct and pct > bestPct then
                bestPct = pct
                bestIdx = i
            end
        end
    end

    if not bestIdx then return end
    local btn = _G["QuestInfoRewardsFrameQuestInfoItem" .. bestIdx] or _G["QuestInfoItem" .. bestIdx]
    if not btn then return end

    if not bestUpgBadge then
        bestUpgBadge = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        bestUpgBadge:SetSize(46, 15)
        bestUpgBadge:SetFrameLevel(btn:GetFrameLevel() + 12)
        WF.Theme.StyleBox(bestUpgBadge, { 0.04, 0.16, 0.08, 0.95 }, { 0.28, 0.94, 0.54, 0.98 }, 0.96)
        local lbl = bestUpgBadge:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(lbl, 9, "OUTLINE")
        lbl:SetPoint("CENTER", 0, 0)
        lbl:SetTextColor(0.38, 1.00, 0.62)
        bestUpgBadge.lbl = lbl
    end

    bestUpgBadge:SetParent(btn)
    bestUpgBadge:ClearAllPoints()
    bestUpgBadge:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
    bestUpgBadge.lbl:SetText(bestPct >= 100 and WF.L("NEW", "NUEVO") or string.format("+%d%%", bestPct))
    bestUpgBadge:Show()
end

-- =============================================================================
-- Green Upgrade Up-Arrow Overlay on Bag Item Slots (works even after Dismiss!)
-- =============================================================================
local UP_ARROW_TEX = "Interface\\AddOns\\Runepath\\Media\\trail_chevron.png"
local upgradeCache = {} -- [itemLink] = boolean
local upgradeInfoCache = {} -- [itemLink] = { isUpg, pct, slot, newSc, curSc, isBoE }

local function ClearUpgradeCache()
    wipe(upgradeCache)
    wipe(upgradeInfoCache)
end

local function GetUpgradeInfoCached(link)
    if not link then return nil end
    local cached = upgradeInfoCache[link]
    if cached ~= nil then return cached or nil end
    local isUpg, pct, slotID, curLink, newSc, curSc = AL.EvaluateUpgrade(link)
    if not newSc or newSc <= 0 then
        upgradeInfoCache[link] = false
        return nil
    end
    local _, _, _, _, _, _, _, _, _, _, _, _, _, bindType = GetItemInfoCompat(link)
    local rec = {
        isUpg   = isUpg and true or false,
        pct     = pct,
        slotID  = slotID,
        curLink = curLink,
        newSc   = newSc,
        curSc   = curSc,
        isBoE   = (bindType == 2),
    }
    upgradeInfoCache[link] = rec
    upgradeCache[link] = isUpg and true or false
    return rec
end

local function IsUpgradeCached(link)
    if not link then return false end
    local cached = upgradeCache[link]
    if cached ~= nil then return cached end
    local isUpg = AL.EvaluateUpgrade(link) and true or false
    upgradeCache[link] = isUpg
    return isUpg
end

local function UpdateSlotArrow(btn, bag, slot)
    if not btn then return end
    local enabled = WF.db and WF.db.armoryLens
    local show = false
    if enabled and bag ~= nil and slot ~= nil then
        local link = GetBagItemLink(bag, slot)
        if link and IsUpgradeCached(link) then
            show = true
        end
    end

    if show then
        if not btn._wfArmoryUp then
            local wrap = CreateFrame("Frame", nil, btn)
            wrap:SetSize(16, 16)
            wrap:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
            wrap:SetFrameLevel((btn:GetFrameLevel() or 1) + 8)

            local sh = wrap:CreateTexture(nil, "ARTWORK", nil, 0)
            sh:SetTexture(UP_ARROW_TEX)
            sh:SetSize(15, 15)
            sh:SetPoint("CENTER", 0, -1)
            sh:SetVertexColor(0.0, 0.0, 0.0, 0.85)

            local fg = wrap:CreateTexture(nil, "OVERLAY", nil, 1)
            fg:SetTexture(UP_ARROW_TEX)
            fg:SetSize(13, 13)
            fg:SetPoint("CENTER", 0, 0)
            fg:SetVertexColor(0.22, 1.00, 0.45, 1.0)

            btn._wfArmoryUp = wrap
        end
        btn._wfArmoryUp:Show()
    elseif btn._wfArmoryUp then
        btn._wfArmoryUp:Hide()
    end
end

function AL.RefreshBagArrows()
    -- 1. Combined Backpack (Retail / Forever modern bags)
    local combined = _G.ContainerFrameCombinedBags
    if combined and combined.IsShown and combined:IsShown() then
        if type(combined.EnumerateValidItems) == "function" then
            local ok, iter, state, init = pcall(combined.EnumerateValidItems, combined)
            if ok and type(iter) == "function" then
                for _, btn in iter, state, init do
                    if btn then
                        local bag = btn.GetBagID and btn:GetBagID()
                        local slot = btn.GetID and btn:GetID()
                        UpdateSlotArrow(btn, bag, slot)
                    end
                end
            end
        elseif type(combined.Items) == "table" then
            for _, btn in ipairs(combined.Items) do
                if btn and btn.IsShown and btn:IsShown() then
                    local bag = btn.GetBagID and btn:GetBagID()
                    local slot = btn.GetID and btn:GetID()
                    UpdateSlotArrow(btn, bag, slot)
                end
            end
        end
    end

    -- 2. Individual Classic/Forever ContainerFrames (1..13)
    for f = 1, 13 do
        local cf = _G["ContainerFrame" .. f]
        if cf and cf.IsShown and cf:IsShown() then
            local bagID = cf.GetID and cf:GetID()
            local size = cf.size or (bagID and GetBagNumSlots(bagID)) or 0
            for s = 1, size do
                local btn = _G["ContainerFrame" .. f .. "Item" .. s]
                if btn then
                    local slot = btn.GetID and btn:GetID()
                    UpdateSlotArrow(btn, bagID, slot)
                end
            end
        end
    end
end

local arrowHooksDone = false
local function EnsureBagHooks()
    if arrowHooksDone then return end
    arrowHooksDone = true
    if _G.ContainerFrameCombinedBags and _G.ContainerFrameCombinedBags.UpdateItems and hooksecurefunc then
        hooksecurefunc(_G.ContainerFrameCombinedBags, "UpdateItems", function()
            AL.RefreshBagArrows()
        end)
    end
    if type(_G.ContainerFrame_Update) == "function" and hooksecurefunc then
        hooksecurefunc("ContainerFrame_Update", function()
            AL.RefreshBagArrows()
        end)
    end
end

local arrowRefreshPending = false
local equipWatcher = CreateFrame("Frame")
equipWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
equipWatcher:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
equipWatcher:RegisterEvent("PLAYER_LEVEL_UP")
equipWatcher:RegisterEvent("PLAYER_TALENT_UPDATE")
equipWatcher:RegisterEvent("BAG_UPDATE_DELAYED")
equipWatcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        EnsureBagHooks()
        ClearUpgradeCache()
        C_Timer.After(0.5, AL.RefreshBagArrows)
    elseif event == "PLAYER_EQUIPMENT_CHANGED" or event == "PLAYER_LEVEL_UP" or event == "PLAYER_TALENT_UPDATE" then
        if event == "PLAYER_TALENT_UPDATE" then InvalidateTalentCache() end
        ClearUpgradeCache()
        if not arrowRefreshPending then
            arrowRefreshPending = true
            C_Timer.After(0.20, function()
                arrowRefreshPending = false
                AL.RefreshBagArrows()
            end)
        end
    elseif event == "BAG_UPDATE_DELAYED" then
        if not arrowRefreshPending then
            arrowRefreshPending = true
            C_Timer.After(0.20, function()
                arrowRefreshPending = false
                AL.RefreshBagArrows()
            end)
        end
    end
end)

WF.On("OPTIONS_CHANGED", function()
    ClearUpgradeCache()
    AL.RefreshBagArrows()
end)

-- =============================================================================
-- Original Runepath Tooltip Comparison Line (works on bags, vendors, loot, AH, chat)
-- =============================================================================
local function AddRunepathTooltipLine(tooltip, itemLink)
    if not (tooltip and itemLink and WF.db and WF.db.armoryLens) then return end
    if not (tooltip.GetItem and tooltip.AddLine) then return end
    if not AL.CanUseItem(itemLink) then return end
    local info = GetUpgradeInfoCached(itemLink)
    if not info or info.pct == nil then return end

    local roleLbl = AL.GetProfileLabel()
    local pct = info.pct
    if info.isUpg then
        local gainTxt = (pct >= 100) and WF.L("NEW", "NUEVO") or string.format("+%d%%", pct)
        local boeTag = info.isBoE and ("  |cFFFFB844[BoE]|r") or ""
        tooltip:AddLine(string.format("|cFFE0B450Runepath|r · %s: |cFF44FF88%s|r%s", roleLbl, gainTxt, boeTag))
    elseif pct <= -1 then
        tooltip:AddLine(string.format("|cFF8892A0Runepath · %s: %d%%|r", roleLbl, pct))
    end
end

local tooltipHooked = false
local function EnsureTooltipHooks()
    if tooltipHooked then return end
    tooltipHooked = true
    if _G.TooltipDataProcessor and _G.Enum and _G.Enum.TooltipDataType and _G.TooltipDataProcessor.AddTooltipPostCall then
        pcall(_G.TooltipDataProcessor.AddTooltipPostCall, _G.Enum.TooltipDataType.Item, function(tip)
            if not (tip and tip.GetItem) then return end
            local ok, _, link = pcall(tip.GetItem, tip)
            if ok and type(link) == "string" and not (WF.IsSecret and WF.IsSecret(link)) then
                AddRunepathTooltipLine(tip, link)
            end
        end)
    else
        local tips = { _G.GameTooltip, _G.ItemRefTooltip, _G.ShoppingTooltip1, _G.ShoppingTooltip2 }
        for _, tip in ipairs(tips) do
            if tip and tip.HookScript then
                pcall(tip.HookScript, tip, "OnTooltipSetItem", function(self)
                    local ok, _, link = pcall(self.GetItem, self)
                    if ok and type(link) == "string" and not (WF.IsSecret and WF.IsSecret(link)) then
                        AddRunepathTooltipLine(self, link)
                    end
                end)
            end
        end
    end
end
EnsureTooltipHooks()

-- =============================================================================
-- Role Override & /rp armory Test Suite
-- =============================================================================
function AL.SetRoleOverride(role)
    role = (type(role) == "string" and role:lower()) or "auto"
    if role ~= "auto" and role ~= "dps" and role ~= "tank" and role ~= "heal" then
        role = "auto"
    end
    if WF.db then WF.db.armoryRole = role end
    ClearUpgradeCache()
    AL.RefreshBagArrows()
    AL.ProcessQueue()
    WF.Print(string.format(
        WF.L("ArmoryLens role: |cFFE0B450%s|r -> |cFF44FF88%s|r",
             "Rol de ArmoryLens: |cFFE0B450%s|r -> |cFF44FF88%s|r"),
        role:upper(), AL.GetProfileLabel()
    ))
end

function AL.CycleRoleOverride()
    local cur = (WF.db and WF.db.armoryRole) or "auto"
    local order = { "auto", "dps", "tank", "heal" }
    local nextRole = "auto"
    for i = 1, #order do
        if order[i] == cur then
            nextRole = order[(i % #order) + 1]
            break
        end
    end
    AL.SetRoleOverride(nextRole)
end

function AL.InspectItem(link)
    if not link then return nil end
    local name = GetItemInfoCompat(link)
    local raw = GetItemStatsCompat(link) or {}
    local tip = ScanTooltipStats(link) or {}
    local isUpg, pct, slotID, curLink, newSc, curSc = AL.EvaluateUpgrade(link)
    return {
        name    = name or link,
        profile = AL.GetProfileLabel(),
        raw     = raw,
        tip     = tip,
        isUpg   = isUpg,
        pct     = pct,
        slotID  = slotID,
        curLink = curLink,
        newSc   = newSc,
        curSc   = curSc,
    }
end

function AL.PrintBagScan()
    local found = 0
    WF.Print(string.format("ArmoryLens [%s] (override=%s):", AL.GetProfileLabel(), tostring((WF.db and WF.db.armoryRole) or "auto")))
    for bag = 0, 4 do
        local n = GetBagNumSlots(bag)
        for slot = 1, n do
            local link = GetBagItemLink(bag, slot)
            if link then
                local isUpg, pct, slotID, _, newSc, curSc = AL.EvaluateUpgrade(link)
                if isUpg then
                    found = found + 1
                    local tip = ScanTooltipStats(link)
                    local tipN = 0
                    for _ in pairs(tip) do tipN = tipN + 1 end
                    WF.Print(string.format("  +%d%% %s (slot %s | %.1f vs %.1f | Equip lines=%d)",
                        pct or 0, link, tostring(slotID), newSc or 0, curSc or 0, tipN))
                end
            end
        end
    end
    if found == 0 then
        WF.Print(WF.L("  No upgrades found in bags.", "  No hay mejoras en tus bolsas."))
    end
end

function AL.HandleSlash(sub)
    local s = (sub or ""):match("^%s*(.-)%s*$") or ""
    local low = s:lower()
    if low == "" or low == "status" then
        InvalidateTalentCache()
        local t1, t2, t3, src = ReadTalentPoints()
        local role = (WF.db and WF.db.armoryRole) or "auto"
        WF.Print(string.format("ArmoryLens 2.0 | Profile: |cFF44FF88%s|r | Talents: %d/%d/%d (%s) | Role: |cFFE0B450%s|r",
            AL.GetProfileLabel(), t1, t2, t3, src, role:upper()))
        WF.Print("  /rp armory role <auto|dps|tank|heal>  — switch evaluation role")
        WF.Print("  /rp armory scan                       — list all bag upgrades + scores")
        WF.Print("  /rp armory test <itemLink>            — inspect Equip: stats & score breakdown")
        WF.Print("  /rp armory demo                       — preview upgrade card on bag/equipped item")
        return
    end
    local newRole = low:match("^role%s+(%a+)$")
    if newRole then
        AL.SetRoleOverride(newRole)
        return
    end
    if low == "scan" then
        AL.PrintBagScan()
        return
    end
    if low:sub(1, 4) == "test" then
        local link = s:match("(|c%x+|Hitem:.-|h%[.-%]|h|r)")
        if not link and GameTooltip and GameTooltip.GetItem then
            local ok, _, hLink = pcall(GameTooltip.GetItem, GameTooltip)
            if ok and type(hLink) == "string" and not (WF.IsSecret and WF.IsSecret(hLink)) then
                link = hLink
            end
        end
        if not link then
            -- Fallback: test equipped main-hand or chest so user sees live breakdown instantly!
            link = GetInventoryItemLink("player", 16) or GetInventoryItemLink("player", 5)
        end
        if not link then
            WF.Print("Usage: /rp armory test [Shift-click itemLink] (or hover an item)")
            return
        end
        local info = AL.InspectItem(link)
        WF.Print(string.format("ArmoryTest [%s] -> %s", info.profile, info.name))
        local rawParts, tipParts = {}, {}
        for k, v in pairs(info.raw) do rawParts[#rawParts + 1] = tostring(k):gsub("ITEM_MOD_", ""):gsub("_SHORT", "") .. "=" .. tostring(v) end
        for k, v in pairs(info.tip) do tipParts[#tipParts + 1] = tostring(k):gsub("RP_", "") .. "=" .. tostring(v) end
        WF.Print("  Base stats: " .. (#rawParts > 0 and table.concat(rawParts, ", ") or "none"))
        WF.Print("  Equip/Tip:  " .. (#tipParts > 0 and table.concat(tipParts, ", ") or "none"))
        WF.Print(string.format("  Score: %.1f vs %.1f (%s%d%%)", info.newSc or 0, info.curSc or 0, (info.pct or 0) >= 0 and "+" or "", info.pct or 0))
        return
    end
    if low == "demo" then
        local bestEntry = nil
        for bag = 0, 4 do
            local n = GetBagNumSlots(bag)
            for slot = 1, n do
                local link = GetBagItemLink(bag, slot)
                if link then
                    local isUpg, pct, slotID = AL.EvaluateUpgrade(link)
                    if isUpg and (not bestEntry or pct > bestEntry.pct) then
                        local name, _, quality, _, _, _, _, _, equipLoc, icon, _, _, _, bindType = GetItemInfoCompat(link)
                        bestEntry = {
                            itemID = ExtractItemID(link), link = link, name = name or link,
                            quality = quality or 1, icon = icon, equipLoc = equipLoc,
                            equipSlot = slotID, isBoE = (bindType == 2), pct = pct, bag = bag, slot = slot,
                        }
                    end
                end
            end
        end
        if not bestEntry then
            local eqLink = GetInventoryItemLink("player", 16) or GetInventoryItemLink("player", 5)
            if eqLink then
                local name, _, quality, _, _, _, _, _, equipLoc, icon = GetItemInfoCompat(eqLink)
                bestEntry = {
                    itemID = ExtractItemID(eqLink), link = eqLink, name = name or eqLink,
                    quality = quality or 2, icon = icon, equipLoc = equipLoc,
                    isBoE = false, pct = 12,
                }
            end
        end
        if bestEntry and WF.ArmoryPopup and WF.ArmoryPopup.ShowEntry then
            WF.ArmoryPopup.ShowEntry(bestEntry, 1)
            WF.Print("ArmoryPopup preview opened (click the role pill at the top to cycle Auto/DPS/Tank/Heal!).")
        end
        return
    end
    AL.HandleSlash("")
end
