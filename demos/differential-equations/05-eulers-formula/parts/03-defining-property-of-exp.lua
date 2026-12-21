-- MiniLessonTitle, ExpGraph and OtherExponentialDerivatives: e^t is its own
-- derivative, seen as the slope of its graph equal to its height; other
-- bases have proportional derivatives (overlaid at the left, as in the
-- video).
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and
-- exponentials.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- What the title's screen shows: e^{it} rotating on the complex plane.
local function rotation_still()
  local plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -1.5, 1.5 }, width = 6, height = 4.5,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  local circle = m.Circle({ radius = plane.x_axis:get_unit_size(), color = m.TEAL, stroke_width = 2 })
  circle:move_to(plane:n2p(0, 0))
  local a = 0.6
  local tip = plane:n2p(math.cos(a), math.sin(a))
  local pos = m.Arrow(plane:n2p(0, 0), tip, { buff = 0, color = m.BLUE, stroke_width = 4 })
  local vel = m.Arrow(tip, tip + m.vec(-math.sin(a), math.cos(a), 0) * 0.9, { buff = 0, color = m.GREEN, stroke_width = 4 })
  local label = m.TexText('Rotate $90^\\circ$', { font_size = 28, color = m.GREEN }):next_to(vel:get_end(), m.UP, 0.1)
  return m.VGroup(plane, circle, pos, vel, label)
end

return function(scene)
  -- MiniLessonTitle
  scene:section('Visualizing complex exponents', { source = 100 })
  C.fresh(scene)
  local title = m.Text('Visualizing complex exponents', { font_size = 72 }):to_edge(m.UP)
  local screen = m.Screen({ height = 5.6, content = rotation_still }):next_to(title, m.DOWN, 0.4)
  scene:play(m.Write(title))
  scene:play(m.FadeIn(screen, { shift = m.UP }))
  scene:wait()

  -- ExpGraph
  scene:section('e^t is its own derivative', { source = 111 })
  C.fresh(scene)
  local t = C.c(m.GREY_B, 't')
  local axes = m.Axes({ x_range = { -1, 4 }, y_range = { 0, 20, 5 }, width = 10, height = 6 })
  axes:to_edge(m.RIGHT)
  local x_label = m.Tex('t'):next_to(axes.x_axis:get_right(), m.UL, m.MED_SMALL_BUFF)
  axes:add(x_label)
  local graph = axes:plot(math.exp, { color = m.BLUE, stroke_width = 3, clip = true })
  local etitle = m.Tex('\\frac{d}{d' .. t .. '} e^' .. t .. ' = e^' .. t, { font_size = 60 })
  etitle:to_edge(m.UP)
  etitle:set_x(axes:c2p(1.5, 0)[1])
  scene:play(m.FadeIn(m.VGroup(axes, graph, etitle)))

  local tt = m.ValueTracker(1)
  local unit = axes.x_axis:get_unit_size()
  local function v_line()
    local x0 = tt:get_value()
    return m.Line(axes:c2p(x0, 0), axes:c2p(x0, math.exp(x0)), { color = m.RED, stroke_width = 3 })
  end
  local height = m.always_redraw(function()
    local line = v_line()
    local label = m.Tex('e^t', { font_size = 42 }):next_to(line, m.RIGHT, m.SMALL_BUFF)
    if label:get_height() > 0.7 * line:get_height() then label:set_height(math.max(0.01, 0.7 * line:get_height())) end
    return m.VGroup(line, label)
  end)
  scene:play(m.VFadeIn(height))
  scene:wait(10)

  -- OtherExponentialDerivatives (the other bases, overlaid at the left)
  local derivs = m.VGroup()
  for _, row in ipairs({ { 2, '0.693' }, { 3, '1.098' }, { 4, '1.386' }, { 5, '1.609' }, { 6, '1.791' } }) do
    derivs:add(m.Tex('\\frac{d}{d' .. t .. '} ' .. row[1] .. '^' .. t .. ' = (' .. row[2] .. '...)'
      .. row[1] .. '^' .. t, { font_size = 36 }))
  end
  derivs:arrange(m.DOWN, 0.5)
  derivs:to_corner(m.UL)
  scene:play(m.LaggedStartMap(m.FadeIn, derivs, { shift = m.UP, lag_ratio = 0.5, run_time = 5 }))
  scene:wait()
  scene:play(m.FadeOut(derivs))

  scene:section('Slopes of graphs', { source = 127 })
  local tangent = m.always_redraw(function()
    return axes:get_tangent_line(tt:get_value(), graph, { length = 10, color = m.BLUE_A }):set_stroke(m.BLUE_A, 1)
  end)
  scene:play(m.VFadeIn(tangent))
  local slope = m.always_redraw(function()
    local x0 = tt:get_value()
    local top = axes:c2p(x0, math.exp(x0))
    local unit_line = m.Line(top, top + m.RIGHT * unit, { color = m.WHITE, stroke_width = 2 })
    local one = m.Integer(1, { font_size = 24 }):next_to(unit_line, m.UP, 0.5 * m.SMALL_BUFF)
    local rise = m.Line(top + m.RIGHT * unit, axes:c2p(x0 + 1, 2 * math.exp(x0)), { color = m.RED, stroke_width = 3 })
    local label = m.Tex('\\tfrac{d}{dt} e^t = e^t', { font_size = 42 }):next_to(rise, m.RIGHT, m.SMALL_BUFF)
    if label:get_height() > 0.8 * rise:get_height() then label:set_height(math.max(0.01, 0.8 * rise:get_height())) end
    return m.VGroup(unit_line, one, rise, label)
  end)
  scene:play(m.VFadeIn(slope))
  -- Move it around (the video cuts to the number line partway).
  scene:play(m.ChangeValue(tt, 2.35, { run_time = 3.5 }))
  scene:play(m.ChangeValue(tt, 0, { run_time = 3.5 }))
end
