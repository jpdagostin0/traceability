-- From2DTo1D, first half: a changing vector in the plane, its rate of
-- change, d/dt v = M v, the vector field it defines, and the two-way link
-- between this equation and e to a matrix. The second half (the 1D case)
-- is part 20, after the Schrodinger equation cutaway.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local ctx = require 'parts.ctx'

local M = { { 0.5, -3 }, { 1, -0.5 } }

local function func(x, y)
  return 0.2 * (M[1][1] * x + M[1][2] * y), 0.2 * (M[2][1] * x + M[2][2] * y)
end

return function(scene)
  scene:section('A vector changing with time', { source = 801 })
  scene:clear()
  -- (Setup vector equation)
  local equation = C.get_2d_equation()
  equation:center()
  equation:to_edge(m.UP, 1.0)
  local deriv, vect_sym, equals, matrix_mob, vect_sym2 = equation[1], equation[2], equation[3], equation[4], equation[5]

  -- (Setup plane)
  local plane = m.NumberPlane({ x_range = { -4, 4 }, y_range = { -2, 2 }, height = 4, width = 8 })
  plane:to_edge(m.DOWN)
  local origin = plane:c2p(0, 0)

  -- The point flows along the field from t0: p(t) = exp(0.2 M (t - t0)) p0.
  local p0 = { 2, 0.5 }
  local t0 = math.huge
  local function get_xy()
    local t = m.frame_time(scene.time)
    if t < t0 then return p0[1], p0[2] end
    local s = 0.2 * (t - t0)
    local E = C.mat_exp({ { M[1][1] * s, M[1][2] * s }, { M[2][1] * s, M[2][2] * s } }, 30)
    return E[1][1] * p0[1] + E[1][2] * p0[2], E[2][1] * p0[1] + E[2][2] * p0[2]
  end
  local vector = m.always_redraw(function()
    local x, y = get_xy()
    return m.Arrow(origin, plane:c2p(x, y), { buff = 0, color = m.YELLOW })
  end)
  local deriv_opacity = m.ValueTracker(0)
  local deriv_vector = m.always_redraw(function()
    local x, y = get_xy()
    local dx, dy = func(x, y)
    local start = plane:c2p(x, y)
    local op = deriv_opacity:get_value()
    if op < 0.01 then return m.VGroup() end
    return m.Arrow(start, start + m.vec(dx, dy, 0) * plane.x_axis:get_unit_size(), { buff = 0, color = m.RED })
      :set_opacity(op)
  end)

  -- Show vector
  local vect_center = vect_sym:get_center()
  vect_sym:set_x(0)
  scene:add(plane)
  local static_vector = m.Arrow(vect_sym:get_corner(m.DL), vect_sym:get_corner(m.UR), { buff = 0, color = m.YELLOW })
  static_vector:set_opacity(0)
  scene:play(m.Transform(static_vector, m.Arrow(origin, plane:c2p(p0[1], p0[2]), { buff = 0, color = m.YELLOW })))
  scene:remove(static_vector)
  scene:add(vector)

  -- Changing with time
  t0 = scene.time
  scene:play(m.FadeIn(vect_sym))
  scene:wait(2)

  -- Show matrix equation
  scene:section('Its rate of change', { source = 805 })
  local deriv_underline = m.Underline(m.VGroup(deriv, vect_sym:copy():set_x(vect_center[1]))):set_stroke(m.RED, 3)
  scene:play(vect_sym:animate():set_x(vect_center[1]), m.FadeIn(deriv))
  scene:play(m.ShowCreation(deriv_underline))
  scene:add(deriv_vector)
  scene:play(m.ChangeValue(deriv_opacity, 1), m.TransformFromCopy(deriv_underline,
    m.Line(origin, origin + m.RIGHT):set_stroke(m.RED, 3):set_opacity(0)))
  scene:wait(1)
  scene:play(m.LaggedStartMap(m.FadeIn, m.VGroup(equals, matrix_mob), { shift = m.RIGHT, lag_ratio = 0.3 }),
    m.TransformFromCopy(vect_sym, vect_sym2, { path_arc = -45 * m.DEGREES, run_time = 2,
      rate_func = m.squish_rate_func(m.smooth, 0.3, 1.0) }))
  scene:wait(1)

  -- Highlight equation
  scene:section('Drawn as a vector field', { source = 812 })
  local deriv_rect = m.SurroundingRectangle(m.VGroup(deriv, vect_sym), { color = m.RED, stroke_width = 2 })
  local rhs_rect = m.SurroundingRectangle(vect_sym2, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.ShowCreation(deriv_rect))
  scene:play(m.ReplacementTransform(deriv_rect, rhs_rect, { path_arc = -45 * m.DEGREES }))

  -- Draw vector field
  local unit = plane.x_axis:get_unit_size()
  local vector_field = m.VectorField(function(p)
    local dx, dy = func((p[1] - origin[1]) / unit, (p[2] - origin[2]) / unit)
    return m.vec(dx * unit, dy * unit, 0)
  end, { x_min = origin[1] - 4 * unit, x_max = origin[1] + 4 * unit, y_min = origin[2] - 2 * unit,
    y_max = origin[2] + 2 * unit, delta_x = 0.5 * unit, delta_y = 0.5 * unit, max_magnitude = 1.2, opacity = 0.5,
    vector_config = { stroke_width = 2 } })
  scene:remove(vector, deriv_vector)
  scene:play(m.FadeOut(rhs_rect), m.LaggedStartMap(m.GrowArrow, vector_field, { lag_ratio = 0 }))
  scene:add(vector, deriv_vector)
  scene:wait(3)

  -- Show relation with matrix exp
  scene:section('The equation and e to a matrix', { source = 818 })
  local mat_exp = C.get_matrix_exponential({ { 'a', 'b' }, { 'c', 'd' } }, { matrix_config = { h_buff = 0.75, v_buff = 0.75 } })
  mat_exp[2]:set_color(m.TEAL)
  mat_exp:move_to(equation[1], m.DOWN)
  mat_exp:to_edge(m.RIGHT, m.LARGE_BUFF)
  equation:generate_target()
  equation.target:to_edge(m.LEFT, m.LARGE_BUFF)
  local arrow1 = m.CurvedArrow and m.CurvedArrow(equation.target:get_corner(m.UR) + m.RIGHT * 0.2, mat_exp:get_corner(m.UL),
    { angle = -45 * m.DEGREES }) or m.Arrow(equation.target:get_corner(m.UR) + m.RIGHT * 0.2, mat_exp:get_corner(m.UL))
  local arrow2 = m.CurvedArrow and m.CurvedArrow(mat_exp:get_corner(m.DL), equation.target:get_corner(m.DR),
    { angle = -45 * m.DEGREES }) or m.Arrow(mat_exp:get_corner(m.DL), equation.target:get_corner(m.DR))
  scene:play(m.MoveToTarget(equation), m.FadeOut(deriv_underline))
  scene:play(m.FadeIn(m.VGroup(mat_exp[1], mat_exp[3])), m.TransformFromCopy(matrix_mob, mat_exp[2]),
    m.Write(arrow1, { run_time = 1 }))
  scene:wait(2)
  scene:play(m.Write(arrow2, { run_time = 2 }))
  scene:wait(2)

  ctx.from2d = { equation = equation, plane = plane, vector = vector, deriv_vector = deriv_vector,
    vector_field = vector_field, mat_exp = mat_exp, arrows = m.VGroup(arrow1, arrow2), get_xy = get_xy }
end
