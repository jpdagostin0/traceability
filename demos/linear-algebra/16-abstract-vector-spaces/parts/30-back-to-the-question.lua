-- BackToTheQuestion: so what are vectors? There are many vector-ish things.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Back to the question', { source = 688 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:student_says('Wait...so how does \\\\ this relate to what vectors \\\\ really are?', { target_mode = 'confused' })
  C.random_blink(scene, cast, 2)
  staging:teacher_says('There are many different \\\\ vector-ish things')
  C.random_blink(scene, cast, 2)
end
