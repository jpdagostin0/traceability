-- AddTwoFunctions: f + g is built output by output: each value of g stacks on the value of f.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local function get_sum_definition(input)
  local function inp() return input:copy() end
  local result = m.VGroup(m.Tex('(f+g)'), m.Tex('('), inp(), m.Tex(')'), m.Tex('='), m.Tex('f('), inp(),
    m.Tex(')'), m.Tex('+'), m.Tex('g('), inp(), m.Tex(')'))
  result:arrange(m.RIGHT, 0.08)
  result[1]:set_color(C.GRAPH_COLORS[3])
  m.VGroup(result[6], result[8]):set_color(C.GRAPH_COLORS[1])
  m.VGroup(result[10], result[12]):set_color(C.GRAPH_COLORS[2])
  return result
end

local function decimal(x) return m.Tex(string.format('%.2f', x)) end

local function show_line_addition(scene, f_lines, g_lines, sum_lines)
  local targets, dots, dot_targets = m.VGroup(), m.VGroup(), m.VGroup()
  for i, f_line in ipairs(f_lines) do
    local g_line = g_lines[i]
    local align_perfectly = f_line:get_end()[2] * g_line:get_end()[2] > 0
    local dot = m.Dot(g_line:get_end(), { radius = 0.07 })
    local target = g_line:copy()
    target:shift(f_line:get_end() - g_line:get_start())
    local dot_target = m.Dot(target:get_end())
    if not align_perfectly then target:shift(m.RIGHT * C.LINE_TO_LINE_BUFF) end
    targets:add(target)
    dots:add(dot)
    dot_targets:add(dot_target)
  end
  local color = sum_lines[1]:get_color()
  dots:set_color(color)
  dot_targets:set_color(color)
  scene:play(m.Create(dots))
  local kwargs = #f_lines == 1 and {} or { lag_ratio = 0.5, run_time = 3 }
  scene:play(m.Transform(m.VGroup(unpack(g_lines)), targets, kwargs), m.Transform(dots, dot_targets, kwargs))
  scene:wait()
end

local function slice(group, from)
  local out = {}
  for i = from, #group.submobjects do out[#out + 1] = group[i] end
  return out
end

return function(scene)
  scene:section('Adding two functions', { source = 139 })
  local fg = C.function_graph_scene(scene)
  local f_graph = C.get_function_graph(fg)
  local g_graph = C.get_function_graph(fg)
  local function sum_func(x) return f_graph.func(x) + g_graph.func(x) end
  local sum_graph = C.get_function_graph(fg, sum_func, { animate = false })
  scene:remove(sum_graph)
  local f_label = C.label_graph(fg, f_graph)
  local g_label = C.label_graph(fg, g_graph)

  local f_lines = C.get_output_lines(fg, f_graph)
  local g_lines = C.get_output_lines(fg, g_graph)
  local sum_lines = C.get_output_lines(fg, sum_graph, { nudge = false })

  local curr_x_point = f_lines[1]:get_start()
  local sum_def = get_sum_definition(decimal(curr_x_point[1]))
  sum_def:to_corner(m.UL)
  local arrow = m.Arrow(sum_def[3]:get_bottom(), curr_x_point, { color = m.WHITE })
  local prefix = sum_def[1]
  local rect = m.BackgroundRectangle(sum_def)
  local brace = m.Brace(prefix)
  local brace_text = m.TexText('New function'):next_to(brace, m.DOWN):shift_onto_screen()
  local brace_group = m.VGroup(brace, brace_text)

  scene:play(m.Write(prefix, { run_time = 2 }), m.FadeIn(brace_group))
  scene:wait()
  scene:section('Output by output', { source = 153 })
  C.add_lines(fg, f_lines)
  C.add_lines(fg, g_lines)
  scene:play(m.FadeOut(f_graph), m.FadeOut(g_graph))
  scene:wait()
  scene:play(m.FadeOut(brace_group))
  scene:play(m.FadeIn(rect), m.Transform(f_label, m.VGroup(sum_def[2], sum_def[3], sum_def[4], sum_def[5],
    sum_def[6], sum_def[7], sum_def[8])), m.Transform(g_label, m.VGroup(sum_def[9], sum_def[10], sum_def[11],
    sum_def[12])))
  scene:remove(f_label, g_label)
  scene:add(sum_def)
  scene:play(m.Create(arrow))

  show_line_addition(scene, { f_lines[1] }, { g_lines[1] }, { sum_lines[1] })
  scene:wait()

  curr_x_point = f_lines[2]:get_start()
  local new_sum_def = get_sum_definition(decimal(curr_x_point[1]))
  new_sum_def:to_corner(m.UL)
  local new_arrow = m.Arrow(sum_def[3]:get_bottom(), curr_x_point, { color = m.WHITE })
  scene:play(m.Transform(sum_def, new_sum_def), m.Transform(arrow, new_arrow))
  show_line_addition(scene, { f_lines[2] }, { g_lines[2] }, { sum_lines[2] })
  scene:wait()

  scene:section('At every input x', { source = 165 })
  local final_sum_def = get_sum_definition(m.Tex('x'))
  final_sum_def:to_corner(m.UL)
  scene:play(m.FadeOut(rect), m.Transform(sum_def, final_sum_def), m.FadeOut(arrow))
  show_line_addition(scene, slice(f_lines, 3), slice(g_lines, 3), slice(sum_lines, 3))
  scene:play(m.Create(sum_graph))
end
