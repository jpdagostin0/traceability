-- OtherVectorishThings: there are other vector-ish things, like functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Other vector-ish things', { source = 123 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  local words = C.text('There are other\\\\', 'vectorish', 'things...')
  words[2]:set_color(m.YELLOW)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'raise_right_hand', 'erm' })
  C.random_blink(scene, cast, 2)
  words = C.text('...like', 'functions')
  words[2]:set_color(m.PINK)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  C.random_blink(scene, cast, 2)
  local holder = m.Rectangle({ width = 2, height = 1, stroke_width = 0 })
  local bubble = staging:teacher_says(holder, { kind = 'thought' })
  C.zoom_in_on_thought_bubble(scene, bubble)
end
