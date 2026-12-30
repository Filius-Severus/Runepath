-- =============================================================================
-- Runepath // NpcFloor (Zero-Stutter Spawn-Z Floor Anchor)
-- WoW Forever exposes no player Z coordinate. When the 3D floor sampler is
-- ambiguous (e.g. after login/reload/hearthstone inside a multi-floor city),
-- use the real spawn Z from Runepath_Data heights of the NPC the
-- player just interacted with (< 10 yd), targeted, or saw via nameplate /
-- mouseover (< 30 yd) within the last 15 s.
-- Refuses any NPC whose nearby spawns sit on multiple levels (> 10 yd apart).
-- =============================================================================

local _, WF = ...

local NpcFloor = {}
WF.NpcFloor = NpcFloor

local SECONDS = 15
local REACH_SQ = 30 * 30
local TALK_SQ = 10 * 10
local LEVEL_TOL = 6.5 -- tighten from 10.0 so stacked 6-9 yd city floors aren't blurred
local RING_SIZE = 8
local WORLD_CACHE_LIMIT = 64

local talkId, talkAt = nil, -1e9
local aimId, aimAt = nil, -1e9
local ringId, ringAt, ringHead = {}, {}, 0
local spawnCache, spawnCacheN = {}, 0

local function GetCreatureId(unit)
    if not (UnitGUID and unit) then return nil end
    local guid = UnitGUID(unit)
    if type(guid) ~= "string" or WF.IsSecret(guid) then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind ~= "Creature" then return nil end
    return tonumber(id)
end

local function RecordTalk(unit)
    local id = GetCreatureId(unit)
    if id then
        talkId = id
        talkAt = (GetTime and GetTime()) or 0
    end
end

local function RecordTarget(unit)
    local id = GetCreatureId(unit)
    if id then
        aimId = id
        aimAt = (GetTime and GetTime()) or 0
    end
end

local function RecordSighting(unit)
    local id = GetCreatureId(unit)
    if not id then return end
    local now = (GetTime and GetTime()) or 0
    for i = 1, RING_SIZE do
        if ringId[i] == id then
            ringAt[i] = now
            return
        end
    end
    ringHead = (ringHead % RING_SIZE) + 1
    ringId[ringHead] = id
    ringAt[ringHead] = now
end

-- Returns cached flat array { inst, wx, wy, z, ... } or false (no Z spawns)
local function GetNpcSpawns(id)
    local cached = spawnCache[id]
    if cached ~= nil then return cached end
    local out = false
    if WF.Data and WF.Data.GetHeights then
        local hs = WF.Data.GetHeights("npc", id)
        if type(hs) == "table" and #hs > 0 then
            local flat, n = {}, 0
            for i = 1, #hs do
                local h = hs[i]
                if type(h) == "table" and type(h.i) == "number" and type(h.x) == "number"
                    and type(h.y) == "number" and type(h.z) == "number" then
                    flat[n + 1] = h.i
                    flat[n + 2] = h.x
                    flat[n + 3] = h.y
                    flat[n + 4] = h.z
                    n = n + 4
                end
            end
            if n > 0 then out = flat end
        end
    else
        return nil
    end
    if spawnCacheN >= WORLD_CACHE_LIMIT then
        wipe(spawnCache)
        spawnCacheN = 0
    end
    spawnCache[id] = out
    spawnCacheN = spawnCacheN + 1
    return out
end

local function ResolveLevelZ(id, instID, wx, wy, maxDistSq)
    local flat = GetNpcSpawns(id)
    if not flat then return nil end
    local lo, hi, bestZ, bestDSq = math.huge, -math.huge, nil, math.huge
    for i = 1, #flat, 4 do
        if flat[i] == instID then
            local dx, dy = flat[i + 1] - wx, flat[i + 2] - wy
            local dSq = dx * dx + dy * dy
            if dSq <= maxDistSq then
                local z = flat[i + 3]
                if z < lo then lo = z end
                if z > hi then hi = z end
                if dSq < bestDSq then
                    bestDSq = dSq
                    bestZ = z
                end
            end
        end
    end
    -- Refuse NPCs spawning across multiple floors (e.g. Undercity guards on both bank & ruins above)
    if bestZ == nil or (hi - lo) > LEVEL_TOL then
        return nil
    end
    return bestZ
end

-- Return a reliable Z floor hint near (instID, wx, wy), or nil when unavailable/ambiguous.
-- Outside capitals, only trusts NPCs whose interact window was actually opened (prevents cliff mobs misleading).
function NpcFloor.GetHint(instID, wx, wy, allowNearbySighting)
    if not (instID and wx and wy) then return nil end
    local now = (GetTime and GetTime()) or 0
    if talkId and (now - talkAt) <= SECONDS then
        local z = ResolveLevelZ(talkId, instID, wx, wy, TALK_SQ)
        if z ~= nil then return z end
    end
    if not allowNearbySighting then return nil end
    if aimId and (now - aimAt) <= SECONDS then
        local z = ResolveLevelZ(aimId, instID, wx, wy, REACH_SQ)
        if z ~= nil then return z end
    end
    local bestAt, bestZ = -1e9, nil
    for i = 1, RING_SIZE do
        local id, at = ringId[i], ringAt[i]
        if id and (now - at) <= SECONDS and at > bestAt then
            local z = ResolveLevelZ(id, instID, wx, wy, REACH_SQ)
            if z ~= nil then
                bestAt = at
                bestZ = z
            end
        end
    end
    return bestZ
end

-- Return a reliable single-floor spawn Z for a specific destination NPC (e.g. Flight Masters
-- on elevated towers like Stormwind's Dungar Longdrink), or nil if missing/multi-floor.
local TARGET_MATCH_SQ = 25 * 25
function NpcFloor.GetTargetZ(npcId, instID, wx, wy)
    if not (npcId and instID and wx and wy) then return nil end
    return ResolveLevelZ(npcId, instID, wx, wy, TARGET_MATCH_SQ)
end

function NpcFloor.Clear()
    talkId, talkAt = nil, -1e9
    aimId, aimAt = nil, -1e9
    for i = 1, RING_SIZE do
        ringId[i], ringAt[i] = nil, nil
    end
    ringHead = 0
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_TARGET_CHANGED")
ev:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
ev:RegisterEvent("NAME_PLATE_UNIT_ADDED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
local TALK_EVENTS = {
    "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE",
    "MERCHANT_SHOW", "TRAINER_SHOW", "TAXIMAP_OPENED", "BANKFRAME_OPENED", "CONFIRM_BINDER",
}
for i = 1, #TALK_EVENTS do
    ev:RegisterEvent(TALK_EVENTS[i])
end
ev:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_ENTERING_WORLD" then
        NpcFloor.Clear()
    elseif event == "PLAYER_TARGET_CHANGED" then
        RecordTarget("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        RecordSighting("mouseover")
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        RecordSighting(unit)
    else
        RecordTalk("npc")
    end
end)
