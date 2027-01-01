-- =============================================================================
-- Runepath // Companion (Lightweight New-Player & QoL Helpers)
--   1. Low-Rank Spell Bar Detector  (/rp ranks)
--   2. Leftover Quest Items in Bags (/rp leftover)
--   3. Library Book & Treasure Proximity Alert (/rp books)
--   4. Friendly Buff Thanks (1-click whisper w/ Runepath branding)
--   5. Level-Up Class Trainer Card (1-click route via PolyNav 3D)
-- Zero navigation interference, async-indexed, secret-safe, full theme sync.
-- =============================================================================

local _, WF = ...

local Comp = {}
WF.Companion = Comp

local function IsSec(v)
    return WF.IsSecret and WF.IsSecret(v)
end

local function IsPopupBusy()
    return WF.CompanionPopup and WF.CompanionPopup.IsShown and WF.CompanionPopup.IsShown()
end

-- -----------------------------------------------------------------------------
-- 1. Low-Rank Spell Bar Detector (Classic / WoW Forever safe)
-- -----------------------------------------------------------------------------
local function ParseRankNumber(subtext)
    if type(subtext) ~= "string" or subtext == "" or IsSec(subtext) then return nil end
    local n = subtext:match("^[Rr][Aa][Nn][Kk]%s+(%d+)$")
        or subtext:match("^[Rr][Aa][Nn][Gg][Oo]%s+(%d+)$")
        or subtext:match("^[Rr][Aa][Nn][Gg]%s+(%d+)$")
    if not n and type(_G.RANK) == "string" and _G.RANK ~= "" then
        local pat = "^" .. _G.RANK:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1") .. "%s+(%d+)$"
        n = subtext:match(pat)
    end
    return n and tonumber(n) or nil
end

local function GetSpellNameAndRank(spellID)
    if not spellID or IsSec(spellID) then return nil, nil end
    local name, subtext
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
        if ok and type(info) == "table" and not IsSec(info.name) then name = info.name end
    elseif _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, spellID)
        if ok and not IsSec(n) then name = n end
    end
    if C_Spell and C_Spell.GetSpellSubtext then
        local ok, s = pcall(C_Spell.GetSpellSubtext, spellID)
        if ok and type(s) == "string" and not IsSec(s) then subtext = s end
    elseif _G.GetSpellSubtext then
        local ok, s = pcall(_G.GetSpellSubtext, spellID)
        if ok and type(s) == "string" and not IsSec(s) then subtext = s end
    end
    return name, ParseRankNumber(subtext)
end

local function CollectMaxSpellRanks()
    local maxByName = {} -- [spellName] = { rank = N, spellID = id }
    if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookSkillLineInfo then
        local okN, numLines = pcall(C_SpellBook.GetNumSpellBookSkillLines)
        if okN and numLines then
            local bank = (_G.Enum and _G.Enum.SpellBookSpellBank and _G.Enum.SpellBookSpellBank.Player) or 0
            local spellType = _G.Enum and _G.Enum.SpellBookItemType and _G.Enum.SpellBookItemType.Spell
            for li = 1, numLines do
                local okL, line = pcall(C_SpellBook.GetSpellBookSkillLineInfo, li)
                if okL and line and not line.shouldHide and line.itemIndexOffset and line.numSpellBookItems then
                    for slot = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
                        local okI, item = pcall(C_SpellBook.GetSpellBookItemInfo, slot, bank)
                        if okI and item and item.spellID and not item.isPassive and not item.isOffSpec
                            and (not spellType or item.itemType == spellType) then
                            local nm, rk = GetSpellNameAndRank(item.spellID)
                            if nm and rk then
                                local prev = maxByName[nm]
                                if not prev or rk > prev.rank then
                                    maxByName[nm] = { rank = rk, spellID = item.spellID }
                                end
                            end
                        end
                    end
                end
            end
        end
    elseif _G.GetNumSpellTabs and _G.GetSpellTabInfo and _G.GetSpellBookItemInfo then
        local tabs = _G.GetNumSpellTabs() or 0
        local bookType = _G.BOOKTYPE_SPELL or "spell"
        for ti = 1, tabs do
            local _, _, offset, count = _G.GetSpellTabInfo(ti)
            if offset and count then
                for slot = offset + 1, offset + count do
                    local sType, sID = _G.GetSpellBookItemInfo(slot, bookType)
                    local isPassive = _G.IsPassiveSpell and _G.IsPassiveSpell(slot, bookType)
                    if sType == "SPELL" and sID and not isPassive then
                        local nm, rk = GetSpellNameAndRank(sID)
                        if nm and rk then
                            local prev = maxByName[nm]
                            if not prev or rk > prev.rank then
                                maxByName[nm] = { rank = rk, spellID = sID }
                            end
                        end
                    end
                end
            end
        end
    end
    return maxByName
