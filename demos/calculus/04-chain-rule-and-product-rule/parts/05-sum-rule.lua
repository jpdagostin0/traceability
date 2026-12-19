-- SumRule (a GraphScene): f(x) = sin(x) + x^2 drawn by stacking the bars of
-- sine on the bars of the parabola; a nudge dx changes the sum by
-- d(sin(x)) + d(x^2), about cos(x) dx + 2x dx, so df/dx = cos(x) + 2x.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR, SUM_COLOR = m.BLUE, m.GREEN, m.YELLOW

local CONFIG = {
  x_labeled_nums = {},
  y_axis_label = '',
  x_max = 4,
  x_axis_width = m.FRAME_WIDTH,
  y_max = 3,
  graph_origin = m.DOWN * 2.5 + m.LEFT * 2.5,
  graph_label_x_value = 1.5,
  example_input = 0.5,
  dx = 0.05,
  v_lines_x_min = -1,
  v_lines_x_max = 2,
  graph_scale_factor = 2,
  tex_scale_factor = 0.8,
}

local function write_function(scene, s)
  local func_mob = m.Tex('f(x)', '=', '\\sin(x)', '+', 'x^2')
  func_mob:scale(CONFIG.tex_scale_factor)
  func_mob:set_color_by_tex('f(x)', SUM_COLOR)
  func_mob:set_color_by_tex('\\sin(x)', SINE_COLOR)
  func_mob:set_color_by_tex('x^2', X_SQUARED_COLOR)
  func_mob:to_corner(m.UL)
  scene:add(func_mob)
  s.func_mob = func_mob
end

