-- EigenThingsArentAllThatBad: the topic is not that hard. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Not so bad', { source = 40 })
  local staging = C.staging(scene)
  staging:teacher_says(C.text("Eigen-things aren't \\\\ actually so bad"), { target_mode = 'hooray' })
  staging:play_student_changes({ 'pondering', 'pondering', 'erm' })
  C.random_blink(scene, staging, 4)
end
