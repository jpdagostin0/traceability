-- GuessSine, GuessCosine, ShowFamilyOfRealSolutions, LetsGeneralize and
-- DampedSpringSolutionsOnSPlane: cosine and sine solve the undamped spring
-- when omega = sqrt(k/m), and their combinations are every real solution;
-- but exponentials generalize: with damping the two roots of
-- m s^2 + mu s + k = 0 leave the imaginary axis, and the motion decays.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py and prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local Gn = {}
local omega_tex = C.c(m.PINK, '\\omega')
local red, teal = function(t) return C.c(m.RED, t) end, function(t) return C.c(m.TEAL, t) end

local function guess(scene, func_name)
  local func_tex = func_name .. '(' .. omega_tex .. ' t)'
  local equation = m.Tex('m ' .. red("x''(t)") .. ' + k ' .. teal('x(t)') .. ' = 0'):to_edge(m.LEFT, 0.3)
  local arrow = m.Arrow(m.ORIGIN, m.RIGHT * 2.6, { buff = 0, stroke_width = 6 }):next_to(equation, m.RIGHT)
  local words = m.TexText('Try $' .. teal('x(t)') .. ' = ' .. func_tex .. '$', { font_size = 36 }):next_to(arrow, m.UP, m.SMALL_BUFF)
  local sub = m.Tex('-m ' .. omega_tex .. '^2 ' .. func_tex .. ' + k ' .. func_tex .. ' = 0'):next_to(arrow, m.RIGHT)
  local simple = m.Tex('\\left(-m ' .. omega_tex .. '^2 + k\\right) ' .. func_tex .. ' = 0'):next_to(arrow, m.RIGHT)
  local result = m.TexText('$' .. C.c(m.GREEN, '\\checkmark') .. '$ Valid if $' .. omega_tex .. ' = \\sqrt{k / m}$', { font_size = 36 })
  result:next_to(simple, m.DOWN)
  local g = m.VGroup(equation, arrow, words, sub, simple, result)
  return g
end

function Gn.guess_sine(scene)
  scene:section('Guess a sine or cosine', { source = 1112 })
  C.fresh(scene)
  local rows = {}
  for i, name in ipairs({ '\\sin', '\\cos' }) do
    local g = guess(scene, name)
    g:shift(m.UP * (i == 1 and 1.5 or -1.5))
    rows[i] = g
  end
  for _, g in ipairs(rows) do
    scene:add(g[1], g[2], g[3])
    scene:play(m.TransformFromCopy(g[1], g[4], { path_arc = 30 * C.DEG, run_time = 2 }))
    scene:wait()
    scene:play(m.ReplacementTransform(g[4], g[5]))
    scene:wait()
    scene:play(m.FadeIn(g[6], { shift = m.UP * 0.5 }))
    scene:wait(3)
  end
end

