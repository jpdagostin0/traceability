-- ButSpringsAreReal, ShowIncreaseToK, PureMathEquation, RotatingExponentials
-- and LinearityDefinition: springs are real, yet e^{+-i omega t} solve the
-- equation and a stiffer spring rotates faster; the pure-math equation;
-- the two rotating exponentials, the real part of one driving a spring, and
-- their sum 2 cos(omega t) staying on the real line; linearity: sums and
-- scaled sums of solutions are solutions.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local R = {}
local omega_tex = C.c(m.PINK, '\\omega')

--- An arrow from the plane's origin to `c e^{i u omega t}` (c complex).
local function rot_arrow(plane, start, cx, cy, u, omega, t, color)
  local x, y = C.polar(1, u * omega * t)
  x, y = C.cmul(cx, cy, x, y)
  local o = start or plane:n2p(0, 0)
  local unit = plane.x_axis:get_unit_size()
  return m.Arrow(o, o + m.vec(unit * x, unit * y, 0), { buff = 0, color = color, stroke_width = 4, tip_length = 0.2,
    max_tip_length_to_length_ratio = 0.3 })
end
R.rot_arrow = rot_arrow

--- The last two seconds of the arrow tip's path (manim's TracingTail).
local function tail(plane, center_fn, cx, cy, u, omega, t, color)
  return C.curve(function(s)
    local x, y = C.cmul(cx, cy, C.polar(1, u * omega * s))
    local o = center_fn and center_fn(s) or plane:n2p(0, 0)
    local unit = plane.x_axis:get_unit_size()
    return o + m.vec(unit * x, unit * y, 0)
  end, math.max(0, t - 2), t, 40, { color = color, stroke_width = 3, stroke_opacity = 0.7 })
end
R.tail = tail

