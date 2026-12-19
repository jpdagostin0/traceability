-- NextVideo, WhatAboutNonsquareMatrices: next video: nonsquare matrices.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Next video', { source = 707 })
  scene:clear()
  local title = m.TexText('Next video: Nonsquare matrices')
  title:set_width(m.FRAME_WIDTH - 2)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
  scene:section('What about nonsquare matrices?', { source = 711 })
  local staging = C.teacher_students(scene)
  staging:student_says('What about \\\\ nonsquare matrices?', { index = 1, target_mode = 'raise_right_hand' })
  scene:play(m.ApplyMethod(staging:get_students()[1], function(p) p:change_mode('confused') end))
  for _ = 1, 3 do staging:blink() end
  scene:wait(2)
end
