-- AskAboutSymmetry: why does v . w equal w . v?
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why is it symmetric?', { source = 131 })
  local staging = C.teacher_students(scene)
  local v, w = C.vec('v'), C.vec('w')
  local question = m.Tex('\\text{Why does }', v, '\\cdot', w, '=', w, '\\cdot', v, '\\text{?}')
  question[2]:set_color(C.V_COLOR)
  question[8]:set_color(C.V_COLOR)
  question[4]:set_color(C.W_COLOR)
  question[6]:set_color(C.W_COLOR)
  staging:student_says(question, { target_mode = 'raise_left_hand' })
  staging:play_student_changes({ 'confused' })
  local teacher = staging:get_teacher()
  scene:play(m.ApplyMethod(teacher, function(t) t:change_mode('pondering') end))
  scene:play(m.ApplyMethod(teacher, function(t) t:look(m.RIGHT) end))
  scene:play(m.ApplyMethod(teacher, function(t) t:look(m.LEFT) end))
  staging:blink()
end
