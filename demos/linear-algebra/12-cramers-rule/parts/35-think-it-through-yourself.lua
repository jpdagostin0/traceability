-- ThinkItThroughYourself: try thinking it through!
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Think it through', { source = 698 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Try thinking \\\\ it through!', { target_mode = 'hooray' })
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(4)
end
