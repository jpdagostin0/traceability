-- GeneralAverage: the average of any f on [a, b] is its integral over
-- b - a, the signed area over the width; a sample spaced by dx has about
-- (b - a) / dx points, so adding up f(x) over that is adding f(x) dx over
-- b - a, and finer samples approach the integral.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.general'

return function(scene)
  scene:section('The average of any function', { source = 503 })
  scene:clear()
  local g = G.new()
  local axes = g.axes
  G.setup_axes(scene, g)
  G.add_graph(scene, g)

  -- ask_about_average
  scene:section('The integral over the width', { source = 508 })
  local v_line = axes:get_vertical_line_to_graph(g.bounds[1], g.graph, { line_class = m.DashedLine, color = m.WHITE })
  v_line.vl_x = g.bounds[1]
  local average = m.TexText('Average = ')
  local fraction = G.fraction()
  average:next_to(fraction:get_part_by_tex('over'), m.LEFT)
  local group = m.VGroup(average, fraction)
  group:center():to_edge(m.UP):shift(m.LEFT)
  local count = 0
  local function next_v_line_anim()
    local target = count % 2 == 1 and g.bounds[1] or g.bounds[2]
    count = count + 1
    local start = v_line.vl_x
    v_line.vl_x = target
    return m.UpdateFromAlphaFunc(v_line, function(l, alpha)
      local x = start + (target - start) * alpha
      l:become(axes:get_vertical_line_to_graph(x, g.graph, { line_class = m.DashedLine, color = m.WHITE }))
    end, { run_time = 4 })
  end
  local labels = g.bounds_labels
  scene:play(next_v_line_anim(), m.Write(average, { run_time = 2 }))
  scene:play(next_v_line_anim(),
    m.Write(m.VGroup(fraction:get_part_by_tex('int'), fraction:get_part_by_tex('f(x)'), fraction:get_part_by_tex('dx'),
      fraction:get_part_by_tex('over')), { rate_func = m.squish_rate_func(m.smooth, 0.25, 0.75), run_time = 4 }),
    m.ReplacementTransform(labels[1]:copy(), fraction:get_part_by_tex('_a', { substring = false }), { run_time = 2 }),
    m.ReplacementTransform(labels[2]:copy(), fraction:get_part_by_tex('^b', { substring = false }), { run_time = 2 }))
  scene:play(next_v_line_anim(),
    m.Write(fraction:get_part_by_tex('-'), { run_time = 4, rate_func = m.squish_rate_func(m.smooth, 0.5, 0.75) }),
    m.ReplacementTransform(labels[1]:copy(), fraction:get_part_by_tex('a}', { substring = false }),
      { run_time = 4, rate_func = m.squish_rate_func(m.smooth, 0.25, 0.75) }),
    m.ReplacementTransform(labels[2]:copy(), fraction:get_part_by_tex('b', { substring = false }),
      { run_time = 4, rate_func = m.squish_rate_func(m.smooth, 0.25, 0.75) }))
  scene:play(next_v_line_anim())
  scene:play(m.FadeOut(v_line))
  local average_expression = m.VGroup(average, fraction)

  -- show_signed_area
  scene:section('Signed area', { source = 523 })
  local rect_list = axes:get_riemann_rectangles_list(g.graph, g.num_rect_iterations, { max_dx = g.max_dx,
    x_min = g.bounds[1], x_max = g.bounds[2], end_color = m.BLUE, fill_opacity = 0.75, stroke_width = 0.25 })
  local rects = rect_list[1]
  local plus = m.Tex('+'):move_to(axes:c2p(2, 2))
  local minus = m.Tex('-'):move_to(axes:c2p(5.24, -1))
  scene:play(m.FadeIn(rects, { run_time = 2, lag_ratio = 0.5 }))
  for k = 2, #rect_list do
    scene:play(m.Transform(rects, rect_list[k], { run_time = 2, lag_ratio = 0.5 }))
  end
  scene:play(m.Write(plus))
  scene:play(m.Write(minus))
  scene:wait(2)
  local area = m.VGroup(rects, plus, minus)

  -- put_area_away
  scene:play(m.FadeOut(area), average_expression:animate():scale(0.75):to_corner(m.DR))
  scene:wait()

  -- show_finite_sample
  scene:section('Samples spaced by dx', { source = 545 })
  local function sample_lines(num_lines, stroke_width)
    local lines = axes:get_vertical_lines_to_graph(g.graph, { x_min = g.bounds[1], x_max = g.bounds[2], color = m.GREEN,
      num_lines = num_lines, stroke_width = stroke_width })
    for _, line in ipairs(lines.submobjects) do
      if select(2, axes:p2c(line:get_end())) < 0 then line:set_color(m.RED) end
    end
    return lines
  end
  local v_lines = sample_lines(20)
  local line_pair = m.VGroup(v_lines[7], v_lines[8])
  local brace = m.Brace(line_pair, m.DOWN)
  local dx = brace:get_text('$dx$')
  local num_samples = m.TexText('Num. samples')
  local approx = m.Tex('\\approx')
  local rhs = m.Tex('{b', '-', 'a', '\\over', 'dx}', { display = true })
  rhs:set_color_by_tex('a', g.bound_colors[1])
  rhs:set_color_by_tex('b', g.bound_colors[2])
  local expression = m.VGroup(num_samples, approx, rhs)
  expression:arrange(m.RIGHT)
  expression:next_to(axes.y_axis, m.RIGHT)
  local rhs_copy = rhs:copy()
  local add_up = m.Tex('\\text{Add up }f(x)')
  local add_up_bar = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE, stroke_width = 3 })
  add_up_bar:set_width(add_up:get_width()):next_to(add_up, m.DOWN, m.SMALL_BUFF)
  local add_up_f_over = m.VGroup(add_up, add_up_bar)
  add_up_f_over:next_to(num_samples, m.UP)
  add_up_f_over:to_edge(m.UP)

  scene:play(m.Create(v_lines, { run_time = 2 }))
  scene:play(m.Write(brace), m.Write(dx))
  scene:wait()
  scene:play(m.Write(m.VGroup(num_samples, approx, rhs[1], rhs[2], rhs[3], rhs[4])))
  scene:play(m.ReplacementTransform(dx:copy(), rhs:get_part_by_tex('dx')))
  scene:wait(2)

  local colors, width = {}, v_lines[1].stroke_width or 4
  for i, line in ipairs(v_lines.submobjects) do colors[i] = line:get_color() end
  local fades = { m.FadeIn(add_up_f_over) }
  for _, line in ipairs(v_lines.submobjects) do
    fades[#fades + 1] = m.ApplyFunction(function(l) return l:fade():set_stroke(nil, 2) end, line)
  end
  scene:play(unpack(fades))
  local pulses = {}
  for i, line in ipairs(v_lines.submobjects) do
    local a = 0.8 * (i - 1) / (v_lines:len() - 1)
    pulses[#pulses + 1] = m.ApplyFunction(function(l) return l:set_stroke(colors[i], 5, 1) end, line,
      { run_time = 3, rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.2) })
  end
  scene:play(unpack(pulses))
  local restores = {}
  for i, line in ipairs(v_lines.submobjects) do
    restores[#restores + 1] = line:animate():set_stroke(colors[i], width, 1)
  end
  scene:play(unpack(restores))
  scene:play(rhs_copy:animate():next_to(add_up_f_over, m.DOWN))
  scene:wait(2)
  local frac_line = add_up_bar
  local copy_over = rhs_copy:get_part_by_tex('over')
  scene:play(m.FadeOut(copy_over),
    rhs_copy:get_part_by_tex('dx'):animate():next_to(add_up_f_over[1], m.RIGHT, m.SMALL_BUFF),
    frac_line:animate():stretch(1.2, 1, { about_point = frac_line:get_left() }))
  rhs_copy:remove(copy_over)
  scene:wait(2)

  local int_fraction = average_expression[2]:copy()
  int_fraction:generate_target()
  int_fraction.target:scale(1 / 0.75)
  int_fraction.target:next_to(add_up_f_over, m.RIGHT, m.LARGE_BUFF)
  int_fraction.target:shift_onto_screen()
  local double_arrow = m.Tex('\\Leftrightarrow')
  double_arrow:next_to(int_fraction.target:get_part_by_tex('over'), m.LEFT)
  scene:play(m.MoveToTarget(int_fraction), m.VGroup(add_up_f_over, rhs_copy):animate():shift(m.DOWN * 0.4))
  scene:play(m.Write(double_arrow))
  scene:play(m.FadeOut(dx), m.FadeOut(brace), m.FadeOut(num_samples), m.FadeOut(approx), m.FadeOut(rhs))
  scene:wait()

  -- show_improving_samples
  scene:section('Finer samples', { source = 567 })
  for n = 1, 3 do
    scene:play(m.Transform(v_lines, sample_lines(20 * 2 ^ n, width / n), { run_time = 2, lag_ratio = 0.5 }))
  end
  scene:wait()
end
