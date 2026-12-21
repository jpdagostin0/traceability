-- LoveExample (staging.py) and PassageOfTime: you and your
-- sweetheart (a green stand-in for the TauCreature), love levels on two
-- number lines going round in a cycle, and the two rules: your love grows
-- with theirs, theirs shrinks with yours.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A side step into love', { source = 1259.67 })
  C.reset(scene)
  local you = m.Randolph({ color = m.BLUE_C })
  you:shift(m.FRAME_WIDTH * m.LEFT / 4):to_edge(m.DOWN)
  local tau = m.Randolph({ color = m.GREEN }):flip()
  tau:shift(m.FRAME_WIDTH * m.RIGHT / 4):to_edge(m.DOWN)
  scene:add(you, tau)

  -- show_hearts: hearts rising and fading.
  local hearts = m.VGroup()
  local seed = 3
  for _ = 1, 20 do
    seed = (seed * 16807) % 2147483647
    local s = 0.5 + 2 * seed / 2147483647
    seed = (seed * 16807) % 2147483647
    local x = 4 * seed / 2147483647
    seed = (seed * 16807) % 2147483647
    local y = 4 * seed / 2147483647
    hearts:add(C.heart(m.RED):scale(0.3 * s):shift(m.vec(x, y, 0)))
  end
  hearts:move_to(2 * m.DOWN)
  local fades = {}
  for i, h in ipairs(hearts.submobjects) do
    fades[i] = m.UpdateFromAlphaFunc(h, function(mob, a)
      mob:set_opacity(m.there_and_back(a)):shift(m.UP * (0.02 + 6 * a))
    end, { run_time = 2.5 })
  end
  fades[#fades + 1] = { lag_ratio = 0.01, run_time = 3 }
  scene:play(m.LaggedStart(unpack(fades)), you:animate({ run_time = 2 }):change('hooray', tau),
    tau:animate({ run_time = 2 }):change('hooray', you))
  scene:remove(hearts)
  scene:wait()
  scene:section('A whimsical column', { source = 1260.39 })

  -- add_love_trackers: the state point (love1, love2) starts at (5, 5).
  local love1, love2 = m.ValueTracker(5), m.ValueTracker(5)
  local function label_for(index, tracker, color, x)
    local label = C.get_heart_var(index):move_to(x * m.RIGHT):to_edge(m.UP)
    local eq = m.Tex('='):next_to(label, m.RIGHT, m.SMALL_BUFF):shift(m.SMALL_BUFF * m.UP)
    local d = m.always_redraw(function()
      -- No "-0.00" as the value passes zero.
      local v = tracker:get_value()
      if math.abs(v) < 0.005 then v = 0 end
      return m.DecimalNumber(v, { include_sign = true }):next_to(eq, m.RIGHT, m.SMALL_BUFF)
    end)
    scene:add(label, eq, d)
    return m.VGroup(label, eq), d
  end
  local label1 = label_for(1, love1, m.BLUE_C, -3)
  local label2 = label_for(2, love2, m.GREEN, 3)
  local function number_line(label)
    local nl = m.NumberLine({ x_range = { -8, 8, 2 }, length = 4, include_tip = false, stroke_width = 1 })
    nl:next_to(label, m.DOWN):shift(m.RIGHT * 0.6)
    for k = -6, 6, 2 do
      nl:add(m.Tex(tostring(k)):scale(0.4):next_to(nl:n2p(k), m.DOWN, m.SMALL_BUFF))
    end
    return nl
  end
  local nl1, nl2 = number_line(label1), number_line(label2)
  local dot1 = m.always_redraw(function() return m.Dot(nl1:n2p(love1:get_value()), { color = m.BLUE_C }) end)
  local dot2 = m.always_redraw(function() return m.Dot(nl2:n2p(love2:get_value()), { color = m.GREEN }) end)
  scene:add(nl1, nl2, dot1, dot2)
  local function rotate_point(radians, run_time)
    local x0, y0 = love1:get_value(), love2:get_value()
    local function at(a, k)
      local ang = radians * a
      local x = x0 * math.cos(ang) - y0 * math.sin(ang)
      local y = x0 * math.sin(ang) + y0 * math.cos(ang)
      return k == 1 and x or y
    end
    scene:play(m.UpdateFromAlphaFunc(love1, function(t, a) t:set_value(at(a, 1)) end),
      m.UpdateFromAlphaFunc(love2, function(t, a) t:set_value(at(a, 2)) end), { run_time = run_time, rate_func = m.linear })
  end
  rotate_point(-7 * 2 * math.pi / 8, 10)
  scene:wait()

  -- PassageOfTime: a clock in the corner over the long build-up.
  scene:section('Flirting with someone', { source = 1271 })
  local clock = m.Clock():scale(0.8):to_corner(m.UL)
  scene:play(m.FadeIn(clock))
  scene:play(m.ClockPassesTime(clock, { hours_passed = 48, run_time = 10 }))
  scene:play(m.FadeOut(clock))
  scene:wait(14)

  -- break_down_your_rule
  scene:section('Your rule', { source = 1298 })
  local up_arrow = m.Vector(m.UP, { color = m.GREEN }):next_to(label1, m.RIGHT, 2.2)
  local down_arrow = m.Vector(m.DOWN, { color = m.RED }):next_to(label1, m.RIGHT, 2.2)
  scene:play(m.GrowArrow(up_arrow))
  scene:play(m.ChangeValue(love2, love2:get_value() + 6, { run_time = 2 }))
  scene:wait()
  love2:set_value(love2:get_value() - 13)
  scene:play(m.FadeOut(up_arrow), m.GrowArrow(down_arrow))
  scene:play(m.ChangeValue(love2, love2:get_value() - 0, { run_time = 1 }))
  local equation1 = C.get_love_equation(1):shift(0.5 * m.UP)
  scene:play(m.Write(equation1))
  scene:wait()
  scene:play(equation1:animate():scale(0.5):to_corner(m.UL), m.FadeOut(down_arrow))
  scene:wait(3)

  -- break_down_their_rule
  scene:section('Their rule', { source = 1306.45 })
  local equation2 = C.get_love_equation(2):shift(0.5 * m.UP)
  scene:play(m.Write(equation2))
  local up2 = m.Vector(m.UP, { color = m.GREEN }):next_to(label2, m.RIGHT, 2.2)
  local down2 = m.Vector(m.DOWN, { color = m.RED }):next_to(label2, m.RIGHT, 2.2)
  scene:play(m.GrowArrow(up2))
  scene:play(m.ChangeValue(love1, love1:get_value() - 4, { run_time = 3 }))
  scene:play(m.ChangeValue(love1, love1:get_value() + 11))
  scene:play(m.FadeOut(up2), m.GrowArrow(down2))
  scene:wait(2)
end
