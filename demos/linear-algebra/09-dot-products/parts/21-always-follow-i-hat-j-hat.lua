-- AlwaysfollowIHatJHat: follow where i-hat and j-hat land.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Always follow i-hat and j-hat', { source = 319 })
  local staging = C.teacher_students(scene)
  local i_tex, j_tex = C.hat('i'), C.hat('j')
  local words = m.TexText('Always follow', i_tex, 'and', j_tex, { arg_separator = ' ' })
  words[2]:set_color(m.X_COLOR)
  words[4]:set_color(m.Y_COLOR)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { run_time = 2 })
  C.blinks(staging, 2)
end
