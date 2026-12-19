-- ConstantVelocityPlot: at 10 m/s for 8 s the car goes 10 x 8 meters, the
-- area of a rectangle under the velocity graph; distance as area is
-- strange at first, but the units of area are meters.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Velocity times time', { source = 169 })
  scene:clear()
  local axes = V.axes({ x_axis_label = 'Time' })
  axes.x_axis_label_mob:shift(m.DOWN)
  scene:add(axes)

  -- draw_graph
  local graph = axes:get_graph(function() return 10 end, { x_range = { 0, 8 }, color = V.VELOCITY_COLOR })
  scene:play(m.Create(graph, { rate_func = m.linear, run_time = 3 }))
  scene:wait()

  -- show_product
  local rect = m.Rectangle({ stroke_width = 0, fill_color = V.DISTANCE_COLOR, fill_opacity = 0.5 })
  rect:replace(m.VGroup(graph, m.VectorizedPoint(axes.graph_origin)), nil, true)
  local right_brace, top_brace = m.Brace(rect, m.RIGHT), m.Brace(rect, m.UP)
  local v_label = right_brace:get_text('$10 \\frac{\\text{meters}}{\\text{second}}$'):set_color(V.VELOCITY_COLOR)
  local t_label = top_brace:get_text('8 seconds'):set_color(V.TIME_COLOR)
  local s_label = m.Tex('10', '\\times', '8', '\\text{ meters}')
  s_label:set_color_by_tex('10', V.VELOCITY_COLOR)
  s_label:set_color_by_tex('8', V.TIME_COLOR)
  s_label:move_to(rect)
  scene:play(m.GrowFromCenter(right_brace), m.Write(v_label))
  scene:play(m.GrowFromCenter(top_brace), m.Write(t_label))
  scene:play(m.FadeIn(rect), m.Write(s_label))
  scene:add(graph)
  scene:wait(2)

  -- comment_on_area_wierdness
  scene:section('Distance is area?', { source = 185 })
  local randy = m.Randolph({ height = 2 })
  randy:to_corner(m.DL)
  local bubble = m.ThoughtBubble(m.TexText('Distance \\\\ is area?'):scale(0.8),
    { at = randy:get_corner(m.UR) + m.LEFT * 0.2, fill_opacity = 1 })
  bubble:shift(m.LEFT * 1.5)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change_mode('pondering'))
  scene:play(rect:animate({ rate_func = m.there_and_back }):set_color(m.YELLOW))
  scene:add(s_label, graph)
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change('confused', bubble), m.Create(bubble.shape), m.Write(bubble.content))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(randy:animate():change_mode('pondering'), m.FadeOut(bubble))

  -- note_units
  scene:section('Units of area', { source = 188 })
  local x_line = axes.x_axis:copy():set_color(V.TIME_COLOR)
  local y_line = axes.y_axis:copy():set_color(V.TIME_COLOR)
  local o, e = axes:c2p(0, 0), axes:c2p(1, 1)
  local units = m.VGroup()
  for x = 0, 7 do
    for y = 0, 9 do
      local sq = m.Rectangle({ width = e[1] - o[1], height = e[2] - o[2], stroke_color = m.BLACK, stroke_width = 1,
        fill_color = m.BLUE_E, fill_opacity = 1 })
      sq:move_to(axes:c2p(x, y), m.DL)
      units:add(sq)
    end
  end
  scene:play(m.Create(x_line))
  scene:play(m.Indicate(axes.x_axis_label_mob))
  scene:play(m.FadeOut(x_line))
  scene:play(m.Create(y_line), randy:animate():look_at(axes.y_axis_label_mob))
  scene:play(m.Indicate(axes.y_axis_label_mob))
  scene:play(m.FadeOut(y_line))
  scene:play(m.FadeIn(units, { lag_ratio = 0.5, run_time = 3 }), randy:animate():look_at(rect))
  scene:add(s_label)
  scene:play(m.FadeOut(units, { lag_ratio = 0.5, run_time = 3 }), randy:animate():look_at(rect))
  scene:play(m.Blink(randy))
  scene:wait()
end
