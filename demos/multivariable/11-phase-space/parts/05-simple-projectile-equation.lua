-- SimpleProjectileEquation and SimpleProjectileEquationVGraphFreedom
-- (staging.py): height, velocity and acceleration of a ball thrown
-- up, graphed against time, then y'' = -g integrated twice back to
-- y(t) = -(1/2) g t^2 + v0 t + y0.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.projectile'

local G, Y0, TOTAL = 9.8, 0, 5
local V0 = 0.5 * G * TOTAL

local function ytex(parts, colors)
  local out = {}
  for i, t in ipairs(parts) do out[i] = colors[t] and C.col(colors[t], t) or t end
  return out
end

return function(scene)
  scene:section('The height of a thrown ball', { source = 167 })
  C.reset(scene)

  -- add_axes: t from 0 to 6 (1.5 per unit), y from -30 to 35 (0.1 per unit).
  local axes = m.Axes({ x_range = { 0, 6, 1 }, y_range = { -30, 35, 10 }, x_length = 9, y_length = 6.5,
    axis_config = { stroke_width = 2, tip_width = 0.15 } })
  axes:shift(2 * m.LEFT - axes:c2p(0, 0))
  local coords = m.VGroup()
  for x = 1, 6 do coords:add(m.Tex(tostring(x), { font_size = 24 }):next_to(axes:c2p(x, 0), m.DOWN, m.SMALL_BUFF)) end
  for y = -30, 30, 10 do
    if y ~= 0 then coords:add(m.Tex(tostring(y), { font_size = 24 }):next_to(axes:c2p(0, y), m.LEFT, m.SMALL_BUFF)) end
  end
  local t_label = m.Tex('t'):next_to(axes.x_axis:get_right(), m.UL)
  axes:add(coords, t_label)
  scene:add(axes)

  -- setup_trajectory
  local tracker = m.ValueTracker(0)
  local offset = 3 * m.LEFT
  local function y_func(t) return -0.5 * G * t * t + V0 * t + Y0 end
  local function v_func(t) return -G * t + V0 end
  local unit = axes:c2p(0, 1)[2] - axes:c2p(0, 0)[2]
  local function ball_point(t) return axes:c2p(0, y_func(t)) + offset end
  local function partial(f, color, width, t1)
    local pts = {}
    local n = math.max(2, math.floor(t1 * 24))
    for i = 0, n do local t = t1 * i / n pts[#pts + 1] = axes:c2p(t, f(t)) end
    return m.VMobject(pts, { color = color, stroke_width = width })
  end
  local function now_t() return tracker:get_value() end
  local ball_template = P.get_ball()
  local ball = m.always_redraw(function() return ball_template:copy():move_to(ball_point(now_t())) end)
  local graph = m.always_redraw(function()
    local t = now_t()
    if t < 0.02 then return m.VGroup() end
    return partial(y_func, m.BLUE, 2, t)
  end)
  local traj = m.always_redraw(function()
    local t = now_t()
    local top = math.max(y_func(t), y_func(math.min(t, TOTAL / 2)))
    return m.Line(axes:c2p(0, 0) + offset, axes:c2p(0, top) + offset, { stroke_width = 0.5 })
  end)
  local h_line = m.always_redraw(function()
    local t = now_t()
    return m.DashedLine(ball_point(t), axes:c2p(t, y_func(t)), { stroke_width = 1 })
  end)
  local y_label = m.always_redraw(function()
    local t = math.max(now_t(), 0.02)
    return m.Tex(C.col(m.BLUE, 'y') .. '(t)'):next_to(axes:c2p(t, y_func(t)), m.UR, m.SMALL_BUFF)
  end)
  local function v_vect(at)
    local t = now_t()
    local base = at(t)
    return m.Arrow(base, base + m.UP * unit * v_func(t), { buff = 0, color = m.RED })
  end
  local v_arrow = m.always_redraw(function() return v_vect(ball_point) end)
  local v_label_tex = { m.Tex('{d' .. C.col(m.BLUE, 'y') .. ' \\over dt}(t)', { display = true }):scale(0.8),
    m.Tex(C.col(m.RED, '\\dot y') .. '(t)') }
  local v_state = { switch = math.huge }
  local v_brace = m.always_redraw(function()
    local t = now_t()
    local base = ball_point(t)
    local tip = base + m.UP * unit * v_func(t)
    if math.abs(v_func(t)) < 0.3 then return m.VGroup() end
    local b = m.Brace(m.Line(base, tip), m.LEFT)
    local lab = v_label_tex[C.now(scene) >= v_state.switch and 2 or 1]:copy():next_to(b, m.LEFT, m.SMALL_BUFF)
    return m.VGroup(b, lab)
  end)
  local graphed_v = m.always_redraw(function() return v_vect(function(t) return axes:c2p(t, 0) end) end)
  local v_graph = m.always_redraw(function()
    local t = now_t()
    if t < 0.02 then return m.VGroup() end
    return partial(v_func, m.RED, 2, t)
  end)
  local a_len = unit * G
  local a_labels = { m.Tex('{d^2' .. C.col(m.BLUE, 'y') .. ' \\over dt^2}(t)', { display = true }):scale(0.8),
    m.Tex(C.col(m.YELLOW, '\\ddot y') .. '(t)') }
  local a_state = { switch = math.huge }
  local a_vect = m.always_redraw(function()
    local base = ball_point(now_t())
    local arrow = m.Arrow(base, base + m.DOWN * a_len, { buff = 0, color = m.WHITE })
    local b = m.Brace(arrow, m.RIGHT):next_to(arrow, m.RIGHT, m.SMALL_BUFF)
    return m.VGroup(arrow, b, a_labels[C.now(scene) >= a_state.switch and 2 or 1]:copy():next_to(b, m.RIGHT, m.SMALL_BUFF))
  end)
  local a_graph = m.Line(axes:c2p(0, -G), axes:c2p(TOTAL, -G), { color = m.YELLOW, stroke_width = 2 })
  local graphed_a = m.always_redraw(function()
    local base = axes:c2p(now_t(), 0)
    return m.Arrow(base, base + m.DOWN * a_len, { buff = 0, color = m.WHITE })
  end)

  local function play_trajectory(...)
    tracker:set_value(0)
    scene:play(m.ChangeValue(tracker, TOTAL, { rate_func = m.linear, run_time = TOTAL }), ...)
    scene:wait()
  end

  -- show_trajectory
  scene:add(h_line, traj, ball, graph, y_label)
  play_trajectory()
  scene:add(v_arrow, v_brace, graphed_v, v_graph)
  play_trajectory()
  scene:add(a_vect, a_graph, graphed_a)
  play_trajectory()
  scene:section('Dot notation', { source = 190 })
  v_state.switch = scene.time
  scene:wait(1)
  a_state.switch = scene.time
  scene:wait(1)

  -- show_equation
  scene:section('y double dot is -g', { source = 195 })
  local equation = m.Tex(C.col(m.YELLOW, '\\ddot y') .. '(t)', '=', C.col(m.YELLOW, '-g'))
  equation:move_to(axes):to_edge(m.UP)
  scene:play(m.Write(equation), m.FadeOut(graph), m.FadeOut(y_label), m.FadeOut(h_line), m.FadeOut(v_graph),
    m.FadeOut(graphed_v), m.FadeOut(graphed_a))

  -- solve_for_velocity
  scene:section('Integrating for velocity', { source = 202 })
  local function deriv(term)
    return m.Tex('{d \\over dt}\\big(', term, '\\big)', '=', C.col(m.YELLOW, '-g'))
  end
  local tex_question = deriv(C.col(m.RED, '????'))
  local answer1 = deriv(C.col(m.YELLOW, '-g') .. 't')
  local answer2 = deriv(C.col(m.YELLOW, '-g') .. 't + ' .. C.col(m.RED, 'v_0'))
  for _, d in ipairs({ tex_question, answer1, answer2 }) do d:next_to(equation, m.DOWN, m.MED_LARGE_BUFF) end
  local question = m.TexText('What function has slope ' .. '$' .. C.col(m.YELLOW, '-g') .. '$?')
  question:next_to(tex_question, m.DOWN):add_background_rectangle()
  local v_full = partial(v_func, m.RED, 2, TOTAL)
  local v_start = v_full:get_start()
  local shift = v_start - axes:c2p(0, 0)
  local v_graph2 = v_full:copy():shift(-shift)
  scene:play(m.FadeIn(tex_question, { shift = m.DOWN }), m.FadeIn(question, { shift = m.UP }))
  scene:wait()
  scene:play(m.ReplacementTransform(tex_question, answer1), m.Create(v_graph2))
  scene:wait()
  -- SimpleProjectileEquationVGraphFreedom: the constant is free.
  scene:play(v_graph2:animate({ run_time = 2 }):shift(m.DOWN * 2))
  scene:play(v_graph2:animate({ run_time = 2 }):shift(m.UP * 2))
  scene:play(m.ReplacementTransform(answer1, answer2), v_graph2:animate():shift(shift))
  local v0_dot = m.Dot(v_start, { color = m.PINK })
  local v0_label = m.Tex('v_0'):set_color(m.RED):next_to(v0_dot, m.UR, 0)
  scene:play(m.FadeIn(v0_dot), m.FadeInFromDown(v0_label))
  scene:wait()
  local y_dot_equation = m.Tex(C.col(m.RED, '\\dot y') .. '(t)', '=', C.col(m.YELLOW, '-g') .. 't',
    '+', C.col(m.RED, 'v_0'))
  y_dot_equation:to_corner(m.UR)
  scene:play(m.TransformFromCopy(answer2, y_dot_equation), equation:animate():shift(m.LEFT))
  scene:play(m.FadeOut(question), m.FadeOut(answer2))

  -- solve_for_position
  scene:section('Integrating for position', { source = 228 })
  local function deriv2(term)
    return m.Tex('{d \\over dt}\\big(', term, '\\big)', '=', C.col(m.YELLOW, '-g') .. 't + ' .. C.col(m.RED, 'v_0'))
  end
  local q2 = deriv2(C.col(m.BLUE, '????'))
  local a21 = deriv2('-\\tfrac{1}{2}' .. C.col(m.YELLOW, 'g') .. 't^2 + ' .. C.col(m.RED, 'v_0') .. 't'):scale(0.8)
  local a22 = deriv2('-\\tfrac{1}{2}' .. C.col(m.YELLOW, 'g') .. 't^2 + ' .. C.col(m.RED, 'v_0') .. 't + ' ..
    C.col(m.BLUE, 'y_0')):scale(0.8)
  local above = m.VGroup(equation, y_dot_equation)
  for _, d in ipairs({ q2, a21, a22 }) do
    d:next_to(above, m.DOWN, m.MED_LARGE_BUFF + m.SMALL_BUFF):shift_onto_screen()
    d:add_background_rectangle()
  end
  local y_full = partial(y_func, m.BLUE, 2, TOTAL)
  scene:play(m.FadeIn(q2, { shift = m.DOWN }))
  scene:wait()
  scene:play(m.ReplacementTransform(q2, a21), m.Create(y_full))
  scene:wait()
  scene:play(m.ReplacementTransform(a21, a22))
  scene:play(y_full:animate({ rate_func = m.there_and_back, run_time = 2 }):shift(2 * m.DOWN))
  scene:wait()
  local y_equation = m.Tex(C.col(m.BLUE, 'y') .. '(t)', '=', '-\\tfrac{1}{2}' .. C.col(m.YELLOW, 'g') .. 't^2',
    '+', C.col(m.RED, 'v_0') .. 't', '+', 'y_0')
  y_equation:next_to(above, m.DOWN, m.MED_LARGE_BUFF)
  y_equation:add_background_rectangle()
  scene:play(m.ReplacementTransform(a22, y_equation))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(y_equation)))
  scene:remove(y_full)
  scene:add(graph)
  play_trajectory()
end
