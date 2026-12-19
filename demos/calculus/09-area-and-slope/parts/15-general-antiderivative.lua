-- GeneralAntiderivative: an antiderivative F of f; the integral is
-- F(b) - F(a), a change in height of F's graph (whatever constant shifts it
-- up or down), so the average is the rise over run of F between a and b,
-- the slope of its secant, while f is the slope of its tangents.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.general'

--- GeneralAntiderivative up to `draw_slope` (and `show_tangent_line_slopes`
--- when `tangent`): shared with the endpoints recap after the wrapper.
local function play(scene, opts)
  opts = opts or {}
  local g = G.new()
  local axes = g.axes
  scene:force_skipping()
  G.setup_axes(scene, g)
  G.add_graph(scene, g)
  scene:revert_to_original_skipping_status()
  if opts.skip then scene:force_skipping() end

  -- fade_existing_graph
  g.graph:fade(0.3)
  g.graph_label:fade(0.3)
  g.bound_lines:fade(0.3)

  -- add_fraction
  local fraction = G.fraction()
  fraction:scale(0.8)
  fraction:next_to(axes.y_axis, m.RIGHT)
  fraction:to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:add(fraction)

  -- add_antiderivative_graph
  local x_max = 9.7
  local antideriv_graph = axes:get_graph(G.antiderivative, { color = m.YELLOW, x_range = { axes.x_axis.x_min, x_max } })
  local antideriv_graph_label = axes:get_graph_label(antideriv_graph, 'F(x)', { x_val = x_max, direction = m.RIGHT })
  antideriv_graph_label:shift_onto_screen()
  local deriv = m.Tex('{dF', '\\over', 'dx}', '(x)', '=', 'f(x)', { display = true })
  deriv:set_color_by_tex('dF', m.YELLOW)
  deriv:set_color_by_tex('f(x)', m.BLUE)
  deriv:next_to(antideriv_graph_label, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  deriv:shift_onto_screen()
  scene:play(m.Create(antideriv_graph),
    m.Write(antideriv_graph_label, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }), { run_time = 2 })
  scene:wait()
  scene:play(m.Write(deriv))
  scene:wait()

  -- show_average_in_terms_of_F
  if not opts.skip then scene:section('F(b) minus F(a)', { source = 591 }) end
  local new_fraction = m.Tex('=', '{F', '(', 'b', ')', '-', 'F', '(', 'a', ')', '\\over', 'b', '-', 'a}', { display = true })
  new_fraction:set_color_by_tex('a', g.bound_colors[1])
  new_fraction:set_color_by_tex('b', g.bound_colors[2])
  new_fraction:set_color_by_tex('F', m.YELLOW)
  new_fraction:next_to(fraction, m.RIGHT)
  local to_write = m.VGroup()
  local minus_parts = new_fraction:get_parts_by_tex('-', { substring = false })
  local last_minus = minus_parts[minus_parts:len()]
  for _, tex in ipairs({ '=', 'F', '(', ')', '-' }) do
    for _, part in ipairs(new_fraction:get_parts_by_tex(tex).submobjects) do
      if part ~= last_minus then to_write:add(part) end
    end
  end
  local numerator = m.VGroup(unpack(new_fraction.submobjects, 2, 10))
  local denominator = m.VGroup(unpack(new_fraction.submobjects, 12, 14))
  scene:play(m.Write(to_write))
  scene:play(m.ReplacementTransform(g.bounds_labels[1]:copy(), new_fraction:get_part_by_tex('a'),
      { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0, 0.7) }),
    m.ReplacementTransform(g.bounds_labels[2]:copy(), new_fraction:get_part_by_tex('b'),
      { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.3, 1) }))
  scene:wait()

  -- show_change_in_height
  local num = numerator:copy()
  num:add_to_back(m.BackgroundRectangle(num))
  local a_point, b_point = axes:i2gp(g.bounds[1], antideriv_graph), axes:i2gp(g.bounds[2], antideriv_graph)
  local interim_point = m.vec(b_point[1], a_point[2], 0)
  local v_line = m.Line(b_point, interim_point, { color = m.WHITE })
  local h_line = m.Line(interim_point, a_point, { color = m.WHITE })
  local brace = m.Brace(v_line, m.RIGHT)
  local graph_within_bounds = axes:get_graph(G.antiderivative, { x_range = g.bounds, color = m.YELLOW })
  local b_label = g.bounds_labels[2]
  scene:add(graph_within_bounds)
  scene:play(antideriv_graph:animate():fade(0.7))
  scene:play(m.Create(v_line), b_label:animate():shift(m.RIGHT * b_label:get_width() + m.DOWN * (1.75 * b_label:get_height())))
  scene:play(m.Create(h_line))
  local num_target = num:copy():scale(0.75)
  num_target:next_to(brace, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.Transform(num, num_target), m.GrowFromCenter(brace))
  scene:wait(2)
  local antideriv = m.VGroup(antideriv_graph, graph_within_bounds, v_line, h_line, num, brace)

  -- shift_antideriv_graph_up_and_down
  if not opts.skip then scene:section('Any constant will do', { source = 606 }) end
  for _, vect in ipairs({ m.UP * 2, m.DOWN * 3, m.UP }) do
    scene:play(antideriv:animate({ run_time = 2 }):shift(vect))
  end
  scene:wait()
  if not opts.skip then scene:section('Over b minus a', { source = 621 }) end
  scene:play(m.Write(m.VGroup(unpack(new_fraction.submobjects, 11, 14))))
  scene:wait()
  local h_line_brace = m.Brace(h_line, m.DOWN)
  local denominator_copy = denominator:copy()
  local a_label = g.bounds_labels[1]
  scene:play(m.GrowFromCenter(h_line_brace),
    a_label:animate():shift(m.LEFT * (0.7 * a_label:get_width()) + m.UP * (2.2 * a_label:get_height())))
  scene:play(denominator_copy:animate():next_to(h_line_brace, m.DOWN, m.SMALL_BUFF))
  scene:wait(3)

  -- draw_slope
  if not opts.skip then scene:section('The slope between the endpoints', { source = 631 }) end
  local line = m.Line(a_point, b_point, { color = m.PINK })
  line:scale(1.3)
  scene:play(m.Create(line, { run_time = 2 }))
  scene:wait()
  if opts.skip then scene:revert_to_original_skipping_status() end

  -- show_tangent_line_slopes
  if not opts.skip then scene:section('Tangent slopes', { source = 637 }) end
  local ss_group = axes:get_secant_slope_group(g.bounds[1], antideriv_graph, { dx = 0.001,
    secant_line_color = m.BLUE, secant_line_length = 2 })
  scene:play(m.Create(ss_group.dx_line), m.Create(ss_group.df_line), m.Create(ss_group.secant_line))
  for _ = 1, 2 do
    for _, bound in ipairs({ g.bounds[2], g.bounds[1] }) do
      scene:play(axes:animate_secant_slope_group_change(ss_group, { target_x = bound, run_time = 5 }))
    end
  end
end

return setmetatable({ play = play }, { __call = function(_, scene)
  scene:section('The antiderivative F', { source = 582 })
  scene:clear()
  play(scene)
end })
