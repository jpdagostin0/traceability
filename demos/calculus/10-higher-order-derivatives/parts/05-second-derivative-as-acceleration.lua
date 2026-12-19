-- SecondDerivativeAsAcceleration: a car on a track. Its displacement s(t),
-- velocity ds/dt and acceleration d^2s/dt^2 graphed beside their names,
-- acceleration positive while it speeds up, negative while it slows,
-- and the third derivative, jerk.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local CAR_RUN_TIME = 6

--- n-th derivative of `f` by nested central differences (manim's
--- `derivative` from chapter10.py).
local function derivative(f, n)
  local h = 1e-2
  if n == 0 then return f end
  local g = derivative(f, n - 1)
  return function(x) return (g(x + h) - g(x - h)) / (2 * h) end
end

--- 10 * bezier([0, 0, 0, 1, 1, 1])(t / 10).
local function s_func(t)
  local u = t / 10
  return 10 * (10 * u ^ 3 * (1 - u) ^ 2 + 5 * u ^ 4 * (1 - u) + u ^ 5)
end

--- TrajectoryGraphScene: axes over t in [0, 10] and the graph of `func`.
local function trajectory_graph(config)
  local axes = m.GraphAxes({
    x_min = 0, x_max = 10, x_axis_label = '$t$', y_axis_label = '$' .. (config.y_axis_label or 's') .. '$',
    y_min = config.y_min, y_max = config.y_max,
  })
  local graph = axes:get_graph(config.func or s_func, { x_range = { 0, 10 }, color = config.color or m.BLUE })
  return { axes = axes, graph = graph, group = m.VGroup(axes, graph) }
end

return function(scene)
  scene:section('The second derivative as acceleration', { source = 237 })
  scene:clear()
  local s = {}
  -- init_car_and_line
  local line = m.Line(m.LEFT * 5.5, m.RIGHT * 4.5)
  line:shift(m.DOWN * 2)
  local car = m.Car()
  car:move_to(line:get_left())
  scene:add(line, car)
  local start_center = car:get_center()

  local function show_car_movement(added_anims, opts)
    opts = opts or {}
    local d = car:get_center() - start_center
    local distance = math.sqrt(d[1] ^ 2 + d[2] ^ 2 + d[3] ^ 2)
    if distance > 1 then
      scene:play(m.FadeOut(car))
      car:move_to(line:get_left())
      scene:play(m.FadeIn(car))
    end
    local anims = { m.MoveCar(car, line:get_right(), { run_time = opts.run_time or CAR_RUN_TIME,
      rate_func = opts.rate_func }) }
    for _, a in ipairs(added_anims or {}) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
  end

  -- introduce_acceleration
  local a_words = m.Tex('{d^2 s \\over dt^2}(t)', '\\Leftrightarrow', '\\text{Acceleration}')
  a_words:set_color_by_tex('d^2 s', m.MAROON_B)
  a_words:set_color_by_tex('Acceleration', m.YELLOW)
  a_words:to_corner(m.UR)
  scene:add(a_words)
  show_car_movement()
  scene:wait()

  -- show_functions
  scene:section('Distance traveled against time', { source = 245 })
  local s_scene = trajectory_graph({})
  local f = s_scene.graph.underlying_function
  local v_scene = trajectory_graph({ func = derivative(f, 1), color = m.GREEN, y_max = 4, y_axis_label = 'v' })
  local a_scene = trajectory_graph({ func = derivative(f, 2), color = m.MAROON_B, y_axis_label = 'a', y_min = -2,
    y_max = 2 })
  local j_scene = trajectory_graph({ func = derivative(f, 3), color = m.PINK, y_axis_label = 'j', y_min = -2,
    y_max = 2 })
  local scenes = { s_scene, v_scene, a_scene, j_scene }
  local s_graph, v_graph, a_graph, j_graph = s_scene.group, v_scene.group, a_scene.group, j_scene.group
  for i, sc in ipairs(scenes) do
    sc.group:set_height(m.FRAME_HEIGHT / 2)
    sc.group:to_corner(m.UL)
    sc.group:shift(m.DOWN * ((i - 1) / 2))
  end

  local s_words = m.Tex('s(t)', '\\Leftrightarrow', '\\text{Displacement}')
  s_words:set_color_by_tex('s(t)', s_scene.graph:get_color())
  local v_words = m.Tex('\\frac{ds}{dt}(t)', '\\Leftrightarrow', '\\text{Velocity}')
  v_words:set_color_by_tex('ds', v_scene.graph:get_color())
  local j_words = m.Tex('\\frac{d^3 s}{dt^3}(t)', '\\Leftrightarrow', '\\text{Jerk}')
  j_words:set_color_by_tex('d^3', j_scene.graph:get_color())
  local a_target = a_words:generate_target()
  local words_group = m.VGroup(s_words, v_words, a_target, j_words)
  words_group:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  words_group:to_corner(m.UR)
  j_graph:scale(0.3):next_to(j_words, m.LEFT)

  -- The acceleration's sign while the a graph is full size: green where
  -- it speeds up, red where it slows down.
  local function rect(c0, c1, color)
    local p0, p1 = a_scene.axes:c2p(c0[1], c0[2]), a_scene.axes:c2p(c1[1], c1[2])
    local r = m.Rectangle({ width = math.abs(p1[1] - p0[1]), height = math.abs(p1[2] - p0[2]), stroke_width = 0,
      fill_color = color, fill_opacity = 0.5 })
    return r:move_to((p0 + p1) / 2)
  end
  local positive_rect = rect({ 0, -1 }, { 5, 1 }, m.GREEN)
  local negative_rect = rect({ 5, 1 }, { 10, -1 }, m.RED)

  show_car_movement({ m.MoveToTarget(a_words), m.FadeIn(s_words), m.FadeIn(s_graph) })
  scene:play(s_graph:animate():scale(0.3):next_to(s_words, m.LEFT))
  scene:section('Velocity', { source = 255 })
  scene:play(m.FadeIn(v_graph), m.FadeIn(v_words))
  scene:wait(2)
  scene:play(v_graph:animate():scale(0.3):next_to(v_words, m.LEFT))
  scene:wait(2)
  scene:section('Acceleration', { source = 267 })
  scene:play(m.Indicate(a_words), m.FadeIn(a_graph))
  scene:wait()
  scene:section('Speeding up', { source = 274 })
  scene:play(m.FadeIn(positive_rect))
  for _ = 1, 2 do
    show_car_movement(nil, { run_time = 3, rate_func = function(t) return m.smooth(t / 2) end })
    scene:wait()
  end
  scene:section('Slowing down', { source = 287 })
  scene:play(m.FadeIn(negative_rect))
  scene:wait()
  scene:play(m.MoveCar(car, line:get_end(), { run_time = 3,
    rate_func = function(t) return 2 * m.smooth((t + 1) / 2) - 1 end }))
  scene:wait()
  scene:section('Jerk', { source = 294 })
  scene:play(a_graph:animate():scale(0.3):next_to(a_words, m.LEFT), m.FadeOut(positive_rect),
    m.FadeOut(negative_rect))
  local left = line:get_left()
  scene:play(m.FadeOut(car), m.FadeIn(j_words), m.FadeIn(j_graph),
    line:animate():scale(0.5, { about_point = left }):shift(m.LEFT))
  car:scale(0.5)
  car:move_to(line:get_start())
  scene:play(m.FadeIn(car))
  show_car_movement()
  scene:wait(2)
end
