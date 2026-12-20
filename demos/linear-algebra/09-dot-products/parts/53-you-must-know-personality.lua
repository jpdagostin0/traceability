-- YouMustKnowPersonality: learn a vector's personality.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section("A vector's personality", { source = 798 })
  local staging = C.teacher_students(scene)
  staging:teacher_says("You should learn a \\\\ vector's personality")
  staging:blink()
  staging:play_student_changes({ 'pondering' })
  staging:blink()
  staging:play_student_changes({ 'pondering', 'plain', 'pondering' })
  staging:blink()
end
