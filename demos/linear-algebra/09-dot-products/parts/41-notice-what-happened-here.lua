-- NoticeWhatHappenedHere: take a moment to think about what happened.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('Notice what happened here', { source = 677 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Notice what \\\\ happened here')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  staging:blink()
end
