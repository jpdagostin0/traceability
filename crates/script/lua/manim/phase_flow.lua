-- The flow of points along a vector field (manim's PhaseFlow and
-- ApplyToCenters(PhaseFlow, ...)), integrated once and looked up by time.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, ceil, sqrt, min, max, abs = math.floor, math.ceil, math.sqrt, math.min, math.max, math.abs
local vec, tovec = I.vec, I.tovec

-- Calls f with a point and returns its value as x, y, z numbers.
local function evaluate(f, x, y, z)
  local v = f(vec(x, y, z))
  return v[1] or 0, v[2] or 0, v[3] or 0
end

-- One RK4 step of size h through f, from (x, y, z).
local function rk4(f, x, y, z, h)
  local ax, ay, az = evaluate(f, x, y, z)
  local bx, by, bz = evaluate(f, x + ax * h / 2, y + ay * h / 2, z + az * h / 2)
  local cx, cy, cz = evaluate(f, x + bx * h / 2, y + by * h / 2, z + bz * h / 2)
  local dx, dy, dz = evaluate(f, x + cx * h, y + cy * h, z + cz * h)
  return x + h / 6 * (ax + 2 * bx + 2 * cx + dx),
    y + h / 6 * (ay + 2 * by + 2 * cy + dy),
    z + h / 6 * (az + 2 * bz + 2 * cz + dz)
end

--- The trajectory of `point` under `func` for `virtual_time`, sampled at
--- `samples` + 1 evenly spaced times as a flat { x, y, z, x, y, z, ... }
--- list. Steps shrink where the flow is fast (at most `max_step` units of
--- distance, 0.1, and 64 steps per sample); a point beyond `escape` (16)
--- from the origin, or blowing up faster than that, stops.
function M.flow_trajectory(func, point, virtual_time, samples, opts)
  opts = opts or {}
  local max_step, escape = opts.max_step or 0.1, opts.escape or 16
  local p = tovec(point)
  local x, y, z = p[1], p[2], p[3]
  local out = { x, y, z }
  local dt = virtual_time / samples
  local stopped = false
  for _ = 1, samples do
    if not stopped then
      local left = abs(dt)
      local sign = dt < 0 and -1 or 1
      local guard = 0
      while left > 1e-12 and guard < 64 do
        local vx, vy, vz = evaluate(func, x, y, z)
        local speed = sqrt(vx * vx + vy * vy + vz * vz)
        local h = min(left, speed > 0 and max_step / speed or left)
        x, y, z = rk4(func, x, y, z, sign * h)
        left = left - h
        guard = guard + 1
      end
      if guard >= 64 or x * x + y * y + z * z > escape * escape or x ~= x then stopped = true end
    end
    out[#out + 1], out[#out + 2], out[#out + 3] = x, y, z
  end
  return out
end

-- Position on a sampled trajectory at fraction `a` of it.
local function at(path, a)
  local n = #path / 3 - 1
  local s = max(0, min(1, a)) * n
  local k = min(floor(s), n - 1)
  local f = s - k
  local i = 3 * k
  return path[i + 1] + (path[i + 4] - path[i + 1]) * f,
    path[i + 2] + (path[i + 5] - path[i + 2]) * f,
    path[i + 3] + (path[i + 6] - path[i + 3]) * f
end

--- Carries the mobject along the field `func` for `virtual_time` (1) of
--- flow over the animation (manim's PhaseFlow; rate linear). With
--- `apply_to_centers` (manim's ApplyToCenters(PhaseFlow, dots)) each leaf
--- (a dot) moves rigidly with its centre; otherwise every point flows.
--- Trajectories are integrated once, on first use, at `samples` steps
--- (15 per second of run time; positions between them are interpolated),
--- so frames can be drawn in any order.
function M.PhaseFlow(func, mob, opts)
  opts = opts or {}
  local virtual_time = opts.virtual_time or 1
  local run_time = opts.run_time or 1
  local samples = opts.samples or max(8, ceil(run_time * 15))
  local centers = opts.apply_to_centers
  local paths
  local function build(c)
    paths = {}
    for i, leaf in ipairs(c:family_leaves()) do
      if centers then
        paths[i] = M.flow_trajectory(func, leaf:get_center(), virtual_time, samples, opts)
      else
        local list = {}
        local pts = leaf.points
        for k = 1, #pts, 3 do
          list[#list + 1] = M.flow_trajectory(func, vec(pts[k], pts[k + 1], pts[k + 2]), virtual_time, samples, opts)
        end
        paths[i] = list
      end
    end
  end
  local a = M.UpdateFromAlphaFunc(mob, function(c, alpha)
    if not paths then build(c) end
    for i, leaf in ipairs(c:family_leaves()) do
      local path = paths[i]
      if centers then
        if path then
          local x, y, z = at(path, alpha)
          leaf:shift(vec(x - path[1], y - path[2], z - path[3]))
        end
      elseif path and #path > 0 then
        local k = 0
        leaf:apply_function(function()
          k = k + 1
          local x, y, z = at(path[k], alpha)
          return vec(x, y, z)
        end)
      end
    end
  end, { run_time = run_time, rate_func = opts.rate_func or M.linear })
  return a
end

--- `ApplyToCenters(PhaseFlow, mob, function = f, ...)`: PhaseFlow moving
--- each submobject by its centre.
function M.ApplyToCentersPhaseFlow(func, mob, opts)
  opts = opts or {}
  opts.apply_to_centers = true
  return M.PhaseFlow(func, mob, opts)
end
