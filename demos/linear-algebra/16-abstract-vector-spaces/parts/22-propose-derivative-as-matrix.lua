-- ProposeDerivativeAsMatrix: let's describe the derivative with a matrix.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('The derivative as a matrix?', { source = 410 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:teacher_says("Let's describe the \\\\ derivative with \\\\ a matrix", { target_mode = 'hooray' })
  C.random_blink(scene, cast, 1)
  staging:play_student_changes({ 'pondering', 'confused', 'erm' })
  C.random_blink(scene, cast, 3)
end
