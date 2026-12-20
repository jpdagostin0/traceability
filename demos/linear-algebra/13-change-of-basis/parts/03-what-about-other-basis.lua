-- WhatAboutOtherBasis: "What if we used different basis vectors?"
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Different basis vectors?', { source = 90 })
  local staging = J.teacher_students(scene)
  staging:teacher_says('What if we used \\\\ different basis vectors')
  J.random_blink(staging)
  staging:play_student_changes({ 'pondering' })
  J.random_blink(staging, 2)
end
