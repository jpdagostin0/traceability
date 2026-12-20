-- VectorsAreNotTheOnlyOnes: "Vectors aren't the only thing with
-- coordinates."
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Not only vectors', { source = 530 })
  local staging = J.teacher_students(scene)
  staging:teacher_says("Vectors aren't the \\\\ only thing with coordinates")
  staging:play_student_changes({ 'pondering', 'confused', 'erm' })
  J.random_blink(staging, 3)
end
