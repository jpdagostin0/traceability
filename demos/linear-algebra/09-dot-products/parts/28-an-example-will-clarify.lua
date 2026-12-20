-- AnExampleWillClarify: an example will clarify.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('An example will clarify', { source = 435 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('An example will clarify...')
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  C.blinks(staging, 3)
end
