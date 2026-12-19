-- CannotUseLHopital: the derivative of e^x is itself a limit that looks
-- like 0/0, but L'Hopital's rule can't find it: that requires knowing the
-- derivative of e^x. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Derivative formulas can't come from it", { source = 994 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local deriv = m.Tex('{d(e^x)', '\\over \\,', 'dx}', '(', 'x', ')', '=',
    '\\lim', '_{h', '\\to 0}', '{e^{', 'x', '+', 'h}', '-', 'e^', 'x', '\\over \\,', 'h}')
  deriv:to_edge(m.UP)
  deriv:set_color_by_tex('x', m.RED)
  deriv:set_color_by_tex('dx', m.GREEN)
  deriv:set_color_by_tex('h', m.GREEN)
  deriv:set_color_by_tex('e^', m.YELLOW)

  local anims = { m.Write(deriv) }
  for _, pi in ipairs(staging:get_pi_creatures():get_family()) do
    if pi.pupils then anims[#anims + 1] = pi:animate():change('pondering', deriv) end
  end
  scene:play(unpack(anims))
  scene:wait()
  staging:student_says("Use L'H$\\hat{\\text{o}}$pital's rule!", { target_mode = 'hooray' })
  scene:wait()
  local answer = m.Tex('\\text{That requires knowing }', '{d(e^x)', '\\over \\,', 'dx}')
  answer:set_color_by_tex('e^', m.YELLOW)
  answer:set_color_by_tex('dx', m.GREEN)
  staging:teacher_says(answer, { target_mode = 'hesitant' })
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(3)
end
