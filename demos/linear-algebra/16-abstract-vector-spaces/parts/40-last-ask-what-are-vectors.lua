-- LastAskWhatAreVectors: so what are vectors? The form they take doesn't matter.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('So what are vectors?', { source = 862 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:student_says('So...what are vectors?', { target_mode = 'erm' })
  C.random_blink(scene, cast, 1)
  staging:teacher_says("The form they take \\\\ doesn't really matter")
  C.random_blink(scene, cast, 1)
end
