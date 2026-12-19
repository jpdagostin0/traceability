-- RecapOver: "Recap over!"
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('Recap over', { source = 118 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Recap over!')
end
