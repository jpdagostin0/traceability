-- ThreeLinesChainRule (a ReconfigurableScene): three number lines holding
-- x, x squared and sin(x squared); moving x moves the others, and a nudge
-- dx at x = 1.5 becomes d(x^2) = 2x dx on the second line and d(sin(x^2))
-- = cos(x^2) d(x^2) on the third. Calling x squared h makes the last step
-- the derivative of sine.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR = m.BLUE, m.GREEN

local CONFIG = {
  start_x = 0.5,
  max_x = 1,
  min_x = 0,
  top_x = 3,
  example_x = 1.5,
  dx = 0.1,
  line_width = 8,
  triangle_height = 0.25,
}

local function line_configs()
  return {
    { func = function(x) return x end, func_label = 'x', triangle_color = m.WHITE, center_y = 3,
      x_min = 0, x_max = 3, numbers_to_show = { 0, 1, 2, 3 } },
    { func = function(x) return x * x end, func_label = 'x^2', triangle_color = X_SQUARED_COLOR, center_y = 0.5,
      x_min = 0, x_max = 10, numbers_to_show = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } },
    { func = function(x) return math.sin(x * x) end, func_label = '\\sin(x^2)', triangle_color = SINE_COLOR,
      center_y = -2, x_min = -2, x_max = 2, numbers_to_show = { -2, -1, 0, 1, 2 } },
  }
end

local function get_number_line(config)
  local number_line = m.NumberLine({ x_range = { config.x_min, config.x_max, 0.25 }, length = CONFIG.line_width,
    color = m.GREY })
  number_line:add_numbers(config.numbers_to_show, { include_zero = true, font_size = 36 })
  number_line:shift(m.UP * config.center_y)
  number_line:to_edge(m.LEFT, m.LARGE_BUFF)
  return number_line
end

local function get_line_label(number_line, x, config)
  local triangle = m.RegularPolygon(3, { start_angle = -math.pi / 2, fill_color = config.triangle_color,
    fill_opacity = 0.75, stroke_width = 0 })
  triangle:set_height(CONFIG.triangle_height)
  triangle:move_to(number_line:number_to_point(config.func(x)), m.DOWN)
  local label_mob = m.Tex(config.func_label)
  label_mob:next_to(triangle, m.UP, m.SMALL_BUFF, m.LEFT)
  return m.VGroup(triangle, label_mob)
end

local function lerp(a, b, t) return a + (b - a) * t end

