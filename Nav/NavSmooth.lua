-- =============================================================================
-- Runepath // NavSmooth (Sight-Verified Funnel + Elevation-Locked Curve Smoother)
-- Converts raw grid polylines into smooth, organic, collision-safe routes:
--   1. Cave- & floor-locked sight-verified string-pulling (removes zig-zags)
--   2. Clamped Chaikin corner rounding (<= 3.0 yd deviation, sight-verified!)
--   3. Preserves cave mouth transitions and elevation changes >= 3.5 yd
--   4. Attaches upcoming turn angle (turnDeg) for predictive arrow gliding
-- =============================================================================

local _, WF = ...

local Smooth = {}
WF.NavSmooth = Smooth

local sqrt, abs, acos = math.sqrt, math.abs, math.acos

local function Dist2D(a, b)
    local dx, dy = b.wx - a.wx, b.wy - a.wy
    return sqrt(dx * dx + dy * dy)
end

local function SameFloor(a, b, maxDZ)
    if a.wz == nil or b.wz == nil then return true end
    return abs(a.wz - b.wz) <= (maxDZ or 3.5)
end

local function IsProtectedPoint(nav3D, instID, pt)
    if not (nav3D and nav3D.IsCavePoint and pt and pt.wz) then return false end
    return nav3D.IsCavePoint(instID, pt.wx, pt.wy, pt.wz) == true
end

-- Check clear walkable sight between two points (uses 3D Grid.Sight when available, PolyNav SampleFloor, else 2D Atlas)
local function HasSafeSight(instID, a, b, is3D, nav3D)
    if is3D then
        if nav3D and nav3D.Sight and a.wz and b.wz then
            if abs(a.wz - b.wz) > 2.5 then return false end
            return nav3D.Sight(instID, a.wx, a.wy, a.wz, b.wx, b.wy, b.wz) == true
        end
        if WF.PolyNav and WF.PolyNav.HasPointAt then
            if a.wz and b.wz and abs(a.wz - b.wz) > 2.8 then return false end
            local d = Dist2D(a, b)
            local steps = math.max(2, math.min(8, math.ceil(d / 3.0)))
            for s = 1, steps - 1 do
                local t = s / steps
                local sx = a.wx + (b.wx - a.wx) * t
                local sy = a.wy + (b.wy - a.wy) * t
                local ez = (a.wz and b.wz) and (a.wz + (b.wz - a.wz) * t) or nil
                if not WF.PolyNav.HasPointAt(instID, sx, sy, ez, 2.5) then
                    return false
                end
            end
            return true
        end
        return false
    end
    if WF.PathEngine and WF.PathEngine.HasWorldSight then
        return WF.PathEngine.HasWorldSight(instID, a.wx, a.wy, b.wx, b.wy) == true
    end
    return false
end

