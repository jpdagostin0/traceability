-- LookAtDotProducts: x and y as dot products with the basis vectors, and
-- the hope that the transformed vectors keep those dot products.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = require 'parts.system'

--- resize_corner_rect_to_mobjet: the corner backing fitted around `mob`.
local function resize(rect, mob)
  rect:stretch_to_fit_width(mob:get_width() + m.MED_LARGE_BUFF + m.SMALL_BUFF)
  rect:stretch_to_fit_height(mob:get_height() + m.MED_LARGE_BUFF + m.SMALL_BUFF)
  rect:to_corner(m.UL, 0)
  return rect
end

local function remove_corner_system(scene, st)
  scene:forget(st.corner_rect, st.matrix_system)
  scene:remove(st.corner_rect, st.matrix_system)
  local q_marks, input_vect_mob = st.q_marks, st.input_vect_mob

  local equations = m.VGroup()
  for i = 1, 2 do
    local basis = { 0, 0 }
    basis[i] = 1
    local equation = m.VGroup(m.Matrix({ 'x', 'y' }), m.Tex('\\cdot'), m.IntegerMatrix(basis), m.Tex('='),
      m.Tex(({ 'x', 'y' })[i]))
    equation[1]:scale(st.array_scale_factor)
    equation[3]:scale(st.array_scale_factor)
    equation[3].elements:set_color(({ C.X_COLOR, C.Y_COLOR })[i])
    equation:arrange(m.RIGHT, m.SMALL_BUFF)
    equation:scale(0.7)
    equations:add(equation)
  end
  equations:arrange(m.DOWN, m.MED_LARGE_BUFF)
  equations:to_corner(m.UL)
  equations:set_z_index(101)
  local corner_rect = m.BackgroundRectangle(equations, { fill_opacity = 0.8 })
  corner_rect:set_z_index(100)
  resize(corner_rect, equations)
  corner_rect:save_state()
  resize(corner_rect, equations[1])
  st.equations, st.corner_rect = equations, corner_rect

  local xy_vect_mob = m.Matrix({ 'x', 'y' }, { include_background_rectangle = true })
  xy_vect_mob:scale(st.array_scale_factor)
  xy_vect_mob:next_to(input_vect_mob:get_end(), m.DOWN, m.SMALL_BUFF)
  q_marks:add_background_rectangle()
  q_marks:next_to(xy_vect_mob, m.RIGHT)

  local input_vect_end = input_vect_mob:get_end()
  local x_point = m.vec(input_vect_end[1], 0, 0)
  local y_point = m.vec(0, input_vect_end[2], 0)
  local v_dashed_line = m.DashedLine(input_vect_end, x_point)
  local h_dashed_line = m.DashedLine(input_vect_end, y_point)
  local h_brace = m.Brace(m.Line(x_point, m.ORIGIN), m.UP)
  local v_brace = m.Brace(m.Line(y_point, m.ORIGIN), m.RIGHT)

  scene:add(xy_vect_mob)
  scene:wait()
  local eq1 = equations[1]
  scene:play(
    m.FadeIn(corner_rect),
    m.FadeIn(m.VGroup(eq1[1], eq1[2], eq1[3], eq1[4])),
    m.ShowCreation(v_dashed_line),
    m.GrowFromCenter(h_brace)
  )
  scene:play(m.ReplacementTransform(h_brace:copy(), eq1[5]))
  scene:wait()
  scene:play(m.Restore(corner_rect), m.FadeIn(equations[2]))
  scene:wait()
  scene:play(
    m.ReplacementTransform(equations[2][5]:copy(), v_brace),
    m.ShowCreation(h_dashed_line)
  )
  scene:wait()
  st.to_fade = m.VGroup(h_dashed_line, v_dashed_line, h_brace, v_brace, xy_vect_mob, q_marks)
end

