-- GraphOfXCubed: the graph of x^3 and, traced by a sliding secant, its
-- derivative 3x^2.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local CONFIG = { dx = 0.2, deriv_x_min = -3, deriv_x_max = 3 }

return function(scene)
  scene:section('The graph of x cubed', { source = 380 })
  scene:clear()
  local c = CONFIG
  local nums = {}
  for n = -6, 6 do nums[#nums + 1] = n end
  local axes = m.GraphAxes({
    x_min = -6, x_max = 6, x_axis_width = m.FRAME_WIDTH, x_labeled_nums = nums,
    y_min = -35, y_max = 35, y_axis_height = m.FRAME_HEIGHT, y_tick_frequency = 5,
    y_labeled_nums = { -30, -20, -10, 0, 10, 20, 30 }, graph_origin = m.ORIGIN,
  })
  scene:add(axes)
  local f = function(x) return x ^ 3 end
  local graph = axes:get_graph(f, { clip = true, color = m.BLUE })
  local label = axes:get_graph_label(graph, 'f(x) = x^3', { x_val = 35 ^ (1 / 3), direction = m.LEFT })
  local deriv_graph = axes:plot(function(x) return 3 * x * x end,
    { x_range = { c.deriv_x_min, c.deriv_x_max }, color = C.DERIVATIVE_COLOR, clip = true })
  local full_deriv_graph = axes:plot(function(x) return 3 * x * x end,
    { x_range = { -6, 6 }, color = C.DERIVATIVE_COLOR, clip = true })
  local deriv_label = axes:get_graph_label(deriv_graph, '\\frac{df}{dx}(x) = 3x^2',
    { x_val = -3, direction = m.LEFT })
  deriv_label:shift(m.DOWN * 0.5)
  local ss_group = axes:get_secant_slope_group(c.deriv_x_min, graph, { dx = c.dx,
    dx_line_color = m.WHITE, df_line_color = m.WHITE, secant_line_color = m.YELLOW })

  scene:play(m.Create(graph))
  scene:play(m.Write(label, { run_time = 1 }))
  scene:wait()
  scene:play(m.Write(deriv_label, { run_time = 1 }))
  scene:play(m.Create(ss_group, { lag_ratio = 0 }))
  scene:play(m.SecantSlopeGroupChange(ss_group, { target_x = c.deriv_x_max, run_time = 10 }),
    m.Create(deriv_graph, { run_time = 10 }))
  scene:play(m.FadeIn(full_deriv_graph))
  scene:wait()
  scene:section('High, zero, high', { source = 400 })
  for _, x_val in ipairs({ -2, -c.dx / 2, 2 }) do
    scene:play(m.SecantSlopeGroupChange(ss_group, { target_x = x_val, run_time = 2 }))
    if x_val ~= -c.dx / 2 then
      local v_line = m.DashedLine(axes:c2p(x_val, 0), axes:c2p(x_val, 3 * x_val * x_val))
      scene:play(m.Create(v_line))
      scene:play(m.FadeOut(v_line))
    end
  end
end
