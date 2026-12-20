-- GeneralLinearEquation (with HoldUpGeneralLinear), SpringInTheWind and
-- ShowSpringInWindGraph, ForcedOscillatorSolutionForm, DefineSPlane,
-- AtomsOfCalculus, BreakingDownFunctions, BreakingDownCosine,
-- ContrastDumbTrickAndLT, DifferentialEquationToAlgebra and
-- LaplaceTransformAlgebra: the trick for any linear constant-coefficient
-- equation, its roots in the s-plane and the family of solutions; a forced
-- oscillator whose solution is four exponentials with fixed coefficients;
-- e^{st} as the atoms of calculus; and a preview of the Laplace transform
-- turning derivatives into multiplication by s.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py, exponentials.py
-- and shm.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE. The optics video's footage is a titled card.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.s_plane'
local R = require 'parts.rotating'

local A = {}
local y = function(t) return C.c(m.YELLOW, t) end
local s_ = y('s')

--- A deterministic stand-in for Python's random (an LCG).
local seed = 12345
local function rand()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end

function A.general_linear_equation(scene)
  scene:section('Any linear equation', { source = 1268 })
  C.fresh(scene)
  local xc = m.color_gradient({ m.BLUE, m.TEAL }, 4)
  local ode = C.row({ 'a_n ' .. C.c(xc[1], 'x^{(n)}(t)') .. ' + \\cdots + ', 'a_2 ' .. C.c(xc[2], "x''(t)") .. ' + a_1 ' ..
    C.c(xc[3], "x'(t)") .. ' + a_0 ' .. C.c(xc[4], 'x(t)'), '= 0' })
  ode:to_edge(m.UP)
  scene:play(m.FadeIn(m.VGroup(ode[2], ode[3]), { shift = m.UP }))
  scene:wait()
  scene:play(m.Write(ode[1]))
  -- HoldUpGeneralLinear: the parts of the equation
  local rect = m.SurroundingRectangle(m.VGroup(ode[1], ode[2]), { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect))
  scene:wait()
  scene:play(rect:animate():replace(m.SurroundingRectangle(ode[3]), nil, true))
  scene:wait()
  scene:play(m.FadeOut(rect))

  -- Plug in e^{st}
  scene:section('Plug in e^{st}', { source = 1288 })
  local e = 'e^{' .. s_ .. 't}'
  local exp_version = m.Tex('a_n \\left(' .. s_ .. '^n ' .. e .. '\\right) + \\cdots + a_2 \\left(' .. s_ .. '^2 ' .. e ..
    '\\right) + a_1 \\left(' .. s_ .. e .. '\\right) + a_0 ' .. e .. ' = 0')
  exp_version:next_to(ode, m.DOWN, m.MED_LARGE_BUFF)
  local factored = C.row({ e, '\\big(', 'a_n ' .. s_ .. '^n + \\cdots + a_2 ' .. s_ .. '^2 + a_1 ' .. s_ .. ' + a_0', '\\big) = 0' })
  factored:move_to(exp_version)
  scene:play(m.FadeTransform(ode:copy(), exp_version, { run_time = 4 }))
  scene:wait()
  scene:play(m.TransformMatchingTex(exp_version, factored, { path_arc = C.PI / 4 }))
  scene:wait()
  local poly_rect = m.SurroundingRectangle(factored[3], { color = m.YELLOW, stroke_width = 1 })
  scene:play(m.Create(poly_rect), m.FadeOut(factored[1]), m.FadeOut(factored[2]), m.FadeOut(factored[4]))

  -- Fundamental theorem of algebra: linear factors
  scene:section('Factored into roots', { source = 1304 })
  local terms = { '(' .. s_ .. ' - s_1)', '(' .. s_ .. ' - s_2)', '(' .. s_ .. ' - s_3)', '\\cdots', '(' .. s_ .. ' - s_n)' }
  local fully = C.row({ 'a_n', unpack(terms) }, { font_size = 42 })
  fully:next_to(poly_rect, m.DOWN)
  scene:play(m.FadeIn(fully))
  scene:wait()
  local plane = m.ComplexPlane({ x_range = { -3, 3 }, y_range = { -3, 3 }, width = 4.5, height = 4.5,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  plane:next_to(poly_rect, m.DOWN, m.LARGE_BUFF):set_x(0):shift(m.DOWN * 0.4)
  plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  local c_label = m.Tex('\\mathbb{C}', { font_size = 90, color = m.BLUE }):next_to(plane, m.LEFT, nil, m.UP):shift(m.DOWN * 0.5)
  scene:play(m.FadeIn(plane, { lag_ratio = 0.02 }), m.Write(c_label))
  for _ = 1, 4 do
    local dots = m.VGroup()
    for _ = 1, 3 + math.floor(rand() * 5) do
      local re, im = rand() * 6 - 3, rand() * 6 - 3
      if rand() < 0.25 then
        dots:add(m.GlowDot(plane:n2p(re, 0)))
      else
        dots:add(m.GlowDot(plane:n2p(re, im)), m.GlowDot(plane:n2p(re, -im)))
      end
    end
    scene:play(m.LaggedStartMap(m.FadeIn, dots, { lag_ratio = 0.3, run_time = 1 }))
    scene:play(m.FadeOut(dots))
  end

  -- Turn linear terms into roots
  scene:section('One exponential per root', { source = 1322 })
  local roots = { { 0.2, 1 }, { 0.2, -1 }, { -0.5, 3 }, { -0.5, -3 }, { -2, 0 } }
  local root_dots, root_labels = m.VGroup(), m.VGroup()
  for n, r in ipairs(roots) do
    local dot = m.GlowDot(plane:n2p(r[1], r[2]))
    root_dots:add(dot)
    root_labels:add(m.Tex('s_{' .. n .. '}', { font_size = 36, color = m.YELLOW }):next_to(dot:get_center(), m.UR, m.SMALL_BUFF))
  end
  local fades = {}
  for n = 1, 5 do
    fades[#fades + 1] = m.FadeTransform(fully[n + 1], root_dots[n])
    fades[#fades + 1] = m.FadeIn(root_labels[n])
  end
  fades[#fades + 1] = m.FadeOut(fully[1])
  fades[#fades + 1] = { lag_ratio = 0.15, run_time = 4 }
  scene:play(m.LaggedStart(unpack(fades)))
  scene:wait()

  -- The solutions: a graph per root
  local c_tr = {}
  local axes_list, graphs, labels = m.VGroup(), m.VGroup(), m.VGroup()
  for n, r in ipairs(roots) do
    local ymax = r[1] > 0 and 3 or 1
    local axes = m.Axes({ x_range = { 0, 10 }, y_range = { -ymax, ymax }, width = 5, height = 1.25,
      axis_config = { tick_size = 0.03 } })
    axes_list:add(axes)
    c_tr[n] = { m.ValueTracker(1), m.ValueTracker(0) }
  end
  axes_list:arrange(m.DOWN, 0.75):next_to(plane, m.RIGHT, 6)
  for n, r in ipairs(roots) do
    local axes = axes_list[n]
    graphs:add(m.always_redraw(function()
      local a, b = c_tr[n][1]:get_value(), c_tr[n][2]:get_value()
      return axes:plot(function(t) local x = C.cmul(a, b, C.cexp(r[1], r[2], t)) return x end,
        { color = m.TEAL, stroke_width = 2, samples = 200, clip = true })
    end))
    labels:add(m.Tex('e^{' .. y('s_{' .. n .. '}') .. ' t}', { font_size = 60 }):next_to(axes, m.LEFT, nil, m.UP))
  end
  C.frame_to(scene, m.vec(4.67, -0.94, 0), 10.96, { run_time = 2, added_anims = {
    m.FadeIn(axes_list, { lag_ratio = 0.2 }), m.TransformFromCopy(root_labels, labels) } })
  local box = m.Square({ side_length = 0.01, color = m.TEAL, stroke_width = 3 }):move_to(plane:n2p(0, 0))
  for n = 1, 5 do
    scene:play(m.VFadeIn(graphs[n], { run_time = 1.2 }), box:animate({ run_time = 1.2 }):replace(m.SurroundingRectangle(root_labels[n], { buff = 0.1 }), nil, true))
  end
  scene:play(m.FadeOut(box))
  scene:wait()

  -- Add on constants
  scene:section('Knobs and dials', { source = 1347 })
  local consts = m.VGroup()
  for n = 1, 5 do
    consts:add(m.Tex('c_{' .. n .. '}', { font_size = 60, color = m.BLUE_B }):next_to(labels[n], m.LEFT, m.SMALL_BUFF, m.UP))
  end
  local sol_rect = m.SurroundingRectangle(m.VGroup(labels, axes_list, consts), { buff = m.MED_SMALL_BUFF, color = m.WHITE, stroke_width = 1 })
  local sol_words = m.Text('All Solutions', { font_size = 60 }):next_to(sol_rect, m.UP)
  local targets = { 0.5, 0.25, 1.5, -1.5, -1 }
  local changes = {}
  for n = 1, 5 do changes[#changes + 1] = m.ChangeValue(c_tr[n][1], targets[n]) end
  changes[#changes + 1] = { lag_ratio = 0.5, run_time = 4 }
  scene:play(m.Create(sol_rect), m.Write(sol_words))
  scene:play(m.LaggedStartMap(m.Write, consts, { lag_ratio = 0.5, run_time = 4 }), m.LaggedStart(unpack(changes)))
  scene:wait()
  local value_sets = { { { 1, 0 }, { 1, 0 }, { 1, 0 }, { 1, 0 }, { 1, 0 } },
    { { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -0.5, 0 } },
    { { -0.5, 0 }, { 0, 1 }, { 0, 1 }, { 1, 1 }, { -1, 0 } } }
  for _, set in ipairs(value_sets) do
    local list = {}
    for n = 1, 5 do
      list[#list + 1] = m.AnimationGroup(m.ChangeValue(c_tr[n][1], set[n][1]), m.ChangeValue(c_tr[n][2], set[n][2]))
    end
    list[#list + 1] = { lag_ratio = 0.25, run_time = 3 }
    scene:play(m.LaggedStart(unpack(list)))
    scene:wait()
  end
end

function A.spring_in_the_wind(scene)
  scene:section('A forced oscillator', { source = 1366 })
  C.fresh(scene)
  local F0, omega, k, mu = 1.0, 2.5, 3, 0.25
  local force = function(t) return F0 * math.cos(omega * t) end
  local f = m.spring_motion({ k = k, mu = mu, force = force })
  local clock = m.ValueTracker(0)
  local wind = m.always_redraw(function()
    local w = force(clock:get_value())
    if math.abs(w) < 0.02 then w = 0.02 end
    local g = m.VGroup()
    for i = -6, 6, 2 do
      for j = -2, 2, 2 do
        local p = m.vec(i, j - 1.5, 0)
        g:add(m.Arrow(p, p + m.RIGHT * w, { buff = 0, color = m.WHITE, stroke_width = 6, opacity = 0.5, tip_length = 0.2 }))
      end
    end
    return g
  end)
  local spring = m.always_redraw(function()
    return m.SpringMassSystem({ x0 = (f(clock:get_value())), equilibrium_position = m.DOWN * 1.5 })
  end)
  local axes = m.Axes({ x_range = { 0, 40 }, y_range = { -0.5, 0.5, 0.25 }, width = m.FRAME_WIDTH - 1, height = 2 })
  axes:to_edge(m.UP, 0.6)
  axes:add(m.Text('Time', { font_size = 24 }):next_to(axes.x_axis:get_right(), m.DOWN))
  local graph = m.always_redraw(function()
    local T = clock:get_value()
    return C.curve(function(t) return axes:c2p(t, (f(t))) end, 0, T, math.max(2, math.floor(T * 15)),
      { color = m.BLUE, stroke_width = 3 })
  end)
  scene:add(axes, graph, spring)
  scene:play(m.VFadeIn(wind), m.ChangeValue(clock, 1, { run_time = 1, rate_func = m.linear }))
  -- The optics video (Why light can "slow down") is footage: a titled card.
  local card = C.card('Why light can “slow down”', 'the optics video: charges as damped oscillators, driven by light',
    { height = 3 })
  card:to_corner(m.DR)
  scene:play(m.ChangeValue(clock, 6, { run_time = 5, rate_func = m.linear }), m.FadeIn(card))
  scene:play(m.ChangeValue(clock, 33, { run_time = 27, rate_func = m.linear }))
  scene:play(m.FadeOut(card), m.ChangeValue(clock, 40, { run_time = 7, rate_func = m.linear }))
  scene:play(m.VFadeOut(spring), m.VFadeOut(wind))

  -- Show solution components: the free oscillation plus the driven one
  scene:section('Two components', { source = 1414 })
  local copies = m.VGroup(axes:copy(), axes:copy()):arrange(m.DOWN, 0.75):next_to(axes, m.DOWN, 0.75)
  local s_root = { -mu / 2, math.sqrt(4 * k - mu * mu) / 2 }
  local amp = 0.35
  local shm = copies[1]:plot(function(t) return amp * C.cexp(s_root[1], s_root[2], t) end, { color = m.GREEN, stroke_width = 4, samples = 400 })
  local cosg = copies[2]:plot(function(t) return -amp * math.cos(omega * t) end, { color = m.YELLOW, stroke_width = 4, samples = 400 })
  local equals = m.Tex('=', { font_size = 72 }):rotate(C.PI / 2):move_to(m.vec(-5, (axes:get_y() + copies[1]:get_y()) / 2 - 0.25, 0))
  local plus = m.Tex('+', { font_size = 72 }):move_to(m.vec(-5, copies:get_y(), 0))
  scene:play(m.LaggedStart(m.Write(equals), m.FadeIn(copies[1]), m.FadeIn(shm), m.Write(plus), m.FadeIn(copies[2]),
    m.FadeIn(cosg), { lag_ratio = 0.15 }))
  scene:wait(8)
end

function A.forced_solution_form(scene)
  scene:section('Four specific exponentials', { source = 1424 })
  C.fresh(scene)
  local parts = { 'x(t) = ' }
  for n = 1, 4 do
    if n > 1 then parts[#parts + 1] = '+' end
    parts[#parts + 1] = C.c(m.BLUE, 'c_' .. n)
    parts[#parts + 1] = 'e^{' .. y('s_' .. n) .. ' t}'
  end
  local solution = C.row(parts)
  solution:to_edge(m.RIGHT)
  local first_two = m.VGroup(unpack(solution.submobjects, 1, 6))
  local last_two = m.VGroup(unpack(solution.submobjects, 7))
  local saved = first_two:get_center()
  first_two:shift(m.LEFT * 2)
  scene:add(first_two)
  local ex = m.Tex('\\times', { font_size = 72, color = m.RED }):next_to(first_two, m.UP, m.MED_LARGE_BUFF, m.LEFT)
  local nope = m.Text('Nope!', { font_size = 60, color = m.RED }):next_to(ex, m.RIGHT)
  scene:play(m.Write(ex), m.Write(nope))

  -- Freely tune coefficients (not allowed here)
  local c1, c2 = m.ValueTracker(0), m.ValueTracker(0)
  local sliders = m.always_redraw(function()
    local g = m.VGroup()
    for i, tr in ipairs({ c1, c2 }) do
      local part = first_two[i == 1 and 2 or 5]
      local line = m.NumberLine({ x_range = { -3, 3, 1 }, length = 2, tick_size = 0.05 }):rotate(C.PI / 2)
      line:next_to(part, m.DOWN)
      local p = line:n2p(tr:get_value())
      g:add(line, m.Polygon(p, p + m.vec(0.2, 0.08, 0), p + m.vec(0.2, -0.08, 0), { stroke_width = 0, fill_color = m.BLUE, fill_opacity = 1 }),
        m.DecimalNumber(tr:get_value(), { font_size = 24 }):next_to(p + m.RIGHT * 0.2, m.RIGHT, m.SMALL_BUFF))
    end
    return g
  end)
  scene:play(m.VFadeIn(sliders), m.ChangeValue(c1, 1.4, { run_time = 2 }), m.ChangeValue(c2, -2.1, { run_time = 2 }))
  for _ = 1, 6 do
    scene:play(m.LaggedStart(m.ChangeValue(c1, rand() * 6 - 3), m.ChangeValue(c2, rand() * 6 - 3), { lag_ratio = 0.25, run_time = 2 }))
  end
  scene:wait()

  -- Four particular exponentials
  scene:section('Only specific constants', { source = 1450 })
  local check = m.Tex('\\checkmark', { font_size = 72, color = m.GREEN })
  local actually = m.Text('Actually...', { font_size = 60, color = m.GREEN })
  local plane = m.ComplexPlane({ x_range = { -3, 3 }, y_range = { -2, 2 }, width = 4.9, height = 3.25,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  plane:to_corner(m.UL)
  plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  local s_vals = { { 0, 1.5 }, { 0, -1.5 }, { -0.3, 1 }, { -0.3, -1 } }
  local dots, labels = m.VGroup(), m.VGroup()
  for n, sv in ipairs(s_vals) do
    local dot = m.GlowDot(plane:n2p(sv[1], sv[2]))
    dots:add(dot)
    labels:add(m.Tex('s_' .. n, { font_size = 24, color = m.YELLOW }):next_to(dot, n <= 2 and m.RIGHT or m.LEFT, -0.1))
  end
  scene:play(m.VFadeOut(sliders), m.FadeOut(m.VGroup(ex, nope), { shift = m.LEFT }),
    first_two:animate():move_to(saved), m.FadeIn(last_two, { shift = m.LEFT }), { run_time = 2 })
  check:next_to(solution, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  actually:next_to(check, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.FadeIn(m.VGroup(check, actually), { shift = m.LEFT }))
  scene:play(m.FadeIn(plane), m.LaggedStartMap(m.FadeIn, dots), m.LaggedStartMap(m.FadeIn, labels))
  scene:wait()
  local const_rects = m.VGroup()
  for _, i in ipairs({ 2, 5, 8, 11 }) do const_rects:add(m.SurroundingRectangle(solution[i], { buff = 0.075, color = m.BLUE, stroke_width = 2 })) end
  local words = m.TexText('Only specific $c_n$ work', { color = m.BLUE }):next_to(const_rects, m.DOWN, m.LARGE_BUFF)
  scene:play(m.FadeIn(words, { lag_ratio = 0.1 }), m.FadeOut(check), m.FadeOut(actually),
    m.LaggedStartMap(m.Create, const_rects, { lag_ratio = 0.25 }))
  scene:play(m.FadeOut(const_rects, { lag_ratio = 0.1 }))
  local term_rects = m.VGroup()
  for _, i in ipairs({ 3, 6, 9, 12 }) do term_rects:add(m.SurroundingRectangle(solution[i], { buff = 0.1, color = m.TEAL, stroke_width = 2 })) end
  scene:play(m.FadeOut(words), m.Create(term_rects, { lag_ratio = 0.25, run_time = 1.5 }))
  scene:wait()
  scene:play(m.FadeOut(term_rects))
  scene:wait(4)
end

function A.define_s_plane(scene)
  scene:section('The s-plane, a map of exponentials', { source = 1476 })
  C.fresh(scene)
  local s_plane = P.s_plane()
  scene:add(s_plane)
  local title = m.Text('S-plane', { font_size = 72, color = m.YELLOW }):next_to(s_plane, m.UP, -0.9)
  C.backed(title)
  scene:add(title)
  local icons, dots = m.VGroup(), m.VGroup()
  for a = -2, 2 do
    for b = -2, 2 do
      local icon = P.exp_graph_icon(a, b):move_to(s_plane:n2p(0.85 * a, 0.85 * b))
      icons:add(icon)
      dots:add(m.Dot(icon:get_center(), { radius = 0.1, color = m.YELLOW }))
    end
  end
  scene:play(m.LaggedStartMap(m.FadeIn, dots, { lag_ratio = 0.05, run_time = 2 }))
  local transforms = {}
  for i = 1, 25 do transforms[#transforms + 1] = m.FadeTransform(dots[i], icons[i]) end
  transforms[#transforms + 1] = { lag_ratio = 0.05, run_time = 3 }
  scene:play(m.LaggedStart(unpack(transforms)))
  scene:wait(5)
end

function A.atoms_of_calculus(scene)
  scene:section('The atoms of calculus', { source = 1487 })
  C.fresh(scene)
  local expr = m.Tex('e^{' .. y('s_n') .. ' t}', { font_size = 72 }):to_edge(m.RIGHT, m.LARGE_BUFF)
  local rect = m.SurroundingRectangle(expr, { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  scene:add(expr)
  local words = m.TexText('Atoms of', '\\\\', 'Calculus', { font_size = 60 })
  words:set_x(m.FRAME_WIDTH / 5):set_y(3)
  local arrow = m.CurvedArrow(words:get_right(), rect:get_top(), { angle = -C.PI / 2, color = m.YELLOW })
  scene:play(m.LaggedStart(m.Write(words), m.Write(arrow), m.Create(rect)))
  scene:wait(4)
end

function A.breaking_down_functions(scene)
  scene:section('Functions as sums of exponentials', { source = 1493 })
  C.fresh(scene)
  local out_plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 5, height = 5,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  out_plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  out_plane:to_edge(m.DOWN)
  scene:add(out_plane)
  local s_vals = { { -0.2, 2 }, { -0.2, -2 }, { -0.1, 1 }, { -0.1, -1 }, { -0.2, 0 } }
  local c_vals = { { 0, 1 }, { 0, -1 }, { 0.8, 0 }, { 0.8, 0 }, { -0.75, 0 } }
  local parts = { 'x(t) = ' }
  for n = 1, 5 do
    if n > 1 then parts[#parts + 1] = '+' end
    parts[#parts + 1] = C.c(m.BLUE, 'c_' .. n) .. 'e^{' .. y('s_' .. n) .. ' t}'
  end
  local solution = C.row(parts):next_to(out_plane, m.UP)
  scene:add(solution)
  local T = m.ValueTracker(0)
  local colors = m.color_gradient({ m.PINK, m.MAROON_B }, 5)
  local term_parts = { 2, 4, 6, 8, 10 }
  local diagrams = m.always_redraw(function()
    local g = m.VGroup()
    local t = T:get_value()
    for n = 1, 5 do
      local small = m.ComplexPlane({ x_range = { -1, 1 }, y_range = { -1, 1 }, width = 1.25, height = 1.25,
        background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
      small:next_to(solution[term_parts[n]], m.UP)
      local sv, cv = s_vals[n], c_vals[n]
      local function z(u) return C.cmul(cv[1], cv[2], C.cexp(sv[1], sv[2], u)) end
      local zx, zy = z(t)
      local unit = small.x_axis:get_unit_size()
      g:add(small, m.Arrow(small:n2p(0, 0), small:n2p(0, 0) + m.vec(zx * unit, zy * unit, 0), { buff = 0, color = colors[n],
        stroke_width = 3, tip_length = 0.12, max_tip_length_to_length_ratio = 0.35 }),
        C.curve(function(u) local a, b = z(u) return small:n2p(0, 0) + m.vec(a * unit, b * unit, 0) end, math.max(0, t - 2), t, 30,
          { color = colors[n], stroke_width = 3 }))
    end
    -- The sum, tip to tail, in the output plane, and its trail
    local x, yy = 0, 0
    local unit = out_plane.x_axis:get_unit_size()
    for n = 1, 5 do
      local sv, cv = s_vals[n], c_vals[n]
      local dx, dy = C.cmul(cv[1], cv[2], C.cexp(sv[1], sv[2], t))
      local a = out_plane:n2p(0, 0) + m.vec(x * unit, yy * unit, 0)
      x, yy = x + dx, yy + dy
      g:add(m.Arrow(a, out_plane:n2p(0, 0) + m.vec(x * unit, yy * unit, 0), { buff = 0, color = colors[n], stroke_width = 4,
        tip_length = 0.15, max_tip_length_to_length_ratio = 0.35 }))
    end
    local function total(u)
      local sx, sy = 0, 0
      for n = 1, 5 do
        local dx, dy = C.cmul(c_vals[n][1], c_vals[n][2], C.cexp(s_vals[n][1], s_vals[n][2], u))
        sx, sy = sx + dx, sy + dy
      end
      return sx, sy
    end
    g:add(C.curve(function(u)
      local a, b = total(u)
      return out_plane:n2p(0, 0) + m.vec(a * unit, b * unit, 0) + m.DOWN * 0.25 * (t - u)
    end, math.max(0, t - 12), t, 120, { color = m.RED, stroke_width = 3 }))
    return g
  end)
  scene:add(diagrams)
  scene:play(m.ChangeValue(T, 10, { run_time = 10, rate_func = m.linear }))
  scene:play(m.VFadeOut(diagrams))

  -- Collapse to the s-plane: growth, decay, oscillation
  local s_plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 5, height = 5,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  s_plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  s_plane:move_to(out_plane):to_edge(m.LEFT)
  local compact = m.Tex('x(t) = \\sum_{n=1}^{N} ' .. C.c(m.BLUE, 'c_n') .. ' e^{' .. y('s_n') .. ' t}', { display = true })
  compact:next_to(out_plane, m.UP)
  local s_title = m.Text('S-plane', { font_size = 60, color = m.YELLOW }):next_to(s_plane, m.UP)
  scene:play(m.FadeTransform(solution, compact), m.FadeIn(s_plane), m.Write(s_title))
  local arrows = m.VGroup()
  for _, z in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }) do
    arrows:add(m.Arrow(s_plane:n2p(0, 0), s_plane:n2p(z[1], z[2]), { buff = 0, color = m.GREY_A, stroke_width = 5 }))
  end
  local arrow_labels = m.VGroup(m.Text('Growth', { font_size = 36 }):next_to(arrows[1], m.UP, 0),
    m.Text('Decay', { font_size = 36 }):next_to(arrows[2], m.UP, 0),
    m.Text('Oscillation', { font_size = 36 }):rotate(-C.PI / 2):next_to(arrows[4], m.RIGHT, m.SMALL_BUFF))
  scene:play(m.GrowArrow(arrows[1]), m.FadeIn(arrow_labels[1]))
  scene:play(m.GrowArrow(arrows[2]), m.FadeIn(arrow_labels[2]))
  scene:play(m.GrowArrow(arrows[3]), m.GrowArrow(arrows[4]), m.FadeIn(arrow_labels[3]))
  scene:wait()

  -- Infinitely many, over a continuum
  scene:section('A continuum of exponentials', { source = 1506 })
  local dot_line = m.VGroup()
  for i = 0, 24 do dot_line:add(m.GlowDot(s_plane:n2p(-0.5, -2 + 4 * i / 24))) end
  scene:play(m.FadeOut(arrows), m.FadeOut(arrow_labels), m.FadeOut(out_plane),
    compact:animate():set_height(2):next_to(s_plane, m.RIGHT, m.LARGE_BUFF))
  scene:play(m.LaggedStartMap(m.FadeIn, dot_line, { lag_ratio = 0.2, run_time = 3 }))
  local integral = m.Tex('x(t) = \\int_{' .. y('\\gamma') .. '} c(' .. s_ .. ') e^{' .. s_ .. 't} d' .. s_, { display = true })
  integral:replace(compact, 2):shift(m.RIGHT * 0.5)
  local line = m.Line(dot_line[1]:get_center(), dot_line[25]:get_center(), { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.FadeTransform(compact, integral), m.LaggedStartMap(m.FadeOut, dot_line, { lag_ratio = 0.5 }),
    m.Create(line, { run_time = 2 }))
end

function A.laplace_tool(scene)
  scene:section('How do you find the parts?', { source = 1519 })
  C.fresh(scene)
  local colors = C.COEF
  local eq = m.Tex('m ' .. C.c(colors[3], "x''(t)") .. ' + \\mu ' .. C.c(colors[2], "x'(t)") .. ' + k ' ..
    C.c(colors[1], 'x(t)') .. ' = F_0 \\cos(\\omega_l t)')
  eq:to_edge(m.UP, 1)
  local sol = m.Tex('x(t) = ', '\\,?\\, e^{' .. y('?') .. ' t} + \\,?\\, e^{' .. y('?') .. ' t} + \\,?\\, e^{' .. y('?') ..
    ' t} + \\,?\\, e^{' .. y('?') .. ' t}')
  sol:next_to(eq, m.DOWN, m.LARGE_BUFF)
  scene:play(m.FadeIn(eq))
  scene:play(m.FadeIn(sol, { shift = m.DOWN }))
  local questions = m.VGroup(m.TexText('Why four exponentials?'), m.TexText('Which values of $' .. s_ .. '$?'),
    m.TexText('Which coefficients?'))
  questions:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT }):next_to(sol, m.DOWN, m.LARGE_BUFF)
  for i = 1, 3 do
    scene:play(m.FadeIn(questions[i], { shift = m.UP * 0.25 }))
    scene:wait(3)
  end
  scene:wait(6)
  local name = m.Text('Laplace Transform', { font_size = 72, color = m.BLUE })
  name:to_edge(m.DOWN, 0.8)
  scene:play(m.Write(name))
  scene:wait(2)
end

function A.breaking_down_cosine(scene)
  scene:section('Fourier series ring a bell', { source = 1552 })
  C.fresh(scene)
  local omega = 1
  local T = m.ValueTracker(0)
  local left = m.VGroup()
  for _ = 1, 2 do
    left:add(m.ComplexPlane({ x_range = { -1, 1 }, y_range = { -1, 1 }, width = 2.75, height = 2.75,
      background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } }))
  end
  left:arrange(m.DOWN, 1.0):to_corner(m.DL)
  local labels = m.VGroup(m.Tex('e^{' .. y('+i') .. 't}'), m.Tex('e^{' .. y('-i') .. 't}'))
  for i = 1, 2 do labels[i]:next_to(left[i], m.UP, m.SMALL_BUFF) end
  local right = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 5.5, height = 5.5,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  right:add_coordinate_labels(nil, nil, { font_size = 16 })
  right:next_to(left, m.RIGHT, 2.0)
  local coef = m.ValueTracker(0.5)
  local stuff = m.always_redraw(function()
    local t = T:get_value()
    local k = coef:get_value()
    local v1 = R.rot_arrow(right, nil, k, 0, 1, omega, t, m.TEAL)
    local v2 = R.rot_arrow(right, v1:get_end(), k, 0, -1, omega, t, m.RED)
    return m.VGroup(R.rot_arrow(left[1], nil, 1, 0, 1, omega, t, m.TEAL), R.rot_arrow(left[2], nil, 1, 0, -1, omega, t, m.RED),
      R.tail(left[1], nil, 1, 0, 1, omega, t, m.TEAL), R.tail(left[2], nil, 1, 0, -1, omega, t, m.RED),
      v1, v2, m.GlowDot(v2:get_end(), { color = m.YELLOW }))
  end)
  local cosine = m.Tex('\\cos(t) = \\tfrac{1}{2} e^{' .. y('+i') .. 't} + \\tfrac{1}{2} e^{' .. y('-i') .. 't}')
  cosine:next_to(right, m.UP)
  scene:add(left, labels, right, stuff, cosine)
  C.tick(scene, T, 12)
  C.tick(scene, T, 1, { m.ChangeValue(coef, 1) })
  C.tick(scene, T, 11)
  C.tick(scene, T, 1, { m.ChangeValue(coef, 0.5) })
  C.tick(scene, T, 3)
end

function A.preview(scene)
  scene:section('Dumb trick and Laplace transform', { source = 1580 })
  C.fresh(scene)
  local titles = m.VGroup(m.Text('Dumb trick', { font_size = 60 }), m.Text('Laplace Transform', { font_size = 60 }))
  local unders = m.VGroup()
  for i, title in ipairs(titles.submobjects) do
    title:set_x((i == 1 and -1 or 1) * m.FRAME_WIDTH / 4):to_edge(m.UP, m.MED_SMALL_BUFF)
    unders:add(m.Line(title:get_corner(m.DL), title:get_corner(m.DR), { stroke_width = 2 }):shift(m.DOWN * 0.1))
  end
  local v_line = m.Line(m.UP * 4, m.DOWN * 4)
  scene:play(m.LaggedStartMap(m.FadeIn, titles, { lag_ratio = 0.5 }), m.LaggedStartMap(m.Create, unders, { lag_ratio = 0.5 }),
    m.Create(v_line, { run_time = 2 }), { run_time = 2 })
  scene:wait(12)

  -- DifferentialEquationToAlgebra
  scene:section('Derivatives become multiplication', { source = 1594 })
  C.fresh(scene)
  local arrow = m.Arrow(m.LEFT * 0.75, m.RIGHT * 0.75, { buff = 0, stroke_width = 5 })
  local words = m.VGroup(m.Text('ODE'):next_to(arrow, m.LEFT), m.Text('Algebra'):next_to(arrow, m.RIGHT))
  local symbols = m.VGroup(m.Tex('d / dt'):next_to(arrow, m.LEFT), m.Tex('\\times ' .. s_):next_to(arrow, m.RIGHT))
  local deriv = m.Tex('\\frac{d}{dt} e^{' .. s_ .. 't} = ' .. s_ .. ' e^{' .. s_ .. ' t}', { font_size = 36, display = true })
  deriv:next_to(arrow, m.UP, 0.25)
  scene:play(m.LaggedStart(m.FadeIn(words[1], { lag_ratio = 0.1 }), m.GrowArrow(arrow), m.FadeIn(words[2], { shift = m.RIGHT * 0.25 })))
  scene:wait(4)
  scene:play(m.FadeOut(words[1], { shift = m.UP * 0.5 }), m.FadeIn(symbols[1], { shift = m.UP * 0.5 }), m.FadeIn(deriv))
  scene:play(m.FadeOut(words[2], { shift = m.UP * 0.5 }), m.FadeIn(symbols[2], { shift = m.UP * 0.5 }))
  scene:wait(8)

  -- LaplaceTransformAlgebra
  scene:section('A new language', { source = 1612 })
  C.fresh(scene)
  local colors = C.COEF
  local equation = m.Tex('m ' .. C.c(colors[3], "x''(t)") .. ' + \\mu ' .. C.c(colors[2], "x'(t)") .. ' + k ' ..
    C.c(colors[1], 'x(t)') .. ' = F_0 \\cos(\\omega_l t)')
  equation:to_edge(m.UP, 1.5)
  local down = m.Arrow(m.UP * 0.6, m.DOWN * 0.6, { buff = 0, stroke_width = 6 }):next_to(equation, m.DOWN)
  local L = m.Tex('\\mathcal{L}', { font_size = 72 }):next_to(down, m.RIGHT, m.SMALL_BUFF)
  scene:add(equation)
  scene:wait()
  scene:play(m.GrowArrow(down), m.FadeIn(L, { shift = m.DOWN * 0.5 }))
  local X = 'X(' .. s_ .. ')'
  local transformed = m.Tex('m ' .. s_ .. '^2 ' .. X .. ' + \\mu ' .. s_ .. ' ' .. X .. ' + k ' .. X ..
    ' = \\frac{F_0 ' .. s_ .. '}{' .. s_ .. '^2 + \\omega_l^2}', { display = true })
  transformed:next_to(down, m.DOWN)
  scene:play(m.TransformFromCopy(equation, transformed, { run_time = 2 }))
  scene:wait()
  local factored = m.Tex(X .. ' \\left(m ' .. s_ .. '^2 + \\mu ' .. s_ .. ' + k\\right) = \\frac{F_0 ' .. s_ .. '}{' .. s_ ..
    '^2 + \\omega_l^2}', { display = true })
  factored:move_to(transformed)
  scene:play(m.TransformMatchingTex(transformed, factored, { path_arc = 30 * C.DEG, run_time = 2 }))
  scene:wait()
  local rearranged = m.Tex(X .. ' = \\frac{F_0 ' .. s_ .. '}{' .. s_ .. '^2 + \\omega_l^2} \\frac{1}{m ' .. s_ .. '^2 + \\mu ' ..
    s_ .. ' + k}', { display = true })
  rearranged:next_to(factored, m.DOWN, m.LARGE_BUFF)
  scene:play(m.TransformFromCopy(factored, rearranged))
  scene:wait(12)
end

return A
