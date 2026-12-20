-- EigenvalueCanHaveMultipleEigenVectors: one eigenvalue, more than a line of eigenvectors. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('More than a line of eigenvectors', { source = 741 })
  local staging = C.staging(scene)
  staging:teacher_says(C.text('A single eigenvalue can \\\\ have more that a line \\\\ full of eigenvectors'))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  C.random_blink(scene, staging, 2)
end
