-- ODEStoExp and BasicSpringScene: differential equations explain e^{st}
-- and e^{st} solves them; then a mass on a spring, its position x on a
-- number line, its velocity and acceleration (x, x', x'' from
-- SolveDampedSpringEquation beside it), the pull growing with the offset.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.spring'

local B = {}

function B.odes_to_exp(scene)
  scene:section('Differential equations and e^{st}', { source = 568 })
  C.fresh(scene)
  local odes = m.TexText('Differential', '\\\\', 'Equations')
  local exp = m.Tex('e^{' .. C.c(m.YELLOW, 's') .. 't}', { font_size = 72 })
  exp:match_height(odes)
  local words = m.VGroup(odes, exp):arrange(m.RIGHT, 3.0):to_edge(m.UP, 1.25)
  local top = m.CurvedArrow(odes:get_corner(m.UR), exp:get_corner(m.UL), { angle = -60 * C.DEG, color = m.TEAL })
  local low = m.CurvedArrow(exp:get_corner(m.DL), odes:get_corner(m.DR), { angle = -60 * C.DEG, color = m.TEAL })
  local top_words = m.TexText('Explain', { font_size = 36 }):next_to(top, m.UP, m.SMALL_BUFF)
  local low_words = m.TexText('Solves', { font_size = 36 }):next_to(low, m.DOWN, m.SMALL_BUFF)
  exp:shift(m.UP * 0.25 + m.LEFT * 0.05)
  scene:add(words)
  scene:wait(8)
  scene:play(m.Write(top), m.Write(top_words))
  scene:wait(2)
  scene:play(m.TransformFromCopy(top, low, { path_arc = -C.PI }), m.Write(low_words))
  scene:wait(5)
  -- The general linear equation with constant coefficients, written under
  -- the cycle in the video.
  local general = m.Tex('a_n x^{(n)}(t) + \\cdots + a_2 x\'\'(t) + a_1 x\'(t) + a_0 x(t) = 0', { font_size = 40 })
  general:next_to(words, m.DOWN, 2.2)
  scene:play(m.Write(general, { run_time = 3 }))
  scene:wait()
end

function B.basic_spring(scene)
  scene:section('A mass on a spring', { source = 597 })
  C.fresh(scene)
  local st = S.new({ x0 = 2, mu = 0.1, k = 3, equilibrium_position = m.LEFT * 2, equilibrium_length = 5 })
  local spring = S.mobject(st)
  scene:add(spring)
  local number_line = m.NumberLine({ x_range = { -4, 4, 1 } })
  number_line:move_to(m.LEFT * 2 + m.DOWN * 2)
  number_line:add_numbers(nil, { font_size = 24, include_zero = true })
  local marker = m.always_redraw(function()
    local x = st.x:get_value()
    local p = number_line:n2p(x)
    local top = S.mass_point(st, x) + m.DOWN * 0.5
    local tip = m.Polygon(p, p + m.vec(-0.1, 0.2, 0), p + m.vec(0.1, 0.2, 0),
      { stroke_width = 0, fill_color = m.TEAL, fill_opacity = 1 })
    local label = m.Tex(string.format('x = %.2f', x), { font_size = 24 }):next_to(tip, m.UR, 0.1)
    return m.VGroup(m.DashedLine(top, p + m.UP * 0.2, { color = m.GREY, stroke_width = 2 }), tip, label)
  end)
  S.run(scene, st, 2)
  S.run(scene, st, 1, { m.FadeIn(number_line), m.VFadeIn(marker) })
  S.run(scene, st, 7)

  -- Show velocity and acceleration, with x, x', x'' beside them
  scene:section('Velocity and acceleration', { source = 613 })
  local colors = C.COEF
  local funcs = m.VGroup(m.Tex('x(t)'), m.Tex("x'(t)"), m.Tex("x''(t)"))
  funcs:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  local labels = m.VGroup(m.Text('Position'), m.Text('Velocity'), m.Text('Acceleration'))
  for i = 1, 3 do labels[i]:set_color(colors[i]):next_to(funcs[i], m.RIGHT, m.MED_LARGE_BUFF) end
  for i = 2, 3 do labels[i]:align_to(labels[1], m.LEFT) end
  local column = m.VGroup(funcs, labels):scale(0.8):to_corner(m.UR)
  local v_vect = S.vector(st, { color = colors[2], scale = 0.25 })
  local a_vect = S.vector(st, { color = colors[3], scale = 0.25, force = true, after = true, after_scale = 0.25 })
  S.run(scene, st, 1, { m.Write(funcs[1]), m.Write(labels[1]) })
  S.run(scene, st, 1, { m.VFadeIn(v_vect), m.TransformFromCopy(funcs[1], funcs[2]), m.FadeTransform(labels[1]:copy(), labels[2]) })
  S.run(scene, st, 4)
  S.run(scene, st, 1, { m.VFadeIn(a_vect), m.TransformFromCopy(funcs[2], funcs[3]), m.FadeTransform(labels[2]:copy(), labels[3]) })
  S.run(scene, st, 4)

  -- Show the force law: the farther out, the stronger the pull back
  scene:section('The force law', { source = 623 })
  S.set_x(scene, st, 1, { m.VFadeOut(v_vect) })
  for x = 2, 4 do
    S.set_x(scene, st, x)
    scene:wait()
  end
  B.state = { st = st, spring = spring, number_line = number_line, marker = marker, a_vect = a_vect, column = column }
