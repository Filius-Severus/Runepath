-- =============================================================================
-- Runepath // ArmoryLens
-- 100% original class & spec-aware gear upgrade advisor + quest reward scorer.
--   * Detects class & active talent role automatically across all 9 classes
--   * Strict armor/weapon/level usability rules (e.g. Mail/Plate at Lv 40+)
--   * Evaluates newly looted bag items (combat-safe queue) & quest choices
-- =============================================================================

local _, WF = ...

local AL = {}
WF.ArmoryLens = AL

-- Stat weight profiles per class & talent role
local PROFILES = {
    WARRIOR_DPS = {
        ITEM_MOD_STRENGTH_SHORT = 2.4, ITEM_MOD_AGILITY_SHORT = 1.6, ITEM_MOD_STAMINA_SHORT = 1.2,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.8, ITEM_MOD_HIT_RATING_SHORT = 2.0,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.5, RESISTANCE0_NAME = 0.08,
    },
    WARRIOR_TANK = {
        ITEM_MOD_STAMINA_SHORT = 2.6, ITEM_MOD_STRENGTH_SHORT = 1.6, ITEM_MOD_AGILITY_SHORT = 1.4,
        ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 2.4, ITEM_MOD_DODGE_RATING_SHORT = 2.0,
        ITEM_MOD_PARRY_RATING_SHORT = 2.0, ITEM_MOD_BLOCK_RATING_SHORT = 1.8,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 4.2, RESISTANCE0_NAME = 0.25,
    },
    PALADIN_DPS = {
        ITEM_MOD_STRENGTH_SHORT = 2.3, ITEM_MOD_STAMINA_SHORT = 1.3, ITEM_MOD_AGILITY_SHORT = 1.2,
        ITEM_MOD_INTELLECT_SHORT = 0.8, ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.7,
        ITEM_MOD_SPELL_POWER_SHORT = 0.8, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.2, RESISTANCE0_NAME = 0.08,
    },
    PALADIN_TANK = {
        ITEM_MOD_STAMINA_SHORT = 2.5, ITEM_MOD_INTELLECT_SHORT = 1.3, ITEM_MOD_STRENGTH_SHORT = 1.3,
        ITEM_MOD_SPELL_POWER_SHORT = 1.5, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 2.2,
        ITEM_MOD_DODGE_RATING_SHORT = 1.8, ITEM_MOD_BLOCK_RATING_SHORT = 1.9,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 4.0, RESISTANCE0_NAME = 0.25,
    },
    PALADIN_HEAL = {
        ITEM_MOD_INTELLECT_SHORT = 2.2, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.2, ITEM_MOD_SPELL_POWER_SHORT = 2.0,
        ITEM_MOD_MANA_REGENERATION_SHORT = 2.4, ITEM_MOD_CRIT_RATING_SHORT = 1.5,
        ITEM_MOD_STAMINA_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.7, RESISTANCE0_NAME = 0.05,
    },
    HUNTER = {
        ITEM_MOD_AGILITY_SHORT = 2.6, ITEM_MOD_RANGED_ATTACK_POWER_SHORT = 1.15, ITEM_MOD_ATTACK_POWER_SHORT = 1.0,
        ITEM_MOD_STAMINA_SHORT = 1.1, ITEM_MOD_INTELLECT_SHORT = 0.8, ITEM_MOD_CRIT_RATING_SHORT = 1.9,
        ITEM_MOD_HIT_RATING_SHORT = 2.0, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.8, RESISTANCE0_NAME = 0.06,
    },
    ROGUE = {
        ITEM_MOD_AGILITY_SHORT = 2.5, ITEM_MOD_STRENGTH_SHORT = 1.2, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.8, ITEM_MOD_HIT_RATING_SHORT = 2.0,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.5, RESISTANCE0_NAME = 0.06,
    },
    PRIEST_SHADOW = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.4, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.4,
        ITEM_MOD_INTELLECT_SHORT = 1.8, ITEM_MOD_SPIRIT_SHORT = 1.6, ITEM_MOD_STAMINA_SHORT = 1.2,
        ITEM_MOD_CRIT_RATING_SHORT = 1.4, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 0.5, RESISTANCE0_NAME = 0.03,
    },
    PRIEST_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.4, ITEM_MOD_SPELL_POWER_SHORT = 2.1,
        ITEM_MOD_SPIRIT_SHORT = 2.0, ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_MANA_REGENERATION_SHORT = 2.4,
        ITEM_MOD_STAMINA_SHORT = 1.0, RESISTANCE0_NAME = 0.03,
    },
    SHAMAN_ENH = {
        ITEM_MOD_STRENGTH_SHORT = 2.2, ITEM_MOD_AGILITY_SHORT = 1.8, ITEM_MOD_STAMINA_SHORT = 1.2,
        ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.6,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6.0, RESISTANCE0_NAME = 0.07,
    },
    SHAMAN_ELE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.4, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.4,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_STAMINA_SHORT = 1.2, ITEM_MOD_CRIT_RATING_SHORT = 1.7,
        ITEM_MOD_MANA_REGENERATION_SHORT = 1.5, RESISTANCE0_NAME = 0.05,
    },
    SHAMAN_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.4, ITEM_MOD_SPELL_POWER_SHORT = 2.1,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_MANA_REGENERATION_SHORT = 2.5,
        ITEM_MOD_STAMINA_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.9, RESISTANCE0_NAME = 0.05,
    },
    MAGE = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.5, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.5,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_STAMINA_SHORT = 1.1, ITEM_MOD_SPIRIT_SHORT = 1.0,
        ITEM_MOD_CRIT_RATING_SHORT = 1.7, ITEM_MOD_HIT_RATING_SHORT = 1.8, RESISTANCE0_NAME = 0.03,
    },
    WARLOCK = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.5, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.5,
        ITEM_MOD_STAMINA_SHORT = 1.8, ITEM_MOD_INTELLECT_SHORT = 1.7, ITEM_MOD_SPIRIT_SHORT = 0.9,
        ITEM_MOD_CRIT_RATING_SHORT = 1.5, RESISTANCE0_NAME = 0.03,
    },
    DRUID_FERAL = {
        ITEM_MOD_AGILITY_SHORT = 2.4, ITEM_MOD_STRENGTH_SHORT = 2.1, ITEM_MOD_STAMINA_SHORT = 1.6,
        ITEM_MOD_ATTACK_POWER_SHORT = 1.0, ITEM_MOD_CRIT_RATING_SHORT = 1.7,
        ITEM_MOD_INTELLECT_SHORT = 0.5, RESISTANCE0_NAME = 0.14,
    },
    DRUID_CASTER = {
        ITEM_MOD_SPELL_POWER_SHORT = 2.4, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 2.4,
        ITEM_MOD_INTELLECT_SHORT = 2.0, ITEM_MOD_SPIRIT_SHORT = 1.4, ITEM_MOD_STAMINA_SHORT = 1.1,
        ITEM_MOD_CRIT_RATING_SHORT = 1.6, RESISTANCE0_NAME = 0.05,
    },
    DRUID_HEAL = {
        ITEM_MOD_SPELL_HEALING_DONE_SHORT = 2.4, ITEM_MOD_SPELL_POWER_SHORT = 2.1,
        ITEM_MOD_SPIRIT_SHORT = 2.0, ITEM_MOD_INTELLECT_SHORT = 1.9, ITEM_MOD_MANA_REGENERATION_SHORT = 2.3,
        ITEM_MOD_STAMINA_SHORT = 1.0, RESISTANCE0_NAME = 0.05,
    },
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

