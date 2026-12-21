-- DerivativeOfXSquaredAsGraph: the graph of x^2, a nudge dx and the change
-- df seen through a zoomed camera, and the secant's slope at different x.
-- A GraphScene, ZoomedScene and PiCreatureScene.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local CONFIG = {
  start_x = 2, big_x = 3, dx = 0.1,
  little_rect_nudge = (m.UP * 1.5 + m.RIGHT) * 0.5,
  graph_origin = m.DOWN * 2.5 + m.LEFT,
}

return function(scene)
  scene:section('The graph of x squared', { source = 97 })
  scene:clear()
  local c = CONFIG
  local s = m.PiCreatureScene(scene)
  local pi = s.pi_creature
  scene:add(pi)
  local axes = m.GraphAxes({
    x_min = -9, x_labeled_nums = { -8, -6, -4, -2, 2, 4, 6, 8 }, y_labeled_nums = { 2, 4, 6, 8, 10 },
    graph_origin = c.graph_origin,
  })

  -- draw_graph
  scene:play(m.Write(axes))
  local graph = axes:get_graph(function(x) return x * x end, { clip = true, color = m.BLUE })
  local label = axes:get_graph_label(graph, 'f(x) = x^2', { x_val = math.sqrt(10) })
  scene:play(m.Create(graph))
  scene:play(m.Write(label))
  scene:wait()

  -- ask_about_df_dx
  local ss_group = axes:get_secant_slope_group(c.start_x, graph, { dx = c.dx, dx_label = 'dx', df_label = 'df',
    dx_line_color = m.YELLOW, df_line_color = m.BLUE, secant_line_color = m.GREEN })
  local v_line, nudged_v_line = nil, nil
  local lines = {}
  for i, x in ipairs({ c.start_x, c.start_x + c.dx }) do
    lines[i] = m.DashedLine(axes:c2p(x, 0), axes:i2gp(x, graph), { color = m.RED, dash_length = 0.025 })
  end
  v_line, nudged_v_line = lines[1], lines[2]
  local df_dx = m.Tex('{df', '\\over', 'dx}', '?')
  df_dx[1]:set_color(m.BLUE)
  df_dx[3]:set_color(m.YELLOW)
  df_dx:next_to(axes:i2gp(c.start_x, graph), m.DR, m.MED_SMALL_BUFF)
  local derivative_q = m.TexText('Derivative?')
  derivative_q:next_to(pi:get_corner(m.UL), m.UP)

  scene:section('What is df over dx?', { source = 103 })
  scene:play(m.Write(derivative_q, { run_time = 1 }), pi:animate():change_mode('speaking'))
  scene:wait()
  scene:play(m.FadeOut(derivative_q), pi:animate():change_mode('plain'))
  scene:play(m.Create(v_line))
  scene:wait()
  local moving = v_line:copy()
  scene:play(m.Transform(moving, nudged_v_line))
  scene:remove(moving)
  scene:add(nudged_v_line)
  scene:wait()

  -- activate_zooming: a 4 x 4 display in the upper left; the frame starts
  -- on top of it, then moves to the nudge.
  local camera, display = scene:add_zoomed_camera({ zoomed_display_width = 4, zoomed_display_height = 4,
    zoomed_display_corner = m.UL, zoom_factor = 3 * c.dx / 4, zoomed_camera_config = { magnify_strokes = false } })
  local frame = camera.frame
  local function position_little_rectangle(rect, x)
    rect:set_width(3 * c.dx)
    rect:set_height(3 * c.dx)
    rect:move_to(axes:i2gp(x, graph))
    rect:shift(c.little_rect_nudge * c.dx)
    return rect
  end
  frame:replace(display, nil, true)
  scene:activate_zooming({ camera = camera })
  scene:play(m.FadeIn(frame), m.FadeIn(display))
  scene:play(frame:animate():set_width(3 * c.dx):set_height(3 * c.dx):move_to(
      axes:i2gp(c.start_x, graph) + c.little_rect_nudge * c.dx),
    pi:animate():change('pondering', ss_group))
  scene:play(m.Create(ss_group.dx_line), m.Write(ss_group.dx_label))
  scene:wait()
  scene:play(m.Create(ss_group.df_line), m.Write(ss_group.df_label))
  scene:wait()
  scene:play(m.Write(df_dx))
  scene:wait()
  scene:play(m.FadeOut(v_line), m.FadeOut(nudged_v_line))

  -- show_differing_slopes
  scene:section('Slopes at different points', { source = 123 })
  scene:play(m.Create(ss_group.secant_line), pi:animate():change_mode('thinking'))
  scene:add(ss_group)
  scene:wait()
  local x = c.start_x
  for _, target_x in ipairs({ c.big_x, -c.dx / 2, 1, 2 }) do
    local x0 = x
    scene:play(m.SecantSlopeGroupChange(ss_group, { target_x = target_x }),
      m.UpdateFromAlphaFunc(frame, function(rect, alpha)
        position_little_rectangle(rect, x0 + (target_x - x0) * alpha)
      end, { run_time = 3 }))
    x = target_x
    scene:wait()
  end

  -- mention_alternate_view
  scene:section('Another view', { source = 145 })
  local everything = m.VGroup(axes, graph, label, ss_group, df_dx)
  scene:remove(frame, display)
  scene:play(everything:animate({ rate_func = function(t) return m.running_start(t, -0.1) end })
    :shift(m.LEFT * m.FRAME_WIDTH), pi:animate():change_mode('happy'))
  s:say("Let's try \\\\ another view.", { target_mode = 'speaking' })
  scene:wait(2)
end
