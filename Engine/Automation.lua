-- =============================================================================
-- Runepath // Automation, Tracker Guard, Abandon Zone & Mob Tooltips
--   * Auto-Accept / Auto-TurnIn for In-Site zone quests (hold Shift to pause,
--     never auto-picks multi-choice rewards)
--   * Safe Blizzard Objective Tracker hiding (combat-safe, conflict-aware)
--   * Confirmable "Abandon Zone" action
--   * Mouseover mob tooltip for active zone objectives & drops (by NPC ID)
-- =============================================================================

local _, WF = ...

local Auto = {}
WF.Auto = Auto

-- =============================================================================
-- 1. Quest Automation (hold Shift to pause)
-- =============================================================================
local function ShouldAutomate()
    if IsShiftKeyDown and IsShiftKeyDown() then return false end
    return true
end

local function IsManualGuideMode()
    if WF.db and WF.db.guideMode == "manual" then return true end
    if WF.Engine and WF.Engine.IsQuestLogFull and WF.Engine.IsQuestLogFull() then return true end
    return false
end

local function IsQuestInActiveRoute(questID)
    if not questID then return false end
    -- Dungeon Prep override: quests the player explicitly chose to collect for a dungeon
    -- always auto-accept even when outdoor elite/escort/level filters are OFF.
    if WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(questID) then
        return true
    end
    -- While actively collecting Dungeon Prep quests, never auto-open or auto-accept unrelated outdoor quests!
    if WF.DungeonPrep and WF.DungeonPrep.IsRoutingPrep and WF.DungeonPrep.IsRoutingPrep() then
        return false
    end
    if WF.char and WF.char.skippedQuests and WF.char.skippedQuests[questID] then
        return false
    end

    local R = WF.Router
    local activeMap = R and R.activeMapID or nil
    local pLvl = UnitLevel("player") or 1
    local mode = (WF.db and WF.db.mode) or "normal"
    local q = WF.Data.GetQuest(questID)
    if q then
        local qlvl = tonumber(q.level)
        if qlvl and not WF.Engine.IsQuestInMode(qlvl, pLvl, mode) then
            return false
        end
        if q.minLevel and q.minLevel > pLvl then
            return false
        end
        local isElite = WF.Engine.IsEliteOrGroupQuest and WF.Engine.IsEliteOrGroupQuest(q, activeMap)
        if isElite and not (WF.db and WF.db.elites) then
            return false
        end
        local isEscort = WF.Engine.IsEscortQuest and WF.Engine.IsEscortQuest(q)
        if isEscort and WF.db and WF.db.escorts == false then
            return false
        end
    end

    -- Always accept the exact quest Runepath is actively guiding you to pick up!
    local curTgt = WF.Nav and WF.Nav.target
    local topStep = R and R.steps and R.steps[1]
    if (curTgt and curTgt.kind == "accept" and curTgt.questID == questID)
        or (topStep and topStep.kind == "accept" and topStep.questID == questID) then
        return true
    end

    -- For extra quests on the same NPC, never auto-accept +3/+4 tough (in normal mode)
    -- or cross-map turn-in quests (leave open for manual choice).
    if q then
        local qlvl = tonumber(q.level)
        if mode == "normal" and qlvl and qlvl > (pLvl + 2) then
            return false
        end
    end
    local z = activeMap and WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[activeMap] or nil
    local entry = z and z.questById and z.questById[questID] or nil
    if entry and entry.finishPt and entry.finishPt.mapID and entry.finishPt.mapID ~= activeMap
        and not (WF.Engine and WF.Engine.IsBorderReallyOnMap and WF.Engine.IsBorderReallyOnMap(entry.finishPt, activeMap, entry.finishBorderRehomed)) then
        return false
    end

    if R and R.steps then
        for _, s in ipairs(R.steps) do
            if s.questID == questID then return true end
        end
    end
    if R and R.zoneEval and R.zoneEval.reachable and R.zoneEval.reachable[questID] then
        return true
    end
    if entry then
        return true
    end
    return false
end

local function TryAcceptQuestSafe(expectedQuestID)
    if not ShouldAutomate() then return end
    if not (QuestFrame and QuestFrame:IsShown()) then return end
    local curId = GetQuestID and GetQuestID()
    if curId and not WF.IsSecret(curId) and expectedQuestID and curId ~= expectedQuestID then return end
    if expectedQuestID and not IsQuestInActiveRoute(expectedQuestID) then return end
    if AcceptQuest then
        pcall(AcceptQuest)
    end
end

-- Per-quest decline cooldown so clicking Decline (on either Runepath's popup or Blizzard's
-- Decline button) NEVER loops back through GOSSIP_SHOW / QUEST_GREETING and re-opens the quest!
local declinedQuestAt = {}
local lastGuardWarnAt = {}

local function MarkQuestDeclined(qId)
    if qId and not WF.IsSecret(qId) then
        declinedQuestAt[qId] = GetTime and GetTime() or 0
    end
end

local function IsQuestDeclinedRecently(qId)
    if not (qId and not WF.IsSecret(qId)) then return false end
    local at = declinedQuestAt[qId]
    if not at then return false end
    local now = GetTime and GetTime() or 0
    if (now - at) < 120 then return true end
    declinedQuestAt[qId] = nil
    return false
end

local function ShouldPrintGuardWarn(qId)
    if not (qId and not WF.IsSecret(qId)) then return true end
    local now = GetTime and GetTime() or 0
    local prev = lastGuardWarnAt[qId]
    if prev and (now - prev) < 1.5 then return false end
    lastGuardWarnAt[qId] = now
    return true
end

if _G.QuestFrameDeclineButton and _G.QuestFrameDeclineButton.HookScript then
    _G.QuestFrameDeclineButton:HookScript("OnClick", function()
        local qId = GetQuestID and GetQuestID()
        MarkQuestDeclined(qId)
    end)
end

