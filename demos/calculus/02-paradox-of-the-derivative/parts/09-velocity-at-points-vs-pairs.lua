-- VelocityAtIndividualPointsVsPairs: the velocity graph takes single
-- times, yet a velocity needs a change in time and a change in distance
-- between two points of the distance graph; Randolph is confused.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local START_TIME, END_TIME, DT = 6.5, 3, 1.0

return function(scene)
  scene:section('One time in, one velocity out', { source = 235 })
  scene:clear()
  local g = G.new()
  local axes = g.axes
  local graph = G.get_graph(g, G.sigmoid_trajectory)
  local distance_label = axes:get_graph_label(graph, 's(t)', { x_val = 10, direction = m.RIGHT, buff = m.SMALL_BUFF })
  scene:add(axes, graph, distance_label)
  local velocity_graph = G.get_derivative_graph(g, graph)
  scene:play(m.Create(velocity_graph))
  local velocity_label = axes:get_graph_label(velocity_graph, 'v(t)', { x_val = START_TIME, direction = m.UP,
    buff = m.MED_SMALL_BUFF })
  scene:add(velocity_label)
  velocity_graph:add(velocity_label)

  -- show_individual_times_to_velocity
  local line = axes:get_vertical_line_to_graph(START_TIME, velocity_graph, { line_class = m.DashedLine, stroke_width = 2 })
  scene:play(m.Create(line))
  scene:wait()
  scene:play(m.UpdateFromAlphaFunc(line, function(l, alpha)
    local time = START_TIME + (END_TIME - START_TIME) * alpha
    G.put(l, axes:c2p(time, 0), axes:i2gp(time, velocity_graph))
  end, { run_time = 4, rate_func = m.there_and_back }))
  scene:wait()
  velocity_graph:add(line)
  scene:play(velocity_graph:animate():fade(0.4))

  -- show_two_times_on_distance
  scene:section('Two times on the distance graph', { source = 243 })
  local line1 = axes:get_vertical_line_to_graph(START_TIME - DT / 2, graph, { line_class = m.DashedLine, stroke_width = 2 })
  local line2 = axes:get_vertical_line_to_graph(START_TIME + DT / 2, graph, { line_class = m.DashedLine, stroke_width = 2 })
  local p1, p2 = line1:get_end(), line2:get_end()
  local interim = m.vec(p2[1], p1[2], 0)
  local dt_line = m.Line(p1, interim, { color = G.TIME_COLOR })
  local ds_line = m.Line(interim, p2, { color = G.DISTANCE_COLOR })
  local dt_brace = m.Brace(dt_line, m.DOWN, { buff = m.SMALL_BUFF })
  local ds_brace = m.Brace(ds_line, m.RIGHT, { buff = m.SMALL_BUFF })
  local dt_text = dt_brace:get_text('Change in time', { buff = m.SMALL_BUFF })
  local ds_text = ds_brace:get_text('Change in distance', { buff = m.SMALL_BUFF })
  scene:play(m.Create(m.VGroup(line1, line2)))
  for _, trio in ipairs({ { dt_line, dt_brace, dt_text }, { ds_line, ds_brace, ds_text } }) do
    local l, brace, text = trio[1], trio[2], trio[3]
    brace:set_color(l:get_color())
    text:set_color(l:get_color())
    text:add_background_rectangle()
    scene:play(m.Create(l), m.GrowFromCenter(brace), m.Write(text))
    scene:wait()
  end

  -- show_confused_pi_creature
  scene:section('Paradoxical', { source = 254 })
  local randy = m.Randolph()
  randy:to_corner(m.DL)
  randy:shift(m.RIGHT * 2)
  scene:play(m.FadeIn(randy), randy:animate():change_mode('confused'))
  scene:play(m.Blink(randy))
  scene:wait(2)
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change_mode('erm'))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait(2)
end
