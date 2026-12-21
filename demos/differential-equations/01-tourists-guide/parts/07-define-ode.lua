-- SecondOrderEquationExample (staging.py), as the video plays it: a damped
-- oscillation x(t) on plain axes, "Second Order Differential Equation"
-- x'' = -mu x' - omega x, height, slope and curvature of x(t), higher
-- order examples, then the curvature group sliding along the graph.
-- Before it the video shows the teacher and students with three
-- differential equations (a TeacherStudentsScene cut from the video's
-- staging), rebuilt here.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local X, DX, DDX = C.col(m.BLUE, 'x'), C.col(m.RED, '\\dot x'), C.col(m.YELLOW, '\\ddot x')

return function(scene)
  scene:section('A differential equation', { source = 298 })
  C.reset(scene)

  -- The teacher with three examples of differential equations.
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local examples = m.VGroup(
    m.Tex(C.col(m.RED, '\\dot x') .. '(t) = k ' .. X .. '(t)'),
    C.get_ode(),
    m.Tex('{\\partial ' .. C.col(m.RED, 'T') .. ' \\over \\partial t} = {\\partial^2 ' .. C.col(m.RED, 'T')
      .. ' \\over \\partial x^2} + {\\partial^2 ' .. C.col(m.RED, 'T') .. ' \\over \\partial y^2} + {\\partial^2 '
      .. C.col(m.RED, 'T') .. ' \\over \\partial z^2}'))
  examples:arrange(m.DOWN, m.MED_LARGE_BUFF)
  examples:to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:play(staging:get_teacher():animate():change('raise_right_hand'), m.FadeIn(examples[1], { shift = m.DOWN }))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = examples })
  scene:play(m.FadeIn(examples[2], { shift = m.DOWN }))
  scene:play(m.FadeIn(examples[3], { shift = m.DOWN }))
  scene:wait(4.5)

  -- add_graph
  C.reset(scene)
  local axes = m.Axes({ x_range = { 0, 10.5, 1 }, y_range = { -2.5, 2.5, 1 }, x_length = 10.5, y_length = 5 })
  axes:center()
  axes:to_edge(m.DOWN)
  -- add_coordinates() labels the ticks the video shows: 1-9 and -2, -1, 1.
  axes.x_axis:add_numbers({ 1, 2, 3, 4, 5, 6, 7, 8, 9 }, { font_size = 36 })
  axes.y_axis:add_numbers({ -2, -1, 1 }, { direction = m.LEFT, font_size = 36 })
  local t_label = m.Tex('t'):next_to(axes.x_axis:get_right(), m.UP)
  local x_label = m.Tex(X .. '(t)'):next_to(axes.y_axis:get_top(), m.UP)
  scene:add(axes, t_label, x_label)

  -- write_differential_equation
  local de_word = m.TexText('Differential', 'Equation', { arg_separator = ' ' }):scale(1.25)
  de_word:to_edge(m.UP, m.MED_SMALL_BUFF)
  local so_word = m.TexText('Second Order'):scale(1.25)
  local target = de_word:copy()
  local group = m.VGroup(so_word, target)
  group:arrange(m.RIGHT)
  group:to_edge(m.UP, m.MED_SMALL_BUFF)
  so_word:align_to(target, m.DOWN)
  local so_line = m.Line(m.LEFT, m.RIGHT, { color = m.YELLOW })
  so_line:match_width(so_word)
  so_line:next_to(so_word, m.DOWN, m.SMALL_BUFF)
  local equation = m.Tex(DDX .. '(t)', '=', '-\\mu ' .. DX .. '(t)', '- \\omega ' .. X .. '(t)')
  equation:next_to(de_word, m.DOWN)
  local dd_x_rect = m.SurroundingRectangle(m.VGroup(equation[1], equation[2]))
  scene:add(de_word, equation)
  scene:play(de_word:animate():move_to(target), m.FadeIn(so_word, { shift = m.RIGHT }), m.GrowFromCenter(so_line))
  scene:play(m.ReplacementTransform(so_line, dd_x_rect))
  scene:play(m.FadeOut(dd_x_rect))
  local title = m.VGroup(so_word, de_word)

  -- show_value_slope_curvature
  scene:section('Height, slope, curvature', { source = 308 })
  local function f(t) return -2.5 * math.cos(2 * t) * math.exp(-0.2 * t) end
  local function point(t) return axes:c2p(t, f(t)) end
  local t_tracker = m.ValueTracker(1.25)
  local function tangent(t, len)
    local p1, p2 = point(t - 1e-3), point(t + 1e-3)
    local d = p2 - p1
    d = d / math.sqrt(d[1] * d[1] + d[2] * d[2])
    local p0 = point(t)
    return m.Line(p0 - d * (len / 2), p0 + d * (len / 2), { color = m.RED, stroke_width = 1.5 })
  end
  local v_line = m.always_redraw(function()
    local t = t_tracker:get_value()
    return m.DashedLine(axes:c2p(t, 0), point(t), { dash_length = 0.025, color = m.BLUE, stroke_width = 2 })
  end)
  local dot = m.always_redraw(function() return m.Dot(point(t_tracker:get_value()), { radius = 0.04 }) end)
  local slope_line = m.always_redraw(function() return tangent(t_tracker:get_value(), 1.5) end)
  local function curve_at(t)
    local pts = {}
    for i = 0, 10 do pts[#pts + 1] = point(t - 0.5 + i / 10) end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 1 })
  end
  local curve = m.always_redraw(function() return curve_at(t_tracker:get_value()) end)
  local xs, words = m.VGroup(), m.VGroup()
  local syms = { X, DX, DDX }
  local texts = { { '= Height', m.BLUE }, { '= Slope', m.RED }, { '= “Curvature”', m.YELLOW } }
  for i = 1, 3 do
    xs:add(m.Tex(syms[i] .. '(t)'):set_height(0.5))
    words:add(m.TexText(texts[i][1]):set_color(texts[i][2]):scale(0.75))
  end
  local t = 1.25
  xs[1]:next_to(m.Line(axes:c2p(t, 0), point(t)), m.RIGHT, m.SMALL_BUFF)
  xs[2]:next_to(tangent(t, 1.5):get_end(), m.UP, m.SMALL_BUFF)
  xs[3]:next_to(curve_at(t):get_end(), m.RIGHT, m.SMALL_BUFF)
  for i = 1, 3 do words[i]:next_to(xs[i], m.RIGHT, 2 * m.SMALL_BUFF) end
  scene:play(m.Create(v_line), m.FadeIn(dot), m.FadeIn(xs[1], { shift = m.DOWN }),
    m.FadeIn(words[1], { shift = m.DOWN }))
  scene:play(m.Create(slope_line), m.FadeIn(xs[2], { shift = m.LEFT }), m.FadeIn(words[2], { shift = m.LEFT }))
  scene:play(m.Create(curve), m.FadeIn(xs[3], { shift = m.LEFT }), m.FadeIn(words[3], { shift = m.LEFT }))
  local a_tracker = m.ValueTracker(0)
  local changing = m.always_redraw(function()
    local a = a_tracker:get_value()
    return tangent(t - 0.5 + a, 1.5):set_stroke({ opacity = m.there_and_back(a) })
  end)
  scene:add(changing)
  scene:play(m.ChangeValue(a_tracker, 1, { run_time = 3 }))
  scene:remove(changing)

  -- show_higher_order_examples
  scene:section('Higher order', { source = 319 })
  local main = m.VGroup(title, equation)
  local ex3 = m.VGroup(m.TexText('Third order ODE'):scale(1.2), m.Tex('\\dddot ' .. X .. '(t) + \\dot ' .. X .. '(t)^2 = 0'))
  local ex4 = m.VGroup(m.TexText('Fourth order ODE'):scale(1.2),
    m.Tex('\\ddddot ' .. X .. '(t) + a\\dddot ' .. X .. '(t) \\dot ' .. X .. '(t) + b \\ddot ' .. X .. '(t) ' .. X ..
    '(t) = 1'))
  for _, ex in ipairs({ ex3, ex4 }) do ex:arrange(m.DOWN, m.MED_LARGE_BUFF):to_edge(m.UP, m.MED_SMALL_BUFF) end
  scene:play(m.FadeOut(main), m.FadeIn(ex3))
  scene:wait(2)
  scene:play(m.FadeOut(ex3), m.FadeIn(ex4))
  scene:wait(2)
  scene:play(m.FadeOut(ex4), m.FadeIn(main))
  scene:wait(2)

  -- show_changing_curvature_group
  scene:section('An infinite jigsaw puzzle', { source = 328 })
  scene:play(m.FadeOut(m.VGroup(xs, words)))
  local dashed_pts = {}
  for i = 0, 150 do local tt = t + (10 - t) * i / 150 dashed_pts[#dashed_pts + 1] = point(tt) end
  local dashed = C.dashed_curve(dashed_pts, 100, { color = m.GREEN, stroke_width = 1 })
  scene:add(dashed, v_line, slope_line, curve, dot)
  scene:play(m.ChangeValue(t_tracker, 10), m.Create(dashed), { run_time = 15, rate_func = m.linear })
  scene:wait()
end