end

--- The equation m x'' = -k x - mu x' in parts, coloured like x, x', x''.
local function equation1()
  local c = C.COEF
  return C.row({ 'm', C.c(c[3], "x''(t)"), '=', '-k', C.c(c[1], 'x(t)'), '-\\mu', C.c(c[2], "x'(t)") })
end

function B.spring_equation(scene)
  scene:section('Force is mass times acceleration', { source = 633 })
  local s = B.state
  local st = s.st
  local eq = equation1():to_corner(m.UL)
  local ma = m.VGroup(eq[1], eq[2])
  local braces = {
    m.Brace(ma, m.DOWN), m.Brace(m.VGroup(eq[4], eq[5]), m.DOWN), m.Brace(m.VGroup(eq[6], eq[7]), m.DOWN) }
  local brace_labels = { m.Tex('\\textbf{F}'), m.TexText('Spring force'), m.TexText('Damping') }
  for i = 1, 3 do brace_labels[i]:next_to(braces[i], m.DOWN, m.SMALL_BUFF) end
  local funcs = s.column[1]
  scene:play(m.TransformFromCopy(funcs[3], eq[2], { path_arc = -C.PI / 4 }))
  scene:play(m.GrowFromCenter(braces[1]), m.FadeIn(brace_labels[1]), m.Write(eq[1]))
  scene:wait()
  scene:play(m.Write(eq[3]), m.Write(eq[4]), m.ReplacementTransform(braces[1], braces[2]),
    m.FadeTransform(brace_labels[1], brace_labels[2]), m.TransformFromCopy(funcs[1], eq[5], { path_arc = -C.PI / 4 }))
  -- KIsSomeConstant (overlay)
  local k_rect = m.SurroundingRectangle(eq[4], { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  local k_words = m.Text('Some constant', { font_size = 24, color = m.YELLOW }):next_to(k_rect, m.UP, m.SMALL_BUFF)
  scene:play(m.Create(k_rect), m.FadeIn(k_words))
  scene:wait()
  scene:play(m.FadeOut(k_rect), m.FadeOut(k_words))

  -- Back and forth, then ambient springing
  scene:play(m.UpdateFromAlphaFunc(st.x, function(tr, a) tr:set_value(4 * math.cos(2 * C.TAU * a)) end,
    { rate_func = m.linear, run_time = 8 }))
  st.mu = 0.25
  S.run(scene, st, 9)

  -- Damping term, and WriteMu
  scene:section('A damping term', { source = 666 })
  scene:play(m.ReplacementTransform(braces[2], braces[3]), m.FadeTransform(brace_labels[2], brace_labels[3]),
    m.Write(eq[6]), m.TransformFromCopy(funcs[2], eq[7], { path_arc = -C.PI / 4 }))
  local mu_rect = m.SurroundingRectangle(eq[6], { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  local mu_word = m.TexText('``Mu\'\'', { color = m.YELLOW }):next_to(mu_rect, m.DOWN, m.MED_LARGE_BUFF)
  S.run(scene, st, 1, { m.Write(mu_word), m.Create(mu_rect) })
  S.run(scene, st, 4, { m.FadeOut(mu_word), m.FadeOut(mu_rect), m.FadeOut(braces[3]), m.FadeOut(brace_labels[3]) })
  S.run(scene, st, 6)
  B.state.equation = eq
end

function B.damping_force_demo(scene)
  scene:section('The damping force', { source = 681 })
  C.fresh(scene)
  local st = S.new({ x0 = -4, v0 = 2, k = 0, mu = 0.3, equilibrium_length = 6, mass_width = 0.8 })
  local mass = m.always_redraw(function()
    local sq = m.Square({ side_length = 0.8, color = m.WHITE, stroke_width = 1, fill_color = m.BLUE_E, fill_opacity = 1 })
    sq:move_to(S.mass_point(st, st.x:get_value()))
    return m.VGroup(sq, m.Tex('m'):scale(0.6):move_to(sq))
  end)
  local v_color = m.interpolate_color(m.TEAL, m.RED, 0.5)
  local velocity = S.vector(st, { color = v_color, scale = 0.8 })
  local v_label = m.always_redraw(function()
    local x, v = st.x:get_value(), st.v:get_value()
    local tip = S.mass_point(st, x) + m.vec(0.8 * v, -0.25, 0)
    local label = m.Tex('\\vec{\\textbf{v}}', { font_size = 24, color = v_color }):next_to(tip, m.RIGHT, m.SMALL_BUFF)
    return label
  end)
  local damping = S.vector(st, { color = m.RED, scale = -0.5, v_offset = -0.5 })
  local d_label = m.always_redraw(function()
    local x, v = st.x:get_value(), st.v:get_value()
    local mid = S.mass_point(st, x) + m.vec(-0.25 * v, -0.5, 0)
    return m.Tex('-\\mu v', { font_size = 24, color = m.RED }):next_to(mid, m.DOWN, m.SMALL_BUFF)
  end)
  -- The video keeps the equation and the x, x', x'' column on screen.
  scene:add(B.state.equation, B.state.column, mass, velocity, v_label, damping, d_label)
  S.run(scene, st, 15)
end

function B.solution_graph(scene)
  scene:section('What the solution looks like', { source = 698 })
  C.fresh(scene)
  local s = B.state
  local st = s.st
  st.mu = 0.25
  scene:add(s.spring, s.number_line, s.marker, s.equation, s.column)
  local axes = m.Axes({ x_range = { 0, 20, 1 }, y_range = { -2, 2, 1 }, width = 12, height = 3,
    axis_config = { color = m.GREY } })
  axes:next_to(m.vec(0, 0.5, 0), m.UP, m.LARGE_BUFF)
  axes:align_to(s.number_line, m.LEFT)
  axes:add(m.Text('Time', { font_size = 24 }):next_to(axes.x_axis, m.RIGHT, 0.1),
    m.Tex('x(t)', { font_size = 24 }):next_to(axes.y_axis:get_top(), m.RIGHT, 0.1))
  C.frame_to(scene, m.vec(2.88, 1.88, 0), 12.48, { added_anims = { m.FadeIn(axes), m.ChangeValue(st.x, 2), m.ChangeValue(st.v, 0) } })
  local f = m.spring_motion({ x0 = 2, v0 = 0, k = st.k, mu = st.mu })
  local clock = m.ValueTracker(0)
  local graph = m.always_redraw(function()
    local T = clock:get_value()
    return C.curve(function(t) return axes:c2p(t, (f(t))) end, 0, T, math.max(2, math.floor(T * 20)),
      { color = m.BLUE, stroke_width = 3 })
  end)
  scene:add(graph)
  S.run(scene, st, 20, { m.ChangeValue(clock, 20, { run_time = 20, rate_func = m.linear }) })
end

function B.rearrange(scene)
  scene:section('Everything on one side', { source = 719 })
  local s = B.state
  local c = C.COEF
  local eq2 = C.row({ 'm', C.c(c[3], "x''(t)"), '+\\mu', C.c(c[2], "x'(t)"), '+k', C.c(c[1], 'x(t)'), '= 0' })
  eq2:move_to(s.equation, m.UL)
  scene:play(m.TransformMatchingTex(s.equation, eq2, { path_arc = C.PI / 4 }))
  B.state.equation2 = eq2
  scene:wait(4)
end

return B
