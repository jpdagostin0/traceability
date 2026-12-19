-- NoticeTheLackOfComputations: no matrix multiplication necessary.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('No computations', { source = 492 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Notice the lack \\\\ of computations!')
  C.random_blink(staging)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  C.random_blink(staging)
  scene:wait()
end
