-- DiscussTrilogy, ArrowBetweenScreens and VariousExponentials (with the
-- graph of e^{st} and the slider for s that the video lays beside it): the
-- teacher points at the two Laplace chapters ahead and back at this one;
-- this lesson's two halves; e^{st} for a sliding s.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local I = require 'parts.intro'

return function(scene)
  -- DiscussTrilogy, composited over the trilogy's screens: the transform and
  -- its inverse above the last two, Morty above the first.
  scene:section('A trilogy', { source = 8 })
  local intro = C.intro
  local screens, name, laplace = intro.screens, intro.name, intro.laplace
  local y = C.c(m.YELLOW, 's')
  local ilp = m.Tex('f(t) = \\frac{1}{2\\pi i} \\int_{a - i \\infty}^{a + i \\infty} F(' .. y .. ') e^{' .. y .. 't} d' .. y,
    { font_size = 24 })
  local brace2 = m.Brace(m.VGroup(screens[2], screens[3]), m.UP)
  local spots = m.VGroup(laplace:copy():scale(0.8), ilp)
  spots[1]:move_to(screens[2]):next_to(brace2, m.UP, 0.15)
  spots[2]:move_to(screens[3]):next_to(brace2, m.UP, 0.15)
  local name_target = name:copy():scale(0.75):set_color(m.GREY_B):next_to(spots, m.UP, 0.25)
  name_target:set_x(brace2:get_center()[1])
  scene:play(laplace:animate():replace(spots[1]), name:animate():replace(name_target):set_color(m.GREY_B),
    m.FadeIn(ilp, { shift = m.LEFT }))
  local morty = m.Mortimer({ height = 1.4 })
  local brace1 = m.Brace(screens[1], m.UP)
  morty:next_to(brace1, m.UP, 0.1)
  morty:change_mode('tease')
  scene:play(m.FadeIn(morty, { shift = m.UP }))
  scene:play(morty:animate():change_mode('raise_left_hand'):look_at(brace2), m.GrowFromCenter(brace2))
  scene:play(laplace:animate():set_color(m.GREY_B), ilp:animate():set_color(m.GREY_B))
  scene:wait(3)
  scene:play(morty:animate():change_mode('raise_right_hand'):look_at(brace1),
    m.ReplacementTransform(brace2, brace1, { path_arc = -30 * C.DEG }))
  scene:wait(5)

  -- ArrowBetweenScreens: the two halves of this lesson.
  scene:section('What and why', { source = 21 })
  C.fresh(scene)
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0):scale(3)
  local halves = m.VGroup(m.Screen({ content = I.first_half }), m.Screen({ content = I.second_half }))
  halves:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  halves:set_width(m.FRAME_WIDTH - 1)
  halves:move_to(m.DOWN * 0.5)
  scene:add(bg)
  scene:play(m.FadeIn(halves[1]))
  scene:wait(4)
  local arrow = m.CurvedArrow(halves[1]:get_top() + m.UP * 0.25, halves[2]:get_top() + m.UP * 0.25,
    { angle = -120 * C.DEG, color = m.TEAL, stroke_width = 8 })
  scene:play(m.Create(arrow), m.FadeIn(halves[2]))
  scene:wait(6)

  -- VariousExponentials, with the graph of e^{st} for the sliding s.
  scene:section('The exponentials e^{st}', { source = 35 })
  C.fresh(scene)
  local s = m.ValueTracker(-1)
  local axes = m.Axes({ x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, x_length = 6, y_length = 6,
    axis_config = { include_tip = false, stroke_width = 2 } })
  local t_label = m.Tex(C.c(C.T_COLOR, 't'), { font_size = 36 })
  local y_label = m.Tex('e^{st}', { font_size = 24 })
  local axes_group = m.VGroup(axes, t_label, y_label)
  local function place_labels()
    t_label:next_to(axes:c2p(3, 0), m.RIGHT, 0.1)
    y_label:next_to(axes:c2p(0, 3), m.RIGHT, 0.15)
  end
  place_labels()
  local graph = m.always_redraw(function()
    local v = s:get_value()
    return axes:plot(function(t) return math.exp(v * t) end, { x_range = { -3, 3 }, clip = true, samples = 120 })
      :set_stroke(m.GREEN, 3)
  end)
  local gen_exp = m.always_redraw(function()
    local text = string.format('%+.2f', s:get_value())
    return m.Tex('e^{' .. C.c(m.YELLOW, text) .. C.c(C.T_COLOR, 't') .. '}', { font_size = 90 })
      :move_to(m.vec(-3.6, 2.85, 0))
  end)
  scene:add(axes_group, graph, gen_exp)
  scene:play(m.ChangeValue(s, 0.5, { run_time = 4 }))
  scene:wait()
  local exp_st = m.Tex(C.est(), { font_size = 90 }):move_to(m.vec(-3.6, 2.85, 0))
  scene:play(m.VFadeOut(gen_exp), m.FadeIn(exp_st))
  scene:wait(3)
  -- The slider for s, the graph moved aside.
  local line = m.NumberLine({ x_range = { -2, 2, 0.25 }, length = 5, include_numbers = false })
  line:add(m.VGroup(
    m.Tex('-2', { font_size = 20 }):next_to(line:n2p(-2), m.DOWN, 0.1),
    m.Tex('-1', { font_size = 20 }):next_to(line:n2p(-1), m.DOWN, 0.1),
    m.Tex('0', { font_size = 20 }):next_to(line:n2p(0), m.DOWN, 0.1),
    m.Tex('1', { font_size = 20 }):next_to(line:n2p(1), m.DOWN, 0.1),
    m.Tex('2', { font_size = 20 }):next_to(line:n2p(2), m.DOWN, 0.1)))
  local box = m.SurroundingRectangle(line, { buff = 0.35, color = m.YELLOW, stroke_width = 2 })
  local slider = m.VGroup(box, line):move_to(m.vec(-4.3, -2.3, 0))
  local marker = m.always_redraw(function()
    local p = line:n2p(s:get_value())
    local tri = m.Triangle({ fill_color = m.YELLOW, fill_opacity = 1, stroke_width = 0 }):rotate(C.PI)
    tri:set_height(0.15):move_to(p + m.UP * 0.12)
    local lab = m.Tex('s = ' .. string.format('%+.1f', s:get_value()), { font_size = 26, color = m.YELLOW })
    lab:next_to(tri, m.UP, 0.05)
    return m.VGroup(tri, lab)
  end)
  local s_rect = m.SurroundingRectangle(exp_st, { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  s_rect:stretch_to_fit_width(0.45):stretch_to_fit_height(0.5):move_to(exp_st:get_center() + m.vec(0.08, 0.35, 0))
  scene:play(axes_group:animate():shift(m.RIGHT * 3.6), m.FadeIn(slider), m.VFadeIn(marker),
    exp_st:animate():shift(m.RIGHT * 2.6), { run_time = 1.5 })
  s_rect:shift(m.RIGHT * 2.6)
  scene:play(m.Create(s_rect))
  for _, v in ipairs({ -0.5, -1, -0.5 }) do
    scene:play(m.ChangeValue(s, v, { run_time = 1.5 }))
  end
end
