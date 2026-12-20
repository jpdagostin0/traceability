-- GoodLuck: good luck with your future learning.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Good luck', { source = 956 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:teacher_says('Good luck with \\\\ your future learning!', { target_mode = 'hooray' })
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  C.random_blink(scene, cast, 3)
end