local function show_dot_products(scene, st)
  scene:section('Transformed dot products?', { source = 211 })
  local moving_equations = m.VGroup()
  local transformed_equations = m.VGroup()
  local implications = m.VGroup()
  local transformed_input_rects = m.VGroup()
  local transformed_basis_rects = m.VGroup()
  local parts_to_write = {}
  for i, equation in ipairs(st.equations.submobjects) do
    local moving = equation:copy()
    local target = moving:copy()
    moving.target = target
    moving_equations:add(moving)
    local xy_vect, dot, basis, equals, coord = target[1], target[2], target[3], target[4], target[5]
    local h = equation:get_height()
    local function paren(s) return m.Tex(s):stretch_to_fit_height(h) end
    local T1, lp1, rp1 = m.Tex('T'), paren('('), paren(')')
    local T2, lp2, rp2 = m.Tex('T'), paren('('), paren(')')
    local transformed = m.VGroup(T1, lp1, xy_vect, rp1, dot, T2, lp2, basis, rp2, equals, coord)
    transformed:arrange(m.RIGHT, m.SMALL_BUFF)

    local implies = m.Tex('\\Rightarrow'):scale(1.2)
    implies:next_to(equation, m.RIGHT)
    implies:set_color(m.BLUE)
    transformed:next_to(implies, m.RIGHT)
    implies:add(m.Tex('?'):next_to(implies, m.UP, m.SMALL_BUFF))
    implications:add(implies)
    transformed_input_rects:add(m.SurroundingRectangle(m.VGroup(T1, lp1, xy_vect, rp1), { color = C.OUTPUT_COLOR }))
    transformed_basis_rects:add(m.SurroundingRectangle(m.VGroup(T2, lp2, basis, rp2),
      { color = ({ C.X_COLOR, C.Y_COLOR })[i] }))
    parts_to_write[i] = m.VGroup(T1, lp1, rp1, T2, lp2, rp2)
    transformed_equations:add(transformed)
  end
  for _, g in ipairs({ moving_equations, transformed_equations, implications, transformed_input_rects,
    transformed_basis_rects }) do
    g:set_z_index(101)
  end
  for _, g in ipairs(moving_equations.submobjects) do g.target:set_z_index(101) end

  local corner_rect = st.corner_rect
  corner_rect:generate_target()
  resize(corner_rect.target, m.VGroup(st.equations, transformed_equations))

  local arrays = { st.output_vect_label, st.column_mobs[1], st.column_mobs[2] }
  for _, array in ipairs(arrays) do
    array.rect = m.SurroundingRectangle(array, { color = array.elements:get_color() })
    array.rect:set_z_index(101)
  end

  scene:play(m.MoveToTarget(corner_rect), m.FadeOut(st.to_fade), m.LaggedStartMap(m.Write, implications))
  scene:remove(st.input_vect_mob)
  scene:apply_matrix(st.matrix, { added_anims = {
    m.MoveToTarget(moving_equations[1]),
    m.LaggedStartMap(m.FadeIn, parts_to_write[1]),
    m.FadeIn(st.column_mobs),
    m.ReplacementTransform(st.input_vect_mob:copy(), st.output_vect_mob),
  } })
  scene:play(
    m.MoveToTarget(moving_equations[2], { path_arc = -30 * m.DEGREES }),
    m.LaggedStartMap(m.FadeIn, parts_to_write[2]),
    { run_time = 2 }
  )
  scene:wait()

  scene:play(
    m.LaggedStartMap(m.ShowCreation, transformed_input_rects, { lag_ratio = 0.8 }),
    m.ShowCreation(st.output_vect_label.rect)
  )
  for i = 1, 2 do
    scene:play(m.ShowCreation(transformed_basis_rects[i]), m.ShowCreation(st.column_mobs[i].rect))
  end
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(transformed_input_rects, transformed_basis_rects, st.output_vect_label.rect,
    st.column_mobs[1].rect, st.column_mobs[2].rect)))

  -- The output's projections onto the two transformed basis vectors.
  local o = st.output_vect_mob:get_end()
  local c1, c2 = scene.basis_vectors[1]:get_end(), scene.basis_vectors[2]:get_end()
  local function project(c)
    local k = (o[1] * c[1] + o[2] * c[2]) / (c[1] * c[1] + c[2] * c[2])
    return c * k
  end
  local to_x = m.DashedLine(o, project(c1))
  local to_y = m.DashedLine(o, project(c2))
  scene:play(m.ShowCreation(to_x))
  scene:play(m.ShowCreation(to_y))
  scene:wait()
end

return function(scene)
  scene:section('Coordinates as dot products', { source = 198 })
  local st = S.fast_forward(scene, { quit_before_final_transformation = true, equation_scale_factor = 0.7 })
  remove_corner_system(scene, st)
  show_dot_products(scene, st)
end