--- The labels follow x to `target_x` over `opts.run_time` (2).
local function animate_x_change(scene, s, target_x, opts)
  opts = opts or {}
  local start_x = s.x_val
  local anims = {
    m.UpdateFromAlphaFunc(s.labels, function(c, alpha)
      local x = lerp(start_x, target_x, alpha)
      for i, config in ipairs(s.configs) do c[i]:become(get_line_label(s.lines[i], x, config)) end
    end),
  }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  local run_time = opts.run_time or 2
  if run_time == 0 then
    -- manim's run_time = 0: the end state at once.
    for i, config in ipairs(s.configs) do s.labels[i]:become(get_line_label(s.lines[i], target_x, config)) end
  else
    anims[#anims + 1] = { run_time = run_time, rate_func = opts.rate_func }
    scene:play(unpack(anims))
  end
  if not (opts.rate_func and math.abs(opts.rate_func(1)) < 1e-9) then s.x_val = target_x end
end

local function wiggle_by_dx(scene, s)
  animate_x_change(scene, s, s.x_val + CONFIG.dx, { run_time = 1, rate_func = m.there_and_back })
end

local function introduce_line_group(scene, s)
  s.configs = line_configs()
  s.lines, s.labels = m.VGroup(), m.VGroup()
  for _, config in ipairs(s.configs) do
    local number_line = get_number_line(config)
    s.lines:add(number_line)
    s.labels:add(get_line_label(number_line, CONFIG.start_x, config))
  end
  s.x_val = CONFIG.start_x
  for _, line in ipairs(s.lines.submobjects) do
    scene:play(m.Write(line, { run_time = 2 }))
  end
  scene:wait()
  local last_label = s.labels[1]:copy()
  last_label:to_corner(m.UL)
  last_label:set_fill(nil, 0)
  for _, label in ipairs(s.labels.submobjects) do
    scene:play(m.ReplacementTransform(last_label:copy(), label))
    scene:wait()
    last_label = label
  end
  scene:add(s.labels)
  for _, x in ipairs({ CONFIG.max_x, CONFIG.min_x, CONFIG.start_x }) do
    animate_x_change(scene, s, x, { run_time = 1 })
  end
  scene:wait()
end

local function draw_function_arrows(scene, s)
  local lines = s.lines
  local labels = m.VGroup(m.Tex('(\\dots)^2', { color = X_SQUARED_COLOR }), m.Tex('\\sin(\\dots)', { color = SINE_COLOR }))
  local arrows = m.VGroup()
  for k, subset in ipairs({ m.VGroup(lines[1], lines[2]), m.VGroup(lines[2], lines[3]) }) do
    local label = labels[k]
    local arrow = m.Arc({ start_angle = math.pi / 3, angle = -2 * math.pi / 3 })
    arrow:add_tip()
    arrow:set_color(label:get_color())
    arrow:next_to(subset)
    arrows:add(arrow)
    label:next_to(arrow, m.RIGHT)
    scene:play(m.Create(arrow), m.Write(label))
    scene:wait()
  end
  s.arrows, s.arrow_labels = arrows, labels
end

local function talk_through_movement(scene, s)
  local labels = s.labels
  animate_x_change(scene, s, CONFIG.top_x, { run_time = 4 })
  scene:wait()
  for _, label in ipairs({ labels[1], labels[2] }) do
    local oval = m.Circle({ color = m.YELLOW })
    oval:replace(label, nil, true)
    oval:scale(2.5)
    oval:move_to(label:get_bottom())
    scene:play(m.Create(oval))
    scene:wait()
    scene:play(m.FadeOut(oval))
  end
  scene:section('sin(9)', { source = 586 })
  local sine_text = m.Tex('\\sin(9) \\approx 0.412')
  sine_text:move_to(labels[3][2])
  sine_text:to_edge(m.DOWN)
  local sine_arrow = m.Arrow(sine_text:get_top(), labels[3][1]:get_bottom(), { buff = m.SMALL_BUFF, color = m.YELLOW })
  scene:play(m.FadeIn(sine_text), m.Create(sine_arrow))
  scene:wait(2)
  scene:play(m.FadeOut(sine_text), m.FadeOut(sine_arrow))
  animate_x_change(scene, s, CONFIG.example_x, { run_time = 3 })
end

--- Label texts of the second and third lines (x^2 or h) and the pieces
--- that name them.
local function brace_text(label, color, brace)
  local text = brace:get_text(#label == 1 and ('$d' .. label .. '$') or ('$d(' .. label .. ')$'), { color = color })
  text:next_to(brace, m.DOWN, m.SMALL_BUFF)
  return text
end

local function dsine_value_for(inner, dsine_text)
  local v = m.TexText('$=\\cos(' .. inner .. ')$', '$d' .. (#inner == 1 and inner or ('(' .. inner .. ')')) .. '$')
  v:next_to(dsine_text)
  return v
end

local function nudge_x(scene, s)
  local lines, labels = s.lines, s.labels
  local function value_points()
    local out = {}
    for i = 1, 3 do out[i] = labels[i][1]:get_bottom() end
    return out
  end
  local starts = value_points()
  animate_x_change(scene, s, CONFIG.example_x + CONFIG.dx, { run_time = 0 })
  local ends = value_points()
  animate_x_change(scene, s, CONFIG.example_x, { run_time = 0 })

  local nudge_lines, braces, numbers = m.VGroup(), m.VGroup(), m.VGroup()
  for i, config in ipairs(s.configs) do
    local color = config.triangle_color
    local nudge_line = m.Line(starts[i], ends[i])
    nudge_line:set_stroke(color, 6)
    local brace = m.Brace(nudge_line, m.DOWN)
    brace:set_color(color)
    local label = brace_text(config.func_label, color, brace)
    local group = m.VGroup(brace, label)
    group.brace, group.label = brace, label
    lines[i]:add(nudge_line)
    nudge_lines:add(nudge_line)
    braces:add(group)
    numbers:add(lines[i].numbers)
    lines[i]:remove(lines[i].numbers)
  end
  local dx_brace, dx_squared_brace, dsine_brace = braces[1], braces[2], braces[3]
  local x_value_label = m.Tex('=' .. CONFIG.example_x)
  x_value_label:next_to(labels[1][2], m.RIGHT)
  local dx_squared_value = m.Tex('= 2x\\,dx ', '\\\\ = 2(' .. CONFIG.example_x .. ')dx')
  dx_squared_value:shift(dx_squared_brace.label:get_right() + m.RIGHT * m.MED_SMALL_BUFF - dx_squared_value[1]:get_left())
  local dsine_value = dsine_value_for('x^2', dsine_brace.label)
  local less_than_zero = m.Tex('<0')
  less_than_zero:next_to(dsine_brace.label)

  scene:play(m.FadeOut(numbers))
  local grow = { m.GrowFromCenter(dx_brace) }
  for _, l in ipairs(nudge_lines.submobjects) do grow[#grow + 1] = m.Create(l) end
  animate_x_change(scene, s, CONFIG.example_x + CONFIG.dx, { run_time = 1, added_anims = grow })
  animate_x_change(scene, s, CONFIG.example_x)
  scene:wait()
  scene:section('Start at x = 1.5', { source = 601 })
  scene:play(m.Write(x_value_label))
  scene:wait()
  scene:section('d(x squared)', { source = 608 })
  scene:play(m.FocusOn(dx_squared_brace))
  scene:play(m.Write(dx_squared_brace))
  wiggle_by_dx(scene, s)
  scene:wait()
  for _, part in ipairs(dx_squared_value.submobjects) do
    scene:play(m.Write(part))
    scene:wait()
  end
  scene:play(m.FadeOut(dx_squared_value))
  scene:wait()

  -- replace_x_squared_with_h (the third brace and its value come along
  -- unseen, as in the original).
  scene:section('Call x squared h', { source = 631 })
  local function relabel(inner, outer, third_shown)
    s.configs[2].func_label = inner
    s.configs[3].func_label = outer
    local anims = {}
    for i = 2, 3 do
      anims[#anims + 1] = m.Transform(labels[i], get_line_label(lines[i], s.x_val, s.configs[i]))
      local text = brace_text(s.configs[i].func_label, s.configs[i].triangle_color, braces[i].brace)
      if i == 2 or third_shown then
        anims[#anims + 1] = m.Transform(braces[i].label, text)
      else
        braces[i].label:become(text)
      end
    end
    return anims
  end
  local shown_value = dsine_value_for('h', dsine_brace.label)
  local anims = relabel('h', '\\sin(h)', false)
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:wait()
  scene:section('d sine of h', { source = 642 })
  scene:play(m.GrowFromCenter(dsine_brace.brace), m.Write(dsine_brace.label))
  -- discuss_dsine_sign
  wiggle_by_dx(scene, s)
  scene:wait()
  scene:section('A negative change', { source = 655 })
  animate_x_change(scene, s, CONFIG.example_x + CONFIG.dx, { run_time = 2 })
  scene:wait()
  scene:play(m.Write(less_than_zero))
  animate_x_change(scene, s, CONFIG.example_x, { run_time = 2 })
  scene:wait()
  scene:play(m.FadeOut(less_than_zero))
  scene:wait()
  scene:section('cos(h) dh', { source = 666 })
  shown_value:next_to(dsine_brace.label)
  scene:play(m.Write(shown_value))
  scene:wait()
  scene:section('Unfold h back into x squared', { source = 679 })
  dsine_value = dsine_value_for('x^2', brace_text('\\sin(x^2)', SINE_COLOR, dsine_brace.brace))
  anims = relabel('x^2', '\\sin(x^2)', true)
  anims[#anims + 1] = m.Transform(shown_value, dsine_value)
  anims[#anims + 1] = { lag_ratio = 0.5, run_time = 3 }
  scene:play(unpack(anims))
  scene:wait()
  for _, part in ipairs(shown_value.submobjects) do
    scene:play(m.Indicate(part))
    scene:wait()
  end

  scene:section('d(x squared) is about 2x dx', { source = 691 })
  local two_x_dx = dx_squared_value[1]
  local dx_squared = shown_value[2]
  local two_x_dx_copy = m.Tex('2x', '\\,dx'):move_to(two_x_dx, m.RIGHT)
  scene:play(m.FocusOn(two_x_dx))
  scene:play(m.Write(two_x_dx))
  scene:play(two_x_dx_copy:animate():move_to(dx_squared, m.LEFT), dx_squared:animate():next_to(dx_squared, m.UP),
    { run_time = 2 })
  scene:play(m.FadeOut(dx_squared))
  for _, sub in ipairs(two_x_dx_copy.submobjects) do
    scene:play(m.Indicate(sub))
    scene:wait()
  end
  scene:wait(2)
  s.final_derivative = shown_value
end

local function give_example_of_meaning(scene, s)
  local words = m.TexText('For example,')
  local expression = m.Tex('\\cos(1.5^2)\\cdot 2(1.5)\\,dx')
  local group = m.VGroup(words, expression)
  group:arrange(m.DOWN, nil, { aligned_edge = m.LEFT })
  group:scale(0.8)
  group:to_edge(m.RIGHT)
  local arrow = m.Arrow(group:get_bottom(), s.final_derivative[1]:get_top(), { color = m.YELLOW })
  scene:play(m.FadeOut(s.arrows), m.FadeOut(s.arrow_labels))
  scene:play(m.FadeIn(group))
  scene:play(m.Create(arrow))
  scene:wait()
  wiggle_by_dx(scene, s)
  scene:wait()
end

return function(scene)
  scene:section('Three number lines', { source = 545 })
  scene:clear()
  local s = {}
  introduce_line_group(scene, s)
  scene:section('x squared, then sine', { source = 566 })
  draw_function_arrows(scene, s)
  scene:section('Move x up to 3', { source = 573 })
  talk_through_movement(scene, s)
  scene:section('Nudge x by dx', { source = 594 })
  nudge_x(scene, s)
  scene:section('For example, at 1.5', { source = 704 })
  give_example_of_meaning(scene, s)
end
