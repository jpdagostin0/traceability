-- HowToReadNotation: reading d^2 f / dx^2. Two steps dx from an input of
-- x squared, the changes df1 and df2 they cause, their difference d(df),
-- about some constant times dx squared, and d(df) / (dx)^2 written as
-- d^2 f / dx^2.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local CONFIG = { x_max = 5, dx = 0.4, x = 2, graph_origin = m.DOWN * 2.5 + m.LEFT * 5 }

--- The step lines and braces for a step size `dx` (ReconfigurableScene
--- rebuilds them for each configuration).
local function steps(s, dx)
  local v_lines = {}
  for i = 0, 2 do
    local x = CONFIG.x + i * dx
    v_lines[i + 1] = m.DashedLine(s.axes:c2p(x, 0), s.axes:i2gp(x, s.graph), { color = m.WHITE })
  end
  local braces = {}
  for i = 1, 2 do
    local brace = m.Brace(m.VGroup(v_lines[i], v_lines[i + 1]), m.DOWN)
    brace.dx = m.Tex('dx')
    local max_width = 0.7 * brace:get_width()
    if brace.dx:get_width() > max_width then brace.dx:set_width(max_width) end
    brace.dx:next_to(brace, m.DOWN, m.SMALL_BUFF)
    braces[i] = brace
  end
  return v_lines, braces
end

local function add_graph(scene, s)
  s.axes = m.GraphAxes({ x_max = CONFIG.x_max, graph_origin = CONFIG.graph_origin })
  local o, u = s.axes:c2p(0, 0)[2], s.axes:c2p(0, 1)[2] - s.axes:c2p(0, 0)[2]
  s.graph = s.axes:get_graph(function(x) return x * x end,
    { x_range = { -1, CONFIG.x_max }, color = m.BLUE, clip = { -1, (m.FRAME_HEIGHT / 2 - o) / u } })
  -- manim's x_val 3.3 puts the label above the frame; shifted back on
  -- screen it slid onto the curve. Lower, it keeps its gap.
  local graph_label = s.axes:get_graph_label(s.graph, 'f(x)', { direction = m.LEFT, x_val = 3 })
  scene:add(s.axes, s.graph, graph_label)
end

local function take_two_steps(scene, s)
  local v_lines, braces = steps(s, CONFIG.dx)
  scene:play(m.Create(v_lines[1]))
  scene:wait()
  for i = 1, 2 do
    local brace = braces[i]
    scene:play(m.ReplacementTransform(m.VectorizedPoint(brace:get_corner(m.UL)), brace),
      m.Write(brace.dx, { run_time = 1 }))
    scene:play(m.Create(v_lines[i + 1]))
  end
  scene:wait()
  s.v_lines, s.braces = v_lines, braces
end

