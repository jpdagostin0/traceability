-- TransformationsAndOperators: a student asks about linear operators.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Operators', { source = 248 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:student_says('Are these the same \\\\ as “linear operators”?', { index = 1 })
  C.random_blink(scene, cast, 1)
  staging:teacher_says('Yup!', { target_mode = 'hooray', run_time = 1 })
  C.random_blink(scene, cast, 2)
end