function Gn.family_of_real_solutions(scene)
  scene:section('The family of real solutions', { source = 1136 })
  C.fresh(scene)
  local omega = C.PI
  local function small(f, name, color)
    local axes = m.Axes({ x_range = { 0, 6 }, y_range = { -2, 2 }, width = 6, height = 2 })
    local graph = axes:plot(function(t) return f(omega * t) end, { color = color, stroke_width = 3, samples = 200 })
    local label = m.Tex(name, { font_size = 36 }):move_to(axes, m.UP)
    return m.VGroup(axes, graph, label)
  end
  local smalls = m.VGroup(small(math.cos, '\\cos(' .. omega_tex .. ' t)', m.BLUE), small(math.sin, '\\sin(' .. omega_tex .. ' t)', m.RED))
  smalls:arrange(m.RIGHT, m.LARGE_BUFF):to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:add(smalls)
  local c1, c2 = m.ValueTracker(1), m.ValueTracker(1)
  local axes = m.Axes({ x_range = { 0, 10 }, y_range = { -3, 3 }, width = 10, height = 4 }):to_edge(m.DOWN)
  local function f(t) return c1:get_value() * math.cos(omega * t) + c2:get_value() * math.sin(omega * t) end
  local graph = m.always_redraw(function() return axes:plot(f, { color = m.TEAL, stroke_width = 5, samples = 300 }) end)
  local label = m.always_redraw(function()
    local y = function(v) return C.c(m.YELLOW, string.format('%+.2f', v)) end
    return m.Tex(y(c1:get_value()) .. ' \\cos(' .. omega_tex .. ' t) ' .. y(c2:get_value()) .. ' \\sin(' .. omega_tex .. ' t)')
      :next_to(axes.y_axis:get_top(), m.UR)
  end)
  scene:add(axes, graph, label)
  for _, v in ipairs({ { -0.5, 2 }, { 1.5, 0 }, { 0.25, -2 } }) do
    scene:play(m.LaggedStart(m.ChangeValue(c1, v[1]), m.ChangeValue(c2, v[2]), { lag_ratio = 0.5 }))
    scene:wait()
  end
  -- Tweak with a spring following the graph
  for _, v in ipairs({ { 1.6, 1.8 }, { -2.7, 0.18 } }) do
    scene:play(m.LaggedStart(m.ChangeValue(c1, v[1]), m.ChangeValue(c2, v[2]), { lag_ratio = 0.5 }))
    local a, b = v[1], v[2]
    local g = function(t) return a * math.cos(omega * t) + b * math.sin(omega * t) end
    local clock = m.ValueTracker(0)
    local follower = m.always_redraw(function()
      local T = clock:get_value()
      local trace = C.curve(function(t) return axes:c2p(t, g(t)) end, 0, T, math.max(2, math.floor(T * 30)),
        { color = m.TEAL, stroke_width = 5 })
      local unit = axes.y_axis:get_unit_size()
      local sys = m.SpringMassSystem({ equilibrium_length = 4, equilibrium_position = axes:get_right() + m.RIGHT + m.UP * (axes:c2p(0, 0)[2] - axes:get_center()[2]),
        direction = m.UP, mass_width = 0.75, spring_radius = 0.2, x0 = unit * g(T) })
      local h = m.Line(sys.mass:get_left(), axes:c2p(T, g(T)), { color = m.WHITE, stroke_width = 1 })
      return m.VGroup(trace, sys, h)
    end)
    scene:play(graph:animate():set_opacity(0.2), m.VFadeIn(follower, { run_time = 1 }),
      m.ChangeValue(clock, 10, { run_time = 10, rate_func = m.linear }))
    scene:play(m.VFadeOut(follower), graph:animate():set_opacity(1))
  end
end

function Gn.lets_generalize(scene)
  scene:section("Let's generalize", { source = 1166 })
  C.fresh(scene)
  local morty = m.Mortimer():to_corner(m.DR)
  scene:add(morty)
  scene:play(m.PiCreatureSays(morty, "Let's\\\\ generalize!", { target_mode = 'hooray' }))
  scene:play(m.Blink(morty))
end

