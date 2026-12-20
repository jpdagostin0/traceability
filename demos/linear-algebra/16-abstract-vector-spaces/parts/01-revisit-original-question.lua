-- RevisitOriginalQuestion: the teacher asks again what vectors are.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('What are vectors?', { source = 16 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:teacher_says("Let's revisit \\\\ an old question")
  C.random_blink(scene, cast, 1)
  local question = m.TexText('What are ', 'vectors', '?')
  question[2]:set_color(m.YELLOW)
  staging:play_student_changes({ 'pondering', 'raise_right_hand', 'erm' }, { run_time = 0.01 })
  staging:teacher_says(question)
  C.random_blink(scene, cast, 2)
end
