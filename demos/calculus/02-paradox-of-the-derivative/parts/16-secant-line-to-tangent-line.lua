-- SecantLineToTangentLine: as dt shrinks from 2 to 0.01 the secant through
-- t and t + dt turns into the tangent at t; dt is not "infinitely small"
-- and not 0; the tangent slides along the graph; the best constant
-- approximation around a point.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'
local S = require 'parts.secant'

local CONFIG = { start_time = 6, end_time = 2, alt_end_time = 10, start_dt = 2, end_dt = 0.01,
  secant_line_length = 10 }

return function(scene)
  scene:section('Secant lines', { source = 482 })
  scene:clear()
  local c = {}
  for k, v in pairs(CONFIG) do c[k] = v end
  local g = G.new()
  local axes = g.axes
  axes.x_axis:remove(axes.x_axis_label_mob)
  axes.y_axis:remove(axes.y_axis_label_mob)
  local deriv_def = S.derivative_definition(axes.y_axis_label_mob:get_corner(m.UL))
  scene:add(deriv_def)
  local graph = G.get_graph(g, G.double_smooth)
  local graph_label = axes:get_graph_label(graph, 's(t)', { x_val = 10, direction = m.DR, buff = m.SMALL_BUFF })

  -- draw_axes
  scene:play(m.Write(m.VGroup(axes, graph, graph_label), { run_time = 4 }))
  scene:wait()

  -- show_tangent_line
  local curr_time = c.start_time
  local function group_for(time, dt) return S.get_ds_dt_group(axes, graph, time, dt, c.secant_line_length) end
  local ds_dt_group = group_for(curr_time, c.start_dt)
  S.animate_ds_dt_group(scene, ds_dt_group)
  scene:wait()
  scene:section('dt approaches 0', { source = 497 })
  local function shrink(rate_func, run_time)
    scene:play(m.UpdateFromAlphaFunc(ds_dt_group, function(grp, a)
      grp:become(group_for(curr_time, c.start_dt + (c.end_dt - c.start_dt) * a))
    end, { run_time = run_time, rate_func = rate_func }))
  end
  shrink(m.smooth, 15)
  scene:wait()
  local function slide(from, to, run_time, rate_func)
    scene:play(m.UpdateFromAlphaFunc(ds_dt_group, function(grp, a)
      grp:become(group_for(from + (to - from) * a, c.end_dt))
    end, { run_time = run_time, rate_func = rate_func }))
  end
  slide(c.start_time, c.end_time, 8, m.there_and_back)
  scene:wait()

  -- what_this_is_not_saying
  scene:section('What dt is not', { source = 522 })
  local phrases = {}
  for _, s in ipairs({ "``infinitely small''", '0' }) do
    local phrase = m.TexText('$dt$', ' is', ' not', ' ' .. s, { arg_separator = '' })
    phrase[1]:set_color(G.TIME_COLOR)
    phrase[3]:set_color(m.RED)
    phrases[#phrases + 1] = phrase
  end
  phrases[1]:shift(m.DOWN + m.RIGHT * 2)
  phrases[2]:next_to(phrases[1], m.DOWN, nil, m.LEFT)
  for _, phrase in ipairs(phrases) do scene:play(m.Write(phrase)) end
  local what_dt_is_not_text = m.VGroup(phrases[1], phrases[2])
  scene:wait()
  shrink(function(t) return 1 - m.there_and_back(t) end, 8)
  scene:wait()
  scene:play(m.FadeOut(what_dt_is_not_text))

  scene:section('The tangent along the graph', { source = 543 })
  local v_line = axes:get_vertical_line_to_graph(curr_time, graph, { line_class = 'Line', color = m.MAROON_B,
    stroke_width = 3 })
  scene:play(m.Create(v_line))
  scene:wait()
  local start_time = c.start_time
  for _, end_time in ipairs({ c.alt_end_time, c.end_time, c.start_time }) do
    local from = start_time
    scene:play(m.UpdateFromAlphaFunc(m.VGroup(ds_dt_group, v_line), function(grp, a)
      local time = from + (end_time - from) * a
      grp[1]:become(group_for(time, c.end_dt))
      G.put(grp[2], axes:c2p(time, 0), axes:i2gp(time, graph))
    end, { run_time = math.abs(end_time - from) }))
    start_time = end_time
  end
  curr_time = start_time
  scene:play(m.FadeOut(v_line))

  -- best_constant_approximation_around_a_point
  scene:section('Best constant approximation', { source = 570 })
  local words = m.TexText('Best constant \\\\ approximation \\\\ around a point')
  words:next_to(axes.x_axis, m.UP, nil, m.RIGHT)
  local circle = m.Circle({ radius = 0.25, color = m.WHITE }):shift(axes:i2gp(curr_time, graph))
  scene:play(m.Write(words))
  scene:play(m.Create(circle))
  scene:wait()
end
