-- NonZeroDeterminantCase: with det(A) not zero every input has one output
-- and every output one input; played forwards and backwards.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Z = require 'parts.zero'

return function(scene)
  scene:section('Nonzero determinant', { source = 177 })
  scene:setup_linear_transformation()
  local equation = Z.add_equation(scene)
  Z.show_det_equation(scene, equation, '\\neq')

  local output_vect, matrix = C.OUTPUT, C.MATRIX
  local input_vect = C.solve2(matrix, output_vect)
  local input_vect_mob = scene:get_vector(input_vect, { color = C.INPUT_COLOR })
  local output_vect_mob = scene:get_vector(output_vect, { color = C.OUTPUT_COLOR })
  local function label(text, vm)
    local l = m.TexText(text)
    l:next_to(vm:get_end(), m.DOWN, m.SMALL_BUFF)
    l:set_color(vm:get_color())
    l:scale(1.25, { about_edge = m.UP })
    l:add_background_rectangle()
    return l
  end
  local input_vect_label, output_vect_label = label('Input', input_vect_mob), label('Output', output_vect_mob)

  scene:apply_matrix(matrix)
  scene:wait()
  scene:apply_inverse(matrix)
  scene:wait()
  scene:play(m.GrowArrow(input_vect_mob), m.Write(input_vect_label), { run_time = 1 })
  scene:wait()
  scene:remove(input_vect_mob, input_vect_label)
  scene:apply_matrix(matrix, { run_time = 2, added_anims = {
    m.ReplacementTransform(input_vect_mob:copy(), output_vect_mob),
    m.ReplacementTransform(input_vect_label:copy(), output_vect_label),
  } })
  scene:wait()
  scene:remove(output_vect_mob, output_vect_label)
  scene:apply_inverse(matrix, { run_time = 2, added_anims = {
    m.ReplacementTransform(output_vect_mob:copy(), input_vect_mob),
    m.ReplacementTransform(output_vect_label:copy(), input_vect_label),
  } })
  scene:wait()
end
