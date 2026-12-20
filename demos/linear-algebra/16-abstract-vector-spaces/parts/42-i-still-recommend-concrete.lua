-- IStillRecommendConcrete: begin concretely, with arrows in 2D space.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Think concretely', { source = 908 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:teacher_says('I still recommend \\\\ thinking concretely')
  C.random_blink(scene, cast, 2)
  local holder = m.Rectangle({ width = 2, height = 1, stroke_width = 0 })
  local bubble = staging:student_says(holder, { kind = 'thought' })
  C.zoom_in_on_thought_bubble(scene, bubble)
end
