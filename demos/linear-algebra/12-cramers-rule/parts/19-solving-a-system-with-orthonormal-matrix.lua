-- SolvingASystemWithOrthonormalMatrix: for a rotation the coordinates of
-- the input are the output's dot products with the matrix's columns.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function get_column_animations(matrix_mobject, column_mobs)
  local anims = {}
  for i, cm in ipairs(column_mobs.submobjects) do
    local k = i - 1
    local function kw() return { rate_func = m.squish_rate_func(m.smooth, 0.4 * k, 0.6 + 0.4 * k), run_time = 2 } end
    anims[#anims + 1] = m.FadeIn(cm[1], kw())
    anims[#anims + 1] = m.ReplacementTransform(matrix_mobject.brackets:copy(), cm.brackets, kw())
    anims[#anims + 1] = m.ReplacementTransform(C.column(matrix_mobject, i):copy(), cm.elements, kw())
  end
  return anims
end

return function(scene)
  scene:section('An orthonormal system', { source = 293 })
  scene:setup_linear_transformation()
  local sf = 0.6
  local angle = 2 * math.pi / 12
  local cs, sn = math.cos(angle), math.sin(angle)
  local matrix = { { cs, -sn }, { sn, cs } }
  local output_vect = { 1, 2 }
  local symbolic = {
    { '\\cos(30^\\circ)', '-\\sin(30^\\circ)' },
    { '\\sin(30^\\circ)', '\\cos(30^\\circ)' },
  }
  local system = C.LinearSystem(symbolic, output_vect, {
    matrix_config = { h_buff = 2.5, element_to_mobject = function(v) return m.Tex(v) end },
    height = 1.25,
  })
  system:to_corner(m.UL)
  system.matrix_mobject:set_column_colors(C.X_COLOR, C.Y_COLOR)
  system.input_vect_mob.elements:set_color(m.WHITE)
  local system_rect = m.BackgroundRectangle(system, { buff = m.MED_SMALL_BUFF })

  local matrix_brace = m.Brace(system.matrix_mobject, m.DOWN)
  local orthonormal_label = m.TexText('Orthonormal')
  orthonormal_label:next_to(matrix_brace, m.DOWN, m.SMALL_BUFF)
  orthonormal_label:add_background_rectangle()

  local output_vect_mob = scene:get_vector(output_vect, { color = C.OUTPUT_COLOR })
  local output_vect_label = system.output_vect_mob:copy()
  output_vect_label:add_background_rectangle()
  output_vect_label:scale(sf)
  output_vect_label:next_to(output_vect_mob:get_end(), m.RIGHT, m.SMALL_BUFF)

  local input_vect = { cs * output_vect[1] + sn * output_vect[2], -sn * output_vect[1] + cs * output_vect[2] }
  local input_vect_mob = scene:get_vector(input_vect, { color = C.INPUT_COLOR })
  local input_vect_label = m.TexText('Mystery input vector')
  input_vect_label:set_color(C.INPUT_COLOR)
  input_vect_label:add_background_rectangle()
  input_vect_label:next_to(input_vect_mob:get_end(), m.RIGHT, m.SMALL_BUFF)

  local column_mobs = m.VGroup()
  for i, dir in ipairs({ m.DR, m.DL }) do
    local entries = {}
    for r, e in ipairs(C.column(system.matrix_mobject, i).submobjects) do entries[r] = { e:copy() } end
    local column_mob = m.MobjectMatrix(entries)
    column_mob:add_background_rectangle()
    column_mob:scale(sf)
    column_mob:next_to(m.vec(matrix[1][i], matrix[2][i], 0), dir, m.SMALL_BUFF)
    column_mobs:add(column_mob)
  end
  column_mobs[2]:shift(m.UP * m.SMALL_BUFF)
  column_mobs:set_z_index(101)

  local x_point, y_point = m.vec(input_vect[1], 0, 0), m.vec(0, input_vect[2], 0)
  local input_end = input_vect_mob:get_end()
  local input_dashed_lines = m.VGroup(m.DashedLine(input_end, x_point), m.DashedLine(input_end, y_point))
  local output_dashed_lines = input_dashed_lines:copy()
  output_dashed_lines:rotate(angle, { about_point = m.ORIGIN })

  for _, mob in ipairs({ system_rect, system, matrix_brace, orthonormal_label }) do mob:set_z_index(101) end
  system_rect:set_z_index(100)
  scene:add_foreground_mobjects(system_rect, system, matrix_brace, orthonormal_label, output_vect_mob,
    output_vect_label)

  scene:apply_matrix(matrix)
  scene:wait()
  scene:play(m.LaggedStartMap(m.ShowCreation, output_dashed_lines))
  scene:play(unpack(get_column_animations(system.matrix_mobject, column_mobs)))
  scene:wait()
  scene:remove(output_dashed_lines)
  scene:section('Back to the input', { source = 300 })
  scene:apply_inverse(matrix, { added_anims = {
    m.FadeOut(column_mobs),
    m.ReplacementTransform(output_vect_mob:copy(), input_vect_mob),
    m.ReplacementTransform(output_dashed_lines:copy(), input_dashed_lines),
    m.FadeIn(input_vect_label),
  } })
  scene:wait()
  scene:remove(input_dashed_lines, input_vect_mob)
  scene:apply_matrix(matrix, { added_anims = {
    m.FadeOut(input_vect_label),
    m.ReplacementTransform(input_vect_mob:copy(), output_vect_mob),
    m.ReplacementTransform(input_dashed_lines:copy(), output_dashed_lines),
    m.FadeIn(column_mobs),
  } })

  scene:section('x and y as dot products', { source = 313 })
  local equations = m.VGroup()
  for i = 1, 2 do
    local moving_label = output_vect_label:copy()
    local moving_column = column_mobs[i]:copy()
    local moving_var = system.input_vect_mob.mob_matrix[i][1]:copy()
    local equation = m.VGroup(moving_var:generate_target(), m.Tex('='), moving_label:generate_target(),
      m.Tex('\\cdot'), moving_column:generate_target())
    equation.movers = m.VGroup(moving_var, moving_label, moving_column)
    equation.to_write = m.VGroup(equation[2], equation[4])
    equation[3]:match_height(equation[5])
    equation:arrange(m.RIGHT, m.SMALL_BUFF)
    equation.background_rectangle = m.BackgroundRectangle(equation)
    equation:add_to_back(equation.background_rectangle)
    equations:add(equation)
  end
  equations:arrange(m.DOWN, m.MED_LARGE_BUFF)
  equations:scale(1.25)
  equations:to_corner(m.UR, m.MED_SMALL_BUFF)
  local equations_rect = m.BackgroundRectangle(equations, { buff = m.MED_LARGE_BUFF, fill_opacity = 0.9 })
  equations_rect:set_z_index(100)
  equations:set_z_index(101)
  for _, equation in ipairs(equations.submobjects) do
    for _, mover in ipairs(equation.movers.submobjects) do mover:set_z_index(101) end
  end

  for i, equation in ipairs(equations.submobjects) do
    local movers = {}
    for _, mover in ipairs(equation.movers.submobjects) do
      movers[#movers + 1] = m.MoveToTarget(mover, { path_arc = 60 * m.DEGREES })
    end
    movers[#movers + 1] = { lag_ratio = 0.05 }
    local anims = {
      m.FadeIn(equation.background_rectangle),
      m.Write(equation.to_write),
      m.LaggedStart(unpack(movers)),
    }
    if i == 1 then table.insert(anims, 1, m.FadeIn(equations_rect)) end
    scene:play(unpack(anims))
    scene:wait()
  end
end
