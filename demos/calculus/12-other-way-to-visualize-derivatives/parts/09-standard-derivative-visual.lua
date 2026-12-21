-- StandardDerivativeVisual: the graph of a function with an input moving
-- along x and its output on y, the derivative as the slope of the graph,
-- Morty's warning not to take that as the definition, and wiggling the
-- input to show the output's sensitivity.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function func(x)
  x = x - 5
  return 0.1 * (x + 3) * (x - 3) * x + 3
end

return function(scene)
  scene:section('The standard derivative visual', { source = 100 })
  scene:clear()

  -- add_title
  local title = m.TexText('Standard derivative visual')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT)
  h_line:set_width(m.FRAME_WIDTH - 2 * m.LARGE_BUFF)
  h_line:next_to(title, m.DOWN)
  scene:add(title, h_line)

  -- show_function_graph
  local axes = m.GraphAxes({ y_max = 8, y_axis_height = 5 })
  scene:add(axes)
  -- GraphScene's first graph colour (default_graph_colors) was BLUE.
  local graph = axes:get_graph(func, { samples = 160, color = m.BLUE })
  local graph_label = axes:get_graph_label(graph, 'f(x)', { x_val = 9.5 })
  local input_tracker = m.ValueTracker(4)
  local deriv_input_tracker = m.ValueTracker(4)

  local function pieces(x)
    local y = func(x)
    local x_point, y_point, graph_point = axes:c2p(x, 0), axes:c2p(0, y), axes:c2p(x, y)
    local input_triangle = m.RegularPolygon(3, { start_angle = math.pi / 2, stroke_width = 0,
      fill_color = m.WHITE, fill_opacity = 1 }):scale(0.1)
    input_triangle:move_to(x_point, m.UP)
    local output_triangle = m.RegularPolygon(3, { start_angle = 0, stroke_width = 0,
      fill_color = m.WHITE, fill_opacity = 1 }):scale(0.1)
    output_triangle:move_to(y_point, m.RIGHT)
    local x_label = m.Tex('x'):next_to(input_triangle, m.DOWN, m.SMALL_BUFF)
    local output_label = m.Tex('f(x)'):next_to(output_triangle, m.LEFT, m.SMALL_BUFF)
    return {
      input_triangle = input_triangle, output_triangle = output_triangle,
      x_label = x_label, output_label = output_label,
      v_line = m.DashedLine(x_point, graph_point, { stroke_width = 2 }),
      h_line = m.DashedLine(graph_point, y_point, { stroke_width = 2 }),
      graph_dot = m.Dot(graph_point, { color = m.YELLOW }),
    }
  end

  local p = pieces(4)
  scene:play(m.Create(graph), m.Write(graph_label))
  scene:play(m.DrawBorderThenFill(p.input_triangle, { run_time = 1 }), m.Write(p.x_label), m.Create(p.v_line),
    m.GrowFromCenter(p.graph_dot))
  scene:play(m.Create(p.h_line), m.Write(p.output_label), m.DrawBorderThenFill(p.output_triangle, { run_time = 1 }))
  scene:remove(p.input_triangle, p.x_label, p.v_line, p.graph_dot, p.h_line, p.output_label, p.output_triangle)
  -- From here on they follow the input.
  local follow = m.always_redraw(function()
    local q = pieces(input_tracker:get_value())
    return m.VGroup(q.v_line, q.h_line, q.input_triangle, q.x_label, q.output_triangle, q.output_label, q.graph_dot)
  end)
  scene:add(follow)
  scene:play(m.ChangeValue(input_tracker, 8, { run_time = 6, rate_func = m.there_and_back }))

  -- show_slope_of_graph
  scene:section('Derivative as slope', { source = 104 })
  local function get_slope_line()
    return axes:get_secant_slope_group(deriv_input_tracker:get_value(), graph,
      { dx = 0.01, secant_line_length = 4, include_secant_line = true }).secant_line
  end
  local slope_line = get_slope_line()
  local deriv_label = m.Tex('\\frac{df}{dx}(x) =', '\\text{Slope}', '=')
  deriv_label[2]:set_color(slope_line:get_color())
  deriv_label:next_to(slope_line, m.UP)
  local function slope_decimal_at(x)
    local d = m.DecimalNumber(axes:slope_of_tangent(x, graph), { color = slope_line:get_color() })
    d:next_to(deriv_label, m.RIGHT, m.SMALL_BUFF):shift(m.DOWN * 0.2 * m.SMALL_BUFF)
    return d
  end
  local slope_decimal = slope_decimal_at(4)
  scene:play(m.Create(slope_line), m.Write(deriv_label), m.Write(slope_decimal), { run_time = 1 })
  scene:wait()
  scene:remove(slope_line, slope_decimal)
  local moving_slope = m.always_redraw(function()
    local x = deriv_input_tracker:get_value()
    return m.VGroup(get_slope_line(), slope_decimal_at(x))
  end)
  scene:add(moving_slope)
  for _, x in ipairs({ 9, 2, 4 }) do
    scene:play(m.ChangeValue(input_tracker, x, { run_time = 3 }), m.ChangeValue(deriv_input_tracker, x, { run_time = 3 }))
    scene:wait()
  end

  -- encourage_not_to_think_of_slope_as_definition
  scene:section('Not the definition', { source = 119 })
  local morty = m.Mortimer({ height = 2 })
  morty:to_corner(m.DR)
  scene:play(m.FadeIn(morty))
  scene:play(m.PiCreatureSays(morty, "Don't think of \\\\ this as the definition"))
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.RemovePiCreatureBubble(morty), m.FadeOut(morty))

  -- show_sensitivity
  scene:section('Sensitivity to nudges', { source = 125 })
  local function wiggle_input(dx, run_time)
    dx, run_time = dx or 0.5, run_time or 3
    local x = input_tracker:get_value()
    local x_min, x_max = x - dx, x + dx
    local y_min, y_max = func(x_min), func(x_max)
    local x_rect = m.Rectangle({ width = math.abs(axes:c2p(x_max, 0)[1] - axes:c2p(x_min, 0)[1]), height = 0.25,
      stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.5 })
    x_rect:move_to((axes:c2p(x_min, 0) + axes:c2p(x_max, 0)) / 2)
    local y_rect = m.Rectangle({ width = 0.25, height = math.max(0.01, math.abs(axes:c2p(0, y_max)[2] - axes:c2p(0, y_min)[2])),
      stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.5 })
    y_rect:move_to((axes:c2p(0, y_min) + axes:c2p(0, y_max)) / 2)
    local rects = m.VGroup(x_rect, y_rect)
    scene:play(m.ChangeValue(input_tracker, x + dx, { rate_func = function(t) return m.wiggle(t, 6) end }),
      m.FadeIn(rects, { rate_func = m.squish_rate_func(m.smooth, 0, 0.33) }), { run_time = run_time })
    -- The wiggle ends where it started.
    input_tracker:set_value(x)
    scene:play(m.FadeOut(rects))
  end
  wiggle_input()
  -- The video cuts away after the wiggle at 9 (the scene goes on to 7 and 2).
  for _, x in ipairs({ 9 }) do
    scene:play(m.ChangeValue(input_tracker, x, { run_time = 3 }), m.ChangeValue(deriv_input_tracker, x, { run_time = 3 }))
    wiggle_input()
  end
end
