-- WhatAboutTheGeometricView: what does this association mean geometrically?
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('What does it mean geometrically?', { source = 421 })
  local staging = C.teacher_students(scene)
  staging:student_says('What does this association \\\\ mean geometrically?', { target_mode = 'raise_right_hand' })
  staging:play_student_changes({ 'pondering', 'raise_right_hand', 'pondering' })
  C.blinks(staging, 2)
end
