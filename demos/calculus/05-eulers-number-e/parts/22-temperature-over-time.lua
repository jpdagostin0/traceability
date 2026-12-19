-- TemperatureOverTimeOfWarmWater: hot water in a cool room; the difference
-- Delta T from the room's temperature shrinks at a rate proportional to
-- itself.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function temperature(scene, include_solution)
  local T_room, x_min, x_max = 4, 0, 10
  local axes = m.GraphAxes({ x_min = x_min, x_axis_label = '$t$', y_axis_label = 'Temperature' })
  scene:add(axes)
  local f = function(t) return 3 * math.exp(-0.3 * t) + T_room end
  local h_line = m.DashedLine(axes:c2p(x_min, T_room), axes:c2p(x_max, T_room))
  local T_room_label = m.Tex('T_{\\text{room}}')
  T_room_label:next_to(h_line, m.LEFT)
  local ode = m.Tex('\\frac{d\\Delta T}{dt} = -k \\Delta T')
  ode:to_corner(m.UR)
  local solution = m.Tex('\\Delta T(', 't', ') = e', '^{-k', 't}')
  solution:next_to(ode, m.DOWN, m.MED_LARGE_BUFF)
  solution:set_color_by_tex('t', m.YELLOW)
  solution:set_color_by_tex('Delta', m.WHITE)

  -- The graph drawn up to `x`, with the brace from its end down to T_room.
  local function graph_to(x)
    x = math.max(x, x_min + 1e-3)
    local graph = axes:get_graph(f, { color = m.RED, x_range = { x_min, x } })
    local top = axes:c2p(x, f(x))
    local v_line = m.Line(top, axes:c2p(x, T_room))
    local brace = m.Brace(v_line, m.RIGHT)
    brace:stretch_to_fit_height(v_line:get_height())
    brace:move_to(v_line):next_to(v_line, m.RIGHT, m.SMALL_BUFF)
    local label = m.Tex('\\Delta T')
    label:set_height(math.min(label:get_height(), brace:get_height()))
    label:next_to(brace, m.RIGHT, m.SMALL_BUFF)
    return m.VGroup(graph, brace, label)
  end
  local growth = graph_to(x_min)

  scene:add(ode)
  scene:play(m.Write(T_room_label), m.Create(h_line, { run_time = 2 }))
  if include_solution then scene:play(m.Write(solution)) end
  scene:play(m.GrowFromCenter(growth[2]), m.Write(growth[3]))
  scene:add(growth)
  scene:play(m.UpdateFromAlphaFunc(growth, function(g, alpha)
    g:become(graph_to(x_min + (x_max - x_min) * alpha))
  end, { run_time = 15, rate_func = m.linear }))
  scene:wait(2)
end

return function(scene)
  scene:section('Water cooling', { source = 734 })
  scene:clear()
  temperature(scene, false)
end
