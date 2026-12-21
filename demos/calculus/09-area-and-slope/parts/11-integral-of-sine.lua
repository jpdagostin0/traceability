-- IntegralOfSine: the integral of sin x from 0 to pi as rectangles of
-- width dx and height sin x; the number of samples is about pi / dx, so the
-- average of the sample becomes the sum of sin(x) dx over pi, the integral
-- over pi: the area divided by the width is the average height.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

local PI = math.pi

return function(scene)
  scene:section('Rectangles of width dx', { source = 183 })
  scene:clear()
  local s
  scene:force_skipping()
  s = S.finite_sample(scene, { dx = 0.1, thin_dx = 0.01, rect_opacity = 0.75 })
  s.axes.y_axis:remove(s.axes.y_axis_label_mob)
  scene:remove(s.x_axis_labels[1], s.x_axis_labels[3])
  scene:revert_to_original_skipping_status()
  local axes = s.axes
  local average_start = s.average:copy()

  -- put_average_in_corner
  s.plusses:set_stroke(nil, 0.5)
  scene:play(s.average:animate():scale(0.75):to_corner(m.DR))

  -- write_integral
  local integral = m.Tex('\\int_0^\\pi', '\\sin(x)', '\\,dx')
  integral:move_to(s.graph_portion_between_bounds)
  integral:to_edge(m.UP)
  scene:play(m.Write(integral))
  scene:wait(2)

  -- show_riemann_rectangles
  local function rects_of(graph, dx, stroke_width)
    return axes:get_riemann_rectangles(graph, { dx = dx, x_min = s.bounds[1], x_max = s.bounds[2],
      fill_opacity = s.rect_opacity, stroke_width = stroke_width })
  end
  local rects = rects_of(s.graph, s.dx, 1)
  rects:set_stroke(m.YELLOW, 1)
  local flat_rects = rects_of(axes:get_graph(function() return 0 end), s.dx, 1)
  flat_rects:set_stroke(m.YELLOW, 1)
  local thin_rects = rects_of(s.graph, s.thin_dx, 0)

  local start_index, end_index = 21, 25
  local low_opacity, high_opacity = 0.5, 1
  local start_rect = rects[start_index]
  local side_brace = m.Brace(start_rect, m.LEFT)
  local bottom_brace = m.Brace(start_rect, m.DOWN)
  local sin_x = m.Tex('\\sin(x)'):next_to(side_brace, m.LEFT, m.SMALL_BUFF)
  local dx = bottom_brace:get_text('$dx$')

  scene:play(m.ReplacementTransform(flat_rects, rects, { run_time = 2, lag_ratio = 0.5 }))
  scene:remove(s.v_lines)
  scene:wait()

  scene:section('sin(x) times dx', { source = 193 })
  rects:save_state()
  scene:play(m.ApplyMethod(rects, function(g)
    for i, rect in ipairs(g.submobjects) do
      rect:set_stroke(m.BLACK, 1)
      rect:set_fill(nil, i == start_index and high_opacity or low_opacity)
    end
  end), m.GrowFromCenter(side_brace), m.GrowFromCenter(bottom_brace), m.Write(sin_x), m.Write(dx))
  scene:wait()
  for i = start_index + 1, end_index - 1 do
    local new_side = m.Brace(rects[i], m.LEFT)
    local new_bottom = m.Brace(rects[i], m.DOWN)
    scene:play(rects[i - 1]:animate():set_fill(nil, low_opacity), rects[i]:animate():set_fill(nil, high_opacity),
      m.Transform(side_brace, new_side), m.Transform(bottom_brace, new_bottom),
      sin_x:animate():shift(new_side:get_center() - side_brace:get_center()),
      dx:animate():shift(new_bottom:get_center() - bottom_brace:get_center()))
    scene:wait()
  end
  -- The video keeps the braces up into the next stretch of narration.
  scene:wait()

  -- let_dx_approach_zero
  scene:section('dx approaches 0', { source = 208 })
  scene:play(m.Restore(rects), m.FadeOut(sin_x), m.FadeOut(dx), m.FadeOut(side_brace), m.FadeOut(bottom_brace))
  local start_state = rects:copy()
  scene:play(m.Transform(rects, thin_rects:copy(), { run_time = 3, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.Transform(rects, start_state:copy(), { run_time = 2, lag_ratio = 0.5 }))
  scene:remove(rects)
  rects = start_state
  rects:set_fill(nil, 1)
  scene:add(rects)
  scene:play(rects:animate():set_fill(nil, s.rect_opacity))

  -- bring_back_average
  scene:section('Back to the average', { source = 225 })
  local num_samples = s.denominator
  local example_dx = m.Tex('0.1'):move_to(dx)
  local input_range = m.Line(axes:c2p(s.bounds[1], 0), axes:c2p(s.bounds[2], 0), { color = m.RED })
  local average_target = average_start:copy():center():to_edge(m.UP)
  scene:play(m.Transform(s.average, average_target, { run_time = 2 }),
    integral:animate({ run_time = 2 }):to_edge(m.DOWN))
  scene:wait()
  scene:play(m.Write(bottom_brace), m.Write(dx))
  scene:wait()
  scene:play(m.FadeOut(dx), m.FadeIn(example_dx))
  scene:play(m.Indicate(example_dx))
  scene:wait()
  scene:play(m.Create(input_range))
  scene:play(m.FadeOut(input_range))
  scene:wait()

  -- Ask how many there are
  scene:section('How many samples?', { source = 239 })
  local num_samples_copy = num_samples:copy()
  scene:add(num_samples_copy)
  local v_lines = s.v_lines
  local bounces = {}
  for i, line in ipairs(v_lines.submobjects) do
    local a = 0.7 * (i - 1) / (v_lines:len() - 1)
    bounces[#bounces + 1] = m.ApplyFunction(function(l) return l:shift(m.UP * 0.5):set_color(m.GREEN) end, line,
      { run_time = 3, rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.3) })
  end
  bounces[#bounces + 1] = num_samples_copy:animate():set_color(m.GREEN)
  scene:play(unpack(bounces))
  scene:play(m.FadeOut(v_lines))
  scene:wait()

  -- Count number of samples
  scene:section('About pi over 0.1', { source = 251 })
  num_samples_copy:generate_target()
  num_samples_copy.target:shift(m.DOWN + m.LEFT * 0.5)
  local rhs = m.Tex('\\approx', '\\pi', '/', '0.1')
  rhs:next_to(num_samples_copy.target, m.RIGHT)
  local approx = rhs:get_part_by_tex('approx')
  scene:play(m.MoveToTarget(num_samples_copy), m.Write(approx))
  scene:play(m.Create(input_range))
  scene:play(m.ReplacementTransform(s.x_axis_labels[2]:copy(), rhs:get_part_by_tex('pi')))
  scene:play(m.FadeOut(input_range))
  scene:play(m.ReplacementTransform(example_dx:copy(), rhs:get_part_by_tex('0.1')), m.Write(rhs:get_part_by_tex('/')))
  scene:wait(2)

  -- Substitute number of samples
  scene:section('pi over dx', { source = 267 })
  scene:play(m.ReplacementTransform(example_dx, dx))
  local rhs_dx = rhs:get_part_by_tex('0.1')
  scene:play(m.Transform(rhs_dx, m.Tex('dx'):move_to(rhs_dx)))
  scene:wait(2)
  rhs:remove(approx)
  scene:play(m.FadeOut(num_samples), m.FadeOut(num_samples_copy), m.FadeOut(approx),
    rhs:animate():next_to(s.frac_line, m.DOWN))
  scene:wait()

  -- distribute_dx
  scene:section('Distributing dx', { source = 274 })
  local numerator, frac_line = s.numerator, s.frac_line
  local pi, over = rhs[1], rhs[2]
  local parens = m.Tex('(', ')')
  local lp, rp = parens[1], parens[2]
  parens:set_height(numerator:get_height())
  lp:next_to(numerator, m.LEFT)
  rp:next_to(numerator, m.RIGHT)
  rhs_dx:generate_target()
  rhs_dx.target:next_to(rp, m.RIGHT)
  scene:play(m.MoveToTarget(rhs_dx, { path_arc = PI / 2 }), m.Write(parens),
    frac_line:animate():stretch_to_fit_width(parens:get_width() + rhs_dx:get_width())
      :shift(m.RIGHT * (rhs_dx:get_width() / 2)),
    m.FadeOut(over))
  scene:wait(2)

  scene:section('The integral over pi', { source = 296 })
  local average = m.VGroup(parens, numerator, rhs_dx, frac_line, pi)
  integral:generate_target()
  local bar = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE, stroke_width = 3 })
  bar:set_width(integral:get_width() * 1.1)
  local over_pi = m.VGroup(bar, m.Tex('\\pi'):next_to(bar, m.DOWN, m.SMALL_BUFF))
  integral.target:next_to(bar, m.UP, m.SMALL_BUFF)
  local integral_over_pi = m.VGroup(integral.target, over_pi)
  integral_over_pi:to_corner(m.UR)
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.YELLOW_C })
  arrow:next_to(integral.target, m.LEFT)
  local average_moved = average:copy():scale(0.9)
  -- The 31 summed lines are wider than the room left of the arrow here.
  local room = arrow:get_left()[1] + m.FRAME_X_RADIUS - 2 * m.MED_SMALL_BUFF
  if average_moved:get_width() > room then average_moved:set_width(room) end
  average_moved:next_to(arrow, m.LEFT):shift_onto_screen()
  scene:play(m.Transform(average, average_moved), m.Create(arrow), m.Write(over_pi),
    m.MoveToTarget(integral, { run_time = 2 }))
  scene:wait(2)
  scene:play(m.FadeOut(dx), m.FadeOut(bottom_brace))
  integral_over_pi = m.VGroup(integral, over_pi)

  -- let_dx_approach_zero(restore = False)
  scene:play(m.Transform(rects, thin_rects:copy(), { run_time = 3, lag_ratio = 0.5 }))
  scene:wait(2)

  -- write_area_over_width
  scene:section('Area over width', { source = 311 })
  local average_height = m.TexText('Average height = ')
  local area_over_width = m.Tex('{\\text{Area}', '\\over\\,', '\\text{Width}}', '=')
  area_over_width:get_part_by_tex('Area'):set_color_by_gradient(m.BLUE, m.GREEN)
  -- Shift 2 left as the original does, less if the words would leave the frame.
  local needed = area_over_width:get_width() + average_height:get_width() + 2 * m.DEFAULT_MOBJECT_TO_EDGE_BUFF
  local shift = math.min(2, bar:get_left()[1] - needed + m.FRAME_X_RADIUS - m.DEFAULT_MOBJECT_TO_EDGE_BUFF)
  scene:play(integral_over_pi:animate():shift(m.LEFT * shift), m.FadeOut(average), m.FadeOut(arrow))
  area_over_width:next_to(bar, m.LEFT)
  average_height:next_to(area_over_width, m.LEFT)
  scene:play(m.FadeIn(average_height), m.FadeIn(area_over_width))
  scene:wait()

  -- show_moving_v_line
  local mean = (s.bounds[1] + s.bounds[2]) / 2
  local v_line = S.v_line(s, mean, s.graph, { line_class = m.DashedLine, color = m.WHITE })
  scene:play(m.Create(v_line))
  for _ = 1, 2 do
    for _, x in ipairs({ s.bounds[1], s.bounds[2], mean }) do
      scene:play(S.v_line_change(s, v_line, x, { run_time = 3 }))
    end
  end
end
