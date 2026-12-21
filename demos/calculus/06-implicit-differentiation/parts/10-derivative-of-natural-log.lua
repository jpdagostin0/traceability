-- DerivativeOfNaturalLog: the graph of y = ln(x) as the implicit curve
-- e^y = x; a tiny step changes the sides by e^y dy and dx, so the slope
-- dy/dx is 1/e^y = 1/x, the graph of 1/x following the tangent's slope.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'
local C = require 'parts.circle'
local log, atan, PI = math.log, math.atan, math.pi
local backed = C.backed

return function(scene)
  scene:section('The graph of ln(x)', { source = 770.6 })
  scene:clear()
  local example_color = m.MAROON_B
  local zf = 10
  local z = Z.new(scene, { zoom_factor = zf, zoomed_canvas_corner = m.DR })
  local X = m.FRAME_WIDTH / 2

  -- add_plane
  local plane = m.NumberPlane({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, x_length = 14, y_length = 8 })
  plane:fade()
  plane:add_coordinates()
  scene:add(plane)

  -- draw_graph
  local graph = m.FunctionGraph(log, { x_range = { 0.02, X }, samples = 200 })
  local formula = backed(m.Tex('y', '=', '\\ln', '(', 'x', ')'))
  formula:next_to(m.ORIGIN, m.LEFT, m.MED_LARGE_BUFF)
  formula:to_edge(m.UP)
  scene:add(formula)
  scene:play(m.ShowCreation(graph))
  scene:wait()
  local f = formula.tex

  -- describe_as_implicit_curve
  local dot = m.Dot(m.ORIGIN, { color = example_color })
  local label = backed(m.Tex('(', 'x', ',', 'y', ')', { color = example_color }))
  local function place(d, l, alpha)
    -- The 2017 graph's proportion ran along its 100 equal x steps, not
    -- along its arc length (which the steep start near 0 would eat).
    local prop = 0.1 + (0.7 - 0.1) * alpha
    local x = 0.02 + prop * (X - 0.02)
    local point = m.vec(x, log(x), 0)
    d:move_to(point)
    local vect = point - (m.DOWN + m.RIGHT) * (m.FRAME_HEIGHT / 2)
    vect = vect * (1 / C.norm(vect))
    l:move_to(point + vect * (0.5 * l:get_width()))
  end
  local dot_and_label = m.VGroup(dot, label)
  place(dot, label, 0)
  scene:play(m.FadeIn(dot), m.FadeIn(label))
  scene:play(m.UpdateFromAlphaFunc(dot_and_label, function(g, a) place(g[1], g[2], a) end, { run_time = 3 }))
  scene:wait()
  local xy_start = m.VGroup(label.tex[2], label.tex[4]):copy()
  local xy_end = m.VGroup(f[5], f[1]):copy()
  xy_end:set_color(example_color)
  scene:play(m.Transform(xy_start, xy_end, { run_time = 2 }))
  scene:wait()
  scene:play(m.UpdateFromAlphaFunc(dot_and_label, function(g, a) place(g[1], g[2], a) end,
    { run_time = 3, rate_func = function(t) return 1 - 0.6 * m.smooth(t) end }))
  scene:play(m.FadeOut(xy_start), m.FadeOut(label))

  -- slope_gives_derivative
  scene:section('Its slope is the derivative of ln(x)', { source = 789.4 })
  local point = dot:get_center()
  local line = m.Line(m.LEFT, m.RIGHT)
  line:scale(X)
  line:rotate(atan(1 / point[1]))
  line:move_to(point)
  local new_point = line:point_from_proportion(0.6)
  local interim_point = m.vec(point[1], new_point[2], 0)
  local dy_line = m.Line(point, interim_point, { color = m.RED })
  local dx_line = m.Line(interim_point, new_point, { color = m.GREEN })
  local equation = m.Tex('\\text{Slope} =', '{d', 'y', '\\over', 'd', 'x}', '=', '{d(\\ln(x))', '\\over', 'dx}')
  m.VGroup(equation[2], equation[3], equation[8]):set_color(m.RED)
  m.VGroup(equation[5], equation[6], equation[10]):set_color(m.GREEN)
  equation:scale(0.8)
  equation:next_to(m.ORIGIN, m.RIGHT)
  equation:to_edge(m.UP, m.MED_SMALL_BUFF)
  local slope_equation = backed(equation, { buff = 0.15 })

  scene:play(m.GrowFromCenter(line))
  scene:add(dot)
  scene:play(m.ShowCreation(m.VGroup(dy_line, dx_line)))
  scene:add(slope_equation[1])
  for _, part in ipairs({ m.VGroup(equation[1]), m.VGroup(equation[2], equation[3], equation[4], equation[5],
    equation[6], equation[7]), m.VGroup(equation[8], equation[9], equation[10]) }) do
    scene:play(m.Write(part, { run_time = 2 }))
  end
  scene:wait()

  -- rearrange_equation
  scene:section('Rearrange: e^y = x', { source = 796.6 })
  local y, eq, ln, x = f[1], f[2], f[3], f[5]
  local new_formula = m.Tex('e', '^y', '=', 'x')
  new_formula:next_to(formula, m.DOWN, m.MED_LARGE_BUFF)
  local e, new_y, new_eq, new_x = new_formula[1], new_formula[2], new_formula[3], new_formula[4]
  local rect = m.BackgroundRectangle(new_formula)
  local y_copy = new_y:copy():replace(y)
  scene:play(m.Indicate(formula, { scale_factor = 1 }))
  scene:play(m.ReplacementTransform(ln:copy(), e))
  scene:play(m.ReplacementTransform(y_copy, new_y))
  scene:play(m.ReplacementTransform(eq:copy(), new_eq))
  scene:play(m.FadeIn(rect), m.ReplacementTransform(x:copy(), new_x))
  scene:wait(2)
  for _, mob in ipairs({ e, new_y, new_x }) do scene:play(m.Indicate(mob)) end
  scene:wait()

  -- take_derivative
  scene:section('Differentiate both sides', { source = 811.9 })
  local derivative = m.Tex('e', '^y', '\\,dy', '=', 'dx')
  derivative:next_to(new_formula, m.DOWN, m.MED_LARGE_BUFF)
  derivative[5]:set_color(m.GREEN)
  derivative[3]:set_color(m.RED)
  local d_rect = m.BackgroundRectangle(derivative)
  local de, dy_, deq, dx_ = m.VGroup(derivative[1], derivative[2]), derivative[3], derivative[4], derivative[5]
  for _, pr in ipairs({ { m.VGroup(e, new_y), de }, { new_y, dy_ }, { new_eq, deq }, { new_x, dx_ } }) do
    scene:play(m.ReplacementTransform(pr[1]:copy(), pr[2]))
  end
  scene:play(m.FadeIn(d_rect))
  scene:wait()

  -- show_tiny_nudge
  scene:section('A tiny nudge', { source = 819.5 })
  local group = m.VGroup(dot, dx_line, dy_line)
  scene:play(group:animate():scale(1 / zf, { about_point = point }))
  local labels = {}
  for _, item in ipairs({ { dx_line, 'dx', m.UP }, { dy_line, 'dy', m.LEFT } }) do
    local l = m.Tex(item[2], { color = item[1]:get_color() })
    l:next_to(item[1], item[3], m.SMALL_BUFF)
    l = backed(l)
    l:scale(1 / zf, { about_point = item[1]:get_center() })
    labels[#labels + 1] = l
  end
  Z.activate(z)
  local lil_rect = z.little_rectangle
  lil_rect:move_to(group)
  lil_rect:scale(zf)
  scene:play(lil_rect:animate():scale(1 / zf))
  scene:play(m.Write(labels[1]))
  scene:play(m.Write(labels[2]))
  scene:wait()

  -- note_derivatives
  scene:section('e^y dy must equal dx', { source = 824.5 })
  scene:play(m.FocusOn(derivative[1]))
  scene:play(m.Indicate(m.VGroup(derivative[1], derivative[2], derivative[3])))
  scene:wait()
  scene:play(m.Indicate(dx_))
  scene:wait()

  -- solve_for_dy_dx
  scene:section('dy/dx = 1/e^y = 1/x', { source = 837.9 })
  local rearranged = m.Tex('{dy \\over ', ' dx}', '=', '{1 \\over ', 'e', '^y}')
  local r_dy, r_dx, r_eq, one_over, r_e, r_y = rearranged[1], rearranged[2], rearranged[3], rearranged[4],
    rearranged[5], rearranged[6]
  local new_ey_group = m.VGroup(r_e, r_y)
  r_dx:set_color(m.GREEN)
  r_dy:set_color(m.RED)
  rearranged:shift(deq:get_center() - r_eq:get_center())
  rearranged:shift(m.DOWN * m.MED_SMALL_BUFF)
  local new_rect = m.BackgroundRectangle(rearranged)
  local list = {}
  for _, pr in ipairs({ { d_rect, new_rect }, { dx_, r_dx }, { dy_, r_dy }, { deq, r_eq }, { de, new_ey_group },
    { derivative[1]:copy(), one_over } }) do
    list[#list + 1] = m.ReplacementTransform(pr[1], pr[2], { run_time = 2, path_arc = -PI / 2 })
  end
  scene:play(unpack(list))
  scene:wait()

  -- Change denominator
  local ey_group = m.VGroup(e, new_y):copy()
  ey_group:set_color(m.YELLOW)
  local x_copy = new_x:copy()
  scene:play(new_ey_group:animate():set_color(m.YELLOW))
  scene:play(m.Transform(new_ey_group, ey_group))
  scene:play(new_ey_group:animate():set_color(m.WHITE), x_copy:animate():set_color(m.YELLOW))
  scene:play(x_copy:animate():next_to(one_over, m.DOWN, m.MED_SMALL_BUFF))
  scene:wait(2)

  local equals_one_over_x = m.VGroup(r_eq, one_over, x_copy):copy()
  local one_rect = m.BackgroundRectangle(equals_one_over_x)
  one_rect:stretch(1.1, 1)
  equals_one_over_x = m.VGroup(one_rect, equals_one_over_x)
  scene:add(equals_one_over_x)
  scene:play(equals_one_over_x:animate():next_to(slope_equation, m.RIGHT, 0), { run_time = 2 })
  scene:wait()

  -- show_slope_above_x
  scene:section('The slope above x is 1/x', { source = 855.8 })
  local start_x = line:get_center()[1]
  local target_x = 0.2
  local inverse = m.FunctionGraph(function(t) return 1 / t end, { x_range = { 0.25, X }, samples = 200, color = m.PINK })
  local function update_line(l, alpha)
    local x0 = start_x + (target_x - start_x) * alpha
    l:rotate(atan(1 / x0) - l:get_angle())
    l:move_to(m.vec(x0, log(x0), 0))
  end
  scene:play(m.UpdateFromAlphaFunc(line, update_line, { rate_func = m.there_and_back, run_time = 6 }))
  scene:wait()
  scene:play(m.ShowCreation(inverse, { run_time = 3 }))
  scene:wait()
  scene:play(m.UpdateFromAlphaFunc(line, update_line, { rate_func = m.there_and_back, run_time = 6 }))
  scene:wait()
end