local function GetTalentPointsSpent(tab)
    if not GetTalentTabInfo then return 0 end
    local ok, _, _, r3, _, r5 = pcall(GetTalentTabInfo, tab)
    if not ok then return 0 end
    -- Classic returns (name, icon, pointsSpent); some clients return (id, name, desc, icon, pointsSpent)
    if type(r3) == "number" then return r3 end
    if type(r5) == "number" then return r5 end
    return 0
end

function AL.GetProfileKey()
    local cls = select(2, UnitClass("player")) or "WARRIOR"
    local t1 = GetTalentPointsSpent(1)
    local t2 = GetTalentPointsSpent(2)
    local t3 = GetTalentPointsSpent(3)
    local topTab = 1
    if t2 > t1 and t2 >= t3 then topTab = 2
    elseif t3 > t1 and t3 > t2 then topTab = 3 end
    local hasPts = (t1 + t2 + t3) >= 5

    if cls == "WARRIOR" then
        return (hasPts and topTab == 3) and "WARRIOR_TANK" or "WARRIOR_DPS"
    elseif cls == "PALADIN" then
        if hasPts and topTab == 1 then return "PALADIN_HEAL"
        elseif hasPts and topTab == 2 then return "PALADIN_TANK" end
        return "PALADIN_DPS"
    elseif cls == "PRIEST" then
        return (hasPts and topTab == 3) and "PRIEST_SHADOW" or "PRIEST_HEAL"
    elseif cls == "SHAMAN" then
        if hasPts and topTab == 1 then return "SHAMAN_ELE"
        elseif hasPts and topTab == 3 then return "SHAMAN_HEAL" end
        return "SHAMAN_ENH"
    elseif cls == "DRUID" then
        if hasPts and topTab == 1 then return "DRUID_CASTER"
        elseif hasPts and topTab == 3 then return "DRUID_HEAL" end
        return "DRUID_FERAL"
    elseif PROFILES[cls] then
        return cls
    end
    return "WARRIOR_DPS"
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

    local weights = PROFILES[AL.GetProfileKey()] or PROFILES.WARRIOR_DPS
    local stats = GetItemStatsCompat(itemLink)
    local score = 0

    if type(stats) == "table" then
        for statKey, val in pairs(stats) do
            local w = weights[statKey]
            if w and type(val) == "number" then
                score = score + (val * w)
            end
        end
    end

    -- Fallback tiny score from itemLevel + quality so low-level white/green armor with zero stats still evaluates sanely
    if score <= 0 and itemLevel and itemLevel > 0 then
        score = itemLevel * 0.15 + ((quality or 1) * 0.5)
    end

    -- Gentle penalty if a plate/mail/leather melee/tank wears cloth (unless it's a healer/caster spec)
    local pKey = AL.GetProfileKey()
    local isPhysical = (pKey == "WARRIOR_DPS" or pKey == "WARRIOR_TANK" or pKey == "PALADIN_DPS"
        or pKey == "PALADIN_TANK" or pKey == "ROGUE" or pKey == "HUNTER" or pKey == "DRUID_FERAL" or pKey == "SHAMAN_ENH")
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
        if C_Container and C_Container.UseContainerItem then
            pcall(C_Container.UseContainerItem, bag, slot)
        elseif UseContainerItem then
            pcall(UseContainerItem, bag, slot)
        elseif EquipItemByName and link then
            pcall(EquipItemByName, link)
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
        C_Timer.After(0.25, ScanNewBagItems)
    elseif event == "PLAYER_REGEN_ENABLED" then
        C_Timer.After(0.35, function() AL.ProcessQueue() end)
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

local function ClearUpgradeCache()
    wipe(upgradeCache)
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

local equipWatcher = CreateFrame("Frame")
equipWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
equipWatcher:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
equipWatcher:RegisterEvent("PLAYER_LEVEL_UP")
equipWatcher:RegisterEvent("BAG_UPDATE_DELAYED")
equipWatcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        EnsureBagHooks()
        ClearUpgradeCache()
        C_Timer.After(0.5, AL.RefreshBagArrows)
    elseif event == "PLAYER_EQUIPMENT_CHANGED" or event == "PLAYER_LEVEL_UP" then
        ClearUpgradeCache()
        C_Timer.After(0.15, AL.RefreshBagArrows)
    elseif event == "BAG_UPDATE_DELAYED" then
        C_Timer.After(0.15, AL.RefreshBagArrows)
    end
end)

WF.On("OPTIONS_CHANGED", function()
    ClearUpgradeCache()
    AL.RefreshBagArrows()
end)