StaticPopupDialogs["RUNEPATH_HIGH_LEVEL_CONFIRM"] = {
    text = "%s",
    button1 = WF.L("Accept anyway", "Aceptar igual"),
    button2 = WF.L("Decline", "No, rechazar"),
    OnAccept = function(self, data)
        if not (data and data.questID) then return end
        declinedQuestAt[data.questID] = nil
        if QuestFrame and QuestFrame:IsShown() then
            local curId = GetQuestID and GetQuestID()
            if (not curId) or WF.IsSecret(curId) or curId == data.questID then
                if AcceptQuest then pcall(AcceptQuest) end
            end
        end
    end,
    OnCancel = function(self, data)
        local qId = (data and data.questID) or (GetQuestID and GetQuestID())
        MarkQuestDeclined(qId)
        if QuestFrame and QuestFrame:IsShown() then
            if DeclineQuest then pcall(DeclineQuest) end
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

StaticPopupDialogs["RUNEPATH_CROSS_ZONE_CONFIRM"] = {
    text = "%s",
    button1 = WF.L("Accept anyway", "Aceptar igual"),
    button2 = WF.L("Decline", "No, rechazar"),
    OnAccept = function(self, data)
        if not (data and data.questID) then return end
        declinedQuestAt[data.questID] = nil
        if QuestFrame and QuestFrame:IsShown() then
            local curId = GetQuestID and GetQuestID()
            if (not curId) or WF.IsSecret(curId) or curId == data.questID then
                if AcceptQuest then pcall(AcceptQuest) end
            end
        end
    end,
    OnCancel = function(self, data)
        local qId = (data and data.questID) or (GetQuestID and GetQuestID())
        MarkQuestDeclined(qId)
        if QuestFrame and QuestFrame:IsShown() then
            if DeclineQuest then pcall(DeclineQuest) end
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local function IsTurnInOutsideCurrentZone(q, curMap)
    if not (q and q.finish and curMap and WF.Data and WF.Data.ResolveEntityPoint) then return nil end
    if WF.Data.CITY_MAPS and WF.Data.CITY_MAPS[curMap] then return nil end
    if WF.Data.EXCLUDED_MAPS and WF.Data.EXCLUDED_MAPS[curMap] then return nil end
    local finPt = WF.Data.ResolveEntityPoint(q.finish, curMap)
    if not (finPt and finPt.mapID and finPt.mapID ~= curMap) then return nil end
    -- Never false-alarm on genuine border-overlap NPCs (e.g. Duskwood/Deadwind edge)
    if finPt.x and finPt.y and WF.Nav and WF.Nav.MapToWorld and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D then
        local fInst, fwx, fwy = WF.Nav.MapToWorld(finPt.mapID, finPt.x, finPt.y)
        if fInst and fwx and fwy then
            local okP, _, mPos = pcall(C_Map.GetMapPosFromWorldPos, fInst, CreateVector2D(fwx, fwy), curMap)
            if okP and mPos and mPos.GetXY then
                local rx, ry = mPos:GetXY()
                if rx and ry and rx >= -0.15 and rx <= 1.15 and ry >= -0.15 and ry <= 1.15 then
                    return nil
                end
            end
        end
    end
    return finPt.mapID
end

local qFrame = CreateFrame("Frame")
qFrame:RegisterEvent("GOSSIP_SHOW")
qFrame:RegisterEvent("QUEST_GREETING")
qFrame:RegisterEvent("QUEST_DETAIL")
qFrame:RegisterEvent("QUEST_FINISHED")
qFrame:RegisterEvent("QUEST_ACCEPTED")
qFrame:RegisterEvent("QUEST_PROGRESS")
qFrame:RegisterEvent("QUEST_COMPLETE")

local recentAcceptAt = {} -- [questID] = GetTime(), protects against GOSSIP_SHOW/QUEST_DETAIL race!
local lastAnyAcceptAt = -100
local lastAutoBatchAt = -100 -- tracks auto-accept / auto-turnin bursts so we only auto-close after Runepath acted
local lastBatchWasPrep = false

function Auto.IsQuestAccepting(windowSec)
    local now = (GetTime and GetTime()) or 0
    return (now - lastAnyAcceptAt) < (windowSec or 4.0)
end

local function MarkRecentAccept(qId)
    if not qId then return end
    local now = (GetTime and GetTime()) or 0
    recentAcceptAt[qId] = now
    lastAnyAcceptAt = now
end

local function MarkAutoBatch(isPrep)
    lastAutoBatchAt = (GetTime and GetTime()) or 0
    if isPrep then lastBatchWasPrep = true end
end

local function WasRecentAutoBatch(windowSec)
    local now = (GetTime and GetTime()) or 0
    return (now - lastAutoBatchAt) < (windowSec or 3.5)
end

local function GetQuestSkipReason(q, qId, curMap)
    if not q then return nil end
    -- Dungeon Prep override: never nag/block dungeon quests the player chose to pick up!
    if WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(qId) then
        return nil
    end
    local pLvl = UnitLevel("player") or 1
    local mode = (WF.db and WF.db.mode) or "normal"
    local qlvl = tonumber(q.level)
    if WF.char and WF.char.skippedQuests and WF.char.skippedQuests[qId] then
        return "skipped", qlvl, pLvl
    end
    if qlvl and not WF.Engine.IsQuestInMode(qlvl, pLvl, mode) then
        if qlvl > (pLvl + 2) then
            return "high", qlvl, pLvl
        end
        return "grey", qlvl, pLvl
    end
    local isElite = WF.Engine.IsEliteOrGroupQuest and WF.Engine.IsEliteOrGroupQuest(q, curMap)
    if isElite and not (WF.db and WF.db.elites) then
        return "elite", qlvl, pLvl
    end
    local isEscort = WF.Engine.IsEscortQuest and WF.Engine.IsEscortQuest(q)
    if isEscort and WF.db and WF.db.escorts == false then
        return "escort", qlvl, pLvl
    end
    return nil
end

local function CloseQuestWindowAfterBatch(isGossip, leftCount)
    lastAutoBatchAt = -100 -- consume burst so the next manual click on this NPC stays open!
    lastBatchWasPrep = false
    if leftCount and leftCount > 0 then
        WF.Print(string.format(
            WF.L(
                "Route quests done here (%d extra left outside your filters). Talk again anytime to view them.",
                "Misiones de la ruta listas aquí (%d extra fuera de tus filtros). Habla otra vez si quieres verlas."
            ),
            leftCount
        ))
    end
    local function DoClose()
        if not ShouldAutomate() then return end
        if isGossip then
            if GossipFrame and GossipFrame:IsShown() then
                if C_GossipInfo and C_GossipInfo.CloseGossip then
                    pcall(C_GossipInfo.CloseGossip)
                elseif CloseGossip then
                    pcall(CloseGossip)
                end
            end
        else
            if QuestFrame and QuestFrame:IsShown() and CloseQuest then
                pcall(CloseQuest)
            end
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0.08, DoClose)
    else
        DoClose()
    end
end

local function CheckSilentMissingAccept(offeredSet)
    local cur = WF.Nav and WF.Nav.target
    if not (cur and cur.kind == "accept" and cur.questID and cur.npcId) then return end
    if cur.isDungeonPrep then return end -- Never permanently skip a Dungeon Prep quest!
    local targetQId = cur.questID
    local targetNpcId = cur.npcId
    local now = (GetTime and GetTime()) or 0
    -- Never skip a quest that was just opened in QUEST_DETAIL or auto-accepted (WoW 16001 race window!)
    if recentAcceptAt[targetQId] and (now - recentAcceptAt[targetQId]) < 6.0 then
        return
    end
    local okG, guid = pcall(UnitGUID, "npc")
    if not okG or not guid or WF.IsSecret(guid) or type(guid) ~= "string" then return end
    local uType, _, _, _, _, npcId = strsplit("-", guid)
    if (uType == "Creature" or uType == "Vehicle") and tonumber(npcId) == targetNpcId then
        if not offeredSet[targetQId] and not WF.Engine.IsOnQuest(targetQId) and not WF.Engine.IsCompleted(targetQId) then
            local checkAt = now
            C_Timer.After(0.65, function()
                local tNow = (GetTime and GetTime()) or 0
                if recentAcceptAt[targetQId] and (tNow - recentAcceptAt[targetQId]) < 6.0 then return end
                local cur2 = WF.Nav and WF.Nav.target
                if not (cur2 and cur2.kind == "accept" and cur2.questID == targetQId) then return end
                if WF.Engine.IsOnQuest(targetQId) or WF.Engine.IsCompleted(targetQId) then return end
                if WF.Log then
                    WF.Log("AUTO", string.format("missing_accept_skip q=%d npc=%s dt=%.2f",
                        targetQId, tostring(targetNpcId), tNow - checkAt))
                end
                local qTitle = (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(targetQId))
                    or ("Quest #" .. tostring(targetQId))
                WF.Print(string.format(
                    WF.L("Skipped unavailable quest: |cFFFFFFFF%s|r (not offered by NPC).",
                         "Misión omitida automáticamente: |cFFFFFFFF%s|r (el NPC no la ofrece)."),
                    qTitle
                ))
                WF.Router.SkipQuest(targetQId)
            end)
        end
    end
end

qFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "GOSSIP_SHOW" and C_GossipInfo then
        local avail = C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests() or {}
        local offered = {}
        for _, q in ipairs(avail) do
            if q.questID and not WF.IsSecret(q.questID) then offered[q.questID] = true end
        end
        CheckSilentMissingAccept(offered)
        if not ShouldAutomate() then return end

        local active = C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests() or {}
        for _, q in ipairs(active) do
            if q.isComplete and q.questID and not WF.IsSecret(q.questID) and WF.Engine.IsQuestReadyToTurnIn(q.questID) then
                C_GossipInfo.SelectActiveQuest(q.questID)
                return
            end
        end
        if not IsManualGuideMode() then
            for _, q in ipairs(avail) do
                if q.questID and not WF.IsSecret(q.questID)
                    and not (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(q.questID))
                    and (not IsQuestDeclinedRecently(q.questID)) and IsQuestInActiveRoute(q.questID) then
                    local isP = WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(q.questID)
                    MarkAutoBatch(isP)
                    C_GossipInfo.SelectAvailableQuest(q.questID)
                    return
                end
            end
            -- Finished all needed turn-ins & accepts here: close automatically ONLY after a Runepath auto-batch
            -- (For Dungeon Prep, close cleanly even if gossip/extra quests exist so we never chain into unrelated quests!)
            if WasRecentAutoBatch(3.5) then
                local opts = C_GossipInfo.GetOptions and C_GossipInfo.GetOptions() or {}
                if #opts == 0 or lastBatchWasPrep then
                    CloseQuestWindowAfterBatch(true, #avail)
                    return
                end
            end
        end

    elseif event == "QUEST_GREETING" then
        local nAvail = GetNumAvailableQuests and GetNumAvailableQuests() or 0
        local offered = {}
        for i = 1, nAvail do
            local qId = GetAvailableQuestInfo and select(5, GetAvailableQuestInfo(i))
            if qId and not WF.IsSecret(qId) then offered[qId] = true end
        end
        CheckSilentMissingAccept(offered)
        if not ShouldAutomate() then return end

        local nAct = GetNumActiveQuests and GetNumActiveQuests() or 0
        for i = 1, nAct do
            local _, isComplete = GetActiveTitle(i)
            local qId = GetActiveQuestID and GetActiveQuestID(i)
            if isComplete and ((not qId) or WF.IsSecret(qId) or WF.Engine.IsQuestReadyToTurnIn(qId)) then
                SelectActiveQuest(i)
                return
            end
        end
        if not IsManualGuideMode() then
            for i = 1, nAvail do
                local qId = GetAvailableQuestInfo and select(5, GetAvailableQuestInfo(i))
                if qId and not WF.IsSecret(qId)
                    and not (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(qId))
                    and (not IsQuestDeclinedRecently(qId)) and IsQuestInActiveRoute(qId) then
                    local isP = WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(qId)
                    MarkAutoBatch(isP)
                    SelectAvailableQuest(i)
                    return
                end
            end
            if WasRecentAutoBatch(3.5) then
                CloseQuestWindowAfterBatch(false, nAvail)
                return
            end
        end

    elseif event == "QUEST_FINISHED" then
        if StaticPopup_Hide then
            pcall(StaticPopup_Hide, "RUNEPATH_HIGH_LEVEL_CONFIRM")
            pcall(StaticPopup_Hide, "RUNEPATH_CROSS_ZONE_CONFIRM")
        end

    elseif event == "QUEST_ACCEPTED" then
        local a1 = (arg1 ~= nil and not WF.IsSecret(arg1)) and tonumber(arg1) or nil
        local a2 = (arg2 ~= nil and not WF.IsSecret(arg2)) and tonumber(arg2) or nil
        local qid = a2 or a1
        if qid and WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(qid)
            and WF.DungeonPrep.IsRoutingPrep and WF.DungeonPrep.IsRoutingPrep() then
            if C_Timer and C_Timer.After then
                C_Timer.After(0.18, function()
                    if not ShouldAutomate() then return end
                    local isGossip = (GossipFrame and GossipFrame:IsShown()) and true or false
                    local isQuest = (QuestFrame and QuestFrame:IsShown()) and true or false
                    if not isGossip and not isQuest then return end
                    -- Keep open only if another unaccepted DungeonPrep quest is offered on this same NPC
                    local morePrep = false
                    if isGossip and C_GossipInfo and C_GossipInfo.GetAvailableQuests then
                        for _, aq in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
                            if aq.questID and not WF.IsSecret(aq.questID) and aq.questID ~= qid
                                and not (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(aq.questID))
                                and WF.DungeonPrep.IsPrepQuest(aq.questID) then
                                morePrep = true
                                break
                            end
                        end
                    elseif isQuest and GetNumAvailableQuests and GetAvailableQuestInfo then
                        for i = 1, (GetNumAvailableQuests() or 0) do
                            local aqId = select(5, GetAvailableQuestInfo(i))
                            if aqId and not WF.IsSecret(aqId) and aqId ~= qid
                                and not (WF.Engine and WF.Engine.IsOnQuest and WF.Engine.IsOnQuest(aqId))
                                and WF.DungeonPrep.IsPrepQuest(aqId) then
                                morePrep = true
                                break
                            end
                        end
                    end
                    if morePrep then return end
                    lastAutoBatchAt = -100
                    lastBatchWasPrep = false
                    if isGossip then
                        if C_GossipInfo and C_GossipInfo.CloseGossip then
                            pcall(C_GossipInfo.CloseGossip)
                        elseif CloseGossip then
                            pcall(CloseGossip)
                        end
                    end
                    if isQuest and CloseQuest then
                        pcall(CloseQuest)
                    end
                end)
            end
        end

    elseif event == "QUEST_DETAIL" then
        if StaticPopup_Hide then
            pcall(StaticPopup_Hide, "RUNEPATH_HIGH_LEVEL_CONFIRM")
            pcall(StaticPopup_Hide, "RUNEPATH_CROSS_ZONE_CONFIRM")
        end
        local qId = GetQuestID and GetQuestID()
        if qId and not WF.IsSecret(qId) then
            local isPrep = WF.DungeonPrep and WF.DungeonPrep.IsPrepQuest and WF.DungeonPrep.IsPrepQuest(qId)
            local routingPrep = WF.DungeonPrep and WF.DungeonPrep.IsRoutingPrep and WF.DungeonPrep.IsRoutingPrep()
            -- While actively preparing a dungeon, never auto-accept or pop filter/cross-zone dialogs for unrelated quests!
            if routingPrep and not isPrep then
                return
            end
            MarkRecentAccept(qId)
            local q = WF.Data.GetQuest(qId)
            local curMap = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))
                or (WF.Router and WF.Router.activeMapID)
            if curMap and WF.IsSecret(curMap) then curMap = nil end

            -- Filter guard: warn & ask before accepting quests outside the player's Runepath filters
            -- (over-level, grey/low, elite/group, escort, or previously skipped).
            local skipReason, qlvl, pLvl = GetQuestSkipReason(q, qId, curMap)
            if skipReason == "high" then
                local qTitle = WF.Data.GetQuestTitle(qId) or (GetTitleText and GetTitleText()) or ("Quest #" .. qId)
                local warnMsg = string.format(
                    WF.L("Warning: This quest is level %d (you are level %d) — outside your current filter!",
                         "¡Aviso! Esta misión es de nivel %d (eres nivel %d) y supera tu filtro actual."),
                    qlvl, pLvl
                )
                WF.Log("AUTO", string.format("BLOCK_HIGH_LVL q=%d '%s' qlvl=%d pLvl=%d",
                    qId, tostring(qTitle), qlvl, pLvl))
                WF.Print("|cFFFFCC44" .. warnMsg .. "|r")
                local popMsg = string.format(
                    WF.L(
                        "This quest is above your current filter!\n\n|cFFFFD040%s|r  |cFFFF6050[Lv %d]|r\nYour level: |cFFFFFFFF%d|r\n\nDo you still want to accept it?",
                        "¡Esta misión supera tu filtro actual de Runepath!\n\n|cFFFFD040%s|r  |cFFFF6050[Nv %d]|r\nTu nivel actual: |cFFFFFFFF%d|r\n\n¿Seguro que quieres aceptarla?"
                    ),
                    qTitle, qlvl, pLvl
                )
                if StaticPopup_Show then
                    local dlg = StaticPopup_Show("RUNEPATH_HIGH_LEVEL_CONFIRM", popMsg)
                    if dlg then
                        dlg.data = { questID = qId }
                    end
                end
                return -- Never auto-accept an over-level quest; ask first!
            elseif skipReason == "elite" or skipReason == "escort" or skipReason == "grey" or skipReason == "skipped" then
                local qTitle = WF.Data.GetQuestTitle(qId) or (GetTitleText and GetTitleText()) or ("Quest #" .. qId)
                local reasonEn, reasonEs
                if skipReason == "elite" then
                    reasonEn = "Elite / Group quest (disabled in your filters)"
                    reasonEs = "Misión Élite / de grupo (desactivada en tus filtros)"
                elseif skipReason == "escort" then
                    reasonEn = "Escort quest (disabled in your filters)"
                    reasonEs = "Misión de escolta (desactivada en tus filtros)"
                elseif skipReason == "grey" then
                    reasonEn = string.format("Low-level / grey quest [Lv %d] (outside your filter)", qlvl or 0)
                    reasonEs = string.format("Misión gris / nivel bajo [Nv %d] (fuera de tu filtro)", qlvl or 0)
                else
                    reasonEn = "You previously skipped this quest"
                    reasonEs = "Omitiste esta misión anteriormente"
                end
                WF.Print("|cFFFFCC44" .. string.format(
                    WF.L("Note: '%s' — %s.", "Aviso: '%s' — %s."),
                    qTitle, WF.L(reasonEn, reasonEs)
                ) .. "|r")
                local popMsg = string.format(
                    WF.L(
                        "This quest is outside your current Runepath filters:\n\n|cFFFFD040%s|r\n%s\n\nDo you still want to accept it?",
                        "Esta misión está fuera de tus filtros actuales de Runepath:\n\n|cFFFFD040%s|r\n%s\n\n¿Seguro que quieres aceptarla?"
                    ),
                    qTitle, WF.L(reasonEn, reasonEs)
                )
                if StaticPopup_Show then
                    local dlg = StaticPopup_Show("RUNEPATH_HIGH_LEVEL_CONFIRM", popMsg)
                    if dlg then
                        dlg.data = { questID = qId }
                    end
                end
                return
            end
            -- Cross-zone turn-in guard: warn before accepting quests that turn in on another zone!
            local destMap = (not isPrep) and IsTurnInOutsideCurrentZone(q, curMap) or nil
            if destMap then
                local qTitle = WF.Data.GetQuestTitle(qId) or (GetTitleText and GetTitleText()) or ("Quest #" .. qId)
                local destName = WF.Data.GetMapName and WF.Data.GetMapName(destMap) or ("Zone #" .. destMap)
                local curName = WF.Data.GetMapName and WF.Data.GetMapName(curMap) or ("Zone #" .. curMap)
                local warnMsg = string.format(
                    WF.L("Warning: '%s' turns in at %s (not here in %s)!",
                         "¡Ojo! '%s' se entrega en %s (no aquí en %s)."),
                    qTitle, destName, curName
                )
                WF.Log("AUTO", string.format("BLOCK_CROSS_ZONE q=%d '%s' cur=%d dest=%d",
                    qId, tostring(qTitle), curMap, destMap))
                if ShouldPrintGuardWarn(qId) then
                    WF.Print("|cFFFFCC44" .. warnMsg .. "|r")
                end
                local popMsg = string.format(
                    WF.L(
                        "Careful! This quest turns in in another zone.\n\n|cFFFFD040%s|r\nTurn-in: |cFFFF9040%s|r\nCurrent zone: |cFFFFFFFF%s|r\n\nDo you still want to accept it?",
                        "¡Ojo! Esta misión se entrega en otra zona.\n\n|cFFFFD040%s|r\nSe entrega en: |cFFFF9040%s|r\nTu zona actual: |cFFFFFFFF%s|r\n\n¿Seguro que quieres aceptarla?"
                    ),
                    qTitle, destName, curName
                )
                if StaticPopup_Show then
                    local dlg = StaticPopup_Show("RUNEPATH_CROSS_ZONE_CONFIRM", popMsg)
                    if dlg then
                        dlg.data = { questID = qId }
                    end
                end
                return -- Never auto-accept a cross-zone turn-in quest; ask first!
            end
            if (not IsManualGuideMode()) and ShouldAutomate() and IsQuestInActiveRoute(qId) then
                MarkRecentAccept(qId)
                MarkAutoBatch(isPrep)
                WF.Log("AUTO", string.format("AUTO_ACCEPT q=%d", qId))
                -- Slight 0.08s delay + 0.24s safety retry prevents WoW 16001 from ignoring instant same-frame AcceptQuest()
                C_Timer.After(0.08, function() TryAcceptQuestSafe(qId) end)
                C_Timer.After(0.24, function() TryAcceptQuestSafe(qId) end)
            end
        end

    elseif event == "QUEST_PROGRESS" then
        if not ShouldAutomate() then return end
        C_Timer.After(0.08, function()
            if not ShouldAutomate() then return end
            if QuestFrame and QuestFrame:IsShown() and IsQuestCompletable and IsQuestCompletable() and CompleteQuest then
                MarkAutoBatch()
                pcall(CompleteQuest)
            end
        end)

    elseif event == "QUEST_COMPLETE" then
        local numChoices = GetNumQuestChoices and GetNumQuestChoices() or 0
        if numChoices > 1 then
            -- Highlight the highest vendor-value reward (+Gold) & best gear upgrade (+XX% via Armory Lens)
            C_Timer.After(0.05, function()
                if Auto.HighlightBestRewardValue then Auto.HighlightBestRewardValue(numChoices) end
                if WF.ArmoryLens and WF.ArmoryLens.HighlightQuestRewards then
                    WF.ArmoryLens.HighlightQuestRewards(numChoices)
                end
            end)
        elseif ShouldAutomate() and numChoices <= 1 and GetQuestReward then
            C_Timer.After(0.08, function()
                if not ShouldAutomate() then return end
                if QuestFrame and QuestFrame:IsShown() then
                    local nc = GetNumQuestChoices and GetNumQuestChoices() or 0
                    if nc <= 1 then
                        MarkAutoBatch()
                        pcall(GetQuestReward, nc == 1 and 1 or nil)
                    end
                end
            end)
        end
    end
end)

