-- LHopitalExample (chapter7.py) on its own: sin(pi x) / (x^2 - 1) with its
-- hole at x = 1, the value near 1, the question of a systematic way; then
-- (after DerivativeLimitReciprocity, which the video cuts to) the graphs
-- of numerator and denominator, a zoomed view of x = 1 with the nudges
-- d(sin(pi x)) = -pi dx and d(x^2 - 1) = 2 dx, their ratio -pi / 2 and the
-- height of the hole. GeneralLHoptial subclasses it.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'

local L = {}


local function func(x)
  if math.abs(x) ~= 1 then return math.sin(x * math.pi) / (x ^ 2 - 1) end
  return math.pi * math.cos(x * math.pi) / (2 * x)
end

--- activate_zooming with the 2017 settings: a 5 x 5 display in the lower
--- left; returns the frame, `zoom_factor` times the display's size, on
--- `zoomed_rect_center_coords`.
function L.zoom(scene, s)
  local lil_rect = require('parts.zoom').activate(scene, { corner = m.DL, zoom_factor = s.zoom_factor,
    shape = { 5, 5 }, corner_buff = m.MED_SMALL_BUFF })
  lil_rect:scale(s.zoom_factor)
  lil_rect:move_to(G.c2p(s, s.zoomed_rect_center_coords[1], s.zoomed_rect_center_coords[2]))
  return lil_rect
end

--- setup_axes on a fresh LHopitalExample state; `overrides` (a CONFIG)
--- for GeneralLHoptial.
function L.setup(scene, overrides)
  local s = G.new(G.GRAPH_LIMIT, G.COUNTER, G.LHOPITAL, overrides or {})
  s.func = func
  scene:add(s.axes)
  return s
end

--- get_func_label: sin(pi a) / (a^2 - 1), `argument` in RED.
function L.get_func_label(s, argument)
  local in_tex = '{' .. tostring(argument or 'x') .. '}'
  local result = m.Tex('{\\sin(\\pi ', in_tex, ')', ' \\over \\,', in_tex, '^2 - 1}')
  result:set_color_by_tex(in_tex, s.x_color)
  return result
end

--- Mortimer in the lower left (create_pi_creature).
function L.morty()
  return m.Mortimer():to_corner(m.DL)
end

--- The zoom-sized TeX scale and buffers: labels inside the zoomed view are
--- drawn `zoom_factor` times smaller.
function L.zoom_scale(s)
  return math.min(0.75 / s.zoom_factor, 1.5 * s.dx)
end