end

local lastLowRankSig = nil
function Comp.ScanLowRanks(showPopup)
    if WF.db and WF.db.companionEnabled == false then return {} end
    if WF.db and WF.db.companionLowRank == false then return {} end
    if not showPopup and (InCombatLockdown and InCombatLockdown()) then return {} end
    if not _G.GetActionInfo then return {} end

    local maxByName = CollectMaxSpellRanks()
    if not next(maxByName) then return {} end

    local today = (date and date("%Y-%m-%d")) or "1"
    local ignored = (WF.db and WF.db.ignoredLowRank) or {}

    -- Pass 1: record which spells already have max rank on a bar (respects intentional downranking)
    local hasMax = {}
    local lowCands = {}
    for slot = 1, 120 do
        local okA, aType, aID = pcall(_G.GetActionInfo, slot)
        if okA and aType == "spell" and aID and not IsSec(aType) and not IsSec(aID) then
            local nm, rk = GetSpellNameAndRank(aID)
            if nm and rk then
                local best = maxByName[nm]
                if best then
                    if rk >= best.rank then
                        hasMax[nm] = true
                    elseif ignored[nm] ~= today and ignored[nm] ~= true then
                        local prev = lowCands[nm]
                        if not prev or rk < prev.oldRank then
                            lowCands[nm] = {
                                name    = nm,
                                slot    = slot,
                                oldRank = rk,
                                newRank = best.rank,
                                spellID = best.spellID,
                            }
                        end
                    end
                end
            end
        end
    end

    local found = {}
    for nm, entry in pairs(lowCands) do
        if not hasMax[nm] then
            found[#found + 1] = entry
        end
    end
    table.sort(found, function(a, b) return a.name < b.name end)

    if #found > 0 then
        local sigParts = {}
        for i = 1, #found do
            sigParts[i] = found[i].name .. ":" .. found[i].oldRank .. ">" .. found[i].newRank
        end
        local sig = table.concat(sigParts, "|")
        if showPopup or (sig ~= lastLowRankSig and not IsPopupBusy()) then
            local shown = WF.CompanionPopup and WF.CompanionPopup.ShowLowRanks and WF.CompanionPopup.ShowLowRanks(found)
            if shown or showPopup then
                lastLowRankSig = sig
            end
        end
    else
        lastLowRankSig = nil
    end
    return found
end

-- -----------------------------------------------------------------------------
-- 2. Leftover Quest Items in Bags (conservative safe-to-toss check)
-- -----------------------------------------------------------------------------
-- Permanent dungeon keys, attunements & reusable quest-class items: never suggest tossing!
local KEEP_QUEST_ITEMS = {
    [9240]  = true, -- Mallet of Zul'Farrak
    [10818] = true, -- Yeh'kinya's Scroll
    [12384] = true, -- Cache of Mau'ari
    [17191] = true, -- Scepter of Celebras
    [19858] = true, -- Zandalar Honor Token
}

local function GetBagNumSlots(bag)
    if C_Container and C_Container.GetContainerNumSlots then
        return C_Container.GetContainerNumSlots(bag) or 0
    end
    return (_G.GetContainerNumSlots and _G.GetContainerNumSlots(bag)) or 0
end

local function GetBagItem(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info and not IsSec(info.itemID) then
            local link = (not IsSec(info.hyperlink)) and info.hyperlink or nil
            local cnt = (not IsSec(info.stackCount)) and info.stackCount or 1
            return info.itemID, link, cnt
        end
        return nil
    end
    if _G.GetContainerItemID and _G.GetContainerItemLink then
        local id = _G.GetContainerItemID(bag, slot)
        if id and not IsSec(id) then
            local link = _G.GetContainerItemLink(bag, slot)
            if IsSec(link) then link = nil end
            return id, link, 1
        end
    end
    return nil
end

local lastLeftoverSig = nil
function Comp.ScanLeftoverItems(showPopup)
    if WF.db and WF.db.companionEnabled == false then return {} end
    if WF.db and WF.db.companionLeftover == false then return {} end
    if not showPopup and (InCombatLockdown and InCombatLockdown()) then return {} end
    if not (WF.Data and WF.Data.GetItem and WF.Engine and WF.Engine.IsCompleted) then return {} end

    local leftover = {}
    local seen = {}
    for bag = 0, 4 do
        local slots = GetBagNumSlots(bag)
        for slot = 1, slots do
            local itemID, link, count = GetBagItem(bag, slot)
            if itemID and not seen[itemID] and not KEEP_QUEST_ITEMS[itemID] then
                seen[itemID] = true
                local it = WF.Data.GetItem(itemID)
                -- Strict filter: class 12 (Quest) AND shopKind == "questItem" (never rewards/keys/reagents/consumables)
                if it and it.class == 12 and it.shopKind == "questItem"
                    and not (type(it.recipes) == "table" and #it.recipes > 0) then
                    local linked = {}
                    if type(it.quests) == "table" then
                        for _, qid in ipairs(it.quests) do
                            if qid and qid > 0 then linked[#linked + 1] = qid end
                        end
                    end
                    if it.startsQuest and it.startsQuest > 0 then linked[#linked + 1] = it.startsQuest end
                    if #linked > 0 then
                        local allDone, anyOn = true, false
                        for _, qid in ipairs(linked) do
                            if WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(qid) then
                                anyOn = true; allDone = false; break
                            end
                            local q = WF.Data.GetQuest and WF.Data.GetQuest(qid)
                            -- Fail closed: if quest metadata missing or quest is repeatable, never tell player to toss
                            if not q or q.repeatable then
                                allDone = false; break
                            end
                            if not WF.Engine.IsCompleted(qid) then
                                allDone = false; break
                            end
                        end
                        if allDone and not anyOn then
                            leftover[#leftover + 1] = {
                                itemID = itemID,
                                name   = it.name or ("Item #" .. tostring(itemID)),
                                link   = link,
                                bag    = bag,
                                slot   = slot,
                                count  = count or 1,
                            }
                        end
                    end
                end
            end
        end
    end

    if #leftover > 0 then
        local sp = {}
        for i = 1, #leftover do sp[i] = leftover[i].itemID end
        table.sort(sp)
        local sig = table.concat(sp, ",")
        if showPopup or (sig ~= lastLeftoverSig and not IsPopupBusy()) then
            local shown = WF.CompanionPopup and WF.CompanionPopup.ShowLeftover and WF.CompanionPopup.ShowLeftover(leftover)
            if shown or showPopup then
                lastLeftoverSig = sig
            end
        end
    else
        lastLeftoverSig = nil
    end
    return leftover
end

-- -----------------------------------------------------------------------------
-- 3. Library Book & Treasure Proximity Alert (async sliced index, zero stutter)
-- -----------------------------------------------------------------------------
local proxIndex = nil   -- [mapID] = { { oid, name, kind, mapID, x, y, skey }, ... }
local proxBuilding = false
local proxBuildCursor = 1
local proxBuildIds = nil
local seenProx = {}     -- session dedupe by spawn key (oid:mapID:x:y)
local lastDiscoveryAt = -1e9
local DISCOVERY_COOLDOWN = 45

local function ClassifyObject(o)
    if not (o and o.name and type(o.spawns) == "table") then return nil end
    local lo = o.name:lower()
    if lo:find("book", 1, true) or lo:find("tome", 1, true) or lo:find("grimoire", 1, true)
        or lo:find("almanac", 1, true) or lo:find("digest", 1, true) or lo:find("primer", 1, true)
        or lo:find("codex", 1, true) or lo:find("compendium", 1, true) or lo:find("scrolls", 1, true)
        or lo:find("mural of ta'zo", 1, true) then
        return "book"
    end
    if o.treasure == true
        or lo:find("solid chest", 1, true) or lo:find("battered chest", 1, true)
        or lo:find("mithril bound chest", 1, true) or lo:find("iron bound chest", 1, true) then
        return "chest"
    end
    return nil
end

local function ProcessObjectIntoIndex(target, oid, getObjFn)
    local okO, o = pcall(getObjFn, oid)
    if not (okO and type(o) == "table") then return end
    local kind = ClassifyObject(o)
    if not kind then return end
    for mapID, coords in pairs(o.spawns) do
        if type(coords) == "table" and #coords >= 2 then
            local bucket = target[mapID]
            if not bucket then bucket = {}; target[mapID] = bucket end
            for s = 1, #coords - 1, 2 do
                local x, y = coords[s], coords[s + 1]
                if x and y then
                    bucket[#bucket + 1] = {
                        oid   = oid,
                        name  = o.name,
                        kind  = kind,
                        mapID = mapID,
                        x     = x,
                        y     = y,
                        skey  = tostring(oid) .. ":" .. tostring(mapID) .. ":" .. tostring(x) .. ":" .. tostring(y),
                    }
                end
            end
        end
    end
end

local function StartProximityIndexBuild(syncNow)
    if proxIndex then return proxIndex end
    if not (WF.Data and WF.Data.GetAllObjectIDs) then return nil end
    -- Prefer raw RunepathData.GetObject so bulk scan does not pin 12,522 objects in DataBridge's strong cache
    local rpd = _G.RunepathData
    local getObjFn = (rpd and rpd.GetObject) or WF.Data.GetObject
    if not getObjFn then return nil end

    if syncNow then
        local ids = WF.Data.GetAllObjectIDs()
        if type(ids) ~= "table" or #ids == 0 then return nil end
        local built = {}
        for i = 1, #ids do ProcessObjectIntoIndex(built, ids[i], getObjFn) end
        proxIndex = built
        return proxIndex
    end

    if proxBuilding then return nil end
    local ids = WF.Data.GetAllObjectIDs()
    if type(ids) ~= "table" or #ids == 0 then return nil end
    proxBuilding = true
    proxBuildIds = ids
    proxBuildCursor = 1
    local partial = {}
    local function Step()
        local t0 = debugprofilestop and debugprofilestop() or 0
        local n = #proxBuildIds
        while proxBuildCursor <= n do
            ProcessObjectIntoIndex(partial, proxBuildIds[proxBuildCursor], getObjFn)
            proxBuildCursor = proxBuildCursor + 1
            if debugprofilestop and (proxBuildCursor % 64 == 0) and (debugprofilestop() - t0) >= 4.0 then
                break
            end
        end
        if proxBuildCursor <= n then
            if C_Timer and C_Timer.After then C_Timer.After(0.05, Step) end
        else
            proxIndex = partial
            proxBuildIds = nil
            proxBuilding = false
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0.05, Step)
    else
        while proxBuildCursor <= #proxBuildIds do
            ProcessObjectIntoIndex(partial, proxBuildIds[proxBuildCursor], getObjFn)
            proxBuildCursor = proxBuildCursor + 1
        end
        proxIndex = partial
        proxBuildIds = nil
        proxBuilding = false
    end
    return proxIndex
end

function Comp.CheckProximity(force)
    if WF.db and WF.db.companionEnabled == false then return nil end
    if WF.db and WF.db.companionBooks == false then return nil end
    if not force then
        if InCombatLockdown and InCombatLockdown() then return nil end
        if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return nil end
        if WF.db and WF.db.routePaused then return nil end
        if IsPopupBusy() then return nil end
        local now = (GetTime and GetTime()) or 0
        if (now - lastDiscoveryAt) < DISCOVERY_COOLDOWN then return nil end
    end
    if IsInInstance and select(1, IsInInstance()) then return nil end
    if UnitOnTaxi and UnitOnTaxi("player") then return nil end
    if not (WF.Nav and WF.Nav.GetPlayerWorldPos and WF.Nav.MapToWorld) then return nil end

    local pInst, pwx, pwy, pMap = WF.Nav.GetPlayerWorldPos()
    if not (pInst and pwx and pwy and pMap) then return nil end

    local idx = proxIndex or StartProximityIndexBuild(force == true)
    local list = idx and idx[pMap]
    if not list then return nil end

    local maxD = force and 400 or 65
    local maxDSq = maxD * maxD
    local best, bestDSq = nil, maxDSq
    for i = 1, #list do
        local e = list[i]
        if force or not seenProx[e.skey] then
            if not e.inst then
                e.inst, e.wx, e.wy = WF.Nav.MapToWorld(e.mapID, e.x, e.y)
            end
            if e.inst == pInst and e.wx and e.wy then
                local dSq = (e.wx - pwx) ^ 2 + (e.wy - pwy) ^ 2
                if dSq <= bestDSq then
                    bestDSq, best = dSq, e
                end
            end
        end
    end
    if best then
        seenProx[best.skey] = true
        lastDiscoveryAt = (GetTime and GetTime()) or 0
        local dist = math.floor(math.sqrt(bestDSq) + 0.5)
        if WF.CompanionPopup and WF.CompanionPopup.ShowDiscovery then
            WF.CompanionPopup.ShowDiscovery(best, dist)
        end
        if PlaySound then
            local kit = (_G.SOUNDKIT and _G.SOUNDKIT.UI_BONUS_LOOT_ROLL_END) or 3158
            pcall(PlaySound, kit)
        end
        return best, dist
    end
    return nil
end

-- -----------------------------------------------------------------------------
-- 4. Friendly Buff Thanks (with polite Runepath branding, 1-click by default)
-- -----------------------------------------------------------------------------
local FRIENDLY_BUFFS = {
    ["Power Word: Fortitude"] = true, ["Prayer of Fortitude"] = true,
    ["Mark of the Wild"] = true,      ["Gift of the Wild"] = true,
    ["Arcane Intellect"] = true,      ["Arcane Brilliance"] = true,
    ["Blessing of Might"] = true,     ["Greater Blessing of Might"] = true,
    ["Blessing of Wisdom"] = true,    ["Greater Blessing of Wisdom"] = true,
    ["Blessing of Kings"] = true,     ["Greater Blessing of Kings"] = true,
    ["Blessing of Salvation"] = true, ["Blessing of Sanctuary"] = true,
    ["Thorns"] = true,                ["Shadow Protection"] = true,
    ["Palabra de poder: entereza"] = true, ["Marca de lo Salvaje"] = true,
    ["Intelecto Arcano"] = true,      ["Bendición de poderío"] = true,
    ["Bendición de sabiduría"] = true,["Bendición de reyes"] = true,
    ["Espinas"] = true,
}
local thankedPlayers = {} -- [guidOrName] = timestamp

function Comp.SendBuffThanks(targetName, spellName)
    if not (targetName and targetName ~= "" and not IsSec(targetName)) then return false end
    if InCombatLockdown and InCombatLockdown() then return false end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return false end
    local sendFn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if not sendFn then return false end
    local msg
    if WF.db and WF.db.companionBranding ~= false then
        msg = string.format(
            WF.L("Thanks for the %s! (Sent with Runepath — your 3D leveling companion for WoW Forever)",
                 "¡Gracias por el %s! (Enviado con Runepath — tu compañero 3D de leveo en WoW Forever)"),
            spellName or WF.L("buff", "buff")
        )
    else
        msg = string.format(WF.L("Thanks for the %s!", "¡Gracias por el %s!"), spellName or "buff")
    end
    local ok = pcall(sendFn, msg, "WHISPER", nil, targetName)
    return ok == true
end

local function OnCombatLogBuff()
    if WF.db and WF.db.companionEnabled == false then return end
    if WF.db and WF.db.companionBuffThanks == false then return end
    if not _G.CombatLogGetCurrentEventInfo then return end
    local ok, _, subEvt, _, srcGUID, srcName, srcFlags, _, dstGUID, _, _, _, _, spellName =
        pcall(_G.CombatLogGetCurrentEventInfo)
    if not ok then return end
    -- Check secret values BEFORE any comparison or table lookup!
    if IsSec(subEvt) or IsSec(srcGUID) or IsSec(srcName) or IsSec(srcFlags) or IsSec(dstGUID) or IsSec(spellName) then
        return
    end
    if subEvt ~= "SPELL_AURA_APPLIED" then return end
    if not (spellName and FRIENDLY_BUFFS[spellName] and srcName and dstGUID) then return end
    local pGUID = UnitGUID and UnitGUID("player")
    if not pGUID or IsSec(pGUID) then return end
    if dstGUID ~= pGUID then return end
    if srcGUID and srcGUID == pGUID then return end
    -- Ignore non-players (NPCs/pets) via COMBATLOG_OBJECT_TYPE_PLAYER (0x00000400)
    if srcFlags and bit and bit.band and bit.band(srcFlags, 0x00000400) == 0 then return end
    -- Ignore own party/raid (avoid whisper noise during dungeon runs)
    if UnitInParty then
        local okP, inP = pcall(UnitInParty, srcName)
        if okP and inP then return end
    end
    if UnitInRaid then
        local okR, inR = pcall(UnitInRaid, srcName)
        if okR and inR then return end
    end

    local dedupeKey = srcGUID or srcName
    local now = (GetTime and GetTime()) or 0
    if thankedPlayers[dedupeKey] and (now - thankedPlayers[dedupeKey]) < 120 then return end
    thankedPlayers[dedupeKey] = now

    if WF.db and WF.db.autoBuffThanks == true then
        Comp.SendBuffThanks(srcName, spellName)
    elseif WF.CompanionPopup and WF.CompanionPopup.ShowBuffThanks then
        WF.CompanionPopup.ShowBuffThanks(srcName, spellName)
    end
end

-- -----------------------------------------------------------------------------
-- 5. Level-Up Trainer Helper (1-click route to nearest Class Trainer)
-- -----------------------------------------------------------------------------
function Comp.RouteToClassTrainer()
    if WF.Services and WF.Services.FindNearest and WF.Services.GoToPoint then
        local npc = WF.Services.FindNearest("class")
        if npc then
            if WF.Places and WF.Places.ClearAlly then WF.Places.ClearAlly() end
            if WF.Places and WF.Places.BeginTempTravel then WF.Places.BeginTempTravel() end
            WF.Services.GoToPoint({
                kind    = "service",
                service = "class",
                title   = WF.L("Class Trainer", "Instructor de clase"),
                npcId   = npc.id,
                npcName = npc.name,
                mapID   = npc.mapID,
                x       = npc.x,
                y       = npc.y,
            }, false, false)
            return true
        end
    end
    return false
end

-- -----------------------------------------------------------------------------
-- Event Driver (debounced, secret-safe, zero idle CPU)
-- -----------------------------------------------------------------------------
local pendingRank, pendingBag = false, false
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("SPELLS_CHANGED")
ev:RegisterEvent("LEARNED_SPELL_IN_TAB")
ev:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
pcall(ev.RegisterEvent, ev, "COMBAT_LOG_EVENT_UNFILTERED")

ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "COMBAT_LOG_EVENT_UNFILTERED" then
        OnCombatLogBuff()
        return
    end
    if WF.db and WF.db.companionEnabled == false then return end
    if event == "PLAYER_LEVEL_UP" then
        local raw = (not IsSec(arg1)) and tonumber(arg1) or nil
        local newLvl = raw or ((UnitLevel and UnitLevel("player")) or 0)
        if C_Timer and C_Timer.After then
            C_Timer.After(1.5, function()
                if WF.CompanionPopup and WF.CompanionPopup.ShowLevelUp then
                    WF.CompanionPopup.ShowLevelUp(newLvl)
                end
            end)
            C_Timer.After(6.5, function()
                if not IsPopupBusy() then Comp.ScanLowRanks(false) end
            end)
        end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        if C_Timer and C_Timer.After then
            C_Timer.After(3.5, function()
                Comp.ScanLowRanks(false)
            end)
            C_Timer.After(7.0, function()
                if not IsPopupBusy() then Comp.ScanLeftoverItems(false) end
            end)
        end
        return
    end
    if event == "BAG_UPDATE_DELAYED" then
        if not pendingBag and C_Timer and C_Timer.After then
            pendingBag = true
            C_Timer.After(1.8, function()
                pendingBag = false
                Comp.ScanLeftoverItems(false)
            end)
        end
        return
    end
    if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" or event == "ACTIONBAR_SLOT_CHANGED" then
        if not pendingRank and C_Timer and C_Timer.After then
            pendingRank = true
            C_Timer.After(1.6, function()
                pendingRank = false
                Comp.ScanLowRanks(false)
            end)
        end
    end
end)

-- Light proximity poll every 3.5s (only checks current map bucket)
if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(3.5, function()
        Comp.CheckProximity(false)
    end)
end
