-- DsOverDtGraphically: zoomed in on the distance graph above t = 3, dt is
-- a small step right and ds the rise it causes, so ds / dt is rise over
-- run; sliding t along makes it a function of t, the velocity v(t), which
-- the computer drew as (s(t + dt) - s(t)) / dt with dt = 0.01, for any
-- distance function. Then a pause to reflect.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'
local Z = require 'parts.zoom-inset'

local DT, START_TIME, END_TIME = 0.1, 3, 7

return function(scene)
  scene:section('Zooming in at t = 3', { source = 331 })
  scene:clear()
  local g = G.new()
  local axes = g.axes
  local f = G.sigmoid_trajectory
  local graph = G.get_graph(g, f)
  local distance_label = axes:get_graph_label(graph, 's(t)', { x_val = 9, direction = m.UL, buff = m.SMALL_BUFF })
  scene:add(axes, graph, distance_label)
  local input_point_line = axes:get_vertical_line_to_graph(START_TIME, graph,
    { line_class = m.DashedLine, dash_length = 0.02, stroke_width = 4, color = m.WHITE })
  local display = Z.display()
  local zoom = 6
  local inset, frame = Z.ds_dt_inset(display, axes, f, START_TIME, DT, zoom)

  -- Initially zoom in
  scene:play(m.Create(input_point_line))
  scene:play(m.FadeIn(display), m.FadeIn(frame), m.FadeIn(inset[1]))
  local final_zoom = zoom / (4 * DT)
  local function zoom_to(z)
    local new_inset, new_frame = Z.ds_dt_inset(display, axes, f, START_TIME, DT, z)
    return new_inset, new_frame
  end
  local mid = inset[1]
  scene:play(m.UpdateFromAlphaFunc(m.VGroup(mid, frame), function(grp, a)
    local i, fr = zoom_to(zoom + (final_zoom - zoom) * a)
    grp[1]:become(i[1])
    grp[2]:become(fr)
  end, { run_time = 3 }))
  local old_frame = frame
  inset, frame = Z.ds_dt_inset(display, axes, f, START_TIME, DT, final_zoom)
  scene:remove(mid, old_frame)
  scene:add(inset[1], frame)
  for k = 2, 3 do
    local line, brace, text = inset[k][1], inset[k][2], inset[k][3]
    scene:play(m.Create(line))
    scene:play(m.GrowFromCenter(brace), m.Write(text))
    scene:wait()
  end

  -- Show as function
  scene:section('ds over dt is rise over run', { source = 351 })
  local frac = m.Tex('{ds', '\\over', 'dt}')
  frac[1]:set_color(G.DISTANCE_COLOR)
  frac[3]:set_color(G.TIME_COLOR)
  frac:next_to(axes:i2gp(5.25, graph), m.DR)
  local rise_over_run = m.Tex('=\\frac{\\text{rise}}{\\text{run}}')
  rise_over_run:next_to(frac, m.RIGHT)
  local of_t = m.Tex('(t)')
  of_t:next_to(frac, m.RIGHT, m.SMALL_BUFF)
  local dt_choice = m.Tex('dt = 0.01'):set_color(G.TIME_COLOR)
  dt_choice:next_to(of_t, m.UP, m.LARGE_BUFF, m.LEFT)
  local full_formula = m.Tex('=', '{s(t+', 'dt', ')-s(t)', '\\over', 'dt}')
  full_formula:next_to(of_t, m.RIGHT)
  local equals, numerator = full_formula[1], m.VGroup(full_formula[2], full_formula[3], full_formula[4])
  local frac_line, lower_dt = full_formula[5], full_formula[6]
  full_formula[2]:set_color(G.DISTANCE_COLOR)
  full_formula[4]:set_color(G.DISTANCE_COLOR)
  full_formula[3]:set_color(G.TIME_COLOR)
  lower_dt:set_color(G.TIME_COLOR)
  local velocity_graph = G.get_derivative_graph(g, graph)
  local t_tick_marks = m.VGroup()
  for i = 0, 74 do
    local p = axes:c2p(10 * i / 74, 0)
    t_tick_marks:add(m.Line(p + m.UP * 0.1, p + m.DOWN * 0.1, { color = G.TIME_COLOR, stroke_width = 3 }))
  end
  local v_line_at_t = axes:get_vertical_line_to_graph(END_TIME, graph, { color = m.MAROON_B, stroke_width = 2 })
  local v_line_at_t_plus_dt = axes:get_vertical_line_to_graph(END_TIME + DT, graph,
    { color = m.MAROON_B, stroke_width = 2 })

  scene:play(m.Write(frac))
  scene:play(m.Write(rise_over_run))
  scene:wait()
  local moving = m.VGroup(input_point_line, inset, frame)
  scene:play(m.UpdateFromAlphaFunc(moving, function(grp, a)
    local time = START_TIME + (END_TIME - START_TIME) * a
    G.put(grp[1], axes:c2p(time, 0), axes:i2gp(time, graph))
    local i, fr = Z.ds_dt_inset(display, axes, f, time, DT, final_zoom)
    grp[2]:become(i)
    grp[3]:become(fr)
  end, { run_time = 6 }))
  scene:play(m.FadeOut(input_point_line))
  scene:wait()

  scene:section('A function of t', { source = 360 })
  scene:play(m.FadeOut(rise_over_run))
  scene:play(m.Write(of_t))
  scene:wait(2)
  scene:play(m.Create(velocity_graph))
  local velocity_label = axes:get_graph_label(velocity_graph, 'v(t)', { x_val = 6, direction = m.DL, buff = m.SMALL_BUFF })
  scene:add(velocity_label)
  scene:wait(2)

  scene:section('How the computer drew it', { source = 379 })
  scene:play(m.Write(dt_choice))
  scene:wait()
  scene:play(m.FadeIn(t_tick_marks, { lag_ratio = 0.5, run_time = 2 }))
  scene:play(m.FadeOut(t_tick_marks, { lag_ratio = 0.5, run_time = 2 }))
  scene:play(m.Write(equals), m.Write(numerator))
  scene:wait()
  scene:play(m.Create(v_line_at_t))
  scene:wait()
  scene:play(m.Create(v_line_at_t_plus_dt))
  scene:wait()
  scene:play(m.FadeOut(v_line_at_t), m.FadeOut(v_line_at_t_plus_dt))
  scene:play(m.Write(frac_line), m.Write(lower_dt))
  scene:wait(2)

  -- Show different curves
  scene:section('Any distance function', { source = 424 })
  scene:remove(display, inset, frame)
  graph:save_state()
  velocity_graph:save_state()
  velocity_label:save_state()
  for _, fn in ipairs({ G.steep_slope, G.sin_wiggle, G.double_smooth }) do
    local new_graph = G.get_graph(g, fn)
    scene:play(m.Transform(graph, new_graph))
    scene:play(m.Transform(velocity_graph, G.get_derivative_graph(g, new_graph)))
    scene:wait(2)
  end
  scene:play(m.Restore(graph))
  scene:play(m.Restore(velocity_graph), m.Restore(velocity_label))

  -- Pause and reflect
  scene:section('Pause and reflect', { source = 430 })
  local randy = m.Randolph()
  randy:to_corner(m.DL):shift(m.RIGHT * 2)
  randy:look_at(frac_line)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change_mode('pondering'))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change_mode('thinking'))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait()
end
