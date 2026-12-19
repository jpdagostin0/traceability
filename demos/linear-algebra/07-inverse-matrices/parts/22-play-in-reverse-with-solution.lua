-- PlayInReverseWithSolution: x = A inverse v: v followed back.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('x equals A inverse v', { source = 329 })
  local t_matrix = { { 2, 1 }, { 2, 3 } }
  scene:setup_linear_transformation({ show_basis_vectors = false })
  local equation = C.row({ C.vec('x'), '=', 'A^{-1}', C.vec('v') })
  equation:to_edge(m.UP)
  equation[1]:set_color(m.PINK)
  equation[4]:set_color(m.YELLOW)
  equation[3]:set_color(m.GREEN)
  equation:add_background_rectangle()
  scene:add_foreground_mobject(equation)
  local title = m.TexText('$\\det(A) \\ne 0$')
  title:next_to(equation, m.DOWN, 1)
  title:add_background_rectangle()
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
