-- ShowZeroDeterminantCase: a matrix that squishes the plane onto a line:
-- no input lands off the line, many land on each point of it.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Z = require 'parts.zero'

return function(scene)
  scene:section('Zero determinant', { source = 157 })
  scene:setup_linear_transformation()
  local matrix = { { 3, -2 }, { 1, -2 / 3 } }
  local equation = Z.add_equation(scene)

  local vect_in_span = { 2, 2 / 3 }
  local vect_off_span = { 1, 2 }
  local vect_in_span_mob = scene:get_vector(vect_in_span, { color = C.OUTPUT_COLOR })
  local vect_off_span_mob = scene:get_vector(vect_off_span, { color = C.OUTPUT_COLOR })
  for _, vm in ipairs({ vect_in_span_mob, vect_off_span_mob }) do
    vm.circle = m.Circle({ color = m.WHITE, radius = 0.15, stroke_width = 2 })
    vm.circle:move_to(vm:get_end())
  end
  local off_words = m.TexText('No input lands here')
  off_words:next_to(vect_off_span_mob.circle, m.UP)
  off_words:add_background_rectangle()
  local in_words = m.TexText('Many inputs lands here')
  in_words:next_to(vect_in_span_mob.circle, m.DR)
  in_words:shift_onto_screen()
  in_words:add_background_rectangle()

  local moving_group = m.VGroup(scene.plane, scene.basis_vectors)
  moving_group:save_state()

  -- The least-squares solution plus multiples of the null space (2/3, 1).
  local solution = { 6 / 13, -4 / 13 }
  local null = { 2 / 3, 1 }
  local solution_vectors = m.VGroup()
  for k = 0, 19 do
    local x = -4 + 8 * k / 19
    solution_vectors:add(m.Vector(m.vec(solution[1] + x * null[1], solution[2] + x * null[2], 0),
      { stroke_width = 2.5, tip_length = 0.2 }))
  end
  solution_vectors:set_color_by_gradient(m.YELLOW, m.MAROON_B)

  scene:apply_matrix(matrix, { path_arc = 0 })
  scene:wait()
  Z.show_det_equation(scene, equation, '=')
  scene:wait()

  scene:play(m.GrowArrow(vect_off_span_mob))
  scene:play(m.ShowCreation(vect_off_span_mob.circle), m.Write(off_words))
  scene:wait()
  scene:play(
    m.FadeOut(vect_off_span_mob.circle),
    m.ReplacementTransform(vect_off_span_mob, vect_in_span_mob),
    m.ReplacementTransform(off_words, in_words),
    m.ReplacementTransform(vect_off_span_mob.circle:copy(), vect_in_span_mob.circle)
  )
  scene:wait(2)
  scene:play(
    m.FadeOut(in_words),
    m.FadeOut(vect_in_span_mob.circle),
    m.Restore(moving_group, { run_time = 2 }),
    m.ReplacementTransform(m.VGroup(vect_in_span_mob), solution_vectors, { run_time = 2 })
  )
  scene:wait()
end