-- =============================================================================
-- 2. Blizzard Objective Tracker Guard (combat-safe)
-- =============================================================================
local pendingTrackerShow = false

local function IsAddonLoadedSafe(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        return C_AddOns.IsAddOnLoaded(name) == true
    elseif IsAddOnLoaded then
        return IsAddOnLoaded(name) == true
    end
    return false
end

function Auto.GetBlizzTrackerConflict()
    if IsAddonLoadedSafe("HideQuestTracker") then
        return "HideQuestTracker",
            WF.L("HideQuestTracker addon is enabled and hides Blizzard's tracker.",
                 "El addon HideQuestTracker está activo y oculta el rastreador de Blizzard.")
    end
    if IsAddonLoadedSafe("!KalielsTracker") or IsAddonLoadedSafe("KalielsTracker") then
        return "Kaliel's Tracker",
            WF.L("Kaliel's Tracker is enabled and manages the quest tracker.",
                 "Kaliel's Tracker está activo y gestiona el rastreador de misiones.")
    end
    if IsAddonLoadedSafe("MonkeyQuest") then
        return "MonkeyQuest",
            WF.L("MonkeyQuest is enabled and replaces Blizzard's quest tracker.",
                 "MonkeyQuest está activo y sustituye al rastreador de Blizzard.")
    end
    if IsAddonLoadedSafe("SorhaQuestLog") then
        return "Sorha Quest Log",
            WF.L("Sorha Quest Log is enabled and replaces Blizzard's quest tracker.",
                 "Sorha Quest Log está activo y sustituye al rastreador de Blizzard.")
    end
    if IsAddonLoadedSafe("ButterQuestTracker") then
        return "Butter Quest Tracker",
            WF.L("Butter Quest Tracker is enabled and manages the quest tracker.",
                 "Butter Quest Tracker está activo y gestiona el rastreador de misiones.")
    end
    if IsAddonLoadedSafe("Questie") and type(_G.Questie) == "table" and type(_G.Questie.db) == "table"
        and type(_G.Questie.db.profile) == "table" and _G.Questie.db.profile.trackerEnabled == true then
        return "Questie",
            WF.L("Questie's tracker is enabled and replaces Blizzard's tracker.",
                 "El rastreador de Questie está activo y sustituye al de Blizzard.")
    end
    if IsAddonLoadedSafe("Polestar") and type(_G.PolestarDB) == "table" then
        local psQolHide = type(_G.PolestarDB.settings) == "table"
            and type(_G.PolestarDB.settings.qol) == "table"
            and _G.PolestarDB.settings.qol.hideQuestTracker == true
        if psQolHide or _G.PolestarDB.hideQuestTracker or _G.PolestarDB.hideBlizzTracker then
            return "Polestar",
                WF.L("Polestar already has 'Hide the game's quest tracker' enabled.",
                     "Polestar ya tiene activado 'Ocultar el rastreador de misiones del juego'.")
        end
    end
    return nil, nil
end

function Auto.GetBlizzTrackerConflictInfo()
    local name, detail = Auto.GetBlizzTrackerConflict()
    if not name then return nil, nil end
    if type(detail) ~= "string" or detail == "" then
        detail = string.format(
            WF.L("%s is managing the quest tracker.", "%s está gestionando el rastreador de misiones."),
            tostring(name)
        )
    end
    return tostring(name), detail
end

local function GetTrackerFrames()
    local list = {}
    if _G.ObjectiveTrackerFrame then list[#list + 1] = _G.ObjectiveTrackerFrame end
    if _G.QuestWatchFrame then list[#list + 1] = _G.QuestWatchFrame end
    return list
end

function Auto.ApplyHideBlizzTracker(showRequested)
    if Auto.GetBlizzTrackerConflict() then return end
    local hide = WF.db and WF.db.hideBlizzTracker == true
    local inCombat = InCombatLockdown and InCombatLockdown()

    for _, f in ipairs(GetTrackerFrames()) do
        if hide then
            if not f._wfHooked then
                f._wfHooked = true
                hooksecurefunc(f, "Show", function(self)
                    if WF.db and WF.db.hideBlizzTracker then
                        if InCombatLockdown and InCombatLockdown() then
                            self:SetAlpha(0)
                        else
                            pcall(self.Hide, self)
                        end
                    end
                end)
            end
            if inCombat then
                f:SetAlpha(0)
            else
                pcall(f.Hide, f)
                f:SetAlpha(1)
            end
        else
            f:SetAlpha(1)
            if showRequested then
                if inCombat then
                    pendingTrackerShow = true
                else
                    pcall(f.Show, f)
                end
            end
        end
    end
    if hide or not inCombat then
        pendingTrackerShow = false
    end
end

local trkEv = CreateFrame("Frame")
trkEv:RegisterEvent("PLAYER_REGEN_ENABLED")
trkEv:RegisterEvent("PLAYER_LOGIN")
trkEv:RegisterEvent("PLAYER_ENTERING_WORLD")
trkEv:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if (WF.db and WF.db.hideBlizzTracker) or pendingTrackerShow then
            Auto.ApplyHideBlizzTracker(pendingTrackerShow)
        end
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        Auto.ApplyHideBlizzTracker(false)
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function() Auto.ApplyHideBlizzTracker(false) end)
        end
    end
end)

-- =============================================================================
-- 3. Abandon All Active Quests in Current Zone (with confirmation popup)
-- =============================================================================
StaticPopupDialogs["RUNEPATH_ABANDON_ZONE"] = {
    text = "%s",
    button1 = ACCEPT or "Yes",
    button2 = CANCEL or "Cancel",
    OnAccept = function(self, data)
        if not (data and data.questIDs) then return end
        local count = 0
        for _, qId in ipairs(data.questIDs) do
            if C_QuestLog and C_QuestLog.SetSelectedQuest and C_QuestLog.SetAbandonQuest and C_QuestLog.AbandonQuest then
                pcall(C_QuestLog.SetSelectedQuest, qId)
                pcall(C_QuestLog.SetAbandonQuest)
                pcall(C_QuestLog.AbandonQuest)
                count = count + 1
            end
        end
        WF.Print(string.format(
            WF.L("Abandoned %d quests in %s.", "Abandonadas %d misiones en %s."),
            count, tostring(data.zoneName or "")
        ))
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function Auto.PromptAbandonActiveZone()
    local mapID = WF.Router and WF.Router.activeMapID
    if not mapID then return end
    local active = WF.Engine.GetActiveQuestsForMap(mapID)
    if #active == 0 then
        WF.Print(WF.L("No active quests to abandon in this zone.", "No hay misiones activas que abandonar en esta zona."))
        return
    end
    local ids = {}
    for _, aq in ipairs(active) do ids[#ids + 1] = aq.id end
    local zName = WF.Data.GetMapName(mapID)
    local msg = string.format(
        WF.L("Abandon all %d active quests in |cFFE0B450%s|r?", "¿Abandonar las %d misiones activas de |cFFE0B450%s|r?"),
        #ids, zName
    )
    local dlg = StaticPopup_Show("RUNEPATH_ABANDON_ZONE", msg)
    if dlg then
        dlg.data = { questIDs = ids, zoneName = zName }
    end
end

-- =============================================================================
-- 3B. Detect & Abandon ONLY Quests Outside the Current Active Guide
-- =============================================================================
function Auto.GetOutsideGuideQuests(includeReady)
    local out = {}
    local keptReady = {}
    local keptDungeon = {}
    local R = WF.Router
    local mapID = R and R.activeMapID
    if not mapID then return out, keptReady, keptDungeon end
    local z = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    local inGuide = {}
    if z and z.questById then
        for qId in pairs(z.questById) do inGuide[qId] = true end
    end
    if R.steps then
        for _, s in ipairs(R.steps) do
            if s.questID then inGuide[s.questID] = true end
        end
    end

    local isDungFn = WF.DungeonPrep and WF.DungeonPrep.IsProtectedDungeonQuest
    local escortsOff = (WF.db and WF.db.escorts == false)
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        local n = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, n do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
                local qId = info.questID
                local isReady = WF.Engine.IsQuestReadyToTurnIn(qId)
                local entry = z and z.questById and z.questById[qId]
                local isFilteredEscort = escortsOff and (not isReady)
                    and WF.Engine.IsQuestEscort and WF.Engine.IsQuestEscort(qId, entry)
                if (not inGuide[qId]) or isFilteredEscort then
                    local rec = {
                        id    = qId,
                        title = (info.title and not WF.IsSecret(info.title)) and info.title or WF.Data.GetQuestTitle(qId),
                        ready = isReady,
                        reason = isFilteredEscort and "escort" or "outside",
                    }
                    if isDungFn and isDungFn(qId) then
                        keptDungeon[#keptDungeon + 1] = rec
                    elseif isReady and not includeReady then
                        keptReady[#keptReady + 1] = rec
                    else
                        out[#out + 1] = rec
                    end
                end
            end
        end
    end
    return out, keptReady, keptDungeon
end

function Auto.GetIncompleteLocalQuestsForMap(mapID)
    local incomplete = {}
    local keptReady = {}
    if not mapID or not (WF.Engine and WF.Engine.GetActiveQuestsForMap) then return incomplete, keptReady end
    local active = WF.Engine.GetActiveQuestsForMap(mapID) or {}
    for _, aq in ipairs(active) do
        local qId = aq.id
        local title = (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(qId)) or ("Quest #" .. tostring(qId))
        local rec = { id = qId, title = title, ready = aq.ready }
        if aq.ready then
            keptReady[#keptReady + 1] = rec
        else
            incomplete[#incomplete + 1] = rec
        end
    end
    return incomplete, keptReady
end

function Auto.AbandonIncompleteQuestsInMap(mapID)
    local incomplete, keptReady = Auto.GetIncompleteLocalQuestsForMap(mapID)
    local abandoned = 0
    for _, q in ipairs(incomplete) do
        if C_QuestLog and C_QuestLog.SetSelectedQuest and C_QuestLog.SetAbandonQuest and C_QuestLog.AbandonQuest then
            pcall(C_QuestLog.SetSelectedQuest, q.id)
            pcall(C_QuestLog.SetAbandonQuest)
            pcall(C_QuestLog.AbandonQuest)
            abandoned = abandoned + 1
        end
    end
    return abandoned, #keptReady
end

function Auto.PromptAbandonOutsideGuide()
    local outside, keptReady, keptDungeon = Auto.GetOutsideGuideQuests(false)
    if #outside == 0 then
        if #keptDungeon > 0 and #keptReady > 0 then
            WF.Print(string.format(
                WF.L("Keeping %d completed quest(s) and %d dungeon quest(s).",
                     "Se conservan %d misión(es) lista(s) y %d de mazmorra."),
                #keptReady, #keptDungeon
            ))
        elseif #keptDungeon > 0 then
            WF.Print(string.format(
                WF.L("Keeping %d dungeon quest(s) in your log.",
                     "Se conservan %d misión(es) de mazmorra en tu diario."),
                #keptDungeon
            ))
        elseif #keptReady > 0 then
            WF.Print(string.format(
                WF.L("Keeping %d completed off-guide quest(s) ready to turn in.",
                     "Se conservan %d misiones listas para entregar (fuera de guía)."),
                #keptReady
            ))
        else
            WF.Print(WF.L("All your active quests belong to the current guide.", "Todas tus misiones activas pertenecen a la guía actual."))
        end
        return
    end
    local ids = {}
    local names = {}
    for i, q in ipairs(outside) do
        ids[#ids + 1] = q.id
        if i <= 4 then
            local tag = (q.reason == "escort") and WF.L(" (escort)", " (escolta)") or ""
            names[#names + 1] = "• " .. tostring(q.title) .. tag
        end
    end
    if #outside > 4 then
        names[#names + 1] = string.format(WF.L("... and %d more", "... y %d más"), #outside - 4)
    end
    local keptNote = ""
    if #keptReady > 0 then
        keptNote = keptNote .. string.format(
            WF.L("\n|cFF44FF66(Keeping %d completed quest(s) ready to turn in)|r",
                 "\n|cFF44FF66(Se conservarán %d listas para entregar)|r"),
            #keptReady
        )
    end
    if #keptDungeon > 0 then
        keptNote = keptNote .. string.format(
            WF.L("\n|cFF44FF66(Keeping %d dungeon quest(s) and chains)|r",
                 "\n|cFF44FF66(Se conservarán %d misiones/cadenas de mazmorra)|r"),
            #keptDungeon
        )
    end
    local msg = string.format(
        WF.L("Abandon %d incomplete quests NOT in your current guide?\n\n%s\n\n|cFF90E0A8(Your current zone quests will NOT be touched)|r%s",
             "¿Abandonar %d misiones incompletas que NO son de tu guía actual?\n\n%s\n\n|cFF90E0A8(Las misiones de tu zona actual NO se tocarán)|r%s"),
        #ids, table.concat(names, "\n"), keptNote
    )
    local dlg = StaticPopup_Show("RUNEPATH_ABANDON_ZONE", msg)
    if dlg then
        dlg.data = {
            questIDs = ids,
            zoneName = WF.L("off-guide quests", "misiones fuera de guía"),
        }
    end
end

-- =============================================================================
-- 3C. Skip or Abandon the Current Single Step / Quest from the HUD
-- =============================================================================
StaticPopupDialogs["RUNEPATH_ABANDON_SINGLE"] = {
    text = "%s",
    button1 = ACCEPT or "Yes",
    button2 = CANCEL or "Cancel",
    OnAccept = function(self, data)
        if not (data and data.questID) then return end
        local qId = data.questID
        if C_QuestLog and C_QuestLog.SetSelectedQuest and C_QuestLog.SetAbandonQuest and C_QuestLog.AbandonQuest then
            pcall(C_QuestLog.SetSelectedQuest, qId)
            pcall(C_QuestLog.SetAbandonQuest)
            pcall(C_QuestLog.AbandonQuest)
        end
        if WF.Router and WF.Router.SkipQuest then
            WF.Router.SkipQuest(qId)
        end
        WF.Print(string.format(
            WF.L("Abandoned and skipped: |cFFFFFFFF%s|r", "Abandonada y omitida: |cFFFFFFFF%s|r"),
            tostring(data.title or ("Quest #" .. qId))
        ))
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

StaticPopupDialogs["RUNEPATH_SKIP_STEP_CONFIRM"] = {
    text = "%s",
    button1 = WF.L("Skip", "Omitir"),
    button2 = CANCEL or "Cancel",
    OnAccept = function(self, data)
        if not (data and data.questID) then return end
        local qId = data.questID
        if WF.Router and WF.Router.SkipQuest then
            WF.Router.SkipQuest(qId)
        end
        WF.Print(string.format(
            WF.L("Skipped step: |cFFFFFFFF%s|r", "Paso omitido: |cFFFFFFFF%s|r"),
            tostring(data.title or ("Quest #" .. qId))
        ))
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function Auto.PromptSkipStep(questID, title)
    if not questID then return end
    local qTitle = title or (WF.Data and WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(questID)) or ("Quest #" .. tostring(questID))
    local msg = string.format(
        WF.L("Skip |cFFE0B450%s|r?\n\nThis quest will be hidden from the guide. You can recover it anytime using |cFFFFFFFFRestore skipped quests|r or |cFFFFFFFF/rp unskip|r.",
             "¿Omitir |cFFE0B450%s|r?\n\nEsta misión se ocultará de la guía. Podrás recuperarla cuando quieras con |cFFFFFFFFRestaurar misiones omitidas|r o |cFFFFFFFF/rp unskip|r."),
        tostring(qTitle)
    )
    local dlg = StaticPopup_Show("RUNEPATH_SKIP_STEP_CONFIRM", msg)
    if dlg then
        dlg.data = { questID = questID, title = qTitle }
    end
end

StaticPopupDialogs["RUNEPATH_CANCEL_TARGET_CONFIRM"] = {
    text = "%s",
    button1 = WF.L("Cancel target", "Sí, cancelar"),
    button2 = WF.L("Keep", "Seguir"),
    OnAccept = function()
        if WF.Nav and WF.Nav.ClearManualTarget then
            WF.Nav.ClearManualTarget()
        end
        if WF.GuideFrame and WF.GuideFrame.Refresh then WF.GuideFrame.Refresh() end
        if WF.RadarFrame and WF.RadarFrame.Refresh then WF.RadarFrame.Refresh() end
        WF.Print(WF.L("Cancelled target; returned to automatic route.", "Destino cancelado; de vuelta a la ruta automática."))
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function Auto.SkipOrAbandonCurrentStep()
    if WF.Nav and WF.Nav.manualTarget then
        local mt = WF.Nav.manualTarget
        local j = WF.Services and WF.Services.journey
        local lbl = (mt and mt.title)
            or (mt and mt.npcName)
            or (j and j.finalStep and j.finalStep.title)
            or WF.L("current target", "destino actual")
        local msg
        if j and j.isAuto then
            msg = string.format(
                WF.L("Cancel travel route |cFFE0B450%s|r?\n\nRunepath will stop guiding you to this flight/boat and return to the quest step directly.",
                     "¿Cancelar la ruta de viaje |cFFE0B450%s|r?\n\nRunepath dejará de guiarte a este vuelo/barco y volverá directamente a la misión."),
                tostring(lbl)
            )
        else
            msg = string.format(
                WF.L("Cancel |cFFE0B450%s|r?\n\nYou will return to your automatic quest route.",
                     "¿Cancelar |cFFE0B450%s|r?\n\nVolverás a tu ruta automática de misiones."),
                tostring(lbl)
            )
        end
        StaticPopup_Show("RUNEPATH_CANCEL_TARGET_CONFIRM", msg)
        return
    end
    local cur = (WF.Nav and WF.Nav.target) or (WF.Router and WF.Router.steps and WF.Router.steps[1])
    if not (cur and cur.questID) then
        WF.Print(WF.L("No active step to skip right now.", "No hay ningún paso activo que omitir ahora."))
        return
    end
    local qId = cur.questID
    local title = cur.title or WF.Data.GetQuestTitle(qId)
    if WF.Engine.IsOnQuest(qId) then
        local msg = string.format(
            WF.L("Abandon and skip |cFFE0B450%s|r?\n\nThis will abandon the quest from your log and hide it from this guide.",
                 "¿Abandonar y omitir |cFFE0B450%s|r?\n\nLa abandonará de tu registro de misiones y la ocultará de esta guía."),
            tostring(title)
        )
        local dlg = StaticPopup_Show("RUNEPATH_ABANDON_SINGLE", msg)
        if dlg then
            dlg.data = { questID = qId, title = title }
        end
    else
        Auto.PromptSkipStep(qId, title)
    end
end

-- =============================================================================
-- 4. Active Objective Mob Tooltip (by numeric NPC ID — works in any language!)
-- =============================================================================
local targetNpcs = {} -- [npcID] = { quest, line, isPreFarm, have, need, chance }

local function IsTradeablePreFarmItem(itemID)
    return WF.Data.IsTradeablePreFarmItem(itemID)
end

local doneKillNpcs = {}

local function RebuildMobCache()
    wipe(targetNpcs)
    wipe(doneKillNpcs)
    local R = WF.Router
    if not (R and R.activeMapID) then return end

    -- 1. Active quests in this zone (BOTH kill & loot objectives count!)
    local active = WF.Engine.GetActiveQuestsForMap(R.activeMapID)
    for _, aq in ipairs(active) do
        if not aq.ready then
            local q = WF.Data.GetQuest(aq.id)
            local qTitle = WF.Data.GetQuestTitle(aq.id)
            local liveObjs = WF.Data.GetLiveObjectives(aq.id)
            if q and type(q.objectives) == "table" then
                for idx, obj in ipairs(q.objectives) do
                    local done = liveObjs and liveObjs[idx] and liveObjs[idx].finished
                    if done then
                        if obj.kind == "kill" and obj.target then
                            doneKillNpcs[obj.target] = true
                        end
                    else
                        local line = (liveObjs and liveObjs[idx] and liveObjs[idx].text) or qTitle
                        local prog = type(line) == "string" and line:match("(%d+/%d+)") or nil
                        if obj.kind == "kill" and obj.target then
                            targetNpcs[obj.target] = {
                                questID   = aq.id,
                                objIdx    = idx,
                                quest     = qTitle,
                                line      = line,
                                isPreFarm = false,
                                kind      = "kill",
                                prog      = prog,
                            }
                        elseif obj.kind == "item" and obj.target then
                            local it = WF.Data.GetItem(obj.target)
                            if it and type(it.sources) == "table" then
                                for _, src in ipairs(it.sources) do
                                    if src.kind == "npc" and src.id then
                                        targetNpcs[src.id] = {
                                            questID   = aq.id,
                                            objIdx    = idx,
                                            quest     = qTitle,
                                            line      = line,
                                            isPreFarm = false,
                                            kind      = "loot",
                                            prog      = prog,
                                        }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- 2. Unaccepted reachable quests in this zone -> TRUE PRE-FARM ONLY (tradeable loot drops, NEVER kills!)
    if R.zoneEval and R.zoneEval.reachable then
        for qId in pairs(R.zoneEval.reachable) do
            local q = WF.Data.GetQuest(qId)
            if q and type(q.objectives) == "table" then
                local qTitle = WF.Data.GetQuestTitle(qId)
                for _, obj in ipairs(q.objectives) do
                    if obj.kind == "item" and obj.target then
                        local okPF, itRec = IsTradeablePreFarmItem(obj.target)
                        if okPF and itRec and type(itRec.sources) == "table" then
                            local need = tonumber(obj.count) or 1
                            local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(obj.target, true))
                                or (GetItemCount and GetItemCount(obj.target, true)) or 0
                            if have < need then
                                local itemName = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(obj.target))
                                    or (GetItemInfo and GetItemInfo(obj.target))
                                    or itRec.name or ("Item #" .. obj.target)
                                for _, src in ipairs(itRec.sources) do
                                    local ch = tonumber(src.chance)
                                    -- Skip unknown/tiny random world drops (< 10%, e.g. Healing Potion on beasts)
                                    if src.kind == "npc" and src.id and ch and ch >= 10 and not targetNpcs[src.id] then
                                        targetNpcs[src.id] = {
                                            quest     = qTitle,
                                            line      = itemName,
                                            isPreFarm = true,
                                            kind      = "loot",
                                            have      = have,
                                            need      = need,
                                            prog      = string.format("%d/%d", have, need),
                                            chance    = ch,
                                        }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

local activeQuestHints = {}

local function RebuildActiveQuestHints()
    wipe(activeQuestHints)
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and WF.Data and WF.Data.GetQuestSummary) then
        return
    end
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
            local qId = info.questID
            if not WF.Engine.IsQuestReadyToTurnIn(qId) then
                local summary = WF.Data.GetQuestSummary(qId)
                if summary and #summary >= 8 then
                    local liveObjs = WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(qId)
                    local line = nil
                    if type(liveObjs) == "table" then
                        for _, o in ipairs(liveObjs) do
                            if o and not o.finished and o.text and o.text ~= "" then
                                line = o.text
                                break
                            end
                        end
                    end
                    activeQuestHints[#activeQuestHints + 1] = {
                        questID      = qId,
                        quest        = info.title or WF.Data.GetQuestTitle(qId) or ("Quest #" .. qId),
                        summaryLower = summary:lower(),
                        line         = line or summary,
                    }
                end
            end
        end
    end
end

local function MatchQuestHintByUnitName(unit)
    if #activeQuestHints == 0 then return nil end
    local okA, canAtk = pcall(UnitCanAttack, "player", unit)
    if not okA or WF.IsSecret(canAtk) or not canAtk then return nil end
    local okN, name = pcall(UnitName, unit)
    if not okN or type(name) ~= "string" or WF.IsSecret(name) or #name < 5 then return nil end
    local low = name:lower()
    local stem = low:gsub("s$", "")
    for i = 1, #activeQuestHints do
        local h = activeQuestHints[i]
        if h.summaryLower:find(low, 1, true) or (#stem >= 5 and h.summaryLower:find(stem, 1, true)) then
            local liveObjs = WF.Data and WF.Data.GetLiveObjectives and WF.Data.GetLiveObjectives(h.questID)
            if type(liveObjs) == "table" and #liveObjs > 0 then
                local matchedAny, matchedUnfinished, firstUnfinished = false, nil, nil
                for _, o in ipairs(liveObjs) do
                    if o and type(o.text) == "string" and o.text ~= "" then
                        if (not o.finished) and (not firstUnfinished) then
                            firstUnfinished = o.text
                        end
                        local oLow = o.text:lower()
                        if oLow:find(low, 1, true) or (#stem >= 5 and oLow:find(stem, 1, true)) then
                            matchedAny = true
                            if not o.finished then
                                matchedUnfinished = o.text
                                break
                            end
                        end
                    end
                end
                -- If this mob has its own objective line and it is already finished (e.g. 8/8 Gordunni Warlock),
                -- NEVER show another unfinished mob's objective (e.g. 6/8 Gordunni Shaman) on its tooltip!
                if matchedUnfinished then
                    return { questID = h.questID, quest = h.quest, line = matchedUnfinished }
                elseif not matchedAny and firstUnfinished then
                    return { questID = h.questID, quest = h.quest, line = firstUnfinished }
                end
            else
                return h
            end
        end
    end
    return nil
end

function Auto.GetTargetNpcInfo() return nil end -- reserved

local function AppendMobTooltip(tooltip)
    if not tooltip or tooltip ~= GameTooltip then return end
    if not next(targetNpcs) and #activeQuestHints == 0 then return end
    if IsInInstance and select(1, IsInInstance()) then return end -- 100% safe inside dungeons/raids!
    local okU, _, unit = pcall(tooltip.GetUnit, tooltip)
    if not okU or WF.IsSecret(unit) or type(unit) ~= "string" then unit = "mouseover" end
    local okE, exists = pcall(UnitExists, unit)
    if not okE or not exists or WF.IsSecret(exists) then return end
    local okP, isPl = pcall(UnitIsPlayer, unit)
    if not okP or WF.IsSecret(isPl) or isPl then return end
    local okG, guid = pcall(UnitGUID, unit)
    if not okG or not guid or WF.IsSecret(guid) or type(guid) ~= "string" then return end
    local uType, _, _, _, _, npcId = strsplit("-", guid)
    if uType ~= "Creature" and uType ~= "Vehicle" then return end
    local npcNum = tonumber(npcId)
    local info = npcNum and targetNpcs[npcNum] or nil
    if not info then
        if npcNum and doneKillNpcs[npcNum] then return end
        info = MatchQuestHintByUnitName(unit)
    end
    if not info then return end

    local lineText = info.line
    if (not info.isPreFarm) and info.questID and info.objIdx and WF.Data and WF.Data.GetLiveObjectives then
        local liveObjs = WF.Data.GetLiveObjectives(info.questID)
        local lo = liveObjs and liveObjs[info.objIdx]
        if lo then
            if lo.finished then return end
            if type(lo.text) == "string" and lo.text ~= "" then
                lineText = lo.text
            end
        end
    end

    local p = WF.Theme.Get()
    tooltip:AddLine(" ")
    if info.isPreFarm then
        tooltip:AddLine(WF.L("|cFFFFD040[Runepath — Pre-farm]|r ", "|cFFFFD040[Runepath — Pre-farmeo]|r ") .. tostring(info.quest))
        local ch = (info.chance and info.chance > 0 and info.chance < 100) and string.format(" (%.0f%%)", info.chance) or ""
        tooltip:AddLine(string.format(
            WF.L("  Drops: %s (%d/%d)%s", "  Dropea: %s (%d/%d)%s"),
            tostring(lineText), info.have or 0, info.need or 1, ch
        ), 0.95, 0.91, 0.82)
    else
        tooltip:AddLine("|cFF" .. WF.Theme.RgbToHex(p.accent) .. "[Runepath]|r " .. tostring(info.quest))
        if lineText and lineText ~= info.quest then
            tooltip:AddLine("  • " .. tostring(lineText), 0.92, 0.92, 0.94)
        end
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, AppendMobTooltip)
elseif GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetUnit", AppendMobTooltip)
end

-- =============================================================================
-- 5. Automatic Golden '!' Nameplate Badge + Optional Plater Highlight
-- =============================================================================
local PLATE_QUEST_TEX = "Interface\\AddOns\\Runepath\\Media\\rp_plate_quest.png"

local function IsUnitActiveQuestMob(unit)
    if not unit or (WF.IsSecret and WF.IsSecret(unit)) then return false end
    if not next(targetNpcs) and #activeQuestHints == 0 then return false end
    if IsInInstance and select(1, IsInInstance()) then return false end
    local okE, exists = pcall(UnitExists, unit)
    if not okE or not exists or (WF.IsSecret and WF.IsSecret(exists)) then return false end
    local okP, isPl = pcall(UnitIsPlayer, unit)
    if not okP or isPl or (WF.IsSecret and WF.IsSecret(isPl)) then return false end
    local okD, isDead = pcall(UnitIsDeadOrGhost, unit)
    if okD and isDead and not (WF.IsSecret and WF.IsSecret(isDead)) then return false end
    local okA, canAtk = pcall(UnitCanAttack, "player", unit)
    if not okA or not canAtk or (WF.IsSecret and WF.IsSecret(canAtk)) then return false end
    local okG, guid = pcall(UnitGUID, unit)
    if not okG or not guid or type(guid) ~= "string" or (WF.IsSecret and WF.IsSecret(guid)) then return false end
    local uType, _, _, _, _, npcId = strsplit("-", guid)
    if uType ~= "Creature" and uType ~= "Vehicle" then return false end
    local npcNum = tonumber(npcId)
    local info = npcNum and targetNpcs[npcNum] or nil
    if info then
        if (not info.isPreFarm) and info.questID and info.objIdx and WF.Data and WF.Data.GetLiveObjectives then
            local liveObjs = WF.Data.GetLiveObjectives(info.questID)
            local lo = liveObjs and liveObjs[info.objIdx]
            if lo and lo.finished then return false end
        end
        return true
    end
    if npcNum and doneKillNpcs[npcNum] then return false end
    return MatchQuestHintByUnitName(unit) ~= nil
end

local function UpdateNameplateQuestBadge(unit, forceHide)
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit and unit) then return end
    local okP, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if not okP or not plate then return end
    local show = (not forceHide) and IsUnitActiveQuestMob(unit)
    if not show then
        if plate._rpQuestBadge then plate._rpQuestBadge:Hide() end
        return
    end
    local badge = plate._rpQuestBadge
    if not badge then
        local anchor = plate.UnitFrame or plate.unitFrame or plate
        badge = plate:CreateTexture(nil, "OVERLAY", nil, 7)
        badge:SetSize(20, 20)
        badge:SetTexture(PLATE_QUEST_TEX)
        badge:SetPoint("RIGHT", anchor, "LEFT", -3, 0)
        plate._rpQuestBadge = badge
    end
    badge:Show()
end

local function RefreshAllNameplateBadges()
    if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
    local ok, plates = pcall(C_NamePlate.GetNamePlates)
    if not ok or type(plates) ~= "table" then return end
    for i = 1, #plates do
        local plate = plates[i]
        local unit = plate and (plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit))
        if unit then
            UpdateNameplateQuestBadge(unit, false)
        elseif plate and plate._rpQuestBadge then
            plate._rpQuestBadge:Hide()
        end
    end
end

local function TintPlaterPlate(unit)
    if not (_G.Plater and Plater.SetNameplateColor) then return end
    if not next(targetNpcs) then return end
    if IsInInstance and select(1, IsInInstance()) then return end
    if not unit or WF.IsSecret(unit) then return end
    local okG, guid = pcall(UnitGUID, unit)
    if not okG or not guid or WF.IsSecret(guid) or type(guid) ~= "string" then return end
    local uType, _, _, _, _, npcId = strsplit("-", guid)
    if (uType ~= "Creature" and uType ~= "Vehicle") or not targetNpcs[tonumber(npcId)] then return end
    local plate = C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit)
    if plate and plate.unitFrame then
        local p = WF.Theme.Get()
        pcall(Plater.SetNameplateColor, plate.unitFrame, { p.accent[1], p.accent[2], p.accent[3], 1 })
    end
end

local plateEv = CreateFrame("Frame")
plateEv:RegisterEvent("NAME_PLATE_UNIT_ADDED")
plateEv:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
plateEv:RegisterEvent("PLAYER_TARGET_CHANGED")
plateEv:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then
        UpdateNameplateQuestBadge(unit, false)
        C_Timer.After(0.05, function()
            UpdateNameplateQuestBadge(unit, false)
            TintPlaterPlate(unit)
        end)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        UpdateNameplateQuestBadge(unit, true)
    elseif event == "PLAYER_TARGET_CHANGED" then
        if WF.Nav and WF.Nav.manualTarget then return end
        if IsInInstance and select(1, IsInInstance()) then return end
        if not next(targetNpcs) and #activeQuestHints == 0 then return end
        local okE, exists = pcall(UnitExists, "target")
        if not okE or not exists or WF.IsSecret(exists) then return end
        local okP, isPl = pcall(UnitIsPlayer, "target")
        if not okP or isPl or WF.IsSecret(isPl) then return end
        local okG, guid = pcall(UnitGUID, "target")
        if not okG or not guid or WF.IsSecret(guid) or type(guid) ~= "string" then return end
        local uType, _, _, _, _, npcId = strsplit("-", guid)
        if uType ~= "Creature" and uType ~= "Vehicle" then return end
        local info = targetNpcs[tonumber(npcId)] or MatchQuestHintByUnitName("target")
        if info and info.questID and not info.isPreFarm and WF.Router and WF.Router.SetLiveFocusQuest then
            WF.Router.SetLiveFocusQuest(info.questID)
        end
    end
end)

WF.On("QUEST_PROGRESS_TICK", RefreshAllNameplateBadges)
WF.On("STATE_CHANGED", RefreshAllNameplateBadges)

-- =============================================================================
-- 6. Suggested Auction House Buys for a Zone (tradeable quest items only)
-- =============================================================================
local function IsPlayerSelfFound()
    if C_GameRules and C_GameRules.IsSelfFound and C_GameRules.IsSelfFound() then
        return true
    end
    if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, 431567) -- Self-Found Adventurer
        if ok and aura then return true end
    end
    return false
end

local function IsItemSoldByVendor(itRec)
    if not itRec then return false end
    if itRec.vendor == true then return true end
    if type(itRec.vendors) == "table" and next(itRec.vendors) ~= nil then return true end
    if type(itRec.sources) == "table" then
        for _, src in ipairs(itRec.sources) do
            if src.kind == "vendor" then return true end
        end
    end
    return false
end

function Auto.GetZoneAuctionBuys(ev)
    if not (ev and ev.zone) then return nil end
    if IsPlayerSelfFound() then return nil end
    local needed = {} -- [itemID] = { id, name, need, have }

    local function ScanQuest(qId)
        local q = WF.Data.GetQuest(qId)
        if not (q and type(q.objectives) == "table") then return end
        for _, obj in ipairs(q.objectives) do
            if obj.kind == "item" and obj.target and obj.target > 0 then
                local itemID = obj.target
                local classID = (C_Item and C_Item.GetItemInfoInstant and select(6, C_Item.GetItemInfoInstant(itemID)))
                    or (GetItemInfoInstant and select(6, GetItemInfoInstant(itemID)))
                local bindType = (C_Item and C_Item.GetItemInfo and select(14, C_Item.GetItemInfo(itemID)))
                    or (GetItemInfo and select(14, GetItemInfo(itemID)))
                -- Exclude Quest items (classID 12), BoP (1), Quest-bound (4), and NPC vendor items
                if classID and classID ~= 12 and bindType ~= 1 and bindType ~= 4 then
                    local itRec = WF.Data.GetItem(itemID)
                    if not (itRec and itRec.questItem) and not IsItemSoldByVendor(itRec) then
                        local qty = tonumber(obj.count) or 1
                        local e = needed[itemID]
                        if not e then
                            local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(itemID, true))
                                or (GetItemCount and GetItemCount(itemID, true)) or 0
                            local name = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(itemID))
                                or (GetItemInfo and GetItemInfo(itemID))
                                or (itRec and itRec.name) or ("Item #" .. itemID)
                            e = { id = itemID, name = name, need = 0, have = have }
                            needed[itemID] = e
                        end
                        e.need = e.need + qty
                    end
                end
            end
        end
    end

    if ev.reachable then
        for qId in pairs(ev.reachable) do ScanQuest(qId) end
    end
    for _, entry in ipairs(ev.zone.quests) do
        if WF.Engine.IsOnQuest(entry.id) and not WF.Engine.IsQuestReadyToTurnIn(entry.id) then
            ScanQuest(entry.id)
        end
    end

    local out = {}
    for _, e in pairs(needed) do
        if e.have < e.need then
            e.short = e.need - e.have
            out[#out + 1] = e
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

WF.On("ROUTE_UPDATED", function(meta)
    if meta and meta.proximity then return end
    RebuildMobCache()
end)

-- Smart End-of-Zone Summary helper (ready turn-ins + pre-farmed items in bags)
function Auto.GetZoneCompletionSummary(mapID)
    local readyQuests = {}
    local preFarmItems = {}
    if not mapID then return readyQuests, preFarmItems end

    local active = WF.Engine.GetActiveQuestsForMap(mapID)
    for _, aq in ipairs(active) do
        if aq.ready then
            readyQuests[#readyQuests + 1] = WF.Data.GetQuestTitle(aq.id)
        end
    end

    local z = WF.ZoneIndex and WF.ZoneIndex.zones and WF.ZoneIndex.zones[mapID]
    if z and type(z.quests) == "table" then
        local seenItems = {}
        for _, entry in ipairs(z.quests) do
            if not WF.Engine.IsCompleted(entry.id) and not WF.Engine.IsOnQuest(entry.id) then
                local q = WF.Data.GetQuest(entry.id)
                if q and type(q.objectives) == "table" then
                    for _, obj in ipairs(q.objectives) do
                        if obj.kind == "item" and obj.target and not seenItems[obj.target] then
                            local okPF, itRec = IsTradeablePreFarmItem(obj.target)
                            if okPF then
                                local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(obj.target, false))
                                    or (GetItemCount and GetItemCount(obj.target, false)) or 0
                                if have > 0 then
                                    seenItems[obj.target] = true
                                    local name = (C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(obj.target))
                                        or (GetItemInfo and GetItemInfo(obj.target))
                                        or (itRec and itRec.name) or ("Item #" .. obj.target)
                                    preFarmItems[#preFarmItems + 1] = { name = name, have = have }
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return readyQuests, preFarmItems
end

-- =============================================================================
-- 7. Bag Item Tooltip Protection ("Needed for: <Quest> — Do not sell!")
-- =============================================================================
local neededItemsCache = {} -- [itemID] = { quest, need, have, isPreFarm }

-- Always prefer WoW's live quest-log objective counts (numRequired / numFulfilled) over DB obj.count,
-- because custom WoW Forever quests can carry placeholder count=1 in upstream datasets (e.g. 95261 It Takes Guts).
local function FindLiveItemObjective(liveObjs, objIdx, itemID)
    if type(liveObjs) ~= "table" or #liveObjs == 0 then return nil end
    local itRec = WF.Data and WF.Data.GetItem and WF.Data.GetItem(itemID)
    local name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID))
        or (itRec and itRec.name) or nil
    if type(name) == "string" and name ~= "" and not WF.IsSecret(name) then
        local needle = name:lower()
        for _, cand in ipairs(liveObjs) do
            if cand and type(cand.text) == "string" and not WF.IsSecret(cand.text)
                and cand.text:lower():find(needle, 1, true) then
                return cand
            end
        end
    end
    local lo = objIdx and liveObjs[objIdx] or nil
    if lo and (lo.type == "item" or lo.type == "object" or lo.type == nil) then
        return lo
    end
    return nil
end

local function ResolveLiveItemCounts(qId, objIdx, itemID, fallbackNeed)
    local need = tonumber(fallbackNeed) or 1
    local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(itemID, true))
        or (GetItemCount and GetItemCount(itemID, true)) or 0
    local finished = false
    if qId and WF.Data and WF.Data.GetLiveObjectives then
        local liveObjs = WF.Data.GetLiveObjectives(qId)
        local lo = FindLiveItemObjective(liveObjs, objIdx, itemID)
        if lo then
            local lReq = tonumber(lo.numRequired)
            local lFul = tonumber(lo.numFulfilled)
            if lReq and lReq > 0 then need = lReq end
            if lFul and lFul >= 0 then have = lFul end
            if lo.finished == true then finished = true end
        end
    end
    return have, need, finished
end

local function RebuildNeededItemsCache()
    wipe(neededItemsCache)
    local R = WF.Router
    if not (R and R.activeMapID) then return end

    local function AddQuestItems(qId, isPreFarm)
        local q = WF.Data.GetQuest(qId)
        if not (q and type(q.objectives) == "table") then return end
        local qTitle = WF.Data.GetQuestTitle(qId)
        for idx, obj in ipairs(q.objectives) do
            if obj.kind == "item" and obj.target and obj.target > 0 then
                local itemID = obj.target
                local have, need
                if not isPreFarm then
                    have, need = ResolveLiveItemCounts(qId, idx, itemID, obj.count)
                else
                    need = tonumber(obj.count) or 1
                    have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(itemID, true))
                        or (GetItemCount and GetItemCount(itemID, true)) or 0
                end
                if not neededItemsCache[itemID] then
                    neededItemsCache[itemID] = {
                        quest     = qTitle,
                        questID   = qId,
                        objIdx    = idx,
                        need      = need,
                        have      = have,
                        isPreFarm = isPreFarm,
                    }
                end
            end
        end
    end

    local active = WF.Engine.GetActiveQuestsForMap(R.activeMapID)
    for _, aq in ipairs(active) do
        if not aq.ready then AddQuestItems(aq.id, false) end
    end
    if R.zoneEval and R.zoneEval.reachable then
        for qId in pairs(R.zoneEval.reachable) do
            AddQuestItems(qId, true)
        end
    end
end

local function FindBagStarterQuestForItem(itemID)
    if not (itemID and C_Container and C_Container.GetContainerItemID and C_Container.GetContainerItemQuestInfo) then
        return nil
    end
    for bag = 0, 4 do
        local n = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, n do
            if C_Container.GetContainerItemID(bag, slot) == itemID then
                local qInfo = C_Container.GetContainerItemQuestInfo(bag, slot)
                if qInfo and qInfo.questID and not qInfo.isActive then
                    return qInfo.questID
                end
            end
        end
    end
    return nil
end

local function AppendItemTooltip(tooltip, data)
    if not tooltip or tooltip ~= GameTooltip then return end
    local itemID = data and data.id
    if not itemID and tooltip.GetItem then
        local ok, _, link = pcall(tooltip.GetItem, tooltip)
        if ok and type(link) == "string" and not WF.IsSecret(link) then
            itemID = tonumber(link:match("item:(%d+)"))
        end
    end
    if not itemID or WF.IsSecret(itemID) then return end

    local info = neededItemsCache[itemID]
    local starterQId = FindBagStarterQuestForItem(itemID)
    if not info and not starterQId then return end

    tooltip:AddLine(" ")
    if starterQId and not WF.Engine.IsCompleted(starterQId) and not WF.Engine.IsOnQuest(starterQId) then
        local q = WF.Data.GetQuest(starterQId)
        local qlvl = q and tonumber(q.level) or nil
        local qTitle = WF.Data.GetQuestTitle(starterQId)
        local pLvl = UnitLevel("player") or 1
        local mode = (WF.db and WF.db.mode) or "normal"
        tooltip:AddLine(string.format(
            WF.L("|cFFFFD840[Runepath]|r Starts quest: |cFFFFFFFF%s|r%s",
                 "|cFFFFD840[Runepath]|r Inicia misión: |cFFFFFFFF%s|r%s"),
            qTitle, qlvl and (" (Lv " .. qlvl .. ")") or ""
        ))
        if qlvl and not WF.Engine.IsQuestInMode(qlvl, pLvl, mode) and qlvl > (pLvl + 2) then
            tooltip:AddLine(WF.L("  Tip: This quest is above your current filter — you can save it for later.",
                                 "  Consejo: Esta misión supera tu nivel actual; puedes guardarla para más adelante."), 1.0, 0.68, 0.28, true)
        else
            tooltip:AddLine(WF.L("  Tip: Right-click this item in your bag to accept the quest!",
                                 "  Consejo: ¡Haz clic derecho en este objeto en tu mochila para aceptar la misión!"), 0.45, 0.94, 0.62, true)
        end
    end

    if info then
        if info.isPreFarm then
            tooltip:AddLine(string.format(
                WF.L("|cFFFFD040[Runepath]|r Needed soon for: |cFFFFFFFF%s|r (%d/%d)",
                     "|cFFFFD040[Runepath]|r Lo necesitarás pronto para: |cFFFFFFFF%s|r (%d/%d)"),
                info.quest, info.have, info.need
            ))
            tooltip:AddLine(WF.L("  Keep it in your bags — do not sell or delete it!",
                                 "  ¡Guárdalo en tu mochila — no lo vendas ni lo tires!"), 1.0, 0.72, 0.30, true)
        else
            local liveHave, liveNeed, liveDone = ResolveLiveItemCounts(info.questID, info.objIdx, itemID, info.need)
            tooltip:AddLine(string.format(
                WF.L("|cFF46DCC8[Runepath]|r Active quest: |cFFFFFFFF%s|r (%d/%d)",
                     "|cFF46DCC8[Runepath]|r Misión activa: |cFFFFFFFF%s|r (%d/%d)"),
                info.quest, liveHave, liveNeed
            ))
            if liveDone or liveHave >= liveNeed then
                tooltip:AddLine(WF.L("  You already have enough — ready to turn in!",
                                     "  ¡Ya tienes suficientes para entregar la misión!"), 0.40, 0.95, 0.56, true)
            else
                local left = liveNeed - liveHave
                tooltip:AddLine(string.format(
                    WF.L("  Keep it in your bags — you still need %d more.",
                         "  Guárdalo en tu mochila — aún te faltan %d más."),
                    left
                ), 0.85, 0.90, 0.95, true)
            end
        end
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AppendItemTooltip)
elseif GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetItem", AppendItemTooltip)
end

WF.On("ROUTE_UPDATED", function(meta)
    if meta and meta.proximity then return end
    RebuildNeededItemsCache()
    RebuildActiveQuestHints()
end)

-- =============================================================================
-- 8. Quest-Starter Bag Item Detector (respects active Runepath difficulty mode!)
-- =============================================================================
local announcedStarters = {}

local function ScanStarterItems()
    if not (C_Container and C_Container.GetContainerItemQuestInfo) then return end
    local pLvl = UnitLevel("player") or 1
    local mode = (WF.db and WF.db.mode) or "normal"

    for bag = 0, 4 do
        local n = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, n do
            local qInfo = C_Container.GetContainerItemQuestInfo(bag, slot)
            if qInfo and qInfo.questID and not qInfo.isActive and not announcedStarters[qInfo.questID] then
                local qId = qInfo.questID
                if not WF.Engine.IsCompleted(qId) and not WF.Engine.IsOnQuest(qId) then
                    announcedStarters[qId] = true
                    local q = WF.Data.GetQuest(qId)
                    local qlvl = q and tonumber(q.level) or nil
                    local qTitle = WF.Data.GetQuestTitle(qId)
                    if not qlvl or WF.Engine.IsQuestInMode(qlvl, pLvl, mode) then
                        WF.Print(string.format(
                            WF.L("Quest-starter item in bags: |cFFFFD840%s|r (click it in your bags to accept!)",
                                 "Objeto que inicia misión en tus bolsas: |cFFFFD840%s|r (¡haz clic en él para aceptarla!)"),
                            qTitle
                        ))
                    else
                        WF.Print(string.format(
                            WF.L("Starter item |cFFFF9922%s|r (Lv %d) is outside your current filter (your Lv %d).",
                                 "Objeto inicial |cFFFF9922%s|r (Nv %d) supera tu filtro actual (eres Nv %d)."),
                            qTitle, qlvl, pLvl
                        ))
                    end
                end
            end
        end
    end
end

local starterPending = false
local starterEv = CreateFrame("Frame")
starterEv:RegisterEvent("BAG_UPDATE_DELAYED")
starterEv:SetScript("OnEvent", function()
    if starterPending then return end
    starterPending = true
    C_Timer.After(0.45, function()
        starterPending = false
        ScanStarterItems()
    end)
end)

-- =============================================================================
-- 9. Highlight Highest Vendor-Value Quest Reward Choice (+Gold Coin Tag)
-- =============================================================================
local bestGoldBadge = nil

function Auto.HighlightBestRewardValue(numChoices)
    if bestGoldBadge then bestGoldBadge:Hide() end
    if not numChoices or numChoices <= 1 then return end

    local bestIdx, bestPrice = nil, 0
    for i = 1, numChoices do
        local link = GetQuestItemLink and GetQuestItemLink("choice", i)
        if link then
            local price = (C_Item and C_Item.GetItemInfo and select(11, C_Item.GetItemInfo(link)))
                or (GetItemInfo and select(11, GetItemInfo(link))) or 0
            local _, _, count = GetQuestItemInfo("choice", i)
            local total = (price or 0) * (count or 1)
            if total > bestPrice then
                bestPrice = total
                bestIdx = i
            end
        end
    end

    if not bestIdx or bestPrice <= 0 then return end
    local btn = _G["QuestInfoRewardsFrameQuestInfoItem" .. bestIdx] or _G["QuestInfoItem" .. bestIdx]
    if not btn then return end

    if not bestGoldBadge then
        bestGoldBadge = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        bestGoldBadge:SetSize(44, 15)
        bestGoldBadge:SetFrameLevel(btn:GetFrameLevel() + 10)
        WF.Theme.StyleBox(bestGoldBadge, { 0.12, 0.09, 0.02, 0.94 }, { 1.0, 0.82, 0.24, 0.95 }, 0.96)
        local lbl = bestGoldBadge:CreateFontString(nil, "OVERLAY")
        WF.Theme.SetFont(lbl, 9, "OUTLINE")
        lbl:SetPoint("CENTER", 0, 0)
        lbl:SetTextColor(1.0, 0.86, 0.30)
        lbl:SetText(WF.L("+Gold", "+Oro"))
        bestGoldBadge.lbl = lbl
    end

    bestGoldBadge:SetParent(btn)
    bestGoldBadge:ClearAllPoints()
    bestGoldBadge:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -2, -2)
    bestGoldBadge:Show()
end

-- =============================================================================
-- 7. Proactive Addon Overlap & Conflict Notice (center-screen popup)
--    Zero Lua errors: Runepath isolates all frames/hooks, and politely warns
--    the player once if another active addon overlaps a Runepath feature.
-- =============================================================================
StaticPopupDialogs["RUNEPATH_CONFLICT_NOTICE"] = {
    text = "%s",
    button1 = ACCEPT or "OK",
    button2 = WF.L("Ignore forever", "No avisar más"),
    OnCancel = function()
        if WF.db then WF.db.ignoreConflictWarnings = true end
        WF.Print(WF.L("Overlap notices silenced permanently.", "Avisos de compatibilidad silenciados."))
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local conflictChecked = false
function Auto.CheckAddonOverlaps()
    if conflictChecked then return end
    conflictChecked = true
    if not WF.db or WF.db.ignoreConflictWarnings then return end

    local lines = {}
    if WF.db.atlasLens and IsAddonLoadedSafe("Questie") then
        lines[#lines + 1] = "• |cFFFFD040Questie|r — " .. WF.L(
            "overlaps with Atlas Lens (World Map quest pins)",
            "se solapa con Atlas Lens (iconos de misiones en el mapa)"
        )
    end
    if WF.db.armoryLens and IsAddonLoadedSafe("Pawn") then
        lines[#lines + 1] = "• |cFFFFD040Pawn|r — " .. WF.L(
            "overlaps with Armory Lens (gear upgrade arrows)",
            "se solapa con Armory Lens (flechas de mejora de equipo)"
        )
    end
    if IsAddonLoadedSafe("Polestar") then
        lines[#lines + 1] = "• |cFFFFD040Polestar|r — " .. WF.L(
            "overlaps with Guide, Auto-Quest, or Armory Lens",
            "se solapa con la Guía, Auto-Misiones o Armory Lens"
        )
    end
    if IsAddonLoadedSafe("AutoTurnIn") or IsAddonLoadedSafe("Leatrix_Plus") then
        local nm = IsAddonLoadedSafe("AutoTurnIn") and "AutoTurnIn" or "Leatrix Plus"
        lines[#lines + 1] = "• |cFFFFD040" .. nm .. "|r — " .. WF.L(
            "may overlap with Auto Accept/Turn-In",
            "puede solaparse con Auto-Aceptar/Entregar"
        )
    end

    if #lines == 0 then return end

    local msg = string.format(
        WF.L(
            "|cFFE0B450Runepath — Compatibility Notice|r\n\nAnother active addon overlaps with Runepath:\n\n%s\n\nRunepath prevents Lua errors automatically, but you may see duplicate icons unless you disable one of them in /rp.",
            "|cFFE0B450Runepath — Aviso de compatibilidad|r\n\nHay otro addon activo con funciones similares:\n\n%s\n\nRunepath evita errores de Lua automáticamente, pero podrías ver iconos duplicados si no desactivas una opción en /rp."
        ),
        table.concat(lines, "\n")
    )
    if StaticPopup_Show then
        StaticPopup_Show("RUNEPATH_CONFLICT_NOTICE", msg)
    end
end

WF.On("WORLD_ENTER", function()
    C_Timer.After(2.8, function()
        -- Wait until WelcomeFrame is closed if it is open on first run
        if _G.RunepathWelcomeFrame and _G.RunepathWelcomeFrame:IsShown() then
            _G.RunepathWelcomeFrame:HookScript("OnHide", function()
                C_Timer.After(0.4, Auto.CheckAddonOverlaps)
            end)
        else
            Auto.CheckAddonOverlaps()
        end
    end)
end)

-- =============================================================================
-- 8. Party Sync — Auto-Share, Automatic Objective Announcements & 1-Click Share
-- =============================================================================
local function GetGroupChatChannel()
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        return "INSTANCE_CHAT"
    end
    if IsInRaid and IsInRaid() then return "RAID" end
    if IsInGroup and IsInGroup() then return "PARTY" end
    return nil
end

local pendingPartyMsgs = {}

local function SanitizeChatText(s)
    if s == nil or WF.IsSecret(s) then return "" end
    s = tostring(s)
    -- Strip color/link escapes or raw pipes — WoW rejects unescaped '|' in SendChatMessage!
    s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|", "/")
    s = s:gsub("—", "-")
    return s
end

local function SafeUtf8Truncate(s, maxBytes)
    if #s <= maxBytes then return s end
    local cut = maxBytes - 3
    -- Avoid splitting a multi-byte UTF-8 character
    while cut > 1 and (s:byte(cut) or 0) >= 128 and (s:byte(cut) or 0) < 192 do
        cut = cut - 1
    end
    if cut > 1 and (s:byte(cut) or 0) >= 192 then
        cut = cut - 1
    end
    return s:sub(1, cut) .. "..."
end

local function SendPartySafe(msg, partyOnly)
    msg = SanitizeChatText(msg)
    if not msg or msg == "" then return false end
    local chan = GetGroupChatChannel()
    if not chan then return false end
    if partyOnly and chan ~= "PARTY" and chan ~= "INSTANCE_CHAT" then return false end
    msg = SafeUtf8Truncate(msg, 240)
    -- Never call SendChatMessage during combat / chat messaging lockdown
    local chatLocked = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
    if (InCombatLockdown and InCombatLockdown()) or chatLocked then
        if #pendingPartyMsgs < 4 then
            pendingPartyMsgs[#pendingPartyMsgs + 1] = { msg = msg, partyOnly = partyOnly }
        end
        if not partyOnly then
            WF.Print(WF.L("Queued party message — will send after combat.", "Mensaje en cola — se enviará al salir de combate."))
        end
        return true
    end
    local sendFn = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if not sendFn then
        if not partyOnly then
            WF.Print(WF.L("Chat send API unavailable on this client.", "API de envío de chat no disponible en este cliente."))
        end
        return false
    end
    WF.Log("PARTY", string.format("[%s] %s", chan, msg))
    local ok, err = pcall(sendFn, msg, chan)
    if not ok and not partyOnly then
        WF.Print(WF.L("Could not send to party chat: ", "No se pudo enviar al chat de grupo: ") .. tostring(err))
    end
    return ok
end

function Auto.AnnounceStepToParty(step)
    if not step or step.kind == "done" then
        step = WF.Router and WF.Router.steps and WF.Router.steps[1] or nil
    end
    if not step or step.kind == "done" then
        WF.Print(WF.L("No active quest step to share.", "No hay ninguna misión activa para compartir."))
        return
    end
    if not GetGroupChatChannel() then
        WF.Print(WF.L("Join a party first to share quest progress.", "Únete a un grupo primero para compartir tu progreso."))
        return
    end

    local title = SanitizeChatText(step.title or "Quest")
    local lvlTag = step.level and (" [" .. tostring(step.level) .. "]") or ""
    local msg

    if step.kind == "turnin" or (step.questID and WF.Engine.IsQuestReadyToTurnIn(step.questID)) then
        msg = string.format("[Runepath] %s%s - %s", title, lvlTag, WF.L("Ready to turn in!", "¡Lista para entregar!"))
    elseif step.kind == "accept" then
        local npc = step.npcName and (" (" .. SanitizeChatText(step.npcName) .. ")") or ""
        msg = string.format("[Runepath] %s %s%s%s", WF.L("Heading to accept:", "Yendo a aceptar:"), title, lvlTag, npc)
    else
        local live = step.questID and WF.Data.GetLiveObjectives(step.questID)
        local parts = {}
        if type(live) == "table" then
            for _, o in ipairs(live) do
                local ot = o and o.text and not WF.IsSecret(o.text) and SanitizeChatText(o.text) or ""
                if ot ~= "" and not o.finished then
                    parts[#parts + 1] = ot
                    if #parts >= 3 then break end
                end
            end
        end
        if #parts > 0 then
            msg = string.format("[Runepath] %s%s - %s", title, lvlTag, table.concat(parts, " / "))
        else
            msg = string.format("[Runepath] %s %s%s", WF.L("Working on:", "Haciendo:"), title, lvlTag)
        end
    end

    SendPartySafe(msg, false)
end

-- Snapshot + automatic party announcements when an objective or quest finishes
local partyBaselineReady = false
local prevQuestState = {} -- [questID] = { ready = bool, objs = { [idx] = bool } }
local lastAnnounceAt = {} -- [questID] = GetTime()

local function SnapshotPartyQuests(announceChanges)
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    local num = C_QuestLog.GetNumQuestLogEntries() or 0
    local activeNow = {}
    local syncEnabled = (not WF.db) or (WF.db.partySync ~= false)
    local canAnnounce = announceChanges and partyBaselineReady and syncEnabled
        and (IsInGroup and IsInGroup()) and not (IsInRaid and IsInRaid())
    local now = GetTime and GetTime() or 0

    for i = 1, num do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not info.isHidden and info.questID and not WF.IsSecret(info.questID) then
            local qId = info.questID
            activeNow[qId] = true
            local ready = WF.Engine.IsQuestReadyToTurnIn(qId) and true or false
            local liveObjs = WF.Data.GetLiveObjectives(qId) or {}
            local curObjs = {}
            for idx, o in ipairs(liveObjs) do
                curObjs[idx] = (o.finished == true)
            end

            local prev = prevQuestState[qId]
            if canAnnounce and prev then
                local title = info.title or WF.Data.GetQuestTitle(qId) or ("Quest #" .. qId)
                local lastT = lastAnnounceAt[qId] or 0
                if ready and not prev.ready and (now - lastT) >= 1.0 then
                    lastAnnounceAt[qId] = now
                    SendPartySafe(string.format("[Runepath] %s: %s!", WF.L("Quest Ready", "Misión Lista"), title), true)
                elseif not ready then
                    for idx, o in ipairs(liveObjs) do
                        if curObjs[idx] and not prev.objs[idx] and o.text and o.text ~= "" and (now - lastT) >= 1.0 then
                            lastAnnounceAt[qId] = now
                            SendPartySafe(string.format("[Runepath] %s: %s (%s)", title, o.text, WF.L("Done", "Lista")), true)
                            break
                        end
                    end
                end
            end

            prevQuestState[qId] = { ready = ready, objs = curObjs }
        end
    end

    for qId in pairs(prevQuestState) do
        if not activeNow[qId] then prevQuestState[qId] = nil end
    end
end

local lastRosterSig = nil
local partyFrame = CreateFrame("Frame")
partyFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
partyFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
partyFrame:RegisterEvent("QUEST_ACCEPTED")
partyFrame:RegisterEvent("QUEST_LOG_UPDATE")
pcall(partyFrame.RegisterEvent, partyFrame, "GROUP_ROSTER_UPDATE")
local partyPending = false
partyFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "GROUP_ROSTER_UPDATE" then
        local inGroup = (IsInGroup and IsInGroup()) and true or false
        local isRaid = (IsInRaid and IsInRaid()) and true or false
        local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
        local sig = string.format("%s:%s:%d", tostring(inGroup), tostring(isRaid), count)
        if sig ~= lastRosterSig then
            local prevSig = lastRosterSig
            lastRosterSig = sig
            if WF.Log then
                WF.Log("PARTY", string.format("roster inGroup=%s isRaid=%s count=%d", tostring(inGroup), tostring(isRaid), count))
            end
            if not inGroup then
                pendingPartyMsgs = {}
                lastAnnounceAt = {}
            elseif prevSig and prevSig:sub(1, 5) == "false" then
                pendingPartyMsgs = {}
                lastAnnounceAt = {}
            end
            SnapshotPartyQuests(false)
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if #pendingPartyMsgs > 0 then
            local queue = pendingPartyMsgs
            pendingPartyMsgs = {}
            C_Timer.After(0.25, function()
                if InCombatLockdown and InCombatLockdown() then return end
                for _, item in ipairs(queue) do
                    SendPartySafe(item.msg, item.partyOnly)
                end
            end)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        local inGroup = (IsInGroup and IsInGroup()) and true or false
        local isRaid = (IsInRaid and IsInRaid()) and true or false
        local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
        lastRosterSig = string.format("%s:%s:%d", tostring(inGroup), tostring(isRaid), count)
        if not partyBaselineReady then
            C_Timer.After(1.5, function()
                SnapshotPartyQuests(false)
                partyBaselineReady = true
            end)
        end
    elseif event == "QUEST_ACCEPTED" then
        local qId = (type(arg2) == "number" and arg2) or (type(arg1) == "number" and arg1) or nil
        local syncEnabled = (not WF.db) or (WF.db.partySync ~= false)
        if syncEnabled and qId and not WF.IsSecret(qId)
            and (IsInGroup and IsInGroup()) and not (IsInRaid and IsInRaid()) then
            C_Timer.After(0.45, function()
                if (not WF.db or WF.db.partySync ~= false)
                    and not (InCombatLockdown and InCombatLockdown())
                    and (IsInGroup and IsInGroup()) and not (IsInRaid and IsInRaid()) then
                    local pushable = false
                    if C_QuestLog and C_QuestLog.IsPushableQuest then
                        local okP, res = pcall(C_QuestLog.IsPushableQuest, qId)
                        pushable = okP and (res == true)
                    end
                    if pushable and QuestLogPushQuest then
                        local prevSelected = nil
                        if C_QuestLog and C_QuestLog.GetSelectedQuest then
                            local okS, curS = pcall(C_QuestLog.GetSelectedQuest)
                            if okS and curS and not WF.IsSecret(curS) then prevSelected = curS end
                        end
                        if C_QuestLog and C_QuestLog.SetSelectedQuest then
                            pcall(C_QuestLog.SetSelectedQuest, qId)
                        end
                        local okPush = pcall(QuestLogPushQuest)
                        if prevSelected and prevSelected ~= qId and C_QuestLog and C_QuestLog.SetSelectedQuest then
                            pcall(C_QuestLog.SetSelectedQuest, prevSelected)
                        end
                        if okPush then
                            if WF.Log then WF.Log("PARTY", "auto_share q=" .. tostring(qId)) end
                            WF.Print(string.format(
                                WF.L("Shared with party: |cFFFFFFFF%s|r", "Compartida con el grupo: |cFFFFFFFF%s|r"),
                                WF.Data.GetQuestTitle(qId) or ("Quest #" .. qId)
                            ))
                        end
                    end
                end
            end)
        end
        C_Timer.After(0.4, function() SnapshotPartyQuests(false) end)
    elseif event == "QUEST_LOG_UPDATE" then
        if partyBaselineReady and not partyPending
            and (IsInGroup and IsInGroup()) and not (IsInRaid and IsInRaid()) then
            partyPending = true
            C_Timer.After(0.35, function()
                partyPending = false
                SnapshotPartyQuests(true)
            end)
        end
    end
end)

-- =============================================================================
-- Missing Starter Quest-Item & Full-Bag Helper
-- Alerts the player if bags are full on quest accept, or when clicking a quest
-- world object fails with "Requires <Item>" so they know exactly which NPC to
-- revisit or to abandon & re-accept with free bag space.
-- =============================================================================
local function CountFreeBagSlots()
    if not (C_Container and C_Container.GetContainerNumFreeSlots) then return 1 end
    local total = 0
    for bag = 0, 4 do
        local free, bagType = C_Container.GetContainerNumFreeSlots(bag)
        if free and (bagType == nil or bagType == 0) then
            total = total + free
        end
    end
    return total
end

local reqItemPatterns = {}
do
    local function AddFmt(fmt)
        if type(fmt) ~= "string" or fmt == "" then return end
        local esc = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        local pat = "^" .. esc:gsub("%%%%s", "(.+)") .. "%.?$"
        reqItemPatterns[#reqItemPatterns + 1] = pat
    end
    AddFmt(_G.LOCKED_WITH_ITEM)
    AddFmt(_G.ERR_USE_LOCKED_WITH_ITEM_S)
    AddFmt("Requires %s")
    AddFmt("Requiere %s")
    AddFmt("Necesita %s")
    AddFmt("Necesitas %s")
    AddFmt("Benötigt %s")
    AddFmt("Requiert %s")
    AddFmt("Requer %s")
end

local function ExtractRequiredItemName(msg)
    if type(msg) ~= "string" or msg == "" or WF.IsSecret(msg) then return nil end
    for i = 1, #reqItemPatterns do
        local m = msg:match(reqItemPatterns[i])
        if m and m ~= "" then
            -- Trim trailing period or whitespace
            return (m:gsub("[%.%s]+$", ""))
        end
    end
    return nil
end

Auto.missingItemAlert = nil

local function ExtractToolFromSummary(summary)
    if type(summary) ~= "string" or summary == "" then return nil end
    local pats = {
        "[Uu]se the ([A-Z][%a%d'%- ]-) on ",
        "[Uu]se ([A-Z][%a%d'%- ]-) on ",
        "[Uu]se the ([A-Z][%a%d'%- ]-) to ",
        "[Uu]se ([A-Z][%a%d'%- ]-) to ",
        "[Uu]se the ([A-Z][%a%d'%- ]-) at ",
        "[Uu]se ([A-Z][%a%d'%- ]-) at ",
        "[Uu]se the ([A-Z][%a%d'%- ]-) near ",
        "[Uu]se ([A-Z][%a%d'%- ]-) near ",
        "[Uu]sa el ([A-Z][%a%d'%- ]-) en ",
        "[Uu]sa la ([A-Z][%a%d'%- ]-) en ",
        "[Uu]sa ([A-Z][%a%d'%- ]-) en ",
        "[Uu]sa ([A-Z][%a%d'%- ]-) para ",
    }
    for i = 1, #pats do
        local m = summary:match(pats[i])
        if m then
            m = m:gsub("^%s+", ""):gsub("%s+$", "")
            if #m >= 5 and #m <= 42 and not m:find("[%.,;:]") then
                return m
            end
        end
    end
    return nil
end

local function PlayerHasItemNamed(targetName)
    if not (targetName and C_Container and C_Container.GetContainerNumSlots) then return false end
    local tl = targetName:lower()
    local maxBag = _G.NUM_BAG_SLOTS or 4
    for bag = 0, maxBag do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
            if info and info.hyperlink then
                local nm = (info.itemName or info.hyperlink:match("%[(.-)%]") or ""):lower()
                if nm ~= "" and (nm == tl or nm:find(tl, 1, true) or tl:find(nm, 1, true)) then
                    return true
                end
            end
        end
    end
    return false
end

-- Proactively detects when an active quest's objective requires a provided quest tool
-- (e.g. "Use Zorbin's Ultra-Shrinker on ...") that is missing from the player's bags,
-- and surfaces the golden "Missing Item -> Go NPC" pill automatically!
function Auto.CheckMissingQuestTool(questID, hasBagTool)
    if not questID then return end
    if hasBagTool then
        if Auto.missingItemAlert and Auto.missingItemAlert.questID == questID then
            Auto.missingItemAlert = nil
        end
        return
    end
    if WF.Engine and WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(questID) then return end
    if WF.Engine and WF.Engine.IsCompleted and WF.Engine.IsCompleted(questID) then return end
    if Auto.missingItemAlert and Auto.missingItemAlert.questID == questID then return end
    local summary = WF.Data and WF.Data.GetQuestSummary and WF.Data.GetQuestSummary(questID) or nil
    local toolName = ExtractToolFromSummary(summary)
    if not toolName then return end
    if PlayerHasItemNamed(toolName) then return end
    local q = WF.Data and WF.Data.GetQuest and WF.Data.GetQuest(questID)
    if not (q and q.start and WF.Data.ResolveEntityPoint) then return end
    local mapID = (WF.Router and WF.Router.activeMapID) or nil
    local giverPt = WF.Data.ResolveEntityPoint(q.start, mapID)
    if not (giverPt and giverPt.mapID and giverPt.x and giverPt.y) then return end
    Auto.missingItemAlert = {
        itemName   = toolName,
        questID    = questID,
        questTitle = WF.Data.GetQuestTitle and WF.Data.GetQuestTitle(questID) or q.title or "",
        npcName    = giverPt.name or "NPC",
        hint       = summary,
        mapID      = giverPt.mapID,
        x          = giverPt.x,
        y          = giverPt.y,
    }
end

function Auto.GuideToQuestGiver(questID)
    local t = WF.Nav and WF.Nav.target
    local qId = questID or (t and t.questID)
    if not (qId and WF.Data and WF.Nav) then
        WF.Print(WF.L("No active quest to locate its NPC.", "No hay ninguna misión activa para localizar a su NPC."))
        return false
    end
    local q = WF.Data.GetQuest and WF.Data.GetQuest(qId)
    local prefMap = (t and t.mapID) or (WF.Router and WF.Router.activeMapID)
    local pt = q and q.start and WF.Data.ResolveEntityPoint and WF.Data.ResolveEntityPoint(q.start, prefMap)
    if not (pt and pt.mapID and pt.x and pt.y) then
        WF.Print(WF.L("Quest giver location not found in database.", "No se encontró la ubicación del NPC en la base de datos."))
        return false
    end
    local npcName = pt.name or "NPC"
    Auto.missingItemAlert = nil
    WF.Nav.SetManualTarget({
        kind    = "service",
        title   = npcName,
        detail  = WF.L("Talk to ", "Hablar con ") .. npcName,
        npcName = npcName,
        mapID   = pt.mapID,
        x       = pt.x,
        y       = pt.y,
    })
    if WF.GuideFrame then WF.GuideFrame.Refresh() end
    WF.Print(WF.L("Guiding to: |cFFFFFFFF", "Llevándote a: |cFFFFFFFF") .. tostring(npcName) .. "|r")
    return true
end

local function IsAlertQuestResolved(qId)
    if not (qId and WF.Engine) then return false end
    if WF.Engine.IsCompleted and WF.Engine.IsCompleted(qId) then return true end
    if WF.Engine.IsOnQuest and not WF.Engine.IsOnQuest(qId) then return true end
    if WF.Engine.IsQuestReadyToTurnIn and WF.Engine.IsQuestReadyToTurnIn(qId) then return true end
    return false
end

local lastMissingAlertAt = 0
local missingItemFrame = CreateFrame("Frame")
missingItemFrame:RegisterEvent("QUEST_ACCEPTED")
missingItemFrame:RegisterEvent("QUEST_LOG_UPDATE")
missingItemFrame:RegisterEvent("UI_ERROR_MESSAGE")
missingItemFrame:RegisterEvent("BAG_UPDATE_DELAYED")
missingItemFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "BAG_UPDATE_DELAYED" or event == "QUEST_LOG_UPDATE" then
        if Auto.missingItemAlert and Auto.missingItemAlert.questID and IsAlertQuestResolved(Auto.missingItemAlert.questID) then
            Auto.missingItemAlert = nil
            if WF.GuideFrame then WF.GuideFrame.Refresh() end
        end
    elseif event == "QUEST_ACCEPTED" then
        if CountFreeBagSlots() == 0 then
            WF.Print("|cFFFFC845" .. WF.L(
                "Your bags are full! If this quest gives a starter item, you may not have received it.",
                "¡Tus bolsas están llenas! Si esta misión entrega un objeto inicial, puede que no lo hayas recibido."
            ) .. "|r")
        end
    elseif event == "UI_ERROR_MESSAGE" then
        local msg = (type(arg2) == "string" and arg2) or (type(arg1) == "string" and arg1) or nil
        local itemName = ExtractRequiredItemName(msg)
        if not itemName or itemName == "" then return end
        local now = GetTime and GetTime() or 0
        if (now - lastMissingAlertAt) < 8 then return end

        local t = WF.Nav and WF.Nav.target
        local capQID = t and t.questID or nil
        local capMapID = t and t.mapID or nil
        local capTitle = t and t.title or nil
        local capKind = t and t.kind or nil
        if capQID and (capKind == "turnin" or IsAlertQuestResolved(capQID)) then
            return
        end
        lastMissingAlertAt = now

        local function EmitMissingAlert()
            -- Re-check after a short delay so consuming a starter item (e.g. Empty Phial -> Filled Phial)
            -- never triggers a false "Missing Item" alert right as the quest becomes ready to turn in.
            if capQID and IsAlertQuestResolved(capQID) then return end

            local giverPt, giverName, questTitle, questHint = nil, nil, nil, nil
            if capQID and WF.Data then
                questTitle = capTitle or WF.Data.GetQuestTitle(capQID)
                if WF.Data.GetQuestSummary then
                    questHint = WF.Data.GetQuestSummary(capQID)
                end
                local q = WF.Data.GetQuest and WF.Data.GetQuest(capQID)
                if q and q.start and WF.Data.ResolveEntityPoint then
                    giverPt = WF.Data.ResolveEntityPoint(q.start, capMapID)
                    if giverPt and giverPt.name then giverName = giverPt.name end
                end
            end

            if giverName and questTitle then
                WF.Print(string.format(
                    WF.L(
                        "Missing required item \"|cFFFFD100%s|r\". Talk to |cFFFFFFFF%s|r (or abandon & re-accept \"|cFFFFFFFF%s|r\" with free bag space).",
                        "Te falta el objeto \"|cFFFFD100%s|r\". Habla con |cFFFFFFFF%s|r (o abandona y vuelve a aceptar \"|cFFFFFFFF%s|r\" con espacio libre en las bolsas)."
                    ),
                    itemName, giverName, questTitle
                ))
                if questHint then
                    WF.Print("|cFFB8C4D4" .. questHint .. "|r")
                end
                if giverPt and giverPt.mapID and giverPt.x and giverPt.y then
                    Auto.missingItemAlert = {
                        itemName   = itemName,
                        questID    = capQID,
                        questTitle = questTitle,
                        npcName    = giverName,
                        hint       = questHint,
                        mapID      = giverPt.mapID,
                        x          = giverPt.x,
                        y          = giverPt.y,
                    }
                    if WF.GuideFrame then WF.GuideFrame.Refresh() end
                end
            else
                WF.Print(string.format(
                    WF.L(
                        "Missing required item \"|cFFFFD100%s|r\". Check your bags or abandon & re-accept this quest with free bag space.",
                        "Te falta el objeto \"|cFFFFD100%s|r\". Revisa tus bolsas o abandona y vuelve a aceptar esta misión con espacio libre."
                    ),
                    itemName
                ))
                if questHint then
                    WF.Print("|cFFB8C4D4" .. questHint .. "|r")
                end
            end
        end

        if C_Timer and C_Timer.After then
            C_Timer.After(0.35, EmitMissingAlert)
        else
            EmitMissingAlert()
        end
    end
end)

-- =============================================================================
-- 12. Personal Quest Loot Icon Badge (Golden "!" on Loot Window Icons)
-- Shows a crisp golden "!" in the top-right corner of a loot icon ONLY when
-- YOU personally need that item (incomplete objective in YOUR quest log, or
-- an uncompleted/unaccepted quest-starter item) — never for party-only drops!
-- =============================================================================
local function IsItemNeededByMyActiveQuests(itemID)
    if not (itemID and itemID > 0) then return false end

    -- Fast path: cached active-zone quest items (always re-checked against live quest-log counts)
    local cached = neededItemsCache[itemID]
    if cached and not cached.isPreFarm then
        local have, need, done = ResolveLiveItemCounts(cached.questID, cached.objIdx, itemID, cached.need)
        return (not done) and (have < need)
    end

    -- Full personal quest log check (covers cross-zone & dungeon quests too)
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and WF.Data and WF.Data.GetQuest then
        local num = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, num do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and info.questID and info.questID > 0 then
                local q = WF.Data.GetQuest(info.questID)
                if q and type(q.objectives) == "table" then
                    for idx, obj in ipairs(q.objectives) do
                        if obj.kind == "item" and obj.target == itemID then
                            local have, need, done = ResolveLiveItemCounts(info.questID, idx, itemID, obj.count)
                            if (not done) and (have < need) then return true end
                        end
                    end
                end
            end
        end
    end
    return false
end

local function IsLootSlotNeededByMe(slot)
    if not (slot and slot >= 1 and GetLootSlotInfo) then return false end
    local okInfo, _, _, _, _, _, _, _, questId = pcall(GetLootSlotInfo, slot)
    if okInfo and type(questId) == "number" and questId > 0 and WF.Engine then
        if not WF.Engine.IsCompleted(questId) and not WF.Engine.IsOnQuest(questId) then
            return true
        end
    end
    if GetLootSlotLink then
        local okLink, link = pcall(GetLootSlotLink, slot)
        if okLink and type(link) == "string" and not WF.IsSecret(link) then
            local itemID = tonumber(link:match("item:(%d+)"))
            if itemID and IsItemNeededByMyActiveQuests(itemID) then
                return true
            end
        end
    end
    return false
end

local function SetLootIconQuestBadge(anchorFrame, show)
    if not anchorFrame then return end
    local badge = anchorFrame._rpQuestBadge
    if not show then
        if badge then badge:Hide() end
        return
    end
    if not badge then
        badge = CreateFrame("Frame", nil, anchorFrame)
        badge:SetSize(16, 16)
        badge:SetPoint("TOPRIGHT", anchorFrame, "TOPRIGHT", 2, 2)
        badge:SetFrameLevel((anchorFrame:GetFrameLevel() or 5) + 6)

        local bg = badge:CreateTexture(nil, "ARTWORK")
        bg:SetSize(14, 14)
        bg:SetPoint("CENTER")
        bg:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
        bg:SetVertexColor(0.05, 0.04, 0.02, 0.85)

        local ico = badge:CreateTexture(nil, "OVERLAY")
        ico:SetSize(15, 15)
        ico:SetPoint("CENTER", 0, 0)
        ico:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon")

        anchorFrame._rpQuestBadge = badge
    end
    badge:Show()
end

local function RefreshLootQuestBadges()
    if not (LootFrame and LootFrame:IsShown()) then return end

    -- Modern Retail/Forever ScrollBox LootFrame
    if LootFrame.ScrollBox and LootFrame.ScrollBox.ForEachFrame then
        LootFrame.ScrollBox:ForEachFrame(function(el)
            local slot = el.GetSlotIndex and el:GetSlotIndex()
            local anchor = el.Item or el
            SetLootIconQuestBadge(anchor, IsLootSlotNeededByMe(slot))
        end)
        return
    end

    -- Classic LootButton1..LootButton4 layout
    local page = tonumber(LootFrame.page) or 1
    local perPage = tonumber(_G.LOOTFRAME_NUMBUTTONS) or 4
    for i = 1, perPage do
        local btn = _G["LootButton" .. i]
        if btn and btn:IsShown() then
            local slot = btn.slot or ((page - 1) * perPage + i)
            SetLootIconQuestBadge(btn, IsLootSlotNeededByMe(slot))
        elseif btn then
            SetLootIconQuestBadge(btn, false)
        end
    end
end

local lootBadgeFrame = CreateFrame("Frame")
lootBadgeFrame:RegisterEvent("LOOT_READY")
lootBadgeFrame:RegisterEvent("LOOT_OPENED")
lootBadgeFrame:RegisterEvent("LOOT_SLOT_CHANGED")
lootBadgeFrame:RegisterEvent("LOOT_SLOT_CLEARED")
lootBadgeFrame:SetScript("OnEvent", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, RefreshLootQuestBadges)
    else
        RefreshLootQuestBadges()
    end
end)

if type(_G.LootFrame_UpdateButton) == "function" then
    hooksecurefunc("LootFrame_UpdateButton", function()
        RefreshLootQuestBadges()
    end)
end
if LootFrame and LootFrame.ScrollBox and LootFrame.ScrollBox.RegisterCallback then
    pcall(LootFrame.ScrollBox.RegisterCallback, LootFrame.ScrollBox, "OnUpdate", RefreshLootQuestBadges, lootBadgeFrame)
end

-- =============================================================================
-- 13. Optional Cursor-Anchored GameTooltip (toggled in /rp -> Settings)
-- =============================================================================
if type(_G.GameTooltip_SetDefaultAnchor) == "function" then
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, parent)
        if WF.db and WF.db.tooltipCursor and tooltip and parent then
            tooltip:SetOwner(parent, "ANCHOR_CURSOR")
        end
    end)
