-- The speedometer of 3Blue1Brown's car scenes (manimlib's drawings.py
-- Speedometer): an arc of `arc_angle` with ticks labelled 0, 10, ..., and
-- a yellow needle turning about the arc's centre.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local cos, sin, atan2, PI = math.cos, math.sin, math.atan2, math.pi
local vec, tovec = I.vec, I.tovec

local Speedometer = I.class('Speedometer', M.Mobject)

--- A speedometer of radius 1 at the origin: `opts.arc_angle` (4 pi / 3),
--- `num_ticks` (8, labelled 0 to 70), `tick_length` (0.2), `needle_width`
--- (0.1), `needle_height` (0.8), `needle_color` (YELLOW). Fields `arc`,
--- `needle` and `pivot` (a point at the arc's centre that moves with it).
function M.Speedometer(opts)
  opts = opts or {}
  local arc_angle = opts.arc_angle or 4 * PI / 3
  local num_ticks = opts.num_ticks or 8
  local tick_length = opts.tick_length or 0.2
  local start_angle = PI / 2 + arc_angle / 2
  local s = I.new_mobject('group')
  setmetatable(s, Speedometer)
  s.arc_angle, s.num_ticks, s.start_angle = arc_angle, num_ticks, start_angle
  s.arc = M.Arc({ start_angle = start_angle, angle = -arc_angle })
  s:add(s.arc)
  for i = 0, num_ticks - 1 do
    local a = start_angle - arc_angle * i / (num_ticks - 1)
    local v = vec(cos(a), sin(a), 0)
    s:add(M.Line(v * (1 - tick_length), v))
    local label = M.Tex(tostring(10 * i))
    label:set_height(tick_length)
    label:move_to(v * (1 + tick_length))
    s:add(label)
  end
  local w, h = (opts.needle_width or 0.1) / 2, opts.needle_height or 0.8
  local color = opts.needle_color or M.YELLOW
  s.needle = M.Polygon(vec(-w, 0, 0), vec(0, h, 0), vec(w, 0, 0),
    { stroke_width = 0, fill_color = color, fill_opacity = 1 })
  s.needle:rotate(start_angle - PI / 2, { about_point = M.ORIGIN })
  s.pivot = M.VectorizedPoint(M.ORIGIN)
  s:add(s.needle, s.pivot)
  return s
end

--- The centre the needle turns about.
function Speedometer:get_pivot() return self.pivot:get_center() end

--- The needle's tip.
function Speedometer:get_needle_tip()
  local p = self.needle.points
  return vec(p[4], p[5], p[6])
end

--- The needle's angle from the pivot, in radians.
function Speedometer:get_needle_angle()
  local d = self:get_needle_tip() - self:get_pivot()
  return atan2(d[2], d[1])
end

--- Turns the needle by `angle` about the pivot.
function Speedometer:rotate_needle(angle)
  self.needle:rotate(angle, { about_point = self:get_pivot() })
  return self
end

--- Points the needle at `velocity` on the dial (0 to 10 (num_ticks - 1)).
function Speedometer:move_needle_to_velocity(velocity)
  local proportion = velocity / (10 * (self.num_ticks - 1))
  local target = self.start_angle - self.arc_angle * proportion
  return self:rotate_needle(target - self:get_needle_angle())
end

--- Turns `speedometer`'s needle by `radians` about its pivot, along an
--- arc (chapter 2's `get_added_movement_anims`; `rate_func` there_and_back).
function M.RotateNeedle(speedometer, radians, opts)
  opts = opts or {}
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  o.about_point = speedometer:get_pivot()
  o.rate_func = opts.rate_func or M.there_and_back
  return M.Rotate(speedometer.needle, radians, o)
end

--- A counter: `num_mob` (a Tex) shows `start_num`, `start_num + 1`, ...
--- `changes_per_second` (1) times a second for `run_time` (11) seconds
--- (chapter 2's IncrementNumber), each change in the first half of its second.
function M.IncrementNumber(num_mob, opts)
  opts = opts or {}
  local start = opts.start_num or 0
  local rate = opts.changes_per_second or 1
  local run_time = opts.run_time or 11
  local n = math.floor(run_time * rate)
  local left = num_mob:get_left()
  return M.UpdateFromAlphaFunc(num_mob, function(mob, alpha)
    local k = math.min(n - 1, math.floor(alpha * n))
    mob:become(M.Tex(tostring(start + k)):move_to(left, M.LEFT))
  end, { run_time = run_time, rate_func = M.linear })
end

I.Speedometer = Speedometer
