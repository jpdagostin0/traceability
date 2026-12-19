-- ChainRuleIntuition: ThreeLinesChainRule (chapter 4) for t, 3t and
-- e^(3t): three number lines with a marker each, and a nudge dt to t
-- nudging 3t by d(3t), which nudges e^(3t) by d(e^(3t)).
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local line_configs = {
  { func = function(t) return t end, func_label = 't', triangle_color = m.WHITE, center_y = 3,
    x_min = 0, x_max = 3, numbers_to_show = { 0, 1, 2, 3 }, tick_frequency = 1 },
  { func = function(t) return 3 * t end, func_label = '3t', triangle_color = m.GREEN, center_y = 0.5,
    x_min = 0, x_max = 3, numbers_to_show = { 0, 1, 2, 3 }, tick_frequency = 1 },
  { func = function(t) return math.exp(3 * t) end, func_label = 'e^{3t}', triangle_color = m.BLUE,
    center_y = -2, x_min = 0, x_max = 10, numbers_to_show = { 0, 3, 6, 9 }, tick_frequency = 1 },
}
local line_width, triangle_height = 8, 0.25
local example_x, start_x, max_x, min_x, dx = 0.4, 0.4, 0.6, 0.2, 0.1

local function get_number_line(c)
  local line = m.NumberLine({ x_range = { c.x_min, c.x_max, c.tick_frequency }, length = line_width,
    color = m.GREY })
  line:add_numbers(c.numbers_to_show, { include_zero = true })
  line:shift(m.UP * c.center_y)
  line:to_edge(m.LEFT, m.LARGE_BUFF)
  return line
end

local function get_line_label(line, x, c)
  local triangle = m.RegularPolygon(3, { start_angle = -math.pi / 2, fill_color = c.triangle_color,
    fill_opacity = 0.75, stroke_width = 0 })
  triangle:set_height(triangle_height)
  triangle:move_to(line:n2p(c.func(x)), m.DOWN)
  local label = m.Tex(c.func_label)
  label:next_to(triangle, m.UP, m.SMALL_BUFF, m.LEFT)
  label:set_color(c.triangle_color)
  return m.VGroup(triangle, label)
end

return function(scene)
  scene:section('Nudging t, 3t and e^(3t)', { source = 568 })
  scene:clear()
  local lines, labels = m.VGroup(), m.VGroup()
  for _, c in ipairs(line_configs) do
    local line = get_number_line(c)
    lines:add(line)
    labels:add(get_line_label(line, start_x, c))
  end
  local x_val = start_x

  local function animate_x_change(target_x, run_time)
    local from = x_val
    local function labels_at(x)
      local g = m.VGroup()
      for i, c in ipairs(line_configs) do g:add(get_line_label(lines[i], x, c)) end
      return g
    end
    if run_time == 0 then
      labels:become(labels_at(target_x))
    else
      scene:play(m.UpdateFromAlphaFunc(labels, function(g, alpha)
        g:become(labels_at(from + (target_x - from) * alpha))
      end, { run_time = run_time or 2 }))
    end
    x_val = target_x
  end

  -- introduce_line_group (the video cuts in after it)
  scene:force_skipping()
  for i = 1, lines:len() do scene:play(m.Write(lines[i], { run_time = 2 })) end
  scene:wait()
  local last_label = labels[1]:copy()
  last_label:to_corner(m.UL)
  last_label:set_opacity(0)
  for i = 1, labels:len() do
    scene:play(m.ReplacementTransform(last_label:copy(), labels[i]))
    scene:wait()
    last_label = labels[i]
  end
  for _, x in ipairs({ max_x, min_x, start_x }) do animate_x_change(x, 1) end
  scene:wait()
  scene:revert_to_original_skipping_status()
  scene:add(lines, labels)

  -- nudge_x
  local function value_points()
    local out = {}
    for i, c in ipairs(line_configs) do out[i] = lines[i]:n2p(c.func(x_val)) end
    return out
  end
  local starts = value_points()
  x_val = example_x + dx
  local ends = value_points()
  x_val = example_x
  local nudge_lines, braces = m.VGroup(), m.VGroup()
  for i, c in ipairs(line_configs) do
    local nudge_line = m.Line(starts[i], ends[i])
    nudge_line:set_stroke(c.triangle_color, 6)
    local brace = m.Brace(nudge_line, m.DOWN)
    brace:set_color(c.triangle_color)
    local text = #c.func_label == 1 and ('d' .. c.func_label) or ('d(' .. c.func_label .. ')')
    local label = brace:get_tex(text)
    label:set_color(c.triangle_color)
    nudge_lines:add(nudge_line)
    braces:add(m.VGroup(brace, label))
    lines[i]:remove(lines[i].numbers)
  end
  scene:play(m.FadeIn(nudge_lines), m.FadeIn(braces))
  scene:wait()
  for _ = 1, 3 do
    animate_x_change(example_x + dx, 2)
    animate_x_change(example_x, 2)
  end
  scene:wait()
end
