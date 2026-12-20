-- WhatDoesLinearMean: what does linear mean for a transformation of functions?
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('What does linear mean?', { source = 256 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  local words = m.TexText('What does it mean for \\\\ a transformation of functions \\\\ to be ', 'linear', '?')
  words[2]:set_color(m.BLUE)
  -- 2016 bubbles shrink content to fit their fixed width; this keeps it on screen.
  words:scale(0.8)
  staging:student_says(words)
  staging:play_student_changes({ 'pondering' })
  C.random_blink(scene, cast, 4)
end
