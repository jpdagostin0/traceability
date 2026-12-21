-- ThinkLikeAMathematician: pi R squared, and the question why the argument
-- worked. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.thumbs'

return function(scene)
  scene:section('Think like a mathematician', { source = 402 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local pi_R_squared = m.Tex('\\pi', 'R', '^2')
  pi_R_squared:set_color_by_tex('R', m.YELLOW)
  pi_R_squared:move_to(staging.students, m.UP)
  pi_R_squared:set_fill(nil, 0)
  scene:play(pi_R_squared:animate():shift(m.UP * 2):set_fill(nil, 1))
  staging:play_student_changes({ 'hooray', 'hooray', 'hooray' }, { look_at = pi_R_squared })
  scene:wait(2)
  staging:teacher_says('But why did \\\\ that work?')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  -- The video cuts in a screen of the unwrapped circle where they look.
  local screen = m.Screen({ height = 3.2, content = T.circle_graph }):to_corner(m.UL, m.MED_SMALL_BUFF)
  scene:play(m.FadeOut(pi_R_squared), m.FadeIn(screen))
  staging:look_at(m.UP * 2 + m.LEFT * 4)
  scene:wait(5)
end