end

-- =============================================================================
-- 14. Golden "!" Quest Item Badge on Player Bag Slots
-- Marks every item in your bags that belongs to one of YOUR active quests,
-- starts an uncompleted quest, or is flagged as a quest item (so you spot it
-- at a glance and never sell/delete it by mistake!).
-- =============================================================================
local bagQuestItemSet = {}

local function RebuildBagQuestItemSet()
    wipe(bagQuestItemSet)
    for itemID in pairs(neededItemsCache) do
        bagQuestItemSet[itemID] = true
    end
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and WF.Data and WF.Data.GetQuest then
        local num = C_QuestLog.GetNumQuestLogEntries() or 0
        for i = 1, num do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and info.questID and info.questID > 0 then
                local q = WF.Data.GetQuest(info.questID)
                if q and type(q.objectives) == "table" then
                    for _, obj in ipairs(q.objectives) do
                        if obj.kind == "item" and obj.target and obj.target > 0 then
                            bagQuestItemSet[obj.target] = true
                        end
                    end
                end
            end
        end
    end
end

local function IsBagSlotQuestItem(bag, slot)
    if not (bag and slot) then return false end
    local itemID = nil
    if C_Container and C_Container.GetContainerItemID then
        itemID = C_Container.GetContainerItemID(bag, slot)
    elseif GetContainerItemID then
        itemID = GetContainerItemID(bag, slot)
    end
    if not itemID then return false end

    if bagQuestItemSet[itemID] then return true end

    if C_Container and C_Container.GetContainerItemQuestInfo then
        local okQ, qInfo = pcall(C_Container.GetContainerItemQuestInfo, bag, slot)
        if okQ and type(qInfo) == "table" then
            if qInfo.isQuestItem then return true end
            if qInfo.questID and qInfo.questID > 0 and WF.Engine and not WF.Engine.IsCompleted(qInfo.questID) then
                return true
            end
        end
    end
    return false
