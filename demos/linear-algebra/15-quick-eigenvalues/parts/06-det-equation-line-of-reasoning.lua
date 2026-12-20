-- DetEquationLineOfReasoning: an externally animated scene (not in
-- quick_eigen.py), redrawn from the narration: A - lambda I squishes the
-- plane onto a line, sending the eigenvector to zero, so its determinant is 0.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A minus lambda I squishes space', 62)
  local back = m.NumberPlane({ faded_line_ratio = 0 })
  back:set_stroke(m.GREY, 1, 0.5)
  local plane = m.NumberPlane({ faded_line_ratio = 0, background_line_style = { stroke_width = 2 } })
  local vector = m.Vector({ -1, 1, 0 }, { color = m.YELLOW })
  -- [[3, 1], [0, 2]] - 2 I: the eigenvector (-1, 1) of eigenvalue 2 goes to 0.
  local mod = { { 1, 1 }, { 0, 0 } }
  local label = m.Tex(C.tc(m.BLUE, 'A') .. ' - 2I = \\begin{bmatrix} 1 & 1 \\\\ 0 & 0 \\end{bmatrix}')
  label:to_corner(m.UL)
  label:add_background_rectangle()
  local det = m.Tex('\\text{det}(' .. C.tc(m.BLUE, 'A') .. ' - 2I) = 0')
  det:next_to(label, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  det:add_background_rectangle()
  scene:add(back, plane, vector, label)
  scene:wait()
  scene:play(plane:animate():apply_matrix(mod), vector:animate():scale(0.001, { about_point = m.ORIGIN }),
    { run_time = 3 })
  scene:wait()
  scene:play(m.Write(det))
  scene:wait(2)
end