--- introduce_function, show_non_definedness_at_one, plug_in_value_close_to_one
--- and ask_about_systematic_process.
function L.first_half(scene, s)
  -- introduce_function
  local graph = G.get_graph(s, s.func, { color = m.BLUE })
  local colored_graph = graph:copy():set_color(m.YELLOW)
  local func_label = L.get_func_label(s)
  func_label:next_to(m.ORIGIN, m.RIGHT, m.LARGE_BUFF)
  func_label:to_edge(m.UP)
  local x_copy = s.axes.x_axis_label_mob:copy()
  scene:play(m.Write(func_label), m.Transform(x_copy, func_label:get_parts_by_tex('x')))
  scene:remove(x_copy)
  scene:play(m.Create(graph, { run_time = 3, rate_func = m.linear }))
  scene:wait(4)
  scene:play(m.Create(colored_graph, { run_time = 2 }))
  scene:wait()
  scene:play(m.Create(graph, { run_time = 2 }))
  scene:remove(colored_graph)
  scene:wait()
  s.graph, s.func_label = graph, func_label

  -- show_non_definedness_at_one
  scene:section('A hole at x = 1', { source = 627 })
  local morty = L.morty()
  s.pi_creature = morty
  local words = m.Tex('\\text{Try }', 'x', '=1')
  words:set_color_by_tex('x', s.x_color, { substring = false })
  local v_line = s.axes:get_vertical_line_to_graph(1, graph, { line_class = m.DashedLine, color = s.x_color, stroke_width = 2 })
  local alt_v_line = s.axes:get_vertical_line_to_graph(-1, graph, { line_class = m.DashedLine, color = s.x_color, stroke_width = 2 })
  local hole, alt_hole = G.get_hole(s, 1, s.func(1)), G.get_hole(s, -1, s.func(-1))
  local ed_group = G.get_epsilon_delta_group(s, s.big_delta, { limit_x = 1 })

  local func_1 = L.get_func_label(s, '1')
  func_1:next_to(func_label, m.DOWN, m.MED_LARGE_BUFF)
  local rhs = m.Tex('\\Rightarrow', '{0', '\\over', '0}')
  rhs:next_to(func_1, m.RIGHT)
  local func_1_group = m.VGroup(func_1, rhs)
  func_1_group:add_background_rectangle()

  local lim = m.Tex('\\lim', '_{x', '\\to 1}')
  lim:set_color_by_tex('x', s.x_color)
  lim:move_to(func_label, m.LEFT)
  func_label:generate_target()
  func_label.target:next_to(lim, m.RIGHT)
  local equals_q = m.Tex('=', '???')
  equals_q:next_to(func_label.target, m.RIGHT)

  scene:play(m.FadeIn(morty))
  scene:play(m.PiCreatureSays(morty, words))
  scene:play(m.Blink(morty), m.Create(v_line))
  scene:play(m.RemovePiCreatureBubble(morty, { target_mode = 'pondering', look_at = func_1 }),
    m.ReplacementTransform(func_label:copy(), func_1))
  scene:wait(2)
  scene:play(m.Write(m.VGroup(rhs[1], rhs[2], rhs[3])))
  scene:wait()
  scene:play(m.Write(rhs[4]))
  scene:wait()
  scene:play(m.GrowFromCenter(hole))
  scene:wait()

  scene:play(m.Create(alt_v_line))
  scene:play(m.GrowFromCenter(alt_hole))
  scene:wait()
  scene:play(m.VGroup(alt_v_line, alt_hole):animate():set_stroke(m.GREY, 2))
  scene:play(m.FocusOn(hole))
  scene:wait()

  scene:section('The graph approaches a value at 1', { source = 650 })
  scene:play(m.GrowFromCenter(ed_group.input_range))
  scene:play(m.ReplacementTransform(ed_group.input_range:copy(), ed_group.output_range),
    m.Create(ed_group.delta_lines[1]), m.Create(ed_group.delta_lines[2]))
  scene:play(m.GrowFromCenter(ed_group.epsilon_lines[1]), m.GrowFromCenter(ed_group.epsilon_lines[2]))
  scene:play(morty:animate():change_mode('thinking'))
  G.animate_change(scene, s, ed_group, s.small_delta, { run_time = 4 })
  scene:wait()
  scene:play(m.Write(lim), m.MoveToTarget(func_label), m.Write(equals_q), morty:animate():change('confused', lim))
  scene:wait(2)
  scene:play(func_1_group:animate():to_corner(m.UL), m.FadeOut(morty), m.FadeOut(ed_group))
  scene:wait()

  local lim_group = m.VGroup(lim, func_label, equals_q)
  for _, part in ipairs(lim_group.submobjects) do part:add_background_rectangle() end
  s.lim_group, s.func_1_group, s.v_line, s.hole = lim_group, func_1_group, v_line, hole

  -- plug_in_value_close_to_one
  scene:section('Plug in 1.00001', { source = 666 })
  local num = 1.00001
  local label = L.get_func_label(s, num)
  label:add_background_rectangle()
  local value = m.Tex(string.format('= %.4f\\dots', s.func(num)))
  value:next_to(label, m.RIGHT)
  local approx_group = m.VGroup(label, value)
  approx_group:set_width(m.FRAME_X_RADIUS - 2 * m.MED_LARGE_BUFF)
  approx_group:next_to(m.ORIGIN, m.UP, m.MED_LARGE_BUFF)
  approx_group:to_edge(m.RIGHT)
  scene:play(m.ReplacementTransform(func_label:copy(), label))
  scene:wait()
  scene:play(m.Write(value))
  scene:wait()

  -- ask_about_systematic_process
  scene:section('Is there a better way?', { source = 681 })
  morty:change_mode('plain')
  func_1_group:save_state()
  local numbers = s.axes.x_axis.numbers
  local to_fade = m.VGroup()
  for i = 1, math.floor(numbers:len() / 2) do to_fade:add(numbers[i]) end
  scene:play(m.FadeIn(morty), m.FadeOut(to_fade))
  scene:play(m.PiCreatureSays(morty, 'Is there a \\\\ better way?'))
  scene:wait(2)
  scene:play(m.RemovePiCreatureBubble(morty, { target_mode = 'raise_left_hand', look_at = func_1_group }),
    func_1_group:animate():scale(s.tex_scale_value):move_to(morty:get_corner(m.UL), m.DL):shift(m.UP * m.MED_LARGE_BUFF))
  scene:wait(2)
  scene:play(morty:animate():change_mode('raise_right_hand'):look(m.UR), m.FadeOut(approx_group),
    m.Restore(func_1_group), lim_group:animate():next_to(morty:get_corner(m.UR), m.RIGHT))
  scene:wait(2)
  scene:play(m.FadeOut(func_1_group), lim_group:animate():scale(s.tex_scale_value):to_corner(m.UL),
    morty:animate():change_mode('plain'))
  scene:wait()
  scene:play(m.FadeOut(morty))
