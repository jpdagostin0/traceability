-- MiniLessonTitle, DefiningPropertyOfExp, OtherExponentialDerivatives and
-- ExpGraph: e^t is its own derivative, read as a differential equation with
-- an initial condition; other bases have proportional derivatives; the
-- slope of e^t's graph equals its height.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and
-- exponentials.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  -- MiniLessonTitle
  scene:section('Visualizing complex exponents', { source = 100 })
  C.fresh(scene)
  local title = m.Text('Visualizing complex exponents', { font_size = 72 }):to_edge(m.UP)
  scene:play(m.Write(title))
  scene:wait()

  -- DefiningPropertyOfExp
  scene:section('e^t is its own derivative', { source = 111 })
  C.fresh(scene)
  local t = C.c(m.GREY_B, 't')
  local equation = m.Tex('\\frac{d}{d' .. t .. '}', 'e^{' .. t .. '}', '=', 'e^{' .. t .. '}',
    { font_size = 90, display = true })
  scene:play(m.Write(equation[2]))
  scene:wait()
  scene:play(m.FadeIn(equation[1], { scale = 2 }))
  scene:play(m.Write(equation[3]), m.TransformFromCopy(equation[2], equation[4], { path_arc = C.PI / 2 }))
  scene:wait()

  -- OtherExponentialDerivatives (the other bases, overlaid at the left)
  local derivs = m.VGroup()
  for _, row in ipairs({ { 2, '0.693' }, { 3, '1.098' }, { 4, '1.386' }, { 5, '1.609' }, { 6, '1.791' } }) do
    derivs:add(m.Tex('\\frac{d}{d' .. t .. '} ' .. row[1] .. '^' .. t .. ' = (' .. row[2] .. '...)'
      .. row[1] .. '^' .. t, { font_size = 36, display = true }))
  end
  derivs:arrange(m.DOWN, 0.5)
  derivs:to_corner(m.UL)
  scene:play(equation:animate():shift(m.RIGHT * 2.5),
    m.LaggedStartMap(m.FadeIn, derivs, { lag_ratio = 0.5, run_time = 5 }))
  scene:wait()
  scene:play(m.FadeOut(derivs), equation:animate():shift(m.LEFT * 2.5))

  -- Differential equation
  local x = C.c(m.BLUE, 'x')
  local ode = m.Tex(x .. "'(" .. t .. ') = ' .. x .. '(' .. t .. ')', { font_size = 72 })
  ode:move_to(equation):to_edge(m.UP)
  local ode_label = m.TexText('Differential', '\\\\', 'Equation', { font_size = 36 })
  ode_label:next_to(ode, m.LEFT, m.LARGE_BUFF, m.DOWN)
  scene:play(m.FadeTransform(equation:copy(), ode), m.FadeIn(ode_label))
  scene:wait()

  -- Initial condition
  local abs_ic = m.Tex(x .. '(0) = 1', { font_size = 72 }):next_to(ode, m.RIGHT, 2.0)
  local exp_ic = m.Tex('e^{' .. C.c(m.GREY_B, '0') .. '} = 1', { font_size = 90 })
  exp_ic:set_x(abs_ic:get_x()):set_y(equation:get_y() + 0.1)
  local ic_label = m.TexText('Initial', '\\\\', 'Condition', { font_size = 36 }):next_to(abs_ic, m.RIGHT, 0.75)
  C.frame_to(scene, m.vec(2, 0, 0), nil, { added_anims = {
    m.FadeIn(abs_ic, { shift = m.RIGHT }), m.FadeIn(exp_ic, { shift = m.RIGHT }), m.Write(ic_label) } })
  scene:wait()
  C.frame_to(scene, m.vec(2, -2.5, 0), nil, { run_time = 2 })
  scene:wait()

  -- ExpGraph
  scene:section('Slopes of graphs', { source = 127 })
  C.fresh(scene)
  local axes = m.Axes({ x_range = { -1, 4 }, y_range = { 0, 20, 5 }, width = 10, height = 6 })
  axes:to_edge(m.RIGHT)
  local x_label = m.Tex('t'):next_to(axes.x_axis:get_right(), m.UL, m.MED_SMALL_BUFF)
  axes:add(x_label)
  local graph = axes:plot(math.exp, { color = m.BLUE, stroke_width = 3, clip = true })
  local etitle = m.Tex('\\frac{d}{d' .. t .. '} e^' .. t .. ' = e^' .. t, { font_size = 60, display = true })
  etitle:to_edge(m.UP)
  etitle:set_x(axes:c2p(1.5, 0)[1])
  scene:add(axes, graph, etitle)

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
  -- The video cuts to the number line while t moves on.
  scene:play(m.ChangeValue(tt, 2.35, { run_time = 1 }))
end
