-- ContrastMatrixUnderstandingWithEigenvalue: an axis and an angle versus the full 3x3 matrix. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Axis and angle versus the matrix', { source = 262 })
  local staging = C.staging(scene)
  local axis_and_rotation = m.TexText('Rotate', '$30^\\circ$', 'around',
    '$\\begin{bmatrix} 2 \\\\ 3 \\\\ 1 \\end{bmatrix}$', { arg_separator = ' ' })
  axis_and_rotation[2]:set_color(m.BLUE)
  axis_and_rotation[4]:set_color(m.MAROON_B)
  local matrix = m.Matrix({
    { '\\cos(\\theta)\\cos(\\phi)', '-\\sin(\\phi)', '\\cos(\\theta)\\sin(\\phi)' },
    { '\\sin(\\theta)\\cos(\\phi)', '\\cos(\\theta)', '\\sin(\\theta)\\sin(\\phi)' },
    { '-\\sin(\\phi)', '0', '\\cos(\\phi)' },
  }, { h_buff = 3.8 })
  matrix:scale(0.7)
  axis_and_rotation:to_corner(m.UR)
  matrix:to_corner(m.UR)
  for _, c in ipairs(staging:get_pi_creatures():get_family()) do
    if c.change_mode then c:change_mode('hooray') end
  end
  scene:play(m.Write(axis_and_rotation), { run_time = 2 })
  staging:look_at(axis_and_rotation)
  C.random_blink(scene, staging, 2)
  scene:play(m.Transform(axis_and_rotation, matrix))
  staging:look_at(matrix)
  C.random_blink(scene, staging, 3)
end
