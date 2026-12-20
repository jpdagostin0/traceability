-- WordsOnComputation: not the full details of computation, but the important parts. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Not every detail of computation', { source = 315 })
  local staging = C.staging(scene)
  staging:teacher_says(C.text("I won't cover the full \\\\ details of computation..."), { target_mode = 'guilty' })
  staging:play_student_changes({ 'angry', 'sassy', 'angry' })
  C.random_blink(scene, staging, 1)
  staging:teacher_says(C.text("...but I'll hit the \\\\ important parts"))
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  C.random_blink(scene, staging, 3)
end
