-- NonZeroSolutionsVisually: A - I squishes the plane onto a line, sending (2, -1) to zero.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Squished onto a line', { source = 502 })
  local t = { { 1, 1 }, { 2, 2 } }
  scene:setup_linear_transformation({ t_matrix = t })
  local equation = C.boxed(C.row({ '(A-', '\\lambda', 'I)', C.V, '= \\vec{\\textbf{0}}' },
    { colors = { nil, C.LAMBDA, nil, m.YELLOW }, buff = 0.05 }))
  equation:next_to(m.ORIGIN, m.DOWN, m.MED_SMALL_BUFF)
  equation:to_edge(m.LEFT)
  local det_equation = C.boxed(C.row({ '\\text{Squishification} \\Rightarrow', '\\det', '(A-', '\\lambda', 'I', ')', '=0' },
    { colors = { nil, nil, nil, C.LAMBDA }, buff = 0.05 }))
  det_equation:next_to(equation, m.DOWN, m.MED_SMALL_BUFF)
  det_equation:to_edge(m.LEFT)
  scene:add_foreground_mobject(equation)
  scene:add_vector({ 2, -1 })
  scene:wait()
  scene:apply_transposed_matrix(t)
  scene:wait()
  scene:play(m.Write(det_equation))
  scene:add_foreground_mobject(det_equation)
  scene:wait()
end
