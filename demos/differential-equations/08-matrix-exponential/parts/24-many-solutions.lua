-- ManySolutionsDependingOnInitialCondition: x' = 0.3 x has one solution
-- per initial condition x_0, the general solution e^{0.3t} x_0, and the
-- exponential as something that acts on an initial condition. (The
-- scene's detour through other bases, 2^{0.4328 t} and so on, is not in
-- this video.)
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('One solution per initial condition', { source = 948 })
  scene:clear()
  -- Setup graphs and equations
  local axes = m.Axes({ x_range = { 0, 12 }, y_range = { 0, 10 }, width = 12, height = 6 })
  axes.x_axis:add_numbers()
  local axis_labels = m.VGroup(m.Tex('t'):next_to(axes.x_axis:get_right(), m.UR, m.SMALL_BUFF),
    m.Tex('x'):next_to(axes.y_axis:get_top(), m.UR, m.SMALL_BUFF))
  local equation = C.get_1d_equation('0.3'):to_edge(m.UP)
  local function graph_points(x0, r)
    r = r or 0.3
    local pts = {}
    local t_end = 12
    if x0 > 0 then t_end = math.min(12, math.log(10 / x0) / r) end
    for i = 0, 40 do
      local t = t_end * i / 40
      local p = axes:c2p(t, math.exp(r * t) * x0)
      pts[#pts + 1] = { p[1], p[2], 0 }
    end
    return pts
  end
  local graphs = m.VGroup()
  local n = 0
  for k = 1, 49 do
    local x0 = 0.2 * k
    n = n + 1
    local color = m.interpolate_color(m.BLUE_E, m.YELLOW, (k - 1) / 48)
    graphs:add(m.VMobject(graph_points(x0), { color = color, stroke_width = 1 }))
  end
  local solution = m.Tex('x(t)', '=', 'e^{', '0.3', 't}', '\\cdot', 'x_0')
  solution[4]:set_color(m.BLUE)
  solution[7]:set_color(m.MAROON_B)
  solution:next_to(equation, m.DOWN, m.LARGE_BUFF)
  local text_group = m.VGroup(solution, equation)
  text_group:shift(m.LEFT * 2)
  local sol_main = m.VGroup(solution[1], solution[2], solution[3], solution[4], solution[5])
  local labels = m.VGroup(m.Text('Differential equation', { font_size = 30 }), m.Text('Solution', { font_size = 30 }))
  local arrows = m.VGroup()
  for i, eq in ipairs({ equation, sol_main }) do
    labels[i]:next_to(eq, m.RIGHT, 1.5)
    labels[i]:align_to(labels[1], m.LEFT)
    arrows:add(m.Arrow(labels[i]:get_left(), eq:get_right()))
  end
  local eq_label, sol_label = labels[1], labels[2]
  local eq_arrow, sol_arrow = arrows[1], arrows[2]
  local x0_tracker = m.ValueTracker(1)
  local graph = m.always_redraw(function()
    return m.VMobject(graph_points(x0_tracker:get_value()), { color = m.BLUE, stroke_width = 3 })
  end)

  scene:add(axes, axis_labels, sol_main)
  scene:play(m.ShowCreation(m.VMobject(graph_points(1), { color = m.BLUE, stroke_width = 3 }), { run_time = 2 }))
  scene:add(graph)
  scene:play(m.FadeIn(equation))
  for i = 1, 2 do
    scene:play(m.FadeIn(labels[i], { shift = m.RIGHT * 0.5 }), m.GrowArrow(arrows[i]), { run_time = 0.75 })
  end

  -- Just one solution
  scene:section('One out of many', { source = 954 })
  local one = m.Text('One', { font_size = 30 })
  local many = m.Text('out of many', { font_size = 30 })
  local top_row = m.VGroup(one, sol_label:copy()):arrange(m.RIGHT, m.MED_SMALL_BUFF)
  local sol_group = m.VGroup(top_row, many):arrange(m.DOWN, 0.15)
  sol_group:move_to(sol_label, m.LEFT)
  local dot = m.Dot(axes:c2p(0, 0)):scale(2 / 3)
  scene:remove(graph)
  scene:add(graphs, graph, equation, sol_main)
  scene:play(m.Transform(sol_label, top_row[2], { rate_func = m.squish_rate_func(m.smooth, 0, 0.5) }), m.FadeIn(one),
    m.FadeIn(many), m.ShowIncreasingSubsets(graphs), dot:animate():move_to(axes:c2p(0, 10)), { run_time = 4 })
  scene:wait()

  -- Initial conditions
  scene:section('Initial conditions', { source = 960 })
  local ic_label = m.Text('Initial conditions')
  ic_label:rotate(90 * m.DEGREES)
  ic_label:next_to(axes.y_axis, m.LEFT)
  scene:play(m.Write(ic_label), { run_time = 1 })
  scene:play(dot:animate():move_to(axes:c2p(0, 1)), graphs:animate():set_stroke(nil, nil, 0.5), { run_time = 2 })
  scene:remove(dot)
  local x0_label = m.always_redraw(function()
    local v = x0_tracker:get_value()
    local g = m.VGroup(m.Tex('x_0 = ', { font_size = 36 }), m.DecimalNumber(v, { font_size = 36 }))
    g:arrange(m.RIGHT, m.SMALL_BUFF)
    g:set_color(m.MAROON_B)
    g:next_to(axes:c2p(0, v), m.LEFT, m.MED_SMALL_BUFF)
    return m.VGroup(g, m.Dot(axes:c2p(0, v)):scale(2 / 3))
  end)
  scene:add(x0_label)
  scene:play(m.FadeOut(ic_label))
  scene:play(m.ChangeValue(x0_tracker, 0.1))
  for _, x in ipairs({ 5, 9 }) do
    scene:play(m.ChangeValue(x0_tracker, x, { run_time = 3 }))
    scene:play(m.ChangeValue(x0_tracker, 1, { run_time = 2 }))
  end

  -- Show general solution
  scene:section('The general solution', { source = 975 })
  local new_sol_label = m.Text('General solution', { font_size = 36 })
  new_sol_label:move_to(sol_group, m.LEFT)
  scene:play(m.FadeIn(solution[6]), m.FadeIn(solution[7]),
    m.Transform(sol_arrow, m.Arrow(sol_group:get_left(), solution:get_right())))
  scene:play(m.FadeOut(m.VGroup(one, sol_label, many)), m.FadeIn(new_sol_label))
  local rhs = m.VGroup(solution[3], solution[4], solution[5], solution[6], solution[7]):copy()
  local rhs_rect = m.SurroundingRectangle(rhs, { stroke_width = 2 })
  scene:play(m.ShowCreation(rhs_rect))
  local x_tail = m.VGroup(equation[5], equation[6])
  local moved = rhs:copy():move_to(x_tail, m.LEFT)
  scene:play(m.Transform(rhs, moved), rhs_rect:animate():move_to(moved), m.FadeOut(x_tail), m.FadeOut(eq_arrow),
    m.FadeOut(eq_label))
  scene:play(m.FadeOut(rhs_rect))
  scene:play(m.ChangeValue(x0_tracker, 2.5, { run_time = 2 }))
  scene:play(m.ChangeValue(x0_tracker, 0.5, { run_time = 2 }))
  scene:play(m.FadeOut(rhs), m.FadeIn(x_tail), m.FadeIn(eq_arrow), m.FadeIn(eq_label))

  -- Emphasize solution vs action
  scene:section('It acts on an initial condition', { source = 990 })
  local exp_rect = m.SurroundingRectangle(m.VGroup(solution[3], solution[4], solution[5]), { buff = 0.05, stroke_width = 2 })
  local words1 = m.TexText("Don't think of this\\\\as a solution", { font_size = 30 })
  local words2 = m.TexText("It's something which\\\\", '\\textcolor{#FFFF00}{acts}', ' on an ',
    '\\textcolor{#EC92AB}{initial condition}', '\\\\to give a solution', { font_size = 30 })
  for _, words in ipairs({ words1, words2 }) do
    words:next_to(exp_rect, m.DOWN, m.MED_LARGE_BUFF)
    words:add_background_rectangle()
  end
  scene:play(m.ShowCreation(exp_rect), m.Write(words1, { run_time = 1 }))
  scene:wait(2)
  scene:play(m.FadeOut(words1), m.FadeIn(words2))
  scene:wait(2)
end
