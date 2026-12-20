-- TextbooksAreAbstract: textbooks are abstract; think concretely first, then from the axioms.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Textbooks are abstract', { source = 841 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:student_says('All the textbooks I found \\\\ are pretty abstract.', { target_mode = 'pleading' })
  C.random_blink(scene, cast, 3)
  staging:teacher_says('For each new concept, \\\\ contemplate it for 2d space \\\\ with grid lines...')
  staging:play_student_changes({ 'pondering' })
  C.random_blink(scene, cast, 2)
  staging:teacher_says(C.text('...then in some different\\\\', 'context, like a function space'))
  staging:play_student_changes({ 'pondering', 'pondering' })
  C.random_blink(scene, cast, 1)
  staging:teacher_says(C.text('Only then should you\\\\', 'think from the axioms'), { target_mode = 'surprised' })
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  C.random_blink(scene, cast, 1)
end
