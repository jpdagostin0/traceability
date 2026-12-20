-- SolutionsToMatrixEquation (From2DTo1D with show_solution) and
-- SolutionToRomeoJuliet: the solution of d/dt v = M v is e^{Mt} acting on
-- the initial condition; for Romeo and Juliet that should be a rotation.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local M = { { 0.5, -3 }, { 1, -0.5 } }

return function(scene)
  scene:section('Solutions to the matrix equation', { source = 1006 })
  scene:clear()
  local equation = C.get_2d_equation()
  equation:center()
  equation:to_edge(m.UP, 1.0)
  local plane = m.NumberPlane({ x_range = { -4, 4 }, y_range = { -2, 2 }, height = 4, width = 8 })
  plane:to_edge(m.DOWN)
  local origin = plane:c2p(0, 0)
  local unit = plane.x_axis:get_unit_size()
  local function func(x, y)
    return 0.2 * (M[1][1] * x + M[1][2] * y), 0.2 * (M[2][1] * x + M[2][2] * y)
  end
  local field = m.VectorField(function(p)
    local dx, dy = func((p[1] - origin[1]) / unit, (p[2] - origin[2]) / unit)
    return m.vec(dx * unit, dy * unit, 0)
  end, { x_min = origin[1] - 4 * unit, x_max = origin[1] + 4 * unit, y_min = origin[2] - 2 * unit,
    y_max = origin[2] + 2 * unit, delta_x = 0.5 * unit, delta_y = 0.5 * unit, max_magnitude = 1.2, opacity = 0.5,
    vector_config = { stroke_width = 2 } })
  local t0 = scene.time
  local vector = m.always_redraw(function()
    local s = 0.2 * (m.frame_time(t0) - t0)
    local E = C.mat_exp({ { M[1][1] * s, M[1][2] * s }, { M[2][1] * s, M[2][2] * s } }, 30)
    local x, y = E[1][1] * 2 + E[1][2] * 0.5, E[2][1] * 2 + E[2][2] * 0.5
    return m.Arrow(origin, plane:c2p(x, y), { buff = 0, color = m.YELLOW })
  end)
  local deriv_underline = m.Underline(m.VGroup(equation[1], equation[2])):set_stroke(m.RED, 3)
  scene:add(plane, field, vector, equation, deriv_underline)
  equation:add(deriv_underline)

  -- Show solution
  local mat_exp = C.get_matrix_exponential({ { 'a', 'b' }, { 'c', 'd' } }, { matrix_config = { h_buff = 0.75, v_buff = 0.75 } })
  mat_exp[2]:set_color(m.TEAL)
  equation:generate_target()
  equation.target:to_edge(m.LEFT)
  local implies = m.Tex('\\Rightarrow')
  implies:next_to(equation.target, m.RIGHT)
  local solution = m.VGroup(equation[2]:copy(), m.Tex('='), mat_exp,
    m.Matrix({ { 'x(0)' }, { 'y(0)' } }, { bracket_h_buff = m.SMALL_BUFF, bracket_v_buff = m.SMALL_BUFF }))
  solution[3]:match_height(solution[1])
  solution[4]:match_height(solution[1])
  solution:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  solution:next_to(implies, m.RIGHT, m.MED_LARGE_BUFF)
  solution:shift_onto_screen()
  local solution_rect = m.SurroundingRectangle(solution, { buff = m.MED_SMALL_BUFF })
  scene:wait(2)
  scene:play(m.MoveToTarget(equation))
  scene:play(m.LaggedStart(m.Write(implies), m.ShowCreation(solution_rect),
    m.TransformFromCopy(equation[5], solution[1], { path_arc = 30 * m.DEGREES })))
  scene:wait()
  scene:play(m.LaggedStart(m.TransformFromCopy(equation[4], mat_exp[2]), m.FadeIn(mat_exp[1]), m.FadeIn(mat_exp[3]),
    m.FadeIn(solution[2]), m.FadeIn(solution[4]), { lag_ratio = 0.1 }))
  scene:wait(8)
  scene:play(m.FlashAround(mat_exp, { run_time = 2 }))
  scene:play(m.FlashAround(solution[4], { run_time = 2, color = m.BLUE }))

  -- SolutionToRomeoJuliet
  scene:section('The solution for Romeo and Juliet', { source = 1034 })
  scene:clear()
  local rj_exp = C.get_matrix_exponential({ { '0', '-1' }, { '1', '0' } }, { matrix_config = { h_buff = 1.0 } })
  local rj = m.VGroup(m.Matrix({ { 'x(t)' }, { 'y(t)' } }, { bracket_h_buff = m.SMALL_BUFF, bracket_v_buff = m.SMALL_BUFF }),
    m.Tex('='), rj_exp, m.Matrix({ { 'x(0)' }, { 'y(0)' } }, { bracket_h_buff = m.SMALL_BUFF, bracket_v_buff = m.SMALL_BUFF }))
  rj[3]:match_height(rj[1])
  rj[4]:match_height(rj[1])
  rj:arrange(m.RIGHT)
  scene:play(m.FadeIn(rj))
  scene:wait()
  local rect = m.SurroundingRectangle(rj_exp, { buff = 0.1 })
  local rect_copy = rect:copy()
  scene:play(m.ShowCreation(rect))
  scene:wait(2)
  scene:play(m.Transform(rect, m.SurroundingRectangle(rj[4], { color = m.BLUE })))
  scene:wait(2)
  local rot_question = m.Text('Rotation?', { color = m.YELLOW })
  rot_question:next_to(rect_copy, m.DOWN)
  scene:play(m.Transform(rect, rect_copy), m.Write(rot_question))
  scene:wait(3)
end