-- Step 1: Sight-verified funnel / greedy look-ahead pull that strictly preserves
-- cave mouths, floor changes, and long corridor anchors.
local function FunnelPull(instID, pts, is3D, nav3D)
    local n = #pts
    if n <= 2 then return pts end

    -- Precompute cave flags once so we never cut past a cave entrance transition
    local isCave = {}
    if is3D and nav3D and nav3D.IsCavePoint then
        for i = 1, n do
            isCave[i] = IsProtectedPoint(nav3D, instID, pts[i])
        end
    end

    local out = { { wx = pts[1].wx, wy = pts[1].wy, wz = pts[1].wz, jump = pts[1].jump } }
    local anchor = 1
    local maxLook = is3D and 10 or 8

    while anchor < n do
        local aPt = pts[anchor]
        if aPt.jump then
            -- Never pull across a drop/teleport departure edge
            local nextPt = pts[anchor + 1]
            out[#out + 1] = { wx = nextPt.wx, wy = nextPt.wy, wz = nextPt.wz, jump = nextPt.jump }
            anchor = anchor + 1
        else
            local furthest = anchor + 1
            local upper = math.min(n, anchor + maxLook)

            -- Never skip across a cave mouth transition, jump edge, or major elevation change
            for i = anchor + 1, upper do
                if isCave[i] ~= isCave[anchor] then
                    upper = i
                    break
                end
                if not SameFloor(aPt, pts[i], 3.5) then
                    upper = i
                    break
                end
                if Dist2D(aPt, pts[i]) > 120 then
                    upper = i
                    break
                end
                if pts[i].jump then
                    upper = i
                    break
                end
            end

            for probe = upper, anchor + 2, -1 do
                local pPt = pts[probe]
                if SameFloor(aPt, pPt, 2.5) and isCave[probe] == isCave[anchor] then
                    if HasSafeSight(instID, aPt, pPt, is3D, nav3D) then
                        furthest = probe
                        break
                    end
                end
            end

            local nextPt = pts[furthest]
            out[#out + 1] = { wx = nextPt.wx, wy = nextPt.wy, wz = nextPt.wz, jump = nextPt.jump }
            anchor = furthest
        end
    end

    return out
end

-- Step 2: Elevation-locked, clamped Chaikin corner rounding.
-- Smooths sharp bends into organic arcs ONLY when the rounded chord stays
-- within maxDev yards of the corner and passes walkable sight verification.
local function RoundCorners(instID, pts, is3D, nav3D, maxDev)
    local n = #pts
    if n <= 2 then return pts end
    maxDev = maxDev or 3.0

    local out = { pts[1] }
    for i = 2, n - 1 do
        local prev, cur, nxt = pts[i - 1], pts[i], pts[i + 1]
        local canRound = (not prev.jump) and (not cur.jump) and SameFloor(prev, cur, 2.5) and SameFloor(cur, nxt, 2.5)

        if canRound and is3D and nav3D and nav3D.IsCavePoint then
            local cPrev = IsProtectedPoint(nav3D, instID, prev)
            local cCur  = IsProtectedPoint(nav3D, instID, cur)
            local cNxt  = IsProtectedPoint(nav3D, instID, nxt)
            if cPrev ~= cCur or cCur ~= cNxt then
                canRound = false -- keep cave mouth corner crisp!
            end
        end

        local d1 = Dist2D(prev, cur)
        local d2 = Dist2D(cur, nxt)
        if canRound and d1 >= 10 and d2 >= 10 then
            -- Measure turn angle at cur
            local ux, uy = (cur.wx - prev.wx) / d1, (cur.wy - prev.wy) / d1
            local vx, vy = (nxt.wx - cur.wx) / d2, (nxt.wy - cur.wy) / d2
            local dot = ux * vx + uy * vy
            if dot < -1 then dot = -1 elseif dot > 1 then dot = 1 end
            local ang = acos(dot)

            -- Only round moderate bends (18 deg .. 105 deg); leave straight lines and sharp hairpins untouched
            if ang >= 0.31 and ang <= 1.83 then
                -- Exact trig clamp: guarantees true corner-to-chord deviation <= maxDev at every angle!
                local halfSin = math.max(0.15, math.sin(ang * 0.5))
                local cut = math.min(maxDev / halfSin, d1 * 0.28, d2 * 0.28)
                local t1, t2 = cut / d1, cut / d2
                local q1 = {
                    wx = cur.wx - ux * cut,
                    wy = cur.wy - uy * cut,
                    wz = (prev.wz and cur.wz) and (cur.wz + (prev.wz - cur.wz) * t1) or cur.wz,
                }
                local q2 = {
                    wx = cur.wx + vx * cut,
                    wy = cur.wy + vy * cut,
                    wz = (nxt.wz and cur.wz) and (cur.wz + (nxt.wz - cur.wz) * t2) or cur.wz,
                }
                -- Reject corner rounding if it spikes into a hazard camp
                local hazSpike = false
                if WF.NavHazards and WF.NavHazards.GetPenalty then
                    local pCur = WF.NavHazards.GetPenalty(instID, cur.wx, cur.wy) or 0
                    local pMid = WF.NavHazards.GetPenalty(instID, (q1.wx + q2.wx) * 0.5, (q1.wy + q2.wy) * 0.5) or 0
                    if pMid > pCur + 0.25 then hazSpike = true end
                end
                -- Verify chord stays safe (no clipping walls, cliffs, water, or hazards!)
                if (not hazSpike) and HasSafeSight(instID, q1, q2, is3D, nav3D) then
                    out[#out + 1] = q1
                    out[#out + 1] = q2
                else
                    out[#out + 1] = cur
                end
            else
                out[#out + 1] = cur
            end
        else
            out[#out + 1] = cur
        end
    end
    out[#out + 1] = pts[n]
    return out
end

-- Step 3: Annotate each interior vertex with upcoming turn angle in degrees
local function AnnotateTurns(pts)
    local n = #pts
    if n < 3 then return end
    for i = 2, n - 1 do
        local a, b, c = pts[i - 1], pts[i], pts[i + 1]
        local d1 = Dist2D(a, b)
        local d2 = Dist2D(b, c)
        if d1 > 0.1 and d2 > 0.1 then
            local dot = ((b.wx - a.wx) * (c.wx - b.wx) + (b.wy - a.wy) * (c.wy - b.wy)) / (d1 * d2)
            if dot < -1 then dot = -1 elseif dot > 1 then dot = 1 end
            b.turnDeg = acos(dot) * (180 / math.pi)
        else
            b.turnDeg = 0
        end
    end
end

-- Main entry point: returns smoothed polyline and updated total yard distance
-- Optional opts: { skipFunnel = bool, maxCornerDev = number (0 disables RoundCorners) }
function Smooth.Apply(instID, pts, is3D, opts)
    if type(pts) ~= "table" or #pts < 2 then return pts, 0 end
    local nav3D = _G.RunepathNav3D
    local skipFunnel = opts and opts.skipFunnel == true
    local maxCornerDev = (opts and opts.maxCornerDev ~= nil) and opts.maxCornerDev or 3.0

    -- Copy to keep caller inputs clean
    local work = {}
    for i = 1, #pts do
        local p = pts[i]
        work[i] = { wx = p.wx, wy = p.wy, wz = p.wz, jump = p.jump }
    end

    if #work >= 3 then
        if not skipFunnel then
            work = FunnelPull(instID, work, is3D == true, nav3D)
        end
        if maxCornerDev > 0 then
            work = RoundCorners(instID, work, is3D == true, nav3D, maxCornerDev)
        end
    end
    AnnotateTurns(work)

    local total = 0
    for i = 1, #work - 1 do
        if not work[i].jump then
            total = total + Dist2D(work[i], work[i + 1])
        end
    end
    return work, total
end
