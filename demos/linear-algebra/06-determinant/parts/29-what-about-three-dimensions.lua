-- WhatAboutThreeDimensions: what about 3D transformations? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('What about 3D?', { source = 330 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('What about 3D \\\\ transformations?')
  staging:blink()
  scene:wait()
  staging:blink()
end
