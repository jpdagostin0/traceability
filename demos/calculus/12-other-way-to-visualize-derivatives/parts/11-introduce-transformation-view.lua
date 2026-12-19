-- IntroduceTransformationView: f(x) = x + sin(2x)/2 as a transformation;
-- arrows from inputs to outputs, dots carried along, braces measuring how
-- much a stretch of inputs is stretched or squished, and a zoomed view
-- near x = 2.75.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'

local function func(x) return 0.5 * math.sin(2 * x) + x end

return function(scene)
  scene:section('f(x) as a transformation', { source = 142 })
  local s = NT.setup(scene, { number_line_config = { x_min = 0, x_max = 6, unit_size = 2 } })

  -- add_title
  local title = m.TexText('$f(x)$ as a transformation')
  title:to_edge(m.UP)
  scene:add(title)
  s.title = title

  -- show_animation_preview
  local point_func = NT.number_func_to_point_func(s, func)
  local input_points = NT.get_sample_input_points(s)
  local sample_dots = NT.get_sample_dots(s)
  local sample_dot_ghosts = sample_dots:copy():fade(0.5)
  local arrows = m.VGroup()
  for i = 2, #input_points, 3 do
    local ip = input_points[i]
    arrows:add(m.Arrow(ip, point_func(ip), { buff = m.MED_SMALL_BUFF, stroke_width = 3 }))
  end
  scene:play(m.LaggedStartMap(function(d) return m.FadeIn(d, { scale = 2 }) end, sample_dots, { run_time = 2 }))
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows, { run_time = 6, lag_ratio = 0.3 }))
  scene:add(sample_dot_ghosts)
  scene:add(sample_dots)
  NT.apply_function(s, func, { sample_dots = sample_dots, run_time = 3 })
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, arrows, { run_time = 1 }))

  -- indicate_indicate_point_densities
  scene:section('Stretching and squishing', { source = 153 })
  local input_tracker = m.ValueTracker(0.5)
  local dx = 0.5
  local function braces_at(x)
    local upper_line = m.Line(NT.get_input_point(s, x), NT.get_input_point(s, x + dx))
    local lower_line = m.Line(NT.get_output_point(s, func(x)), NT.get_output_point(s, func(x + dx)))
    local upper = m.Brace(upper_line, m.UP)
    local lower = m.Brace(lower_line, m.UP)
    local factor = (func(x + dx) - func(x)) / dx
    local decimal = m.DecimalNumber(factor, { color = m.YELLOW })
    decimal:next_to(lower, m.UP, m.SMALL_BUFF)
    return upper, lower, decimal
  end
  local upper_brace, lower_brace, stretch_factor = braces_at(0.5)
  local new_title = m.TexText('$\\frac{df}{dx}(x)$ measures stretch/squishing')
  new_title:move_to(title, m.UP)
  scene:play(m.GrowFromCenter(upper_brace), m.FadeOut(title), m.Write(new_title, { run_time = 2 }))
  s.title = new_title
  scene:play(m.ReplacementTransform(upper_brace:copy(), lower_brace),
    m.GrowFromPoint(stretch_factor, upper_brace:get_center()))
  scene:remove(upper_brace, lower_brace, stretch_factor)
  local braces = m.always_redraw(function()
    local u, l, d = braces_at(input_tracker:get_value())
    return m.VGroup(u, l, d)
  end)
  scene:add(braces)
  scene:play(m.ChangeValue(input_tracker, s.input_line.x_max - dx, { run_time = 8,
    rate_func = function(t) return t * t * (3 - 2 * t) end }))
  scene:wait()

  local new_sample_dots = NT.get_sample_dots(s)
  scene:play(m.FadeOut(braces), m.FadeOut(sample_dots), m.FadeOut(s.moving_input_line), m.FadeIn(new_sample_dots))
  sample_dots = new_sample_dots

  -- show_zoomed_transformation
  scene:section('A zoomed view', { source = 161 })
  local x = 2.75
  local local_sample_dots = NT.get_local_sample_dots(s, x)
  NT.zoom_in_on_input(s, x, { local_sample_dots = local_sample_dots,
    local_coordinate_values = NT.get_local_coordinate_values(s, x) })
  scene:wait()
  NT.apply_function(s, func, { sample_dots = sample_dots, local_sample_dots = local_sample_dots,
    target_coordinate_values = NT.get_local_coordinate_values(s, func(x)) })
  scene:wait()
end