end

local function RefreshBagQuestBadges()
    -- Skip bag-quest scanning completely when all bags are closed (avoids work on every combat loot/kill)
    local combined = _G.ContainerFrameCombinedBags
    local anyShown = (combined and combined.IsShown and combined:IsShown()) and true or false
    if not anyShown then
        for f = 1, 13 do
            local cf = _G["ContainerFrame" .. f]
            if cf and cf.IsShown and cf:IsShown() then
                anyShown = true
                break
            end
        end
    end
    if not anyShown then return end

    RebuildBagQuestItemSet()

    -- 1. Combined Bags (WoW Forever / Modern Retail)
    if combined and combined.IsShown and combined:IsShown() then
        if type(combined.EnumerateValidItems) == "function" then
            local ok, iter, state, init = pcall(combined.EnumerateValidItems, combined)
            if ok and type(iter) == "function" then
                for _, btn in iter, state, init do
                    if btn then
                        local bag = btn.GetBagID and btn:GetBagID()
                        local slot = btn.GetID and btn:GetID()
                        SetLootIconQuestBadge(btn, IsBagSlotQuestItem(bag, slot))
                    end
                end
            end
        elseif type(combined.Items) == "table" then
            for _, btn in ipairs(combined.Items) do
                if btn and btn.IsShown and btn:IsShown() then
                    local bag = btn.GetBagID and btn:GetBagID()
                    local slot = btn.GetID and btn:GetID()
                    SetLootIconQuestBadge(btn, IsBagSlotQuestItem(bag, slot))
                end
            end
        end
    end

    -- 2. Individual Classic/Forever ContainerFrames (1..13)
    for f = 1, 13 do
        local cf = _G["ContainerFrame" .. f]
        if cf and cf.IsShown and cf:IsShown() then
            local bagID = cf.GetID and cf:GetID()
            local size = cf.size or (bagID and C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bagID)) or 0
            for s = 1, size do
                local btn = _G["ContainerFrame" .. f .. "Item" .. s]
                if btn then
                    local slot = btn.GetID and btn:GetID()
                    SetLootIconQuestBadge(btn, IsBagSlotQuestItem(bagID, slot))
                end
            end
        end
    end
