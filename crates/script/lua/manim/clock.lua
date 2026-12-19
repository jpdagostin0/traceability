-- A clock face with hour and minute hands, and the animation of time
-- passing on it (3Blue1Brown's Clock and ClockPassesTime).

local shared = require 'manim.shared'
local M = shared.M
local cos, sin, PI, unpack = math.cos, math.sin, math.pi, unpack or table.unpack
local vec = shared.I.vec

--- A clock: a circle of `opts.radius` (1) with twelve ticks, and
--- `hour_hand` (pointing at 12) and `minute_hand` (at 12) fields, centred
--- on the origin. `opts.color` (WHITE) colours everything.
function M.Clock(opts)
  opts = opts or {}
  local r = opts.radius or 1
  local color = opts.color or M.WHITE
  local circle = M.Circle({ radius = r, color = color })
  local ticks = M.VGroup()
  for k = 0, 11 do
    local a = PI / 2 - k * PI / 6
    local d = vec(cos(a), sin(a), 0)
    local inner = k % 3 == 0 and 0.8 or 0.9
    ticks:add(M.Line(d * (r * inner), d * r, { color = color }))
  end
  local hour_hand = M.Line(M.ORIGIN, M.UP * (0.5 * r), { color = color })
  local minute_hand = M.Line(M.ORIGIN, M.UP * (0.8 * r), { color = color })
  local clock = M.VGroup(circle, ticks, hour_hand, minute_hand)
  clock.circle, clock.ticks = circle, ticks
  clock.hour_hand, clock.minute_hand = hour_hand, minute_hand
  return clock
end

--- Time passing on `clock`: over `opts.run_time` (5) the minute hand turns
--- `opts.hours_passed` (12) times and the hour hand a twelfth of that,
--- clockwise about the clock's centre, at a steady rate.
function M.ClockPassesTime(clock, opts)
  opts = opts or {}
  local hours = opts.hours_passed or 12
  local run_time = opts.run_time or 5
  local center = clock.circle:get_center()
  local function turn(hand, angle)
    return M.Rotate(hand, angle, { about_point = center, run_time = run_time, rate_func = M.linear })
  end
  return M.AnimationGroup(unpack({
    turn(clock.minute_hand, -2 * PI * hours),
    turn(clock.hour_hand, -2 * PI * hours / 12),
    { run_time = run_time },
  }))
end
