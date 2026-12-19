-- OneInputMultipleOutputs: one vector would have to map to a whole line of vectors.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('One input, many outputs', { source = 418 })
  scene:setup_linear_transformation()
  local det_text = m.Tex('\\det(A) = 0')
  det_text:scale(1.5)
  det_text:to_corner(m.UL)
  det_text:add_background_rectangle()
  scene:add_foreground_mobject(det_text)
  local t_matrix = { { 2, 1 }, { -2, -1 } }
  local input_vectors = m.VGroup()
  for k = 0, 16 do
    local x = -4 + 0.5 * k
    input_vectors:add(m.Vector({ x + 2, x }))
  end
  input_vectors:set_color_by_gradient(m.PINK, m.YELLOW)
  local output_vector = m.Vector({ 4, 2 }, { color = m.YELLOW })
  local grid = m.VGroup(scene.plane, scene.i_hat, scene.j_hat)
  grid:save_state()

  scene:apply_transposed_matrix(t_matrix, { path_arc = 0 })
  scene:play(m.ShowCreation(output_vector))
  local single_input = m.TexText('Single vector')
  single_input:next_to(output_vector:get_end(), m.UP)
  single_input:set_color(m.YELLOW)
  single_input:add_background_rectangle()
  scene:play(m.Write(single_input))
  scene:wait()
  scene:remove(single_input, output_vector)
  local anims = { m.Restore(grid) }
  for _, iv in ipairs(input_vectors.submobjects) do anims[#anims + 1] = m.Transform(output_vector:copy(), iv) end
  anims[#anims + 1] = { run_time = 3 }
  scene:play(unpack(anims))
  local multiple_outputs = m.TexText('Must map to \\\\', 'multiple vectors', { arg_separator = ' ' })
  multiple_outputs[2]:set_color_by_gradient(m.YELLOW, m.PINK)
  multiple_outputs:next_to(m.ORIGIN, m.DOWN):to_edge(m.RIGHT)
  multiple_outputs:add_background_rectangle()
  scene:play(m.Write(multiple_outputs, { run_time = 2 }))
  scene:wait()
end
