-- OneMustViewThroughTransformations: only with transformations can we
-- truly understand; but first, the standard view.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Only with transformations', { source = 36 })
  local staging = C.teacher_students(scene)
  local words = m.TexText('Only with', 'transformations', '\\\\ can we truly understand', { arg_separator = ' ' })
  words:set_color_by_tex('transformations', m.BLUE)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'plain', 'raise_right_hand' })
  C.blinks(staging, 2)
  scene:section('First, the standard view', { source = 43 })
  staging:teacher_says(m.TexText('First, the', '\\\\ standard view...', { arg_separator = ' ' }))
  C.blinks(staging, 2)
end
