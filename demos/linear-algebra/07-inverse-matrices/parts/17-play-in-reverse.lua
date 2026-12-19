-- PlayInReverse: follow v as the tape rewinds to find x.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Playing it in reverse', { source = 238 })
  local t_matrix = { { 3, 0 }, { 2, 1 } }
  -- FullRankExmapleDet.construct, without the basis vectors.
  local equation = C.linear_system(scene, { show_basis_vectors = false })
  local title = m.TexText('$\\det(A) \\ne 0$')
  title:next_to(equation, m.DOWN, 1)
  title:add_background_rectangle()
  title:shift_onto_screen()
  scene:add_foreground_mobject(title)
  scene:add_unit_square()
  scene:wait()
  scene:apply_transposed_matrix(t_matrix)
  scene:wait()
  local v = scene:add_vector({ -4, -1 }, { color = m.YELLOW })
  scene:label_vector(v, 'v', { color = m.YELLOW })
  scene:add(v:copy())
  scene:apply_inverse_transpose(t_matrix)
  scene:play(m.ApplyMethod(v, function(c) c:set_color(m.PINK) end))
  scene:label_vector(v, 'x', { color = m.PINK })
  scene:wait()
end
