-- GraphCarTrajectory: the car's distance over time traced as a graph s(t)
-- (shallow, steep, shallow), the distance covered in each second as a
-- rise over a run of one second, the velocity bump v(t) drawn from it, and
-- how other distance functions give other velocity functions.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local TIME_COLOR, DISTANCE_COLOR = G.TIME_COLOR, G.DISTANCE_COLOR

return function(scene)
  scene:section('Graphing the drive', { source = 80 })
  scene:clear()
  local g = G.new()
  local axes = g.axes
  scene:add(axes)
  local graph = G.get_graph(g, G.sigmoid_trajectory)
  local origin = axes:c2p(0, 0)

  -- introduce_graph
  local h_line = m.Line(origin, origin, { color = TIME_COLOR, stroke_width = 2 })
  local v_line = m.Line(origin, origin, { color = DISTANCE_COLOR, stroke_width = 2 })
  local function h_update(line, t)
    local e = axes:i2gp(t, graph)
    return G.put(line, m.vec(e[1], origin[2], 0), e)
  end
  local function v_update(line, t)
    local e = axes:i2gp(t, graph)
    return G.put(line, m.vec(origin[1], e[2], 0), e)
  end
  local car = m.Car()
  car:rotate(math.pi / 2)
  car:move_to(origin)
  local car_target = m.vec(origin[1], axes:i2gp(10, graph)[2], 0)
  scene:add(car)
  scene:play(m.Create(graph, { rate_func = m.linear }),
    m.MoveCar(car, car_target, { rate_func = m.smooth }),
    m.UpdateFromAlphaFunc(h_line, function(l, a) h_update(l, 10 * a) end, { rate_func = m.linear }),
    m.UpdateFromAlphaFunc(v_line, function(l, a) v_update(l, 10 * a) end, { rate_func = m.linear }),
    { run_time = g.config.time_of_journey })
  scene:wait()
  scene:play(m.FadeOut(h_line), m.FadeOut(v_line), m.FadeOut(car))

  -- Show example vertical distance
  scene:section('Distance traveled', { source = 94 })
  h_update(h_line, 6)
  local t_dot = m.Dot(h_line:get_start(), { color = TIME_COLOR })
  t_dot:save_state()
  t_dot:move_to(axes.x_axis_label_mob)
  t_dot:set_fill(nil, 0)
  local dashed_h = m.DashedLine(h_line:get_start(), h_line:get_end(), { color = TIME_COLOR })
  local brace = m.Brace(dashed_h, m.RIGHT)
  local brace_text = brace:get_text('Distance traveled')
  -- The video holds the plain graph a few seconds first (the brace is up at 1:46).
  scene:wait(4)
  scene:play(m.Restore(t_dot))
  scene:wait()
  scene:play(m.Create(dashed_h))
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait(2)
  scene:play(m.FadeOut(t_dot), m.FadeOut(dashed_h), m.FadeOut(brace), m.FadeOut(brace_text))

  -- Name graph
  scene:section('s of t', { source = 106 })
  local s_of_t = m.Tex('s', '(t)')
  s_of_t:next_to(axes:i2gp(10, graph), m.DR, m.SMALL_BUFF)
  local s = s_of_t[1]
  local d = m.Tex('d'):move_to(s, m.DOWN):set_color(DISTANCE_COLOR)
  scene:play(m.Write(s_of_t))
  scene:wait()
  s:save_state()
  scene:play(m.Transform(s, d))
  scene:wait()
  scene:play(m.Restore(s))

  -- comment_on_slope
  scene:section('Steeper means faster', { source = 116 })
  local delta_t = 1
  local rect = m.Rectangle({ width = axes:c2p(delta_t, 0)[1] - origin[1], height = axes:c2p(0, 110)[2] - origin[2],
    stroke_width = 0, fill_color = TIME_COLOR, fill_opacity = 0.3 })
  rect:move_to(origin, m.DL)
  local change_lines = G.get_change_lines(g, graph, 0, delta_t)
  scene:play(m.FadeIn(rect))
  scene:wait()
  scene:play(m.Write(change_lines))
  scene:wait()
  for x = 1, 9 do
    local new_change_lines = G.get_change_lines(g, graph, x, delta_t)
    scene:play(rect:animate():move_to(axes:c2p(x, 0), m.DL), m.Transform(change_lines, new_change_lines))
    if x == 5 then
      local text = change_lines[3]:get_text('$\\frac{\\text{meters}}{\\text{second}}$')
      scene:play(m.Write(text))
      scene:wait()
      scene:play(m.FadeOut(text))
    else
      scene:wait()
    end
  end
  scene:play(m.FadeOut(rect), m.FadeOut(change_lines))

  -- show_velocity_graph
  scene:section('The velocity graph', { source = 140 })
  local velocity_graph = G.get_derivative_graph(g, graph)
  local function velocity_label(v_graph)
    return axes:get_graph_label(v_graph, 'v(t)', { direction = m.UR, x_val = 5, buff = m.SMALL_BUFF })
  end
  scene:play(m.Create(velocity_graph))
  local label = velocity_label(velocity_graph)
  scene:play(m.Write(label))
  scene:wait()
  rect:move_to(origin, m.DL)
  scene:play(m.FadeIn(rect))
  scene:wait()
  for _, step in ipairs({ { 4.5, true }, { 9, false } }) do
    scene:play(rect:animate():move_to(axes:c2p(step[1], 0), m.DL))
    if step[2] then
      local lines = G.get_change_lines(g, graph, step[1])
      scene:play(m.FadeIn(lines))
      scene:wait()
      scene:play(m.FadeOut(lines))
    else
      scene:wait()
    end
  end
  scene:play(m.FadeOut(rect))

  -- Change distance and velocity graphs
  scene:section('Other distance functions', { source = 161 })
  graph:save_state()
  velocity_graph:save_state()
  label:save_state()
  for _, f in ipairs({ G.shallow_slope, G.steep_slope, G.double_smooth }) do
    local new_graph = G.get_graph(g, f)
    local new_velocity_graph = G.get_derivative_graph(g, new_graph)
    scene:play(m.Transform(graph, new_graph))
    scene:play(m.Transform(velocity_graph, new_velocity_graph), m.Transform(label, velocity_label(new_velocity_graph)))
    scene:wait(2)
  end
  scene:play(m.Restore(graph))
  scene:play(m.Restore(velocity_graph), m.Restore(label))
  scene:wait(2)

  -- ask_critically_about_velocity
  scene:section('What velocity means', { source = 181 })
  local morty = m.Mortimer({ flip = false }):to_corner(m.DL)
  scene:play(m.FadeIn(morty))
  G.says(scene, morty, 'Think critically about \\\\ what velocity means.')
  scene:play(m.Blink(morty))
  scene:wait()
end