--- transition_to_alt_config(dx = ...): everything built from the step size
--- morphs to the new one, and back to the original configuration.
local function transition_to_alt_config(scene, s, dx, run_time)
  for _, target_dx in ipairs({ dx, CONFIG.dx }) do
    local v_lines, braces = steps(s, target_dx)
    local anims = {}
    for i = 1, 3 do anims[#anims + 1] = m.Transform(s.v_lines[i], v_lines[i]) end
    for i = 1, 2 do
      anims[#anims + 1] = m.Transform(s.braces[i], braces[i])
      anims[#anims + 1] = m.Transform(s.braces[i].dx, braces[i].dx)
    end
    anims[#anims + 1] = { run_time = run_time or 1 }
    scene:play(unpack(anims))
  end
end

local function change_step_size(scene, s)
  transition_to_alt_config(scene, s, 0.6)
  transition_to_alt_config(scene, s, 0.01, 3)
end

local function show_dfs(scene, s)
  local dx_lines, df_lines, df_dx_groups, df_labels = m.VGroup(), m.VGroup(), m.VGroup(), m.VGroup()
  for i = 1, 2 do
    local v_line1, v_line2 = s.v_lines[i], s.v_lines[i + 1]
    local dx_line = m.Line(v_line1:get_bottom(), v_line2:get_bottom(), { color = m.GREEN })
    dx_line:move_to(v_line1:get_top(), m.LEFT)
    dx_lines:add(dx_line)
    local df_line = m.Line(dx_line:get_right(), v_line2:get_top(), { color = m.YELLOW })
    df_lines:add(df_line)
    local df_label = m.Tex('df_' .. i)
    df_label:set_color(m.YELLOW)
    df_label:scale(0.8)
    df_label:next_to(df_line:get_center(), m.UL, m.MED_LARGE_BUFF)
    df_line.label = df_label
    df_line.arrow = m.Arrow(df_label:get_bottom(), df_line:get_center(), { buff = m.SMALL_BUFF, color = m.YELLOW_C })
    df_labels:add(df_label)
    df_dx_groups:add(m.VGroup(df_line, dx_line))
  end
  for i = 1, 2 do
    local brace, dx_line, df_line = s.braces[i], dx_lines[i], df_lines[i]
    scene:play(m.VGroup(brace, brace.dx):animate():next_to(dx_line, m.DOWN, m.SMALL_BUFF), m.FadeIn(dx_line))
    scene:play(m.Create(df_line))
    scene:play(m.Create(df_line.arrow), m.Write(df_line.label))
    scene:wait(2)
  end
  s.df_dx_groups, s.df_labels = df_dx_groups, df_labels
end

local function show_ddf(scene, s)
  local df_dx_groups = s.df_dx_groups:copy()
  local groups_target = df_dx_groups:generate_target()
  groups_target:arrange(m.RIGHT, m.MED_LARGE_BUFF, { aligned_edge = m.DOWN })
  groups_target:next_to(s.df_dx_groups, m.RIGHT, 3, m.DOWN)
  local df_labels = s.df_labels:copy()
  local labels_target = df_labels:generate_target()
  local h_lines = m.VGroup()
  for i = 1, 2 do
    local group, label = groups_target[i], labels_target[i]
    label:next_to(group:get_right(), m.LEFT, m.SMALL_BUFF)
    local width = groups_target:get_width() + m.MED_SMALL_BUFF
    local h_line = m.DashedLine(m.ORIGIN, m.RIGHT * width)
    h_line:move_to(m.vec(groups_target:get_right()[1], group:get_corner(m.UR)[2], 0), m.RIGHT)
    h_lines:add(h_line)
    local max_height = 0.8 * group:get_height()
    if label:get_height() > max_height then label:set_height(max_height) end
  end
  local ddf_brace = m.Brace(h_lines, m.LEFT)
  local ddf = ddf_brace:get_tex('d(df)')
  ddf:scale(df_labels[1]:get_height() / ddf:get_height(), { about_point = ddf:get_right() })
  ddf:set_color(m.MAROON_B)

  scene:play(m.MoveToTarget(df_dx_groups, { run_time = 2 }), m.MoveToTarget(df_labels, { run_time = 2 }))
  scene:play(m.Create(h_lines, { run_time = 2 }))
  scene:play(m.GrowFromCenter(ddf_brace))
  scene:play(m.Write(ddf))
  scene:wait(2)
  s.ddf = ddf
end

local function show_proportionality_to_dx_squared(scene, s)
  local ddf = s.ddf:copy()
  local target = ddf:generate_target()
  target:next_to(s.ddf, m.UP, m.LARGE_BUFF)
  local rhs = m.Tex('\\approx', '(\\text{Some constant})', '(dx)^2')
  rhs:scale(0.8)
  rhs:next_to(target, m.RIGHT)
  -- Keep the line inside the frame (the reader shows all of it).
  local overflow = rhs:get_right()[1] - (m.FRAME_WIDTH / 2 - m.MED_SMALL_BUFF)
  if overflow > 0 then
    target:shift(m.LEFT * overflow)
    rhs:shift(m.LEFT * overflow)
  end
  local example_dx = m.Tex('dx = 0.01 \\Rightarrow (dx)^2 = 0.0001')
  example_dx:scale(0.8)
  example_dx:to_corner(m.UR)

  scene:play(m.MoveToTarget(ddf))
  scene:play(m.Write(rhs))
  scene:wait()
  scene:section('dx = 0.01 gives about 0.0001', { source = 198 })
  scene:play(m.Write(example_dx))
  scene:wait(2)
  scene:play(m.FadeOut(example_dx))
  s.ddf, s.rhs = ddf, rhs
  s.dx_squared = rhs:get_part_by_tex('dx')
end

local function write_second_derivative(scene, s)
  -- One part per glyph that moves on its own (parentheses, the d that
  -- becomes the exponent), where manim indexes the parts' letters.
  local tex = m.Tex('{d', '(', 'd', 'f', ')', '\\over', '(', 'dx', ')', '^2}')
  tex:scale(0.8)
  tex:move_to(s.ddf, m.RIGHT)
  local color = s.ddf:get_color()
  for i = 1, 5 do tex[i]:set_color(color) end
  local df_part = m.VGroup(tex[1], tex[2], tex[3], tex[4], tex[5])
  local dx_part = m.VGroup(tex[7], tex[8], tex[9], tex[10])
  local over = tex[6]
  local parens = m.VGroup(tex[2], tex[5], tex[7], tex[9])
  local right_shifter, left_shifter = tex[1], tex[10]
  local exp_two = m.Tex('2')
  exp_two:set_color(color)
  exp_two:scale(0.5)
  exp_two:move_to(right_shifter:get_corner(m.UR), m.LEFT)
  exp_two:shift(m.RIGHT * m.MED_SMALL_BUFF)
  local pre_exp_two = tex[3]

  scene:play(m.Write(over),
    m.ReplacementTransform(s.ddf, df_part, { path_arc = -math.pi / 2 }),
    m.ReplacementTransform(s.dx_squared, dx_part, { path_arc = -math.pi / 2 }))
  scene:wait(2)
  scene:section('No parentheses on the bottom', { source = 223 })
  scene:play(m.FadeOut(parens))
  scene:play(left_shifter:animate():shift(m.LEFT * 0.2), right_shifter:animate():shift(m.RIGHT * 0.2),
    m.ReplacementTransform(pre_exp_two, exp_two), over:animate():scale(0.8))
  scene:wait(2)
end

return function(scene)
  scene:section('Two steps of size dx', { source = 153 })
  scene:clear()
  local s = {}
  add_graph(scene, s)
  take_two_steps(scene, s)
  scene:section('Big steps here, tiny in principle', { source = 161 })
  change_step_size(scene, s)
  scene:section('df1 and df2', { source = 170 })
  show_dfs(scene, s)
  scene:section('The change in the change, ddf', { source = 183 })
  show_ddf(scene, s)
  scene:section('Proportional to dx squared', { source = 192 })
  show_proportionality_to_dx_squared(scene, s)
  scene:section('d(df) over (dx) squared', { source = 209 })
  write_second_derivative(scene, s)
end
