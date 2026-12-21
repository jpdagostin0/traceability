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
  -- The video plays this TeacherStudentsScene inside the next-video screen.
  local staging = C.teacher_students(scene)
  scene:add(title, rect)
  local pis = staging:get_pi_creatures()
  pis:scale(0.42)
  pis:move_to(rect)
  pis:align_to(rect, m.DOWN)
  pis:shift(m.UP * 0.25)
  local student = staging:get_students()[1]
  local words = m.TexText('What about \\\\ nonsquare matrices?')
  words:scale(0.45)
  local bubble = m.SpeechBubble(words, { at = student:get_corner(m.UR) + m.vec(-0.1, 0.05, 0) })
  bubble:scale(1, { about_point = student:get_corner(m.UR) })
  scene:play(m.GrowFromCenter(bubble.shape), m.Write(bubble.content),
    m.ApplyMethod(student, function(p) p:change_mode('raise_right_hand') end), { run_time = 1.5 })
  scene:play(m.ApplyMethod(student, function(p) p:change_mode('confused') end))
  for _ = 1, 3 do staging:blink() end
  scene:wait(2)
end