end

local bagQuestHooksDone = false
local function EnsureBagQuestHooks()
    if bagQuestHooksDone then return end
    bagQuestHooksDone = true
    if _G.ContainerFrameCombinedBags and _G.ContainerFrameCombinedBags.UpdateItems and hooksecurefunc then
        hooksecurefunc(_G.ContainerFrameCombinedBags, "UpdateItems", RefreshBagQuestBadges)
    end
    if type(_G.ContainerFrame_Update) == "function" and hooksecurefunc then
        hooksecurefunc("ContainerFrame_Update", RefreshBagQuestBadges)
    end
end

local bagQuestPending = false
local bagQuestFrame = CreateFrame("Frame")
bagQuestFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
bagQuestFrame:RegisterEvent("BAG_UPDATE_DELAYED")
bagQuestFrame:RegisterEvent("QUEST_LOG_UPDATE")
bagQuestFrame:RegisterEvent("QUEST_ACCEPTED")
bagQuestFrame:RegisterEvent("QUEST_TURNED_IN")
bagQuestFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        EnsureBagQuestHooks()
    end
    if C_Timer and C_Timer.After then
        if bagQuestPending then return end
        bagQuestPending = true
        C_Timer.After(0.15, function()
            bagQuestPending = false
            RefreshBagQuestBadges()
        end)
    else
        RefreshBagQuestBadges()
    end
end)
