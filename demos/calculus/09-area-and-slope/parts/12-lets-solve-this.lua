-- LetsSolveThis: the integral of sin x over pi in the corner; "Let's
-- compute it", and what is the antiderivative of sin x?
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Let's compute it", { source = 326 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local expression = m.Tex('{\\int_0^\\pi ', ' \\sin(x)', '\\,dx \\over \\pi}', { display = true })
  expression:to_corner(m.UL)
  local question = m.TexText("What's the antiderivative \\\\ of", '$\\sin(x)$', '?', { arg_separator = ' ' })
  for _, tex_mob in ipairs({ expression, question }) do tex_mob:set_color_by_tex('sin', m.BLUE) end
  scene:add(expression)
  staging:teacher_says("Let's compute it.")
  scene:wait()
  staging:student_says(question, { kind = 'thought' })
  scene:wait(2)
end
