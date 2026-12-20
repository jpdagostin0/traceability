-- CanEigenvaluesBeNegative: but of course! (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Negative eigenvalues?', { source = 220 })
  local staging = C.staging(scene)
  staging:student_says('Can eigenvalues be negative?')
  C.random_blink(scene, staging, 1)
  staging:teacher_says('But of course!', { target_mode = 'hooray' })
  C.random_blink(scene, staging, 1)
end
