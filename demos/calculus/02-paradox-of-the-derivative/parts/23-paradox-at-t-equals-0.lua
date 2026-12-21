-- ParadoxAtTEquals0: with s(t) = t cubed, is the car moving at t = 0? Its
-- derivative 3 t squared is 0 there and the tangent is flat; but if it is
-- not moving at 0, when does it start? The question asks for change in a
-- moment; the derivative is the best constant approximation.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local T_CONFIG = {
  y_axis_label = 'Distance', y_min = 0, y_max = 16, y_tick_frequency = 1,
  y_labeled_nums = { 0, 2, 4, 6, 8, 10, 12, 14, 16 },
  x_min = 0, x_max = 4, x_labeled_nums = { 1, 2, 3, 4 },
  graph_origin = m.DOWN * 2.5 + m.LEFT * 6,
}
local TANGENT_LINE_LENGTH = 20

local function cube(t) return t * t * t end

return function(scene)
  scene:section('Is the car moving at t = 0?', { source = 870 })
  scene:clear()
  local g = G.new(T_CONFIG)
  local axes = g.axes
  axes.x_axis_label_mob:set_fill(nil, 0)
  scene:add(axes)

  -- draw_graph: the graph to the top of the axes (t = 16^(1/3)).
  local graph_x_max = 16 ^ (1 / 3)
  local graph = axes:get_graph(cube, { x_range = { 0, graph_x_max }, color = G.DISTANCE_COLOR })
  local origin = axes:c2p(0, 0)
  local h_line = m.Line(origin, origin, { color = G.TIME_COLOR, stroke_width = 2 })
  local v_line = m.Line(origin, origin, { color = G.DISTANCE_COLOR, stroke_width = 2 })
  local car = m.Car()
  car:rotate(math.pi / 2)
  car:move_to(origin)
  scene:add(car)
  local function car_at(c, t)
    c:move_to(m.vec(origin[1], axes:c2p(0, math.min(cube(t), 40))[2], 0))
  end
  scene:play(m.Create(graph, { rate_func = m.linear }),
    m.UpdateFromAlphaFunc(car, function(c, a) car_at(c, graph_x_max * a) end, { rate_func = m.linear }),
    m.UpdateFromAlphaFunc(h_line, function(l, a)
      local p = axes:i2gp(graph_x_max * a, graph)
      G.put(l, m.vec(origin[1], p[2], 0), p)
    end, { rate_func = m.linear }),
    m.UpdateFromAlphaFunc(v_line, function(l, a)
      local p = axes:i2gp(graph_x_max * a, graph)
      G.put(l, m.vec(p[1], origin[2], 0), p)
    end, { rate_func = m.linear }),
    { run_time = 5 })
  scene:play(m.FadeOut(h_line), m.FadeOut(v_line))
  local label = axes:get_graph_label(graph, 's(t) = t^3', { x_val = 0.8 * graph_x_max, direction = m.RIGHT,
    buff = m.SMALL_BUFF })
  scene:add(label)
  scene:wait()

  -- ask_question
  scene:section('The question', { source = 879 })
  local question = m.TexText('At time ', '$t=0$', ',', ' is \\\\ the car ', 'moving', '?', { arg_separator = '' })
  question[2]:set_color(m.RED)
  question:next_to(axes:c2p(0, 10), m.RIGHT)
  -- 2017 manim's Arrow was yellow by default.
  local arrow = m.Arrow(question:get_bottom(), origin, { color = m.YELLOW })
  local first, rest = m.VGroup(question[1], question[2], question[3]), m.VGroup(question[4], question[5], question[6])
  scene:play(m.Write(first, { run_time = 1 }))
  scene:play(m.MoveCar(car, origin))
  scene:wait()
  scene:play(m.Write(rest))
  scene:play(m.Create(arrow))
  scene:wait(2)

  -- show_derivative_text
  scene:section('The derivative at 0', { source = 885 })
  local derivative = m.Tex('{ds', '\\over', 'dt}', '(t) = 3t^2', '= 3(', '0', ')^2', '= 0',
    '\\frac{\\text{m}}{\\text{s}}')
  derivative[1]:set_color(G.DISTANCE_COLOR)
  derivative[3]:set_color(G.TIME_COLOR)
  derivative[6]:set_color(m.RED)
  derivative[9]:scale(0.7)
  derivative:to_edge(m.RIGHT, m.LARGE_BUFF)
  derivative:shift(m.UP * 2)
  scene:play(m.Write(m.VGroup(derivative[1], derivative[2], derivative[3], derivative[4])))
  scene:wait()
  scene:play(m.FadeIn(m.VGroup(derivative[5], derivative[6], derivative[7])))
  scene:play(m.FadeIn(derivative[8]), m.FadeIn(derivative[9]))
  scene:wait(2)

  -- show_tangent_line
  scene:section('A flat tangent', { source = 894 })
  local function tangent_at(line, time)
    local p = axes:i2gp(time, graph)
    local angle = axes:angle_of_tangent(time, graph)
    local d = m.vec(math.cos(angle), math.sin(angle), 0) * (TANGENT_LINE_LENGTH / 2)
    return G.put(line, p - d, p + d)
  end
  local dot = m.Dot(axes:i2gp(2, graph))
  local line = tangent_at(m.Line(m.LEFT, m.RIGHT, { color = G.VELOCITY_COLOR }), 2)
  scene:play(m.Create(line), m.Create(dot))
  scene:play(m.UpdateFromAlphaFunc(m.VGroup(line, dot), function(grp, a)
    local time = 2 * (1 - a)
    tangent_at(grp[1], time)
    grp[2]:move_to(axes:i2gp(time, graph))
  end, { run_time = 4 }))
  scene:wait(2)

  -- if_not_then_when
  scene:section('If not at 0, when?', { source = 907 })
  local morty = m.Mortimer()
  morty:scale(0.7)
  morty:to_corner(m.DR)
  scene:play(m.FadeIn(morty))
  local bubble = G.says(scene, morty, 'If not at $t=0$, when?', { target_mode = 'maybe' })
  scene:play(m.Blink(morty))
  scene:play(m.UpdateFromAlphaFunc(car, function(c, a) car_at(c, 3 * a) end, { run_time = 5, rate_func = m.linear }))
  scene:play(morty:animate():change_mode('pondering'), m.FadeOut(bubble))
  scene:play(m.MoveCar(car, origin))
  scene:play(m.Blink(morty))
  scene:wait(2)

  -- single_out_question
  scene:section('The question makes no sense', { source = 922 })
  local moving_word = question[5]
  local moment_word = first
  local brace = m.Brace(m.VGroup(derivative[5], derivative[6], derivative[7], derivative[8], derivative[9]))
  local brace_text = m.TexText('Best constant \\\\ approximation'):next_to(brace, m.DOWN)
  local everything = m.VGroup(axes, graph, label, car, arrow, derivative, line, dot)
  everything:save_state()
  local q_target = question:copy():center()
  scene:play(everything:animate():fade(0.8), m.Transform(question, q_target), morty:animate():change('confused', m.ORIGIN))
  scene:play(m.Blink(morty))
  for _, word in ipairs({ moving_word, moment_word }) do
    scene:play(word:animate({ rate_func = m.there_and_back, run_time = 1.5 }):scale(1.2):set_color(m.YELLOW))
  end
  scene:wait(2)
  scene:section('Best constant approximation', { source = 933 })
  scene:play(m.Restore(everything), m.FadeOut(question), morty:animate():change('raise_right_hand', derivative))
  scene:play(m.GrowFromCenter(brace), m.FadeIn(brace_text))
  scene:wait()
  scene:play(m.Rotate(line, math.pi / 24, { rate_func = m.wiggle, run_time = 1 }))
  scene:play(m.Blink(morty))
  scene:wait()
end
