-- TransitionToParallelogramIdea: a student objects that rotations are a
-- special case; the teacher turns to other views of x and y.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A super specific case', { source = 326 })
  local staging = C.teacher_students(scene)
  local teacher_words = m.TexText('Now ask about \\\\ other geometric \\\\ views of', '$x$', 'and', '$y$',
    { arg_separator = ' ' })
  teacher_words[2]:set_color(C.X_COLOR)
  teacher_words[4]:set_color(C.Y_COLOR)
  staging.teacher:change_mode('guilty')
  staging:student_says("But that's a super \\\\ specific case", { target_mode = 'sassy' })
  staging:play_student_changes({ 'confused', 'sassy', 'angry' })
  scene:wait()
  staging:teacher_says(teacher_words)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait()
end
