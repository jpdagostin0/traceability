-- SecondDerivativeAsAcceleration's pieces (footnote.py), shared by part 05
-- and the preview part 00 cuts to: the trajectory graphs, their names, and
-- where the 2017 Car.move_to put a car.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local A = {}

A.CAR_RUN_TIME = 6

--- n-th derivative of `f` by nested central differences (manim's
--- `derivative` from chapter10.py).
function A.derivative(f, n)
  local h = 1e-2
  if n == 0 then return f end
  local g = A.derivative(f, n - 1)
  return function(x) return (g(x + h) - g(x - h)) / (2 * h) end
end

--- 10 * bezier([0, 0, 0, 1, 1, 1])(t / 10).
function A.s_func(t)
  local u = t / 10
  return 10 * (10 * u ^ 3 * (1 - u) ^ 2 + 5 * u ^ 4 * (1 - u) + u ^ 5)
end

--- TrajectoryGraphScene: axes over t in [0, 10] and the graph of `func`.
function A.trajectory_graph(config)
  local axes = m.GraphAxes({
    x_min = 0, x_max = 10, x_axis_label = '$t$', y_axis_label = '$' .. (config.y_axis_label or 's') .. '$',
    y_min = config.y_min, y_max = config.y_max,
  })
  local graph = axes:get_graph(config.func or A.s_func, { x_range = { 0, 10 }, color = config.color or m.BLUE })
  return { axes = axes, graph = graph, group = m.VGroup(axes, graph) }
end

--- The 2017 Car.move_to(point) put the car up and to the left of `point`
--- (its lower right corner on it): the centre to move `car` to.
function A.car_spot(car, point)
  return point + (car:get_center() - car:get_corner(m.DR))
end

--- The four trajectory graphs (s, v, a, j) and their names, as the scene
--- lays them out: the names down the upper right, each graph full size in
--- the upper left. Returns the graph scenes and the words.
function A.graphs_and_words()
  local s_scene = A.trajectory_graph({})
  local f = s_scene.graph.underlying_function
  local v_scene = A.trajectory_graph({ func = A.derivative(f, 1), color = m.GREEN, y_max = 4, y_axis_label = 'v' })
  local a_scene = A.trajectory_graph({ func = A.derivative(f, 2), color = m.MAROON_B, y_axis_label = 'a', y_min = -2,
    y_max = 2 })
  local j_scene = A.trajectory_graph({ func = A.derivative(f, 3), color = m.PINK, y_axis_label = 'j', y_min = -2,
    y_max = 2 })
  local scenes = { s_scene, v_scene, a_scene, j_scene }
  for i, sc in ipairs(scenes) do
    sc.group:set_height(m.FRAME_HEIGHT / 2)
    sc.group:to_corner(m.UL)
    sc.group:shift(m.DOWN * ((i - 1) / 2))
  end
  local s_words = m.Tex('s(t)', '\\Leftrightarrow', '\\text{Displacement}')
  s_words:set_color_by_tex('s(t)', s_scene.graph:get_color())
  local v_words = m.Tex('\\frac{ds}{dt}(t)', '\\Leftrightarrow', '\\text{Velocity}')
  v_words:set_color_by_tex('ds', v_scene.graph:get_color())
  local a_words = m.Tex('{d^2 s \\over dt^2}(t)', '\\Leftrightarrow', '\\text{Acceleration}')
  a_words:set_color_by_tex('d^2 s', m.MAROON_B)
  a_words:set_color_by_tex('Acceleration', m.YELLOW)
  local j_words = m.Tex('\\frac{d^3 s}{dt^3}(t)', '\\Leftrightarrow', '\\text{Jerk}')
  j_words:set_color_by_tex('d^3', j_scene.graph:get_color())
  return scenes, { s_words, v_words, a_words, j_words }
end

--- The scene's last frame: the names with their graphs shrunk beside them,
--- and the small car at the end of the half-length track.
function A.final_still()
  local scenes, words = A.graphs_and_words()
  local words_group = m.VGroup(unpack(words))
  words_group:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  words_group:to_corner(m.UR)
  local still = m.VGroup(words_group)
  for i, sc in ipairs(scenes) do
    sc.group:scale(0.3):next_to(words[i], m.LEFT)
    still:add(sc.group)
  end
  local line = m.Line(m.LEFT * 5.5, m.RIGHT * 4.5)
  line:shift(m.DOWN * 2)
  line:scale(0.5, { about_point = line:get_left() }):shift(m.LEFT)
  local car = m.Car()
  car:scale(0.5)
  car:move_to(A.car_spot(car, line:get_end()))
  still:add(line, car)
  return still
end

return A
