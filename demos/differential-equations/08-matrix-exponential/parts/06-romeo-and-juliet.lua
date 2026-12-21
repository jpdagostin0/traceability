-- RomeoAndJuliet: two lovers whose love rises and falls on two scales,
-- Juliet's rule dx/dt = -y(t), Romeo's rule dy/dt = x(t), rate arrows, and
-- the two values circling forever. Stand-in pi creatures (no moods drawn).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.lovers'

return function(scene)
  scene:section('Romeo and Juliet', { source = 398 })
  scene:clear()
  -- Add Romeo and Juliet
  local lovers = L.get_romeo_and_juliet()
  local romeo, juliet = lovers[1], lovers[2]
  lovers:set_height(2)
  lovers:arrange(m.LEFT, 1)
  lovers:move_to(m.DOWN * 0.5)
  scene:add(romeo, juliet, L.heart_eyes(romeo), L.heart_eyes(juliet))
  romeo.love_tracker:set_value(1.5)
  juliet.love_tracker:set_value(1.5)
  L.get_name_labels(lovers)
  for _, creature in ipairs({ romeo, juliet }) do
    scene:play(m.ChangeValue(creature.love_tracker, 2.5), m.Write(creature.name_label, { run_time = 1 }))
  end
  scene:wait()

  -- Add their scales
  scene:section('Love scales', { source = 406 })
  local juliet_scale = L.get_love_scale(juliet, m.LEFT, 'x', m.BLUE_B)
  local romeo_scale = L.get_love_scale(romeo, m.RIGHT, 'y', m.BLUE)
  local scales = { juliet_scale, romeo_scale }
  local scale_labels = m.VGroup(m.TexText("Juliet's love for Romeo", { font_size = 30 }),
    m.TexText("Romeo's love for Juliet", { font_size = 30 }))
  local scale_arrows = m.VGroup()
  for i, sc in ipairs(scales) do
    local label = scale_labels[i]
    local top = sc.number_line:get_top() + m.UP * 0.4
    label:next_to(top, m.UP, 0.7)
    scale_arrows:add(m.Arrow(top, label:get_bottom(), { buff = 0.1 }))
    label:set_color(i == 1 and m.BLUE_B or m.BLUE)
  end
  local finals = { 1, -1 }
  for i, lover in ipairs({ juliet, romeo }) do
    local sc = scales[i]
    scene:add(sc.number_line, sc.dot, sc.label)
    scene:play(m.FlashAround(sc.var:copy():move_to(sc.number_line:get_top() + m.UP * 0.4)))
    scene:play(m.ChangeValue(lover.love_tracker, 5), m.GrowArrow(scale_arrows[i]),
      m.FadeIn(scale_labels[i], { shift = m.UP * 0.5 }))
    scene:play(m.ChangeValue(lover.love_tracker, finals[i], { run_time = 2 }))
    scene:wait()
  end

  -- Juliet's rule
  scene:section("Juliet's rule", { source = 423 })
  local juliet_eq = m.Tex('{dx \\over dt}', '=', '-', 'y(t)')
  local romeo_eq = m.Tex('{dy \\over dt}', '=', 'x(t)')
  local equations = m.VGroup(juliet_eq, romeo_eq)
  -- Measured on the video: just above the label's right end, after the
  -- lovers move down (the source's next_to(UR) + 0.5 UP sits higher).
  juliet_eq:next_to(scale_labels[1], m.UR, 0.1)
  juliet_eq:shift(m.DOWN * 0.7)
  local shift_all = m.VGroup(lovers, romeo.name_label, juliet.name_label, juliet_scale.number_line,
    romeo_scale.number_line, scale_labels, scale_arrows)
  scene:play(shift_all:animate():shift(m.DOWN * 0.7), m.Write(juliet_eq))
  scene:wait()
  scene:play(m.FlashAround(juliet_eq[1]))
  scene:wait()
  local y_rect = m.SurroundingRectangle(juliet_eq[4], { buff = 0.05 })
  scene:play(m.FadeIn(y_rect))
  scene:wait()
  local follow = m.always_redraw(function()
    return m.SurroundingRectangle(m.Dot(romeo_scale.number_line:n2p(romeo.get_love())), { buff = 0.05 })
  end)
  scene:play(m.TransformFromCopy(y_rect, m.SurroundingRectangle(m.Dot(romeo_scale.number_line:n2p(-1)), { buff = 0.05 })))
  scene:add(follow)
  scene:wait()
  scene:play(m.ChangeValue(romeo.love_tracker, -3))
  local nl = juliet_scale.number_line
  local big_arrow = m.Arrow(nl:get_bottom(), nl:get_top(), { color = m.GREEN })
  big_arrow:next_to(nl, m.LEFT)
  scene:play(m.FadeIn(big_arrow), m.ChangeValue(juliet.love_tracker, 5, { run_time = 3, rate_func = m.linear }))
  scene:wait()
  scene:play(m.ChangeValue(romeo.love_tracker, 5))
  -- Rotate and recolour in turn: an .animate on the same arrow would undo the turn.
  scene:play(m.Rotate(big_arrow, math.pi, { run_time = 0.5 }))
  big_arrow:set_color(m.RED)
  scene:play(m.ChangeValue(juliet.love_tracker, -5, { rate_func = m.linear, run_time = 5 }))
  scene:play(m.FadeOut(y_rect), m.FadeOut(follow))

  -- Romeo's rule
  scene:section("Romeo's rule", { source = 447 })
  romeo_eq:next_to(scale_labels[2], m.UL, 0.1)
  scene:play(juliet_eq:animate():to_edge(m.LEFT), m.FadeOut(big_arrow))
  scene:play(m.FadeIn(romeo_eq, { shift = m.UP }))
  local dy_rect = m.SurroundingRectangle(romeo_eq[1])
  local x_rect = m.SurroundingRectangle(romeo_eq[3], { buff = 0.05 })
  scene:play(m.ShowCreation(dy_rect))
  scene:play(m.TransformFromCopy(dy_rect, x_rect))
  local follow_x = m.always_redraw(function()
    return m.SurroundingRectangle(m.Dot(juliet_scale.number_line:n2p(juliet.get_love())), { buff = 0.05 })
  end)
  scene:play(m.TransformFromCopy(x_rect, m.SurroundingRectangle(m.Dot(juliet_scale.number_line:n2p(-5)), { buff = 0.05 })))
  scene:add(follow_x)
  local big_arrow2 = m.Arrow(romeo_scale.number_line:get_top(), romeo_scale.number_line:get_bottom(), { color = m.RED })
  big_arrow2:next_to(romeo_scale.number_line, m.RIGHT)
  scene:play(m.FadeIn(big_arrow2), m.LaggedStartMap(m.FadeOut, m.VGroup(dy_rect, x_rect)))
  scene:play(m.ChangeValue(romeo.love_tracker, -3, { run_time = 3, rate_func = m.linear }))
  juliet.love_tracker:set_value(5)
  scene:play(m.Rotate(big_arrow2, math.pi, { run_time = 0.5 }))
  big_arrow2:set_color(m.GREEN)
  scene:play(m.ChangeValue(romeo.love_tracker, 5, { rate_func = m.linear, run_time = 3 }))
  scene:play(m.FadeOut(follow_x), m.FadeOut(big_arrow2))

  -- Show constant change
  scene:section('Both always changing', { source = 462 })
  local function rate_arrow(character, sc, get_rate)
    return m.always_redraw(function()
      local line = sc.number_line
      local rate = get_rate()
      if rate == 0 then rate = 1e-6 end
      local a = m.Arrow(line:n2p(0), line:n2p(rate), { buff = 0, color = rate > 0 and m.GREEN or m.RED })
      local side = line:get_center()[1] > 0 and m.RIGHT or m.LEFT
      a:shift(side * (line:get_width() / 2 + 0.35))
      return a
    end)
  end
  local left_arrow = rate_arrow(juliet, juliet_scale, function() return -romeo.get_love() end)
  local right_arrow = rate_arrow(romeo, romeo_scale, function() return juliet.get_love() end)
  scene:add(left_arrow)
  scene:play(m.ChangeValue(juliet.love_tracker, 0, { run_time = 3 }))
  -- From here the state circles: x = -5 sin(t / 2), y = 5 cos(t / 2).
  local t0 = scene.time
  juliet.get_love = function()
    local t = m.frame_time(t0)
    if t < t0 then return juliet.love_tracker:get_value() end
    return -5 * math.sin(0.5 * (t - t0))
  end
  romeo.get_love = function()
    local t = m.frame_time(t0)
    if t < t0 then return romeo.love_tracker:get_value() end
    return 5 * math.cos(0.5 * (t - t0))
  end
  scene:add(right_arrow)
  local target = equations:copy()
  target:arrange(m.RIGHT, m.LARGE_BUFF):to_edge(m.UP, 0.2)
  scene:play(m.Transform(equations, target), { run_time = 2 })
  scene:wait(15)
end