function R.but_springs_are_real(scene)
  scene:section('But springs are real', { source = 906 })
  C.fresh(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local stds = staging:get_students()
  staging:student_says('But...springs are real', { index = 2, target_mode = 'confused' })
  scene:wait(4)
  staging:remove_bubbles()
  scene:wait(3)

  -- ShowIncreaseToK (overlay on the answer)
  scene:section('A stiffer spring', { source = 920 })
  C.fresh(scene)
  local answer = C.row({ C.c(m.YELLOW, 's') .. ' = \\pm i', '\\sqrt{k / m}' }, { font_size = 72 })
  local brace = m.Brace(answer[2], m.DOWN)
  local omega = brace:get_tex('\\omega'):set_color(m.PINK)
  scene:add(answer, brace, omega)
  local box = m.SurroundingRectangle(answer[2], { color = m.GREEN, stroke_width = 5 }):scale(0.4):shift(m.LEFT * 0.25 + m.UP * 0.15)
  local center = box:get_center()
  local arrow = m.Arrow(center + m.DOWN * 0.5, center + m.UP * 0.5, { buff = 0, color = m.GREEN })
  scene:play(m.Create(box), m.UpdateFromAlphaFunc(arrow, function(a, alpha)
    a:shift(m.UP * (alpha * 2 - 1)):set_opacity(m.there_and_back(alpha) * 0.7)
  end, { run_time = 4 }))
  scene:remove(arrow)
  scene:wait(8)
end

function R.pure_math_equation(scene)
  scene:section('A pure math equation', { source = 934 })
  C.fresh(scene)
  local red, teal = function(t) return C.c(m.RED, t) end, function(t) return C.c(m.TEAL, t) end
  local physics = m.Tex('m', red("x''(t)") .. ' +', 'k', teal('x(t)') .. ' = 0', { font_size = 72 })
  local math_eq = m.Tex('a_2', red("x''(t)") .. ' +', 'a_0', teal('x(t)') .. ' = 0', { font_size = 72 })
  scene:add(physics)
  scene:play(m.ReplacementTransform(physics[2], math_eq[2]), m.ReplacementTransform(physics[4], math_eq[4]),
    m.FadeOut(physics[1], { shift = m.UP * 0.5 }), m.FadeIn(math_eq[1], { shift = m.UP * 0.5 }),
    m.FadeOut(physics[3], { shift = m.UP * 0.5 }), m.FadeIn(math_eq[3], { shift = m.UP * 0.5 }), { run_time = 2 })
  scene:wait()
  local implies = m.Tex('\\Downarrow', { font_size = 72 })
  local answer = m.Tex('e^{\\pm i' .. omega_tex .. ' t}', { font_size = 90 }):next_to(implies, m.DOWN, m.MED_LARGE_BUFF)
  local omega_eq = m.Tex('\\text{Where } ' .. omega_tex .. ' = \\sqrt{a_0 / a_2}'):next_to(answer, m.DOWN, m.MED_LARGE_BUFF)
  local target = math_eq:copy():next_to(implies, m.UP, m.MED_LARGE_BUFF)
  scene:play(m.LaggedStart(math_eq:animate():move_to(target:get_center()), m.Write(implies),
    m.FadeIn(answer, { shift = m.DOWN }), { lag_ratio = 0.25 }))
  scene:play(m.FadeIn(omega_eq))
  scene:wait(12)
end

function R.rotating_exponentials(scene)
  scene:section('Rotating exponentials', { source = 955 })
  C.fresh(scene)
  local omega = C.PI / 2
  local T = m.ValueTracker(0)
  local planes = m.VGroup()
  for _ = 1, 2 do
    local p = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 3.5, height = 3.5,
      background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
    p:add_coordinate_labels(nil, nil, { font_size = 16 })
    planes:add(p)
  end
  planes:arrange(m.RIGHT, 1.0):to_edge(m.RIGHT):to_edge(m.UP, 1.5)
  local titles = m.VGroup(m.Tex('e^{+i' .. omega_tex .. ' t}', { font_size = 48 }),
    m.Tex('e^{-i' .. omega_tex .. ' t}', { font_size = 48 }))
  for i = 1, 2 do titles[i]:next_to(planes[i], m.UP) end
  scene:add(planes, titles)
  local shift = m.ValueTracker(0)
  local vectors = m.always_redraw(function()
    local t = T:get_value()
    local left = rot_arrow(planes[1], nil, 1, 0, 1, omega, t, m.TEAL)
    local k = shift:get_value()
    local start = planes[2]:n2p(0, 0) + (left:get_end() - planes[1]:n2p(0, 0)) * k
    local right = rot_arrow(planes[2], start, 1, 0, -1, omega, t, m.RED)
    return m.VGroup(left, right)
  end)
  local tails = m.always_redraw(function()
    local t = T:get_value()
    return m.VGroup(tail(planes[1], nil, 1, 0, 1, omega, t, m.TEAL), tail(planes[2], nil, 1, 0, -1, omega, t, m.RED))
  end)
  scene:add(vectors, tails)
  C.tick(scene, T, 7)

  -- Add spring: the real part of the left vector
  local unit = planes[1].x_axis:get_unit_size()
  local function spring_at(plane, scale_x, length)
    return m.always_redraw(function()
      local x = math.cos(omega * T:get_value())
      local sys = m.SpringMassSystem({ equilibrium_position = plane:get_bottom() + m.DOWN, equilibrium_length = length,
        mass_width = 0.5, spring_radius = 0.2, x0 = scale_x * unit * x })
      local tip = plane:n2p(scale_x * x, scale_x == 1 and math.sin(omega * T:get_value()) or 0)
      return m.VGroup(sys, m.Line(sys.mass:get_top(), tip, { color = m.BLUE_A, stroke_width = 2 }))
    end)
  end
  local spring = spring_at(planes[1], 1, 3)
  C.tick(scene, T, 1, { m.VFadeIn(spring) })
  C.tick(scene, T, 9)
  C.tick(scene, T, 1, { m.VFadeOut(spring), m.VFadeOut(tails) })

  -- Add them up
  scene:section('Adding the two', { source = 981 })
  local center = planes:get_center()
  local plus = m.Tex('+'):next_to(planes, m.UP)
  local sum_target = m.VGroup(titles[1]:copy(), plus:copy(), titles[2]:copy()):arrange(m.RIGHT, m.MED_SMALL_BUFF)
  sum_target:next_to(m.VGroup(planes[1]:copy():move_to(center)), m.UP, m.MED_SMALL_BUFF)
  C.tick(scene, T, 2, { planes[1]:animate({ run_time = 2 }):move_to(center),
    planes[2]:animate({ run_time = 2 }):move_to(center):set_opacity(0),
    titles[1]:animate({ run_time = 2 }):move_to(sum_target[1]), titles[2]:animate({ run_time = 2 }):move_to(sum_target[3]),
    m.FadeIn(plus:move_to(sum_target[2]), { run_time = 2 }) })
  C.tick(scene, T, 1, { m.ChangeValue(shift, 1) })
  local result = m.always_redraw(function()
    return m.GlowDot(planes[1]:n2p(2 * math.cos(omega * T:get_value()), 0), { color = m.YELLOW })
  end)
  C.tick(scene, T, 1, { m.VFadeIn(result) })
  C.tick(scene, T, 2)
  local spring2 = spring_at(planes[1], 2, 5)
  C.tick(scene, T, 1, { m.VFadeIn(spring2) })
  C.tick(scene, T, 1)
  local rhs = m.Tex('= 2 \\cos(' .. omega_tex .. ' t)'):next_to(titles[2], m.RIGHT, m.MED_SMALL_BUFF)
  C.tick(scene, T, 1, { m.Write(rhs) })
  C.tick(scene, T, 8)
end

function R.linearity_definition(scene)
  scene:section('Linearity', { source = 999 })
  C.fresh(scene)
  local title = m.Text('Linearity', { font_size = 72 }):to_edge(m.UP)
  scene:add(title)
  local x1, x2 = C.c(m.TEAL, 'x_1'), C.c(m.RED, 'x_2')
  local function eq(x) return "m " .. x .. "''(t) + k " .. x .. '(t) = 0' end
  local eqs = m.VGroup(m.Tex(eq(x1)), m.Tex(eq(x2)),
    m.Tex('m\\Big(' .. x1 .. "''(t) + " .. x2 .. "''(t)\\Big) + k\\Big(" .. x1 .. '(t) + ' .. x2 .. '(t)\\Big) = 0'))
  eqs:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  local phrases = m.VGroup(m.TexText('If $' .. x1 .. '$ solves it:'), m.TexText('and $' .. x2 .. '$ solves it:'),
    m.TexText('Then $(' .. x1 .. ' + ' .. x2 .. ')$ solves it:'))
  for i = 1, 3 do
    if eqs[i]:get_width() > 7 then eqs[i]:set_width(7) end
  end
  eqs:to_edge(m.RIGHT):shift(m.DOWN)
  for i = 1, 3 do
    if phrases[i]:get_width() > 5 then phrases[i]:set_width(5) end
    phrases[i]:next_to(eqs[i], m.LEFT, m.LARGE_BUFF)
  end
  scene:play(m.Write(phrases[1]), m.FadeIn(eqs[1]))
  scene:wait()
  scene:play(m.TransformFromCopy(eqs[1], eqs[2]), m.FadeTransform(phrases[1]:copy(), phrases[2]))
  scene:wait()
  scene:play(m.FadeIn(phrases[3], { shift = m.DOWN }), m.FadeIn(eqs[3], { shift = m.DOWN }))
  scene:wait()

  -- Scaled sums, with changing constants
  local c1, c2 = m.ValueTracker(0), m.ValueTracker(2)
  local scaled = m.always_redraw(function()
    local a = C.c(m.YELLOW, string.format('%.1f', c1:get_value()))
    local b = C.c(m.YELLOW, string.format('%.1f', c2:get_value()))
    local e = m.Tex('m\\Big(' .. a .. x1 .. "''(t) + " .. b .. x2 .. "''(t)\\Big) + k\\Big(" .. a .. x1 .. '(t) + '
      .. b .. x2 .. '(t)\\Big) = 0')
    if e:get_width() > 7 then e:set_width(7) end
    e:move_to(eqs[3], m.LEFT)
    local ph = m.TexText('Then $(' .. a .. x1 .. ' + ' .. b .. x2 .. ')$ solves it:')
    if ph:get_width() > 5 then ph:set_width(5) end
    ph:next_to(e, m.LEFT, m.LARGE_BUFF)
    return m.VGroup(ph, e)
  end)
  scene:play(m.FadeOut(eqs[3], { shift = m.DOWN * 0.5 }), m.FadeOut(phrases[3], { shift = m.DOWN * 0.5 }),
    m.VFadeIn(scaled))
  local values = { { 7.3, 2.1 }, { 4.4, 8.9 }, { 1.2, 5.6 }, { 9.0, 3.3 }, { 6.1, 0.7 }, { 2.5, 7.8 }, { 8.2, 4.9 }, { 3.6, 1.4 } }
  for _, v in ipairs(values) do
    scene:play(m.ChangeValue(c1, v[1]))
    scene:wait(0.5)
    scene:play(m.ChangeValue(c2, v[2]))
    scene:wait(0.5)
  end
end

--- "a + bi" for a complex coefficient.
local function ctext(a, b)
  if math.abs(b) < 0.005 then return string.format('%.2f', a) end
  return string.format('%.2f %s %.2fi', a, b < 0 and '-' or '+', math.abs(b))
end

function R.family_of_complex_solutions(scene)
  scene:section('The family of complex solutions', { source = 1030 })
  C.fresh(scene)
  local omega = C.TAU / 4
  local T = m.ValueTracker(0)
  local colors = C.COEF
  local equation = m.Tex('m ' .. C.c(colors[3], "x''(t)") .. ' + k ' .. C.c(colors[1], 'x(t)') .. ' = 0', { font_size = 42 })
  equation:to_corner(m.UL, 0.5)
  local arrow = m.Arrow(m.ORIGIN, m.RIGHT * 3, { buff = 0, color = m.GREY_B }):next_to(equation, m.RIGHT, m.MED_LARGE_BUFF)
  local strategy = m.VGroup(m.Text('“Strategy”', { font_size = 36 }),
    m.TexText('Guess $e^{' .. C.c(m.YELLOW, 's') .. 't}$', { font_size = 36, color = m.GREY_A }))
  strategy:arrange(m.DOWN):next_to(arrow, m.UP, m.MED_SMALL_BUFF)
  scene:add(equation)
  scene:play(m.GrowArrow(arrow), m.FadeIn(strategy, { lag_ratio = 0.1 }))
  scene:wait()

  -- Two basis solutions on the left
  local left = m.VGroup()
  for _ = 1, 2 do
    left:add(m.ComplexPlane({ x_range = { -1, 1 }, y_range = { -1, 1 }, width = 2.75, height = 2.75,
      background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } }))
  end
  left:arrange(m.DOWN, 1.0):to_corner(m.DL)
  local left_labels = m.VGroup(m.Tex('e^{+i' .. omega_tex .. ' t}'), m.Tex('e^{-i' .. omega_tex .. ' t}'))
  for i = 1, 2 do left_labels[i]:next_to(left[i], m.UP, m.SMALL_BUFF) end
  local brace = m.Brace(left, m.LEFT)
  local rot = m.always_redraw(function()
    local t = T:get_value()
    return m.VGroup(rot_arrow(left[1], nil, 1, 0, 1, omega, t, m.TEAL), rot_arrow(left[2], nil, 1, 0, -1, omega, t, m.RED),
      tail(left[1], nil, 1, 0, 1, omega, t, m.TEAL), tail(left[2], nil, 1, 0, -1, omega, t, m.RED))
  end)
  C.tick(scene, T, 1, { m.GrowFromCenter(brace), m.FadeIn(left), m.FadeIn(left_labels), m.VFadeIn(rot) })
  C.tick(scene, T, 11)

  -- Combination with tunable coefficients
  scene:section('Scaled and added', { source = 1043 })
  local right = m.ComplexPlane({ x_range = { -3, 3 }, y_range = { -3, 3 }, width = 5.5, height = 5.5,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  right:next_to(left, m.RIGHT, 1.5):shift(m.DOWN * 0.3)
  local solution = m.Tex(C.c(m.BLUE, 'c_1') .. ' e^{+i' .. omega_tex .. ' t} + ' .. C.c(m.BLUE, 'c_2') ..
    ' e^{-i' .. omega_tex .. ' t}')
  solution:next_to(right, m.UP)
  local c = { m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(1), m.ValueTracker(0) }
  local function coefs() return c[1]:get_value(), c[2]:get_value(), c[3]:get_value(), c[4]:get_value() end
  local sum = m.always_redraw(function()
    local t = T:get_value()
    local a, b, cc, dd = coefs()
    local v1 = rot_arrow(right, nil, a, b, 1, omega, t, m.TEAL)
    local v2 = rot_arrow(right, v1:get_end(), cc, dd, -1, omega, t, m.RED)
    return m.VGroup(v1, v2)
  end)
  local coef_eqs = m.always_redraw(function()
    local a, b, cc, dd = coefs()
    local g = m.VGroup(m.Tex(C.c(m.BLUE, 'c_1') .. ' = ' .. ctext(a, b), { font_size = 40 }),
      m.Tex(C.c(m.BLUE, 'c_2') .. ' = ' .. ctext(cc, dd), { font_size = 40 }))
    g:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
    -- Beside the plane: the complex values are wider than manim's decimals.
    g:next_to(right, m.RIGHT, m.MED_SMALL_BUFF, m.UP)
    return g
  end)
  C.tick(scene, T, 2, { m.FadeIn(right), m.FadeOut(brace), m.FadeOut(m.VGroup(equation, arrow, strategy)) })
  C.tick(scene, T, 1, { m.FadeIn(solution), m.VFadeIn(sum) })
  C.tick(scene, T, 1, { m.VFadeIn(coef_eqs) })
  C.tick(scene, T, 1, { m.ChangeValue(c[1], 2), m.ChangeValue(c[3], 0.5) })
  local comb_tail = m.always_redraw(function()
    local t = T:get_value()
    local a, b, cc, dd = coefs()
    return C.curve(function(s)
      local x1, y1 = C.cmul(a, b, C.polar(1, omega * s))
      local x2, y2 = C.cmul(cc, dd, C.polar(1, -omega * s))
      return right:n2p(x1 + x2, y1 + y2)
    end, math.max(0, t - 2), t, 40, { color = m.YELLOW, stroke_width = 3 })
  end)
  local glow = m.always_redraw(function()
    local t = T:get_value()
    local a, b, cc, dd = coefs()
    local x1, y1 = C.cmul(a, b, C.polar(1, omega * t))
    local x2, y2 = C.cmul(cc, dd, C.polar(1, -omega * t))
    return m.GlowDot(right:n2p(x1 + x2, y1 + y2), { color = m.YELLOW })
  end)
  scene:add(comb_tail)
  C.tick(scene, T, 1, { m.VFadeIn(glow) })
  C.tick(scene, T, 6)
  C.tick(scene, T, 2, { m.ChangeValue(c[1], 1.5), m.ChangeValue(c[2], 1), m.ChangeValue(c[3], 0.5), m.ChangeValue(c[4], -1.25) })
  C.tick(scene, T, 7)

  -- Change the coefficients (time paused)
  scene:play(m.ChangeValue(c[1], 0.31), m.ChangeValue(c[2], -0.41), m.ChangeValue(c[3], 2.71), m.ChangeValue(c[4], -0.82))
  scene:wait()
  scene:play(m.ChangeValue(c[1], -1.03), m.ChangeValue(c[2], 0.5), m.ChangeValue(c[3], 1.5), m.ChangeValue(c[4], 0.35))
  C.tick(scene, T, 2)

  -- Go to real valued
  scene:section('Real-valued solutions', { source = 1078 })
  C.tick(scene, T, 1, { m.ChangeValue(c[1], 1), m.ChangeValue(c[2], 0), m.ChangeValue(c[3], 1), m.ChangeValue(c[4], 0) })
  C.tick(scene, T, 6)

  -- Initial conditions
  local x0 = m.ValueTracker(2)
  local ics = m.always_redraw(function()
    local g = m.VGroup(m.Tex(string.format('x_0 = %.2f', x0:get_value()), { font_size = 40 }),
      m.Tex('v_0 = 0.00', { font_size = 40 }))
    g:arrange(m.DOWN):to_corner(m.UR):shift(m.LEFT * 0.5)
    return g
  end)
  local implies = m.Tex('\\Downarrow', { font_size = 72 }):to_corner(m.UR):shift(m.LEFT * 1.2 + m.DOWN * 1.3)
  scene:play(m.VFadeIn(ics), m.Write(implies), m.ChangeValue(T, 0))
  scene:wait()
  local highlight = m.SurroundingRectangle(m.Tex('x_0 = 2.00', { font_size = 40 }):to_corner(m.UR):shift(m.LEFT * 0.5 + m.UP * 0.3),
    { color = m.YELLOW, stroke_width = 2 })
  C.tick(scene, T, 1, { m.Create(highlight) })
  C.tick(scene, T, 1)
  C.tick(scene, T, 1, { highlight:animate():shift(m.DOWN * 0.6) })
  C.tick(scene, T, 2)
  C.tick(scene, T, 1, { highlight:animate():shift(m.DOWN * 1.8):stretch(1.8, 2) })
  C.tick(scene, T, 4)
  C.tick(scene, T, 1, { m.ChangeValue(c[1], 1.5), m.ChangeValue(c[3], 1.5), m.ChangeValue(x0, 3), m.FadeOut(highlight) })
  C.tick(scene, T, 4)
end

function R.complain(scene)
  scene:section('Needlessly complicated', { source = 1101 })
  C.fresh(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  staging.teacher:change_mode('guilty')
  staging:student_says('That’s needlessly\\\\complicated!', { index = 2, target_mode = 'angry' })
  scene:wait(3)
  staging:remove_bubbles()
  staging:look_at(m.ORIGIN, { who = staging:get_students() })
  scene:wait(5)
end

return R
