-- GeneralizeToComplexFunctions (_2019/diffyq/part4/complex_functions.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A cosine wave's real output on a line becomes a point in the complex
-- plane, and 2 cos(x) = e^{ix} + e^{-ix}: a sum of two rotations.
local m = require 'manim'
local IO = require 'parts.io'
local cos, sin = math.cos, math.sin

return function(scene)
  scene:section('Generalizing to complex outputs', { source = 603 })
  scene:clear()
  -- show_cosine_wave: time runs through every play and wait.
  local clock = m.VectorClock(scene, { rate = 1 })
  local function get_t() return clock:get_value() end
  local axes = m.Axes({ x_range = { 0, 10, 1 }, y_range = { -2.5, 2.5, 0.25 }, x_length = 10, y_length = 7.5,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:shift(m.LEFT * 2 - axes:c2p(0, 0))
  local y_axis = axes.y_axis
  local y_labels = m.VGroup()
  for v = -2, 2 do y_labels:add(m.Tex(string.format('%.1f', v), { font_size = 24 }):next_to(y_axis:n2p(v), m.LEFT, 0.15)) end
  local function func(x) return 2 * cos(x) end
  local shown = m.always_redraw(function()
    local tmax = math.min(get_t(), 10)
    local pts = {}
    local n = math.max(2, math.floor(tmax * 12))
    for i = 0, n do
      local x = tmax * i / n
      pts[#pts + 1] = axes:c2p(x, func(get_t() - x))
    end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 })
  end)
  local dot = m.always_redraw(function() return m.Dot(y_axis:n2p(func(get_t())), { color = m.PINK }) end)
  local h_line = m.always_redraw(function()
    local tmax = math.min(get_t(), 10)
    return m.Line(y_axis:n2p(func(get_t())), axes:c2p(0, func(get_t())), { stroke_width = 1 })
  end)
  local real_words = m.TexText('Real number\\\\output')
  real_words:to_edge(m.LEFT):shift(m.UP * 2)
  scene:add(axes, y_labels, shown, dot)
  scene:wait(2)
  local real_arrow = m.always_redraw(function()
    return m.Arrow(real_words:get_corner(m.DR), y_axis:n2p(func(get_t())), { buff = 0.15 })
  end)
  scene:play(m.FadeIn(real_words, { shift = m.RIGHT }), m.FadeIn(real_arrow))
  scene:wait(2)
  scene:play(m.FadeOut(shown), m.FadeOut(axes.x_axis))

  -- transition_to_complex_plane
  local plane = IO.complex_plane()
  local line_dot = m.always_redraw(function() return m.Dot(plane:n2p(func(get_t())), { color = m.PINK }) end)
  scene:remove(dot, real_arrow)
  scene:add(plane, line_dot)
  local real_arrow2 = m.always_redraw(function()
    return m.Arrow(real_words:get_corner(m.DR), plane:n2p(func(get_t())), { buff = 0.15 })
  end)
  scene:add(real_arrow2)
  scene:play(m.FadeOut(y_labels), m.FadeOut(y_axis), m.Create(plane), real_words:animate():shift(m.RIGHT * 2 + m.UP))
  scene:play(m.Write(plane.label))
  scene:wait()

  -- add_rotating_vectors_making_cos
  scene:section('A sum of two rotations', { source = 612 })
  local function angle() return get_t() end
  local v1 = m.always_redraw(function()
    local a = angle()
    return m.Arrow(plane:n2p(0), plane:n2p(cos(a), sin(a)), { buff = 0, color = m.BLUE })
  end)
  local v2color = m.interpolate_color(m.GREY_BROWN, m.WHITE, 0.5)
  local v2 = m.always_redraw(function()
    local a = angle()
    return m.Arrow(plane:n2p(0), plane:n2p(cos(a), -sin(a)), { buff = 0, color = v2color })
  end)
  local ghosts = m.always_redraw(function()
    local a = angle()
    local g1 = m.Arrow(plane:n2p(cos(a), -sin(a)), plane:n2p(2 * cos(a), 0), { buff = 0, color = m.BLUE, opacity = 0.5 })
    local g2 = m.Arrow(plane:n2p(cos(a), sin(a)), plane:n2p(2 * cos(a), 0), { buff = 0, color = v2color, opacity = 0.5 })
    return m.VGroup(g1, g2)
  end)
  local circle = m.Circle({ radius = 2, color = m.GREY_BROWN, stroke_width = 1 }):move_to(plane:n2p(0))
  local BL = m.interpolate_color(m.BLUE, m.BLUE, 0)
  local formula = m.Tex('2\\cos(x) =', '{\\textcolor{' .. BL .. '}{e^{ix}}}', '+',
    '{\\textcolor{' .. v2color .. '}{e^{-ix}}}')
  formula:next_to(m.ORIGIN, m.UP, 0.75)
  formula:to_edge(m.LEFT, m.MED_SMALL_BUFF)
  formula:add_background_rectangle()
  local brace = m.Brace(m.VGroup(formula[2], formula[3], formula[4]), m.UP)
  local brace_words = m.TexText('Sum of\\\\rotations'):next_to(brace, m.UP)
  local randy = m.Randolph():to_corner(m.DL)
  randy:look_at(formula)
  scene:play(m.FadeOut(real_words), m.FadeOut(real_arrow2))
  scene:play(m.FadeIn(v1), m.FadeIn(v2), m.FadeIn(circle), m.FadeIn(ghosts))
  scene:wait(2)
  scene:play(m.FadeInFromDown(formula))
  scene:play(m.GrowFromCenter(brace), m.FadeIn(brace_words))
  scene:wait(2)
  scene:play(m.FadeIn(randy))
  randy:change_mode('pleading')
  scene:play(m.Blink(randy))
  scene:wait()
  randy:change_mode('confused')
  scene:play(m.Blink(randy))
  scene:play(m.FadeOut(randy))
  scene:wait(4)
end