end

--- The arrows and labels of the nudges at `x0` for `dx`: `dx_arrow`,
--- `dx_label`, and an arrow from the nudged input up to each graph.
function L.nudge_arrows(s, x0, dx, graphs)
  local tip = 0.15 / s.zoom_factor
  local out = {}
  out.dx_arrow = m.Arrow(G.c2p(s, x0, 0), G.c2p(s, x0 + dx, 0), { tip_length = tip, color = m.WHITE, buff = 0,
    stroke_width = 3 })
  out.graph_arrows = {}
  for i, graph in ipairs(graphs) do
    out.graph_arrows[i] = m.Arrow(G.c2p(s, x0 + dx, 0), G.c2p(s, x0 + dx, graph.underlying_function(x0 + dx)),
      { tip_length = tip, color = graph:get_color(), buff = 0, stroke_width = 3 })
  end
  return out
end

--- show_graph_of_numerator_and_denominator, zoom_in_to_trouble_point,
--- talk_through_sizes_of_nudges, show_final_ratio and show_final_height.
function L.second_half(scene, s)
  local axes = s.axes
  local sine_graph = G.get_graph(s, function(x) return math.sin(math.pi * x) end, { color = s.sin_color })
  local sine_label = axes:get_graph_label(sine_graph, '\\sin(\\pi x)', { x_val = 4.5, direction = m.UP })
  local parabola = G.get_graph(s, function(x) return x ^ 2 - 1 end, { color = s.parabola_color, x_min = -2.1, x_max = 2.1 })
  local parabola_label = axes:get_graph_label(parabola, 'x^2 - 1')
  local fader = m.VGroup()
  for _, vect in ipairs({ m.LEFT, m.RIGHT }) do
    fader:add(m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0, fill_opacity = 0.75,
      fill_color = m.BLACK }):next_to(G.c2p(s, 1, 0), vect, m.MED_LARGE_BUFF))
  end
  scene:play(m.Create(sine_graph, { run_time = 2 }))
  scene:play(m.FadeIn(sine_label))
  scene:wait()
  scene:play(m.Create(parabola, { run_time = 2 }))
  scene:play(m.FadeIn(parabola_label))
  scene:wait()
  scene:play(m.FadeIn(fader, { run_time = 2 }))
  scene:wait()
  scene:play(m.FadeOut(fader))

  -- zoom_in_to_trouble_point
  scene:section('Zoom in on x = 1', { source = 722 })
  local lil_rect = L.zoom(scene, s)
  scene:wait()
  scene:play(lil_rect:animate():scale(1 / s.zoom_factor))
  scene:wait()

  -- talk_through_sizes_of_nudges
  scene:section('A nudge dx', { source = 729 })
  local z = s.zoom_factor
  local zs = L.zoom_scale(s)
  local arrows = L.nudge_arrows(s, 1, s.dx, { sine_graph, parabola })
  local dx_arrow, d_sine_arrow, d_parabola_arrow = arrows.dx_arrow, arrows.graph_arrows[1], arrows.graph_arrows[2]
  local dx_label = m.Tex('dx'):scale(zs)
  dx_label:next_to(dx_arrow, m.UP, m.SMALL_BUFF / z)
  local d_labels = {}
  for i, pair in ipairs({
    { { 'd\\big(', '\\sin(', '\\pi', 'x', ')', '\\big)' }, d_sine_arrow },
    { { 'd\\big(', 'x', '^2', '-1', '\\big)' }, d_parabola_arrow },
    { { '\\cos(', '\\pi', 'x', ')', '\\pi ', '\\, dx' }, d_sine_arrow },
    { { '2', 'x', '\\, dx' }, d_parabola_arrow },
  }) do
    local label = m.Tex(unpack(pair[1]))
    label:set_color_by_tex('x', s.x_color)
    label:set_color_by_tex('dx', s.dx_color)
    label:scale(zs)
    label:next_to(pair[2], m.RIGHT, m.SMALL_BUFF / z)
    d_labels[i] = label
  end
  local d_sine_label, d_parabola_label, cos_dx, two_x_dx = unpack(d_labels)

  -- Show dx
  scene:play(m.Create(dx_arrow))
  scene:play(m.Write(dx_label))
  scene:wait()

  -- Show d_sine bump
  scene:section('The nudge to sin(pi x)', { source = 741 })
  scene:play(m.ReplacementTransform(m.VectorizedPoint(G.c2p(s, 1, 0)), d_sine_arrow))
  scene:wait()
  scene:play(m.ReplacementTransform(dx_label:copy(), d_sine_label, { run_time = 2 }))
  scene:wait(2)
  scene:play(d_sine_label:animate():shift(m.UP * d_sine_label:get_height()))
  for _, tex_pairs in ipairs({
    { { 'sin', 'cos' }, { 'pi', 'pi' }, { 'x', 'x' }, { ')', ')' } },
    { { 'pi', '\\pi ' } },
    { { 'd\\big(', 'dx' }, { '\\big)', 'dx' } },
  }) do
    local anims = {}
    for _, t in ipairs(tex_pairs) do
      anims[#anims + 1] = m.ReplacementTransform(d_sine_label:get_part_by_tex(t[1]):copy(), cos_dx:get_part_by_tex(t[2]))
    end
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:play(m.FadeOut(d_sine_label))
  scene:wait()

  -- Substitute x = 1
  local function substitute_x_equals_1(tex_mob)
    local x = tex_mob:get_part_by_tex('x')
    local equation = m.Tex('x', '=', '1')
    local eq_x, equals, one = equation[1], equation[2], equation[3]
    equation:scale(zs)
    equation:next_to(x, m.UP, m.MED_SMALL_BUFF / z, m.LEFT)
    equation:set_color_by_tex('x', s.x_color)
    equation:set_color_by_tex('1', s.x_color)
    local dot_one = m.Tex('\\cdot', '1')
    dot_one:scale(zs)
    dot_one:set_color(s.x_color)
    dot_one:move_to(x, m.DL)
    scene:play(x:animate():move_to(eq_x))
    scene:wait()
    scene:play(m.ReplacementTransform(x:copy(), eq_x), m.Transform(x, one), m.Write(equals))
    scene:wait()
    scene:play(m.Transform(x, dot_one))
    scene:wait()
    scene:play(m.FadeOut(eq_x), m.FadeOut(equals))
    scene:wait()
  end
  scene:section('Plug in x = 1', { source = 768 })
  substitute_x_equals_1(cos_dx)

  -- Proportionality constant
  scene:section('cos(pi) = -1', { source = 783 })
  local cos_pi = m.VGroup(cos_dx[1], cos_dx[2], cos_dx[3], cos_dx[4], cos_dx[5])
  local cos = m.VGroup(cos_dx[1], cos_dx[2], cos_dx[3], cos_dx[4])
  local brace = m.Brace(m.Line(m.LEFT, m.RIGHT), m.UP)
  brace:set_width(cos_pi:get_width())
  brace:move_to(cos_pi:get_top(), m.DOWN)
  local brace_text = m.TexText('Proportionality \\\\ constant')
  brace_text:scale(0.9 * zs)
  brace_text:add_background_rectangle()
  brace_text:next_to(brace, m.UP, m.SMALL_BUFF / z, m.LEFT)
  local neg_one = m.Tex('-', '1')
  neg_one:add_background_rectangle()
  neg_one:scale(zs)

  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(brace_text))
  scene:wait(2)
  local brace_target = brace:copy()
  brace_target:set_width(cos:get_width())
  brace_target:next_to(cos, m.UP, m.SMALL_BUFF / z)
  scene:play(m.Transform(brace, brace_target), m.FadeOut(brace_text))
  neg_one:next_to(brace, m.UP, m.SMALL_BUFF / z)
  scene:play(m.Write(neg_one))
  scene:wait()
  scene:play(m.FadeOut(cos))
  local neg = neg_one:get_part_by_tex('-'):copy()
  scene:play(neg:animate():next_to(cos_dx[5], m.LEFT, m.SMALL_BUFF / z))
  scene:play(m.FadeOut(neg_one), m.FadeOut(brace))
  local neg_pi_dx = m.VGroup(neg, cos_dx[5], cos_dx[6])
  scene:play(neg_pi_dx:animate():next_to(d_sine_arrow, m.RIGHT, m.SMALL_BUFF / z))
  scene:wait()

  -- Show d_parabola bump
  scene:section('The nudge to x squared minus 1', { source = 792 })
  scene:play(m.ReplacementTransform(m.VectorizedPoint(G.c2p(s, 1, 0)), d_parabola_arrow))
  scene:play(m.ReplacementTransform(dx_label:copy(), d_parabola_label, { run_time = 2 }))
  scene:wait(2)
  scene:play(d_parabola_label:animate():shift(m.UP * d_parabola_label:get_height()))
  for _, tex_pairs in ipairs({
    { { '2', '2' }, { 'x', 'x' } },
    { { 'd\\big(', 'dx' }, { '\\big)', 'dx' } },
  }) do
    local anims = {}
    for _, t in ipairs(tex_pairs) do
      anims[#anims + 1] = m.ReplacementTransform(d_parabola_label:get_part_by_tex(t[1]):copy(), two_x_dx:get_part_by_tex(t[2]))
    end
    scene:play(unpack(anims))
  end
  scene:wait()
  scene:play(m.FadeOut(d_parabola_label))
  scene:wait()
  scene:section('Plug in x = 1 again', { source = 804 })
  substitute_x_equals_1(two_x_dx)

  -- show_final_ratio
  scene:section('The ratio near 1', { source = 814 })
  local lim, ratio, equals_q = s.lim_group[1], s.lim_group[2], s.lim_group[3]
  local numerator = m.VGroup(ratio[2], ratio[3], ratio[4])
  local denominator = m.VGroup(ratio[6], ratio[7])
  local rhs = m.Tex('\\approx', '{-\\pi', '\\, dx', '\\over \\,', '2', '\\, dx}')
  rhs:add_background_rectangle()
  rhs:move_to(equals_q, m.LEFT)
  local approx = rhs:get_part_by_tex('approx')
  local equals = m.Tex('=')
  equals:move_to(approx)
  local dxs = rhs:get_parts_by_tex('dx')
  local circles = m.VGroup()
  for _, dx in ipairs(dxs.submobjects) do
    circles:add(m.Circle({ color = m.GREEN }):replace(dx):scale(1.3))
  end

  scene:play(m.FocusOn(ratio))
  for _, mob in ipairs({ numerator, denominator }) do
    scene:play(m.ApplyWave(mob, { direction = m.UR, amplitude = 0.1 }))
    scene:wait()
  end
  scene:play(m.ReplacementTransform(equals_q, rhs))
  scene:wait()

  -- Cancel dx's
  scene:play(m.Create(circles), { run_time = 2 })
  scene:wait()
  scene:play(dxs:animate():fade(0.75), m.FadeOut(circles))
  scene:wait()

  -- Shrink dx (ReconfigurableScene's transition to dx / 10): the nudges
  -- and their labels shrink with it, then return (its default
  -- return_to_original_configuration, as the video shows).
  scene:section('Smaller and smaller dx', { source = 835 })
  local originals = {}
  for i, mob in ipairs({ dx_arrow, d_sine_arrow, d_parabola_arrow, dx_label, neg_pi_dx, two_x_dx }) do
    originals[i] = { mob, mob:copy() }
  end
  local small = L.nudge_arrows(s, 1, s.dx / 10, { sine_graph, parabola })
  local shrink = math.min(0.75 / z, 1.5 * s.dx / 10) / zs
  local anims = {
    m.Transform(dx_arrow, small.dx_arrow), m.Transform(d_sine_arrow, small.graph_arrows[1]),
    m.Transform(d_parabola_arrow, small.graph_arrows[2]),
  }
  for _, pair in ipairs({ { dx_label, small.dx_arrow, m.UP }, { neg_pi_dx, small.graph_arrows[1], m.RIGHT },
    { two_x_dx, small.graph_arrows[2], m.RIGHT } }) do
    anims[#anims + 1] = pair[1]:animate():scale(shrink):next_to(pair[2], pair[3], m.SMALL_BUFF / z * shrink)
  end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:wait()
  local back = {}
  for i, pair in ipairs(originals) do back[i] = m.Transform(pair[1], pair[2]) end
  back[#back + 1] = { run_time = 2 }
  scene:play(unpack(back))
  scene:play(m.Transform(approx, equals))
  scene:play(m.Indicate(approx))
  scene:wait()

  -- show_final_height
  scene:section('The height of the hole', { source = 849 })
  local height_brace = m.Brace(s.v_line, m.LEFT)
  local height = height_brace:get_tex('\\dfrac{-\\pi}{2}')
  height:add_background_rectangle()
  scene:deactivate_zooming()
  scene:play(m.FadeOut(sine_graph), m.FadeOut(sine_label), m.FadeOut(parabola), m.FadeOut(parabola_label))
  scene:play(m.GrowFromCenter(height_brace))
  scene:play(m.Write(height))
  scene:wait(2)
end

return L
