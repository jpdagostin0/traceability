-- GraphLimitExpression: ((2 + h)^3 - 2^3) / h built up with its graph, the
-- derivative of x cubed at 2 it is; h = 0 gives 0/0, so the graph has a
-- hole; as h approaches 0 from either side the output approaches 12; a
-- skeptic asks what "approach" means; the range of inputs around 0 and
-- the range of outputs above it shrink together.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'

local P = {}

--- GraphLimitExpression.construct on a fresh state; `sections` adds the
--- timeline sections (left out when EpsilonDeltaExample replays it).
function P.construct(scene, sections)
  local function section(name, source)
    if sections then scene:section(name, { source = source }) end
  end
  local s = G.new(G.GRAPH_LIMIT)
  s.func = function(h) return 3 * 2 ^ 2 + 3 * 2 * h + h ^ 2 end
  local axes = s.axes
  scene:add(axes)

  -- introduce_function
  local expression = m.Tex('{(', '2', '+', 'h', ')', '^3', '-', '(', '2', ')', '^3', '\\over \\,', 'h}',
    { arg_separator = '' })
  local limit = m.Tex('\\lim', '_{h', '\\to 0}')
  local derivative = m.Tex('{d(x^3)', '\\over \\,', 'dx}', '(', '2', ')')
  for _, tex_mob in ipairs({ expression, limit, derivative }) do
    for tex, color in pairs({ h = s.h_color, dx = s.h_color, ['2'] = s.two_color }) do
      tex_mob:set_color_by_tex(tex, color)
    end
    tex_mob:next_to(m.ORIGIN, m.RIGHT, m.LARGE_BUFF)
    tex_mob:to_edge(m.UP)
  end
  expression:save_state()
  expression:generate_target()
  expression.target:next_to(limit, m.RIGHT)
  local brace = m.Brace(m.VGroup(limit, expression.target))
  derivative:next_to(brace, m.DOWN)

  local indices = { 0, 6, 11, 13 }
  local funcs = {
    function(h) return (2 + h) ^ 3 end,
    function(h) return (2 + h) ^ 3 - 2 ^ 3 end,
    s.func,
  }
  local graph
  for k, func in ipairs(funcs) do
    local parts = m.VGroup()
    for i = indices[k] + 1, indices[k + 1] do parts:add(expression[i]) end
    local anims = { m.FadeIn(parts, { lag_ratio = 0.5 }) }
    local new_graph = G.get_graph(s, func, { color = m.BLUE, clip = { -2, 24 } })
    if not graph then
      graph = new_graph
      anims[#anims + 1] = m.FadeIn(graph)
    else
      anims[#anims + 1] = m.Transform(graph, new_graph)
    end
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:wait()
  scene:play(m.MoveToTarget(expression), m.FadeIn(limit, { lag_ratio = 0.5 }), m.GrowFromCenter(brace))
  scene:play(m.Write(derivative))
  scene:wait(2)
  scene:play(m.Restore(expression), m.FadeOut(derivative), m.FadeOut(brace), m.FadeOut(limit))
  scene:wait()

  local colored_graph = graph:copy():set_color(m.YELLOW)
  scene:play(m.Create(colored_graph))
  scene:wait()
  scene:play(m.Create(graph))
  scene:remove(colored_graph)
  scene:wait()

  -- emphasize_non_definedness_at_0
  section('h = 0 gives 0/0', 328)
  local dot = m.Dot(s.graph_origin, { color = m.GREEN })
  local h_equals_0 = m.Tex('h', '=', '0', '?')
  h_equals_0:next_to(s.graph_origin, m.UR, m.LARGE_BUFF)
  for _, tex in ipairs({ 'h', '0' }) do h_equals_0:set_color_by_tex(tex, m.GREEN) end
  local arrow = m.Arrow(h_equals_0:get_left(), s.graph_origin, { color = m.WHITE })

  local new_expression = expression:copy()
  for _, h in ipairs(new_expression:get_parts_by_tex('h').submobjects) do
    local zero = m.Tex('0')
    zero:set_color(h:get_color())
    zero:set_height(h:get_height())
    zero:move_to(h)
    h:become(zero)
  end
  local rhs = m.Tex('=', '{\\, 0\\,', '\\over \\,', '0\\,}')
  rhs:set_color_by_tex('0', m.GREEN)
  rhs:next_to(new_expression, m.RIGHT)
  local equation = m.VGroup(new_expression, rhs)
  equation:next_to(expression, m.DOWN, m.LARGE_BUFF)

  local ud_brace = m.Brace(m.VGroup(rhs[2], rhs[3], rhs[4]), m.DOWN)
  local undefined = m.TexText('Undefined')
  undefined:next_to(ud_brace, m.DOWN)
  undefined:to_edge(m.RIGHT)

  scene:play(m.Write(h_equals_0, { run_time = 2 }))
  scene:play(m.Create(arrow), m.Create(dot))
  scene:wait()
  scene:play(m.ReplacementTransform(expression:copy(), new_expression))
  scene:wait()
  scene:play(m.Write(rhs))
  scene:wait()
  scene:play(m.GrowFromCenter(ud_brace), m.Write(undefined))
  scene:wait(2)
  local point_to_zero_group = m.VGroup(h_equals_0, arrow, dot)
  local plug_in_zero_group = m.VGroup(new_expression, rhs, ud_brace, undefined)

  -- draw_limit_point_hole
  section('The hole at h = 0', 337)
  local color = graph:get_color()
  local circle = m.Circle({ radius = 0.07, stroke_color = color, fill_color = m.BLACK, fill_opacity = 1 })
  circle:move_to(G.c2p(s, 0, 12))
  local colored_circle = circle:copy():set_stroke(m.YELLOW):set_fill(nil, 0)
  scene:play(m.GrowFromCenter(circle))
  scene:wait()
  scene:play(m.Create(colored_circle))
  local flash = circle:copy():set_fill(nil, 0)
  scene:play(m.Create(flash))
  scene:remove(flash, colored_circle)
  scene:play(circle:animate():scale(0.3), { run_time = 2, rate_func = m.wiggle })
  scene:wait()
  local limit_point_hole = circle

  -- show_limit
  section('The output approaches 12', 345)
  local ed_group = G.get_epsilon_delta_group(s, s.big_delta)
  local left_v_line, right_v_line = ed_group.delta_lines[1], ed_group.delta_lines[2]
  local bottom_h_line, top_h_line = ed_group.epsilon_lines[1], ed_group.epsilon_lines[2]
  ed_group.delta_lines:save_state()
  ed_group.epsilon_lines:save_state()

  local in_brace = m.Brace(ed_group.input_range, m.UP)
  local brace_text = in_brace:get_text('Inputs around 0', { buff = m.SMALL_BUFF })
  brace_text:add_background_rectangle()
  brace_text:shift(m.RIGHT)

  local limit_point_hole_copy = limit_point_hole:copy():set_stroke(m.YELLOW)
  local h_zero_hole = limit_point_hole_copy:copy():move_to(s.graph_origin)
  ed_group.input_range:add(h_zero_hole)
  ed_group.output_range:add(limit_point_hole_copy)

  -- Show range around 0
  scene:play(m.FadeOut(plug_in_zero_group), m.FadeOut(m.VGroup(h_equals_0, arrow)))
  scene:play(m.GrowFromCenter(in_brace), m.Write(brace_text), m.ReplacementTransform(dot, ed_group.input_range))
  scene:add(h_zero_hole)
  scene:wait()
  scene:play(m.ReplacementTransform(ed_group.input_range:copy(), ed_group.output_range, { run_time = 2 }))
  scene:remove(limit_point_hole)

  -- Show approaching
  scene:play(m.FadeOut(in_brace), m.FadeOut(brace_text))
  for _, pair in ipairs({ { right_v_line, top_h_line }, { left_v_line, bottom_h_line } }) do
    local v_line, h_line = pair[1], pair[2]
    scene:play(m.Create(v_line), m.Create(h_line))
    scene:wait()
    scene:play(v_line:animate():move_to(G.c2p(s, 0, 0), m.DOWN), h_line:animate():move_to(G.c2p(s, 0, s.func(0))),
      { run_time = 3 })
    scene:play(m.VGroup(h_line, v_line):animate():set_stroke(m.GREY, 2))
  end
  scene:wait()

  -- Write limit
  section('The limit is 12', 363)
  limit:next_to(expression, m.LEFT)
  local lim_rhs = m.Tex('=', '12')
  lim_rhs:next_to(expression, m.RIGHT)
  local twelve_copy = lim_rhs[2]:copy()
  scene:play(m.Write(m.VGroup(limit, lim_rhs)))
  scene:wait()
  scene:play(twelve_copy:animate():next_to(top_h_line, m.RIGHT))
  scene:wait()

  -- skeptic_asks
  section('What exactly do you mean by approach?', 369)
  local randy = m.Randolph()
  randy:scale(0.9)
  randy:to_edge(m.DOWN)
  scene:play(m.FadeIn(randy))
  scene:play(m.PiCreatureSays(randy, "What exactly do you \\\\ mean by “approach”",
    { target_mode = 'sassy', fill_opacity = 1 }))
  scene:remove(twelve_copy)
  scene:play(randy:animate():look(m.DOWN))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.RemovePiCreatureBubble(randy, { target_mode = 'pondering', look_at = limit_point_hole }))
  scene:play(m.Restore(ed_group.delta_lines), m.Restore(ed_group.epsilon_lines),
    { rate_func = m.there_and_back, run_time = 5 })
  scene:play(m.Blink(randy))
  scene:play(m.FadeOut(randy))

  -- show_epsilon_delta_intuition
  section('Ranges of inputs and outputs', 390)
  local input_range_brace_group = m.VGroup(in_brace, brace_text)
  scene:play(m.FadeOut(ed_group.epsilon_lines), m.FadeIn(input_range_brace_group))
  ed_group.epsilon_lines:restore()
  scene:wait()
  scene:play(m.Restore(ed_group.delta_lines, { run_time = 2 }))
  scene:play(m.FadeOut(input_range_brace_group))
  scene:play(m.ReplacementTransform(ed_group.input_range:copy(), ed_group.output_range, { run_time = 2 }))
  scene:wait()
  scene:play(m.GrowFromCenter(ed_group.epsilon_lines[1]), m.GrowFromCenter(ed_group.epsilon_lines[2]))
  local swings = {}
  for i = 1, 2 do
    local copy = ed_group.epsilon_lines[i]:copy():set_stroke(m.GREY, 2)
    swings[i] = copy
    scene:add(copy)
  end
  scene:play(swings[1]:animate():move_to(G.c2p(s, 0, s.func(0))),
    swings[2]:animate():move_to(G.c2p(s, 0, s.func(0))), { run_time = 3, rate_func = m.there_and_back })
  scene:remove(swings[1], swings[2])
  scene:wait()

  section('Shrinking the input range', 402)
  local holes = m.VGroup(table.remove(ed_group.input_range.submobjects), table.remove(ed_group.output_range.submobjects))
  holes:save_state()
  scene:add(holes)
  G.animate_change(scene, s, ed_group, s.small_delta, {
    run_time = 8, rate_func = m.smooth,
    added_anims = { holes[1]:animate({ run_time = 8 }):scale(0.5), holes[2]:animate({ run_time = 8 }):scale(0.5) },
  })
  scene:wait()

  s.graph, s.expression, s.limit, s.rhs, s.ed_group, s.holes = graph, expression, limit, lim_rhs, ed_group, holes
  s.limit_point_hole = limit_point_hole
  return s
end

return P