function Gn.damped_spring_s_plane(scene)
  scene:section('Roots on the s-plane', { source = 1172 })
  C.fresh(scene)
  local plane = m.ComplexPlane({ x_range = { -3, 2 }, y_range = { -2, 2 }, width = 6.25, height = 5,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  plane:add_coordinate_labels(nil, nil, { font_size = 24 })
  plane:move_to(m.DOWN):to_edge(m.RIGHT, 1.0)
  scene:add(plane)
  local colors = { m.interpolate_color(m.RED, m.TEAL, 0), m.interpolate_color(m.RED, m.TEAL, 0.5), m.TEAL }
  local names = { 'm', '\\mu', 'k' }
  local trackers = { m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(3) }
  local function build(i, value)
    local line = m.NumberLine({ x_range = { 0, 5, 1 }, length = 1.5, tick_size = 0.05 })
    line:rotate(C.PI / 2)
    local p = line:n2p(value)
    local tip = m.Polygon(p, p + m.vec(0.2, 0.05, 0), p + m.vec(0.2, -0.05, 0),
      { stroke_width = 0, fill_color = colors[i], fill_opacity = 1 })
    local label = m.Tex(C.c(colors[i], names[i]) .. string.format(' = %.2f', value), { font_size = 36 })
    label:next_to(tip, m.RIGHT, m.SMALL_BUFF)
    return m.VGroup(line, tip, label)
  end
  -- manim: the three sliders (labels at 0.00) arranged with MED_LARGE_BUFF
  -- and set above the plane's left edge; each line keeps its place.
  local layout = m.VGroup(build(1, 0), build(2, 0), build(3, 0))
  layout:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  layout:next_to(plane, m.UP, nil, m.LEFT)
  local line_centers = {}
  for i = 1, 3 do line_centers[i] = layout[i][1]:get_center() end
  local function slider(i)
    return m.always_redraw(function()
      local g = build(i, trackers[i]:get_value())
      g:shift(line_centers[i] - g[1]:get_center())
      return g
    end)
  end
  local sliders = { slider(1), slider(2), slider(3) }
  local function roots()
    local a, b, c = trackers[1]:get_value(), trackers[2]:get_value(), trackers[3]:get_value()
    local mid, p = -b / 2 / a, c / a
    local disc = mid * mid - p
    if disc >= 0 then return { mid + math.sqrt(disc), 0 }, { mid - math.sqrt(disc), 0 } end
    return { mid, math.sqrt(-disc) }, { mid, -math.sqrt(-disc) }
  end
  local dots = m.always_redraw(function()
    local r1, r2 = roots()
    return m.VGroup(m.GlowDot(plane:n2p(r1[1], r1[2])), m.GlowDot(plane:n2p(r2[1], r2[2])))
  end)
  local equation = m.Tex(C.c(m.YELLOW, 's') .. ' = {-\\mu \\pm \\sqrt{\\mu^2 - 4mk} \\over 2m}', { display = true, font_size = 36 })
  equation:to_corner(m.UL, 0.4):shift(m.DOWN * 2)
  local s_point = equation:get_right() + m.RIGHT * 0.1
  local lines = m.always_redraw(function()
    local r1, r2 = roots()
    return m.VGroup(m.Line(s_point, plane:n2p(r1[1], r1[2]), { color = m.YELLOW, stroke_width = 2, stroke_opacity = 0.35 }),
      m.Line(s_point, plane:n2p(r2[1], r2[2]), { color = m.YELLOW, stroke_width = 2, stroke_opacity = 0.35 }))
  end)
  scene:add(equation, sliders[1], sliders[3], dots)
  scene:play(m.VFadeIn(lines))
  scene:play(m.ChangeValue(trackers[3], 1, { run_time = 2 }))
  scene:play(m.ChangeValue(trackers[1], 4, { run_time = 2 }))
  scene:wait()
  scene:play(m.ChangeValue(trackers[3], 3, { run_time = 2 }))
  scene:play(m.ChangeValue(trackers[1], 1, { run_time = 2 }))
  scene:wait()

  -- Play with mu
  scene:section('Adding damping', { source = 1190 })
  scene:play(m.VFadeOut(lines), m.VFadeIn(sliders[2]))
  scene:wait()
  scene:play(m.ChangeValue(trackers[2], 3, { run_time = 5 }))
  scene:wait()
  scene:play(m.ChangeValue(trackers[2], 0.5, { run_time = 3 }))

  -- Zoom out and show graph
  scene:section('Decay and oscillation', { source = 1216 })
  local axes = m.Axes({ x_range = { 0, 10, 1 }, y_range = { -1, 1, 1 }, width = 10, height = 3.5 })
  axes:next_to(plane, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local function func(t)
    local r1, r2 = roots()
    local x1 = C.cexp(r1[1], r1[2], t)
    local x2 = C.cexp(r2[1], r2[2], t)
    return 0.5 * (x1 + x2)
  end
  local graph = m.always_redraw(function() return axes:plot(func, { color = m.TEAL, stroke_width = 3, samples = 300 }) end)
  local graph_label = m.Tex('\\text{Re}[e^{' .. C.c(m.YELLOW, 's') .. 't}]', { font_size = 72 })
  graph_label:next_to(axes:get_corner(m.UL), m.DL)
  -- manim: frame.set_height(12, about_point=4 UP + 2 LEFT) -> centre (1, -2).
  C.frame_to(scene, m.vec(1, -2, 0), 12, { run_time = 3, added_anims = { m.FadeIn(axes), m.VFadeIn(graph), m.Write(graph_label) } })
  scene:wait()
  local envelope = m.always_redraw(function()
    local r1 = roots()
    return axes:plot(function(t) return math.exp(r1[1] * t) end, { color = m.WHITE, stroke_width = 1, samples = 100 })
  end)
  scene:play(m.VFadeIn(envelope))
  scene:wait()
  scene:play(m.ChangeValue(trackers[3], 1, { run_time = 2 }))
  scene:play(m.ChangeValue(trackers[3], 4, { run_time = 2 }))
  scene:play(m.VFadeOut(envelope))
  scene:wait()
  scene:play(m.ChangeValue(trackers[2], 2, { run_time = 3 }))
  scene:play(m.ChangeValue(trackers[3], 2, { run_time = 2 }))
  scene:wait()
  scene:play(m.ChangeValue(trackers[2], 3.5, { run_time = 3 }))
  scene:play(m.ChangeValue(trackers[3], 5, { run_time = 2 }))
  scene:wait()
  scene:play(m.ChangeValue(trackers[2], 0.5, { run_time = 3 }), m.ChangeValue(trackers[1], 3, { run_time = 3 }))
  scene:wait()

  -- Overdamped: smooth all the way to the end
  scene:section('Overdamped', { source = 1243 })
  scene:play(m.ChangeValue(trackers[2], 4.2, { run_time = 12 }))
  scene:wait(4)
end

return Gn
