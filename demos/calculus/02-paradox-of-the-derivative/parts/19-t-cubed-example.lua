-- TCubedExample: s(t) = t cubed (1 cubed = 1, 2 cubed = 8); ds/dt at
-- t = 2 for a concrete dt is ((2 + dt) cubed - 2 cubed) / dt; expanded,
-- the 2 cubed terms cancel and so does a dt, leaving 3 (2) squared plus
-- terms with dt, which vanish as dt -> 0: the tangent's slope is 12, and in
-- general the derivative of t cubed is 3 t squared. That's beautiful.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'
local S = require 'parts.secant'

local T_CONFIG = {
  y_axis_label = 'Distance', y_min = 0, y_max = 16, y_tick_frequency = 1,
  y_labeled_nums = { 0, 2, 4, 6, 8, 10, 12, 14, 16 },
  x_min = 0, x_max = 4, x_labeled_nums = { 1, 2, 3, 4 },
  graph_origin = m.DOWN * 2.5 + m.LEFT * 6,
}
local START_TIME, END_TIME, START_DT, END_DT = 2, 0.5, 0.25, 0.001

local function cube(t) return t * t * t end

return function(scene)
  scene:section('s(t) = t cubed', { source = 638 })
  scene:clear()
  local g = G.new(T_CONFIG)
  local axes = g.axes
  axes.x_axis_label_mob:shift(m.DOWN * 0.5)
  scene:add(axes)

  -- draw_graph
  local graph = G.get_graph(g, cube)
  scene:play(m.Create(graph))
  local graph_label = axes:get_graph_label(graph, 's(t) = t^3', { x_val = 0.62 * 4, direction = m.LEFT,
    buff = m.SMALL_BUFF })
  scene:add(graph_label)
  scene:wait()

  -- show_vertical_lines
  scene:section('One cubed, two cubed', { source = 643 })
  local last_group
  for t = 1, 2 do
    local v_line = axes:get_vertical_line_to_graph(t, graph, { line_class = m.DashedLine, color = m.WHITE, stroke_width = 2 })
    local brace = m.Brace(v_line, m.RIGHT)
    local text = m.Tex(string.format('%d^3 = %d', t, t ^ 3))
    text:next_to(brace, m.RIGHT)
    text:shift(m.UP * 0.2)
    local group = m.VGroup(v_line, brace, text)
    if t == 1 then
      scene:play(m.Create(v_line))
      scene:play(m.GrowFromCenter(brace), m.Write(text))
      last_group = group
    else
      scene:play(m.Transform(last_group, group))
    end
    scene:wait()
  end
  scene:play(m.FadeOut(last_group))

  -- bear_with_me
  scene:section('Bear with me', { source = 653 })
  local morty = m.Mortimer()
  morty:to_corner(m.DR)
  scene:play(m.FadeIn(morty))
  local bubble = G.says(scene, morty, 'Bear with \\\\ me here', { target_mode = 'sassy' })
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.FadeOut(morty), m.FadeOut(bubble))

  -- add_ds_dt_group
  scene:section('ds over dt at t = 2', { source = 663 })
  local secant_line_length = 0.01
  local function group_for(time, dt) return S.get_ds_dt_group(axes, graph, time, dt, secant_line_length) end
  local ds_dt_group = group_for(START_TIME, START_DT)
  local v_lines = m.VGroup()
  for _, time in ipairs({ START_TIME, START_TIME + START_DT }) do
    v_lines:add(axes:get_vertical_line_to_graph(time, graph, { line_class = m.DashedLine, color = m.WHITE, stroke_width = 2, dash_length = 0.05 }))
  end
  local lhs = S.lhs('2')
  lhs:next_to(ds_dt_group, m.UR, m.MED_LARGE_BUFF)
  local ds, dt = lhs[1], lhs[3]
  for k, mob in ipairs({ ds, dt }) do
    mob:save_state()
    mob:move_to(ds_dt_group[3 + k])
  end
  local nonzero_size = m.TexText('Nonzero size...for now'):set_color(G.TIME_COLOR)
  nonzero_size:next_to(lhs[3], m.DOWN + m.RIGHT * 2, m.LARGE_BUFF)
  local arrow = m.Arrow(nonzero_size:get_top(), lhs[3]:get_center(), { color = m.YELLOW })
  local rhs = m.Tex('{', 's', '(2+', 'dt', ')', '-', 's', '(2', ')', '\\over', 'dt}')
  rhs:next_to(lhs, m.RIGHT)
  -- On the line of the left side's fraction bar, as manim's whole-Tex boxes put it.
  rhs:shift(m.UP * (lhs[2]:get_center()[2] - rhs[10]:get_center()[2]))
  rhs[4]:set_color(G.TIME_COLOR)
  rhs[11]:set_color(G.TIME_COLOR)
  local numerator = m.VGroup(rhs[1], rhs[2], rhs[3], rhs[4], rhs[5], rhs[6], rhs[7], rhs[8], rhs[9])
  local non_numerator = m.VGroup(rhs[10], rhs[11])
  local numerator_non_minus = m.VGroup(rhs[1], rhs[2], rhs[3], rhs[4], rhs[5], rhs[7], rhs[8], rhs[9])
  local s_pair, rp_pair = { rhs[2], rhs[7] }, { rhs[5], rhs[9] }
  for k = 1, 2 do
    local target = m.Tex('3'):scale(0.7)
    target:move_to(rp_pair[k]:get_corner(m.UR), m.LEFT)
    s_pair[k].target = target
  end

  scene:play(m.Write(ds_dt_group, { run_time = 2 }))
  scene:play(m.FadeIn(m.VGroup(lhs[2], lhs[4], lhs[5])), m.Restore(ds), m.Restore(dt))
  scene:play(m.Create(v_lines[1]))
  scene:wait()
  scene:play(m.Create(arrow), m.Write(nonzero_size))
  scene:wait(2)
  scene:play(m.FadeOut(arrow), m.FadeOut(nonzero_size))
  scene:section('The change in distance', { source = 677 })
  scene:play(m.Write(numerator))
  scene:play(m.Create(v_lines[2]))
  scene:wait()
  scene:play(v_lines[1]:animate({ rate_func = m.there_and_back }):set_color(m.YELLOW))
  scene:wait()
  scene:play(m.Write(non_numerator))
  scene:wait(2)
  scene:section('t cubed', { source = 688 })
  scene:play(m.MoveToTarget(s_pair[1], { path_arc = -math.pi / 2 }), m.MoveToTarget(s_pair[2], { path_arc = -math.pi / 2 }))
  scene:play(numerator_non_minus:animate():shift(m.LEFT * 0.2))
  scene:wait()

  -- brace_for_details
  scene:section('Bear with me again', { source = 696 })
  morty = m.Mortimer()
  morty:next_to(rhs, m.DOWN, m.LARGE_BUFF)
  scene:play(m.FadeIn(morty))
  scene:play(morty:animate():change('hooray', rhs))
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(morty:animate():change_mode('sassy'))
  scene:play(m.Blink(morty))
  scene:play(morty:animate():change_mode('pondering'))
  scene:wait()
  scene:play(m.FadeOut(morty))

  -- show_expansion
  scene:section('Expanding (2 + dt) cubed', { source = 702 })
  -- The expansion is laid out piece by piece (a line for the fraction bar)
  -- so single symbols can fade: the dts, the exponents 2 and 3.
  local specs = { '2^3', '+', '3(2)^2', 'dt', '+', '3(2)(', 'dt', ')', '^2', '+', '(', 'dt', ')', '^3', '-', '2^3' }
  local e = {}
  local numer = m.VGroup()
  for i, spec in ipairs(specs) do
    local sup = spec:sub(1, 1) == '^'
    local piece = m.Tex(sup and spec:sub(2) or spec)
    if spec == 'dt' then piece:set_color(G.TIME_COLOR) end
    if sup then
      piece:scale(0.7)
      piece:next_to(e[i - 1], m.RIGHT, 0.04)
      piece:align_to(e[i - 1], m.UP)
      piece:shift(m.UP * 0.12)
    elseif i > 1 then
      piece:next_to(e[i - 1], m.RIGHT, 0.08)
      piece:set_y(e[1]:get_center()[2])
    end
    e[i] = piece
    numer:add(piece)
  end
  local bar = m.Line(numer:get_corner(m.DL) + m.DOWN * 0.15, numer:get_corner(m.DR) + m.DOWN * 0.15)
  local denom = m.Tex('dt'):set_color(G.TIME_COLOR):next_to(bar, m.DOWN, 0.15)
  e[17], e[18] = bar, denom
  local expression = m.VGroup(numer, bar, denom)
  expression:set_width(m.VGroup(lhs, rhs):get_width())
  -- Below the taller of the two sides (manim's display-size lhs was as tall
  -- as rhs; here rhs reaches lower and its dt sat on the expansion).
  expression:next_to(m.VGroup(lhs, rhs), m.DOWN, m.LARGE_BUFF)
  expression:align_to(lhs, m.LEFT)
  local terms = { m.VGroup(e[1], e[2]), m.VGroup(e[3], e[4]), m.VGroup(e[5], e[6], e[7], e[8], e[9]),
    m.VGroup(e[10], e[11], e[12], e[13], e[14]), m.VGroup(e[15], e[16]), m.VGroup(e[17]), m.VGroup(e[18]) }
  for _, term in ipairs(terms) do
    scene:play(m.FadeIn(term))
    scene:wait()
  end

  -- Cancel out two_cubed terms
  scene:section('The 2 cubed terms cancel', { source = 723 })
  scene:play(terms[1]:animate():scale(1.3, { about_point = terms[1]:get_corner(m.DR) }):set_color(m.RED),
    terms[5]:animate():scale(1.3, { about_point = terms[5]:get_corner(m.DL) }):set_color(m.RED))
  scene:play(m.FadeOut(terms[1]), m.FadeOut(terms[5]))
  local num = m.VGroup(terms[2], terms[3], terms[4])
  scene:play(num:animate():scale(1.4, { about_point = num:get_bottom() }),
    terms[7]:animate():scale(1.4, { about_point = terms[7]:get_top() }))
  scene:wait(2)

  -- Cancel out dt
  local faders = m.VGroup(e[18], e[4], e[9], e[14])
  local new_exp = m.Tex('2')
  new_exp:match_height(e[14])
  new_exp:move_to(e[14])
  scene:play(m.FadeOut(faders), m.FadeIn(new_exp), { run_time = 2 })
  scene:wait()
  -- The faded symbols leave their terms, so moving a term keeps them gone.
  terms[2]:remove(e[4])
  terms[3]:remove(e[9])
  terms[4]:remove(e[14])
  terms[4]:add(new_exp)
  local shift_val = m.DOWN * 0.4
  scene:play(m.FadeOut(terms[6]), terms[2]:animate():shift(shift_val),
    terms[3]:animate():shift(shift_val), terms[4]:animate():shift(shift_val))

  -- Isolate dominant term
  scene:section('Terms that contain dt', { source = 734 })
  local arrow2 = m.Arrow(lhs[3]:get_bottom(), e[3]:get_top(), { color = m.WHITE, buff = m.MED_SMALL_BUFF })
  local brace = m.Brace(m.VGroup(terms[3], terms[4]), m.DOWN)
  local brace_text = m.TexText('Contains', ' $dt$')
  brace_text[2]:set_color(G.TIME_COLOR)
  brace_text:next_to(brace, m.DOWN)
  scene:play(m.Create(arrow2))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait(2)

  -- Shrink dt
  scene:section('As dt approaches 0', { source = 746 })
  local shrink_faders = m.VGroup(terms[3], terms[4], brace, brace_text)
  scene:play(m.FadeOut(v_lines))
  secant_line_length = 10
  scene:play(m.Transform(ds_dt_group, group_for(START_TIME, START_DT)))
  scene:play(m.UpdateFromAlphaFunc(ds_dt_group, function(grp, a)
    grp:become(group_for(START_TIME, START_DT + (END_DT - START_DT) * a))
  end), shrink_faders:animate():fade(0.7), { run_time = 5 })
  scene:wait(2)

  -- Show as derivative
  local deriv_term = e[3]
  local lhs_copy = lhs:copy()
  lhs_copy:generate_target()
  lhs_copy.target:shift(m.DOWN * 3)
  deriv_term:generate_target()
  deriv_term.target:scale(1.1)
  deriv_term.target:next_to(lhs_copy.target, m.RIGHT)
  scene:play(m.FadeOut(arrow2), m.FadeOut(shrink_faders), m.MoveToTarget(deriv_term), m.MoveToTarget(lhs_copy))
  local arrow3 = m.Arrow(rhs:get_bottom(), deriv_term:get_top(), { buff = m.MED_SMALL_BUFF, color = m.WHITE })
  local approach_text = m.TexText('As', ' $dt \\to 0$')
  approach_text[2]:set_color(G.TIME_COLOR)
  approach_text:next_to(arrow3:get_center(), m.RIGHT)
  scene:play(m.Create(arrow3), m.Write(approach_text))
  scene:wait(3)

  -- Emphasize slope
  scene:section('A slope of 12', { source = 768 })
  local v_line = v_lines[1]
  local slope_text = m.TexText('Slope = $12$'):set_color(G.VELOCITY_COLOR)
  slope_text:next_to(v_line:get_end(), m.LEFT)
  scene:play(m.Write(slope_text))
  scene:play(m.Rotate(ds_dt_group, math.pi / 24, { rate_func = m.wiggle }))
  scene:play(m.Create(v_line))
  scene:wait()
  scene:play(m.FadeOut(v_line))
  scene:play(m.FadeOut(slope_text))

  -- Generalize to more t
  scene:section('The derivative of t cubed', { source = 777 })
  local rhs_t = m.Tex('{(t+', 'dt', ')^3-(t)^3', '\\over', 'dt}')
  rhs_t[2]:set_color(G.TIME_COLOR)
  rhs_t[5]:set_color(G.TIME_COLOR)
  local swaps = {
    { lhs, S.lhs('t') }, { rhs, rhs_t }, { lhs_copy, S.lhs('t') },
    { deriv_term, m.Tex('3(t)^2'):set_color(deriv_term:get_color()) },
  }
  local moves = {}
  for _, pair in ipairs(swaps) do
    local old, new = pair[1], pair[2]
    new:match_height(old)
    new:move_to(old, m.LEFT)
    moves[#moves + 1] = m.Transform(old, new)
  end
  scene:play(unpack(moves))
  scene:play(m.UpdateFromAlphaFunc(ds_dt_group, function(grp, a)
    grp:become(group_for(START_TIME + (END_TIME - START_TIME) * a, END_DT))
  end, { run_time = 5, rate_func = m.there_and_back }))
  scene:wait(2)

  -- react_to_simplicity
  scene:section("That's beautiful", { source = 790 })
  morty = m.Mortimer({ flip = false }):to_corner(m.DL)
  scene:play(m.FadeIn(morty))
  bubble = G.says(scene, morty, "That's \\\\ beautiful!", { target_mode = 'hooray' })
  scene:play(m.Blink(morty))
  scene:play(morty:animate():change_mode('happy'), m.FadeOut(bubble))
  for _, mob in ipairs({ numerator, non_numerator, approach_text, deriv_term }) do
    scene:play(mob:animate({ rate_func = m.there_and_back, run_time = 1.5 }):scale(1.2):set_color(m.MAROON_B),
      morty:animate():look_at(mob))
    scene:wait()
  end
  scene:play(m.Blink(morty))
  scene:wait()
end
