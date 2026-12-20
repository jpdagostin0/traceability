-- ShowInfiniteSum (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The step equals an infinite sum of cosines. The terms are walked through
-- one at a time; what an infinite sum means is shown first with numbers
-- (1 - 1/3 + 1/5 - ... = pi/4, partial sums closing in on a number line),
-- then with functions: many inputs at once, then single inputs.
local m = require 'manim'
local R = require 'parts.rods'
local floor, cos, PI = math.floor, math.cos, math.pi

local COLORS = R.COLORS

--- `get_axes_arrow_axes`: two step-sized axes with an arrow between them.
local function axes_arrow_axes()
  local function make()
    local a = m.Axes({ x_range = { 0, 1, 0.1 }, y_range = { -1.5, 1.5, 0.5 }, x_length = 4, y_length = 3,
      axis_config = { include_tip = false, stroke_width = 2 } })
    a.x_axis:add_numbers({ 0.5, 1 }, { font_size = 22 })
    a.y_axis:add_numbers({ -1, 1 }, { font_size = 22, direction = m.LEFT })
    return a
  end
  local axes1, axes2 = make(), make()
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local group = m.VGroup(axes1, arrow, axes2)
  group:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  return group
end

--- `get_infinite_sum`: 4/pi ( cos(1 pi x)/1 - cos(3 pi x)/3 + ... ).
local function infinite_sum()
  local s = m.Tex('{4 \\over \\pi}', '\\Big(', '{\\cos(1\\pi x) \\over 1}', '-', '{\\cos(3\\pi x) \\over 3}', '+',
    '{\\cos(5\\pi x) \\over 5}', '-', '{\\cos(7\\pi x) \\over 7}', '+', '\\cdots', '\\Big)', { display = true })
  local idx = { { 3 }, { 4, 5 }, { 6, 7 }, { 8, 9 } }
  s.terms = m.VGroup()
  for k, list in ipairs(idx) do
    local term = m.VGroup()
    for _, i in ipairs(list) do
      s[i]:set_color(COLORS[k])
      term:add(s[i])
    end
    s.terms:add(term)
  end
  s.dots, s.four_over_pi = s[11], s[1]
  return s
end

--- `get_step_func_definition`: = { 1 if x < 0.5, 0 if x = 0.5, -1 if x > 0.5.
local function step_def()
  local body = m.Tex('= \\begin{cases} 1 & \\text{if } x < 0.5 \\\\ 0 & \\text{if } x = 0.5 \\\\ -1 & '
    .. '\\text{if } x > 0.5 \\end{cases}', { display = true })
  return body
end

return function(scene)
  scene:section('An infinite sum of cosines', { source = 402 })
  scene:clear()
  -- add_equation
  local inf_sum = infinite_sum()
  local def = step_def()
  def:next_to(inf_sum, m.RIGHT)
  local equation = m.VGroup(inf_sum, def)
  equation:set_width(m.FRAME_WIDTH - 1)
  equation:center():to_edge(m.UP)
  scene:add(equation)

  -- add_graphs
  local aaa = axes_arrow_axes()
  aaa:next_to(equation, m.DOWN, 1.2)
  local axes1, axes2 = aaa[1], aaa[3]
  local tfg = R.step_graph(axes2, { color = m.WHITE })
  axes2:add(tfg)
  local n_terms = 50
  local sine_graphs, partial_sums = m.VGroup(), m.VGroup()
  for k = 1, n_terms do
    local n = 2 * k - 1
    if k <= 5 then
      sine_graphs:add(axes1:plot(function(x) return R.nth(n, x) end, { samples = 120 })
        :set_stroke(COLORS[k], 3))
    end
    partial_sums:add(axes1:plot(function(x) return R.partial(k, x) end, { samples = k < 10 and 120 or 240 })
      :set_stroke(COLORS[(k - 1) % 5 + 1], 0.5))
  end
  partial_sums[n_terms]:set_stroke(nil, 2)
  scene:add(aaa, partial_sums)

  -- show_to_infinity
  local arrow = m.Vector(m.RIGHT * 1.5)
  arrow:next_to(inf_sum.dots, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT)
  local words = m.TexText('Sum to $\\infty$')
  words:next_to(arrow, m.DOWN)
  scene:play(m.FadeIn(words, { shift = m.RIGHT }), m.GrowArrow(arrow))
  scene:wait()
  local inf_words = m.VGroup(arrow, words)

  -- walk_through_constants
  local rects = {}
  for k = 1, 4 do rects[k] = m.SurroundingRectangle(inf_sum.terms[k], { color = COLORS[k], stroke_width = 2 }) end
  local dots_rect = m.SurroundingRectangle(inf_sum.dots, { stroke_width = 2 })
  local curr_rect = rects[1]:copy()
  local curr = partial_sums[1]
  local rest = m.VGroup()
  for k = 2, n_terms do rest:add(partial_sums[k]) end
  scene:play(m.FadeOut(rest), m.FadeIn(curr_rect), curr:animate():set_stroke(nil, 3))
  for k = 2, 4 do
    scene:play(m.Transform(curr_rect, rects[k]), m.FadeIn(sine_graphs[k]))
    local ps = partial_sums[k]:copy():set_stroke(nil, 3)
    scene:play(curr:animate():set_stroke(nil, 0.5), m.ReplacementTransform(sine_graphs[k], ps))
    scene:remove(partial_sums[k])
    partial_sums.submobjects[k] = ps
    curr = ps
  end
  local flashes = {}
  for k = 5, n_terms do
    scene:add(partial_sums[k])
    partial_sums[k]:set_stroke(nil, 0)
    flashes[#flashes + 1] = m.UpdateFromAlphaFunc(partial_sums[k], function(mob, a)
      mob:set_stroke(nil, 3 * m.there_and_back(a) + 0.5 * a)
    end)
  end
  flashes[#flashes + 1] = { run_time = 3, lag_ratio = 0.2 }
  scene:play(m.Transform(curr_rect, dots_rect), curr:animate():set_stroke(nil, 0.5), m.LaggedStart(unpack(flashes)))
  scene:play(partial_sums[n_terms]:animate():set_stroke(nil, 2))
  scene:play(m.FadeOut(curr_rect), m.ShowCreationThenDestruction(m.SurroundingRectangle(inf_sum.four_over_pi)))
  scene:wait()

  -- ask_about_infinite_sum
  scene:section('What does an infinite sum mean?', { source = 426 })
  local randy = m.Randolph({ height = 1.5 })
  randy:change_mode('confused')
  local question = m.TexText('What$\\dots$\\\\ does this mean?'):scale(0.7)
  question:next_to(inf_words, m.LEFT)
  randy:next_to(question, m.DOWN, m.MED_SMALL_BUFF, m.RIGHT)
  scene:play(m.FadeIn(question))
  scene:play(m.FadeIn(randy))
  scene:play(m.Blink(randy), m.ShowCreationThenDestruction(m.SurroundingRectangle(words, { color = m.YELLOW,
    stroke_width = 1 })))
  scene:wait()
  scene:play(m.FadeOut(randy), m.FadeOut(question))

  -- show_inf_sum_of_numbers
  scene:section('An infinite sum of numbers', { source = 433 })
  local graph_group = m.VGroup(aaa, partial_sums)
  local number_line = m.NumberLine({ x_range = { 0, 1, 0.1 }, unit_size = 8, color = m.GREY_B })
  number_line:move_to(m.DOWN * 2)
  number_line:add_numbers({ 0, 0.5, 1 }, { font_size = 26 })
  local num_sum = m.Tex('{1 \\over 1}', '-{1 \\over 3}', '+{1 \\over 5}', '-{1 \\over 7}', '+{1 \\over 9}',
    '-{1 \\over 11}', '+\\cdots', '= {\\pi \\over 4}', { display = true })
  num_sum:move_to(m.UP)
  local copies = {}
  for k = 1, 4 do copies[#copies + 1] = m.TransformFromCopy(inf_sum.terms[k], num_sum[k]) end
  scene:play(m.FadeOut(graph_group, { shift = m.DOWN }), m.FadeIn(number_line, { shift = m.UP }), m.FadeOut(inf_words),
    m.TransformFromCopy(inf_sum.dots, m.VGroup(num_sum[5], num_sum[6], num_sum[7])), equation:animate():set_opacity(0.5),
    unpack(copies))
  scene:play(m.Write(num_sum[8]))

  -- Show sums
  local sums, acc = {}, 0
  for j = 1, 500 do
    acc = acc + ((j % 2 == 1) and 1 or -1) / (2 * j - 1)
    sums[j] = acc
  end
  local value = m.ValueTracker(1)
  local count = m.ValueTracker(1)
  local tip = m.always_redraw(function()
    local p = number_line:n2p(value:get_value())
    return m.Polygon(p + m.vec(0, 0.05, 0), p + m.vec(-0.12, 0.27, 0), p + m.vec(0.12, 0.27, 0),
      { fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
  end)
  local decimal = m.always_redraw(function()
    return m.DecimalNumber(value:get_value(), { num_decimal_places = 6 }):next_to(number_line:n2p(value:get_value()),
      m.UP, 0.35)
  end)
  local braces = {}
  for n = 1, 7 do
    local g = m.VGroup()
    for i = 1, n do g:add(num_sum[i]) end
    braces[n] = m.Brace(g, m.DOWN)
  end
  local brace = braces[1]:copy()
  local term_count = m.always_redraw(function()
    local c = floor(count:get_value() + 0.5)
    local g = m.VGroup(m.Integer(c, { color = m.YELLOW }), m.TexText(c == 1 and 'term' or 'terms'))
    g:arrange(m.RIGHT, 0.15)
    return g:next_to(brace, m.DOWN)
  end)
  local pi_tip = m.Polygon(number_line:n2p(PI / 4) + m.vec(0, -0.05, 0), number_line:n2p(PI / 4) + m.vec(-0.12, -0.27, 0),
    number_line:n2p(PI / 4) + m.vec(0.12, -0.27, 0), { fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
  local pi_label = m.Tex('{\\pi \\over 4} = 0.7854', { display = true }):scale(0.8)
  pi_label:next_to(pi_tip, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  scene:play(m.LaggedStartMap(m.FadeIn, m.VGroup(brace, tip, decimal, term_count)), m.FadeIn(pi_tip), m.FadeIn(pi_label))
  local marks = m.VGroup()
  local function leave_mark(v)
    local p = number_line:n2p(v)
    local tick = m.Line(p + m.vec(0, -0.1, 0), p + m.vec(0, 0.1, 0), { color = m.BLUE, stroke_width = 2 })
    marks:add(tick)
    scene:add(tick)
    return tick
  end
  for n = 2, 7 do
    count:set_value(n)
    scene:play(m.Transform(brace, braces[n]), m.ChangeValue(value, sums[n]))
    leave_mark(sums[n])
    scene:wait()
  end
  for n = 8, 15 do
    value:set_value(sums[n])
    count:set_value(n)
    leave_mark(sums[n])
    scene:wait(0.5)
  end
  -- The rest of the 500 partial sums, faster and faster.
  local many = m.always_redraw(function()
    local upto = floor(count:get_value())
    local g = m.VGroup()
    for n = 16, math.min(upto, 500), (upto > 60 and 3 or 1) do
      local p = number_line:n2p(sums[n])
      g:add(m.Line(p + m.vec(0, -0.1, 0), p + m.vec(0, 0.1, 0), { color = m.BLUE, stroke_width = 2 }))
    end
    return g
  end)
  scene:add(many)
  scene:play(m.UpdateFromAlphaFunc(value, function(mob, a)
    mob:set_value(sums[15 + floor(a * 485 + 0.5)])
  end), m.ChangeValue(count, 500), { run_time = 10, rate_func = m.smooth })
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(num_sum, brace, decimal, term_count, tip, number_line, marks, many,
    pi_tip, pi_label), { lag_ratio = 0.3 }))
  scene:play(m.FadeInFromDown(graph_group), equation:animate():set_opacity(1))

  -- show_many_inputs_in_parallel
  scene:section('Many inputs in parallel', { source = 470 })
  local inputs = {}
  for i = 0, 20 do inputs[#inputs + 1] = i / 20 end
  local n_tracker = m.ValueTracker(1)
  local function dot_at(x)
    local y = R.partial(floor(n_tracker:get_value()), x)
    return axes1:c2p(x, y)
  end
  local dots = m.always_redraw(function()
    local g = m.VGroup()
    for i, x in ipairs(inputs) do
      local p = dot_at(x)
      g:add(m.Line(axes1:c2p(x, 0), p, { stroke_width = 1 }))
      g:add(m.Dot(p, { radius = 0.04, color = m.interpolate_color(m.BLUE, m.YELLOW, (i - 1) / 20) }))
    end
    return g
  end)
  scene:play(m.FadeOut(partial_sums), m.FadeIn(dots))
  scene:play(m.ChangeValue(n_tracker, 100), { run_time = 3 })
  local input = m.ValueTracker(0.2)
  local ps_tracker = m.ValueTracker(1)
  local single = m.always_redraw(function()
    local x = input:get_value()
    local p = axes1:c2p(x, R.partial(floor(ps_tracker:get_value() + 0.5), x))
    return m.VGroup(m.Line(axes1:c2p(x, 0), p, { stroke_width = 1 }), m.Dot(p, { radius = 0.06, color = m.BLUE }))
  end)
  scene:add(single)
  scene:play(m.FadeOut(dots))

  -- follow_single_inputs
  scene:section('Follow a single input', { source = 475 })
  local input_label = m.always_redraw(function()
    local x = input:get_value()
    return m.VGroup(m.Tex('x ='), m.DecimalNumber(x, { color = m.BLUE })):arrange(m.RIGHT, 0.12)
      :next_to(axes1:c2p(x, R.partial(1, x)), m.UR, m.SMALL_BUFF)
  end)
  scene:play(m.FadeIn(input_label, { shift = m.RIGHT }))
  local value_labels = m.VGroup()
  local term_braces = m.VGroup()
  for k = 1, 4 do
    local n = 2 * k - 1
    local b = m.Brace(inf_sum.terms[k], m.DOWN)
    term_braces:add(b)
    local sign = (k % 2 == 1) and 1 or -1
    value_labels:add(m.always_redraw(function()
      return m.DecimalNumber(sign / n * cos(PI * n * input:get_value())):scale(0.7):next_to(b, m.DOWN, m.SMALL_BUFF)
    end))
  end
  scene:play(m.LaggedStartMap(m.GrowFromCenter, term_braces), m.LaggedStartMap(m.FadeIn, value_labels))
  scene:wait()
  local curve = m.always_redraw(function()
    local k = floor(ps_tracker:get_value() + 0.5)
    return axes1:plot(function(x) return R.partial(k, x) end, { samples = k < 10 and 120 or 240 })
      :set_stroke(COLORS[(k - 1) % 5 + 1], 2)
  end)
  local n_label = m.always_redraw(function()
    local g = m.VGroup(m.TexText('Sum of'), m.Integer(floor(ps_tracker:get_value() + 0.5), { color = m.YELLOW }),
      m.TexText('waves'))
    return g:arrange(m.RIGHT, 0.15):next_to(axes1:c2p(0.5, 1), m.UR)
  end)
  local bv_rects = {}
  for n = 1, 4 do
    local g = m.VGroup()
    for i = 1, n do g:add(value_labels[i]) end
    bv_rects[n] = m.SurroundingRectangle(g, { color = m.BLUE, stroke_width = 1 })
  end
  local bv_rect = bv_rects[1]:copy()
  scene:play(m.FadeOut(input_label), m.FadeIn(n_label), m.FadeIn(bv_rect), m.FadeIn(curve))
  scene:wait()
  local function next_sum(opts) return m.ChangeValue(ps_tracker, floor(ps_tracker.value + 0.5) + 1, opts) end
  for i = 2, 4 do
    scene:play(m.Transform(bv_rect, bv_rects[i]), next_sum())
    scene:wait()
  end
  scene:play(m.FadeOut(bv_rect), next_sum())
  for _ = 1, 3 do scene:play(next_sum()) end
  scene:section('Inputs above one half', { source = 490 })
  scene:play(m.ChangeValue(input, 0.7))
  for _ = 1, 6 do scene:play(next_sum()) end
  scene:section('The input one half', { source = 497 })
  scene:play(m.ChangeValue(input, 0.5))
  for _ = 1, 40 do scene:play(next_sum({ run_time = 0.5 })) end
end