local function add_graphs(scene, s)
  s.axes = m.GraphAxes(CONFIG)
  scene:add(s.axes)
  local axes = s.axes
  local sine_graph = axes:get_graph(math.sin, { color = SINE_COLOR, x_range = { -1, 4 } })
  local parabola = axes:get_graph(function(x) return x * x end, { color = X_SQUARED_COLOR, x_range = { -1, 4 }, clip = true })
  local sum_graph = axes:get_graph(function(x) return math.sin(x) + x * x end,
    { color = SUM_COLOR, x_range = { -1, 4 }, clip = true })
  local sine_label = axes:get_graph_label(sine_graph, '\\sin(x)',
    { x_val = CONFIG.graph_label_x_value, direction = m.UR, buff = 0 })
  sine_label:scale(CONFIG.tex_scale_factor)
  local parabola_label = axes:get_graph_label(parabola, 'x^2', { x_val = CONFIG.graph_label_x_value })
  parabola_label:scale(CONFIG.tex_scale_factor)
  local graphs = m.VGroup(sine_graph, parabola)
  local labels = m.VGroup(sine_label, parabola_label)
  for _, label in ipairs(labels.submobjects) do label:add_background_rectangle() end
  for i = 1, 2 do
    scene:play(m.Create(graphs[i]), m.Write(labels[i]))
  end
  scene:wait()

  local num_lines = (CONFIG.v_lines_x_max - CONFIG.v_lines_x_min) / CONFIG.dx
  local v_line_sets = {}
  for i = 1, 2 do
    v_line_sets[i] = axes:get_vertical_lines_to_graph(graphs[i], {
      x_min = CONFIG.v_lines_x_min, x_max = CONFIG.v_lines_x_max, num_lines = num_lines, stroke_width = 2,
    })
  end
  v_line_sets[1]:shift(m.RIGHT * 0.02)
  for _, v_lines in ipairs(v_line_sets) do
    scene:play(m.Create(v_lines))
  end
  scene:wait()
  local anims = {}
  for i = 1, v_line_sets[1]:len() do
    local l1, l2 = v_line_sets[1][i], v_line_sets[2][i]
    anims[#anims + 1] = l2:animate():move_to(l1:get_top(), m.DOWN)
  end
  anims[#anims + 1] = graphs:animate():fade()
  scene:play(unpack(anims))
  scene:wait()
  scene:play(m.Create(sum_graph))
  scene:wait()
  s.sum_graph, s.parabola, s.sine_graph = sum_graph, parabola, sine_graph
  s.graph_labels, s.v_line_sets = labels, v_line_sets
end

local function zoom_in_on_graph(scene, s)
  local graph_parts = m.VGroup(s.axes, s.sine_graph, s.parabola, s.sum_graph, s.v_line_sets[1], s.v_line_sets[2])
  graph_parts:generate_target()
  s.graph_labels:generate_target()
  local origin = CONFIG.graph_origin
  for _, mob in ipairs({ graph_parts, s.graph_labels }) do
    mob.target:scale(CONFIG.graph_scale_factor, { about_point = origin })
  end
  for _, label in ipairs(s.graph_labels.target.submobjects) do
    label:scale(1 / CONFIG.graph_scale_factor, { about_point = label:get_bottom() })
    label:shift_onto_screen()
  end
  scene:play(m.MoveToTarget(graph_parts), m.MoveToTarget(s.graph_labels))
  scene:wait()
end

--- A brace beside `line` towards `direction`, labelled `tex`, both backed.
local function line_brace(line, tex, direction)
  local brace = m.Brace(line, direction)
  brace:set_color(line:get_color())
  local text = brace:get_text('$' .. tex .. '$')
  text:scale(CONFIG.tex_scale_factor, { about_point = text:get_critical_point(-direction) })
  text:add_background_rectangle()
  return m.VGroup(brace, text)
end

--- Moves `line` and the brace group following it by `shift`.
local function move_with_brace(line, shift)
  local group = m.VGroup(line)
  if line.brace then group:add(line.brace) end
  return group:animate():shift(shift)
end

local function show_example_stacking(scene, s)
  local v_line_sets = s.v_line_sets
  local num_lines = v_line_sets[1]:len()
  local index = math.floor(num_lines / 2) + 1
  local example_v_lines = m.VGroup(v_line_sets[1][index], v_line_sets[2][index])
  local nudged_v_lines = m.VGroup(v_line_sets[1][index + 1], v_line_sets[2][index + 1])
  for _, line in ipairs(nudged_v_lines.submobjects) do line:save_state() end
  local sine_lines = m.VGroup(example_v_lines[1], nudged_v_lines[1])
  local parabola_lines = m.VGroup(example_v_lines[2], nudged_v_lines[2])
  local faders = m.VGroup()
  for _, set in ipairs(v_line_sets) do
    for _, line in ipairs(set.submobjects) do
      if line ~= example_v_lines[1] and line ~= example_v_lines[2] then faders:add(line) end
    end
  end
  local label_groups = {}
  for k, entry in ipairs({ { '', m.LEFT }, { '+dx', m.RIGHT } }) do
    local line = sine_lines[k]
    local dot = m.Dot(line:get_start(), { radius = 0.03, color = m.YELLOW })
    local label = m.Tex('x=' .. CONFIG.example_input .. entry[1])
    label:next_to(dot, m.DOWN + entry[2], m.MED_LARGE_BUFF)
    local arrow = m.Arrow(label:get_corner(m.UP - entry[2]), dot:get_center(),
      { buff = m.SMALL_BUFF, color = m.WHITE, tip_length = 0.1 })
    label_groups[k] = m.VGroup(label, arrow, dot)
  end
  local brace_specs = {
    { sine_lines[1], '\\sin(0.5)', m.LEFT },
    { sine_lines[2], '\\sin(0.5+dx)', m.RIGHT },
    { parabola_lines[1], '(0.5)^2', m.LEFT },
    { parabola_lines[2], '(0.5+dx)^2', m.RIGHT },
  }

  -- Look at example lines
  scene:play(example_v_lines:animate():set_stroke(nil, 4), faders:animate():fade(), m.Write(label_groups[1]))
  local homes = {}
  for i, line in ipairs(example_v_lines.submobjects) do homes[i] = line:get_center() end
  scene:wait()
  local spec = brace_specs[1]
  spec[1].brace = line_brace(spec[1], spec[2], spec[3])
  scene:play(m.GrowFromCenter(spec[1].brace[1]), m.Write(spec[1].brace[2]))
  scene:wait()
  local sine0, parabola0 = sine_lines[1], parabola_lines[1]
  scene:play(move_with_brace(sine0, m.UP + m.LEFT * 4),
    parabola0:animate():move_to(sine0:get_start(), m.DOWN))
  scene:wait()
  spec = brace_specs[3]
  spec[1].brace = line_brace(spec[1], spec[2], spec[3])
  scene:play(m.GrowFromCenter(spec[1].brace[1]), m.Write(spec[1].brace[2]))
  scene:wait()
  scene:play(move_with_brace(sine0, homes[1] - sine0:get_center()),
    move_with_brace(parabola0, homes[2] - parabola0:get_center()))

  -- Nudged lines
  scene:section('Nudge to 0.5 + dx', { source = 160 })
  local restores = { m.Write(label_groups[2]) }
  for _, line in ipairs(nudged_v_lines.submobjects) do
    restores[#restores + 1] = m.Transform(line, line.saved_state:copy():set_stroke(nil, 4))
  end
  scene:play(unpack(restores))
  scene:wait()
  for _, k in ipairs({ 2, 4 }) do
    spec = brace_specs[k]
    spec[1].brace = line_brace(spec[1], spec[2], spec[3])
    scene:play(m.GrowFromCenter(spec[1].brace[1]), m.Write(spec[1].brace[2]))
  end
  scene:wait()
  s.sine_lines, s.parabola_lines = sine_lines, parabola_lines
end

--- Dashed lines at the tops of `v_lines`, a brace between them labelled
--- with a copy of `target_tex`, which then moves into place.
local function show_difference(scene, v_lines, target_tex, added_tex)
  local distance = v_lines[2]:get_top()[2] - v_lines[1]:get_top()[2]
  local h_lines = m.VGroup(m.DashedLine(m.ORIGIN, m.RIGHT * 2, { stroke_width = 3 }),
    m.DashedLine(m.ORIGIN, m.RIGHT * 2, { stroke_width = 3 }))
  h_lines:arrange(m.DOWN, distance)
  h_lines:move_to(v_lines[2]:get_top(), m.UR)
  local brace = m.Brace(h_lines, m.LEFT)
  local brace_text = target_tex:copy()
  brace_text:next_to(brace, m.LEFT)
  scene:play(m.Create(h_lines))
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  local anims = { m.ReplacementTransform(brace_text:copy(), target_tex) }
  if added_tex then anims[#anims + 1] = m.Write(added_tex) end
  scene:play(unpack(anims))
  return m.VGroup(h_lines, brace, brace_text)
end

local function show_df(scene, s)
  local sine_lines, parabola_lines = s.sine_lines, s.parabola_lines
  local deriv_mob = m.Tex('df', '=', 'd(\\sin(x))', '+', 'd(x^2)')
  deriv_mob[1]:set_color(SUM_COLOR)
  deriv_mob[3]:set_color(SINE_COLOR)
  deriv_mob[5]:set_color(X_SQUARED_COLOR)
  deriv_mob:scale(CONFIG.tex_scale_factor)
  deriv_mob:next_to(s.func_mob, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  for _, part in ipairs(deriv_mob.submobjects) do part:add_background_rectangle() end

  local df_lines = show_difference(scene, parabola_lines, deriv_mob[1], deriv_mob[2])
  scene:wait()
  scene:section('d sine plus d x squared', { source = 184 })
  scene:play(m.FadeOut(df_lines))
  local p0, p1 = parabola_lines[1], parabola_lines[2]
  scene:play(move_with_brace(p0, m.UP * (p1:get_bottom()[2] - p0:get_bottom()[2])))
  s.d_sine_lines = show_difference(scene, sine_lines, deriv_mob[3], deriv_mob[4])
  s.d_x_squared_lines = show_difference(scene, parabola_lines, deriv_mob[5])
  scene:wait()
  s.deriv_mob = deriv_mob
end

local function expand_derivative(scene, s)
  local expanded_deriv = m.Tex('df', '=', '\\cos(x)', '\\,dx', '+', '2x', '\\,dx')
  expanded_deriv:set_color_by_tex('df', SUM_COLOR)
  m.VGroup(expanded_deriv[3], expanded_deriv[4]):set_color(SINE_COLOR)
  m.VGroup(expanded_deriv[6], expanded_deriv[7]):set_color(X_SQUARED_COLOR)
  expanded_deriv:scale(CONFIG.tex_scale_factor)
  expanded_deriv:next_to(s.deriv_mob, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local background_rect = m.BackgroundRectangle(expanded_deriv)

  local rearranged_deriv = m.Tex('{df \\over', 'dx}', '=', '\\cos(x)', '+', '2x')
  rearranged_deriv[1]:set_color(SUM_COLOR)
  rearranged_deriv[4]:set_color(SINE_COLOR)
  rearranged_deriv[6]:set_color(X_SQUARED_COLOR)
  rearranged_deriv:scale(CONFIG.tex_scale_factor)
  rearranged_deriv:move_to(expanded_deriv, m.UL)
  local deriv_target_indices = { 1, 3, 4, 2, 5, 6, 2 }

  scene:play(m.FadeIn(background_rect, { rate_func = m.squish_rate_func(m.smooth, 0.6, 1) }), m.Write(expanded_deriv))
  scene:wait()

  local function indicate(mob)
    scene:play(mob:animate({ rate_func = m.there_and_back }):set_color(m.YELLOW):scale(1.2))
  end
  local pairs = { { '\\cos(0.5)', s.d_sine_lines }, { '2(0.5)', s.d_x_squared_lines } }
  for k, pair in ipairs(pairs) do
    if k == 2 then scene:section('d of x squared is about 2x dx', { source = 223 }) end
    local group = pair[2]
    local old_label = group[3]
    local new_label = m.Tex(pair[1], 'dx')
    local pre_dx, dx = new_label[1], new_label[2]
    new_label:add_background_rectangle()
    new_label:scale(CONFIG.tex_scale_factor)
    new_label:move_to(old_label, m.RIGHT)
    pre_dx:set_color(old_label:get_color())
    dx:set_color(old_label:get_color())
    scene:play(m.FocusOn(old_label))
    indicate(old_label)
    scene:wait()
    scene:play(m.FadeOut(old_label))
    scene:play(m.FadeIn(new_label))
    scene:wait()
    indicate(dx)
    scene:wait()
    indicate(pre_dx)
    scene:wait()
  end
  scene:wait()
  scene:section('df over dx', { source = 232 })
  local anims = {}
  for i, j in ipairs(deriv_target_indices) do
    anims[#anims + 1] = m.Transform(expanded_deriv[i], rearranged_deriv[j], { path_arc = -math.pi / 2 })
  end
  scene:play(unpack(anims))
  scene:wait()
end

return function(scene)
  scene:section('f(x) = sin(x) + x squared', { source = 136 })
  scene:clear()
  local s = {}
  write_function(scene, s)
  add_graphs(scene, s)
  zoom_in_on_graph(scene, s)
  scene:section('Stacking at x = 0.5', { source = 149 })
  show_example_stacking(scene, s)
  scene:section('The change df', { source = 177 })
  show_df(scene, s)
  scene:section('d sine is about cos(x) dx', { source = 202 })
  expand_derivative(scene, s)
end
