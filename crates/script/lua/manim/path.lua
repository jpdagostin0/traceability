-- Paths as flat point arrays `{ x1, y1, z1, x2, ... }`, as `pl:polyline` takes them.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, floor, min, max = math.sqrt, math.floor, math.min, math.max
local vec = I.vec

-- Paths are flat arrays { x1, y1, z1, x2, ... }, as `pl:polyline` takes them.

local function count(points) return #points / 3 end

local function point_at(points, i)
  local k = 3 * (i - 1)
  return vec(points[k + 1], points[k + 2], points[k + 3])
end

local function flat(list)
  local out = {}
  for _, p in ipairs(list) do
    out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3] or 0
  end
  return out
end

local function copy_array(a)
  local out = {}
  for i = 1, #a do out[i] = a[i] end
  return out
end

--- Cumulative arc lengths of a path (closing it when `closed`).
local function arc_lengths(points, closed)
  local n = count(points)
  local lengths = { 0 }
  local total = 0
  local last = closed and n + 1 or n
  for i = 2, last do
    local a = 3 * (i - 2)
    local b = 3 * ((i - 1) % n)
    local dx = points[b + 1] - points[a + 1]
    local dy = points[b + 2] - points[a + 2]
    local dz = points[b + 3] - points[a + 3]
    total = total + sqrt(dx * dx + dy * dy + dz * dz)
    lengths[i] = total
  end
  return lengths, total
end

--- The point a fraction `t` of the way along the path.
local function proportion_point(points, closed, t)
  local n = count(points)
  if n == 0 then return vec() end
  if n == 1 then return point_at(points, 1) end
  local lengths, total = arc_lengths(points, closed)
  if total == 0 then return point_at(points, 1) end
  local target = max(0, min(1, t)) * total
  local lo, hi = 1, #lengths
  while hi - lo > 1 do
    local mid = floor((lo + hi) / 2)
    if lengths[mid] <= target then lo = mid else hi = mid end
  end
  local span = lengths[hi] - lengths[lo]
  local s = span > 0 and (target - lengths[lo]) / span or 0
  local a = point_at(points, lo)
  local b = point_at(points, (hi - 1) % n + 1)
  return a + (b - a) * s
end

--- The path resampled to `n` points evenly spaced along its length.
local function resample(points, closed, n)
  local out = {}
  if count(points) == 0 then
    for i = 1, 3 * n do out[i] = 0 end
    return out
  end
  for i = 0, n - 1 do
    local t = n > 1 and i / (n - 1) or 0
    local p = proportion_point(points, closed, t)
    out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3]
  end
  return out
end

--- The part of the path from fraction `a` to `b` of its length.
local function partial_path(points, closed, a, b)
  local n = count(points)
  if n < 2 or b <= a then return {} end
  if a <= 0 and b >= 1 then
    if closed then
      local out = copy_array(points)
      out[#out + 1], out[#out + 2], out[#out + 3] = points[1], points[2], points[3]
      return out
    end
    return points
  end
  local lengths, total = arc_lengths(points, closed)
  local from, to = a * total, b * total
  local out = {}
  local function push(p) out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3] end
  push(proportion_point(points, closed, a))
  for i = 2, #lengths - 1 do
    if lengths[i] > from and lengths[i] < to then push(point_at(points, (i - 1) % n + 1)) end
  end
  push(proportion_point(points, closed, b))
  return out
end

I.arc_lengths, I.copy_array, I.count, I.flat, I.partial_path, I.point_at = arc_lengths, copy_array, count, flat, partial_path, point_at
I.proportion_point, I.resample = proportion_point, resample
