-- MneumonicExample: left d right, right d left, for sin(x) x squared. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Left d right, right d left', { source = 452 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local deriv_q = m.Tex('\\frac{d}{dx}(', '\\sin(x)', 'x^2', ')')
  local left, right = deriv_q[2], deriv_q[3]
  deriv_q:to_edge(m.UP)
  local words = m.TexText('Left ', 'd(Right) ', '+', ' Right ', 'd(Left)', { arg_separator = '' })
  local deriv = m.Tex('\\sin(x)', '2x', '+', 'x^2', '\\cos(x)')
  for _, mob in ipairs({ words, deriv }) do
    m.VGroup(mob[2], mob[5]):set_color(m.GREEN)
    mob:next_to(deriv_q, m.DOWN, m.MED_LARGE_BUFF)
  end
  deriv:shift(words[3]:get_center() - deriv[3]:get_center())

  scene:add(words)
  staging:get_teacher():change_mode('raise_right_hand')
  scene:play(m.Write(deriv_q))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })

  local left_words = m.VGroup(words[1], words[2])
  local left_terms = m.VGroup(deriv[1], deriv[2])
  scene:play(left_words:animate():next_to(left_terms, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT))
  scene:play(m.ReplacementTransform(left_words:copy(), left_terms))
  scene:wait()
  scene:play(m.Indicate(left), m.Indicate(left_words[1]), m.Indicate(left_terms[1]))
  scene:wait()
  scene:play(m.Indicate(right), m.Indicate(left_words[2]), m.Indicate(left_terms[2]))
  scene:wait()

  local right_words = m.VGroup(words[3], words[4], words[5])
  local right_terms = m.VGroup(deriv[3], deriv[4], deriv[5])
  scene:play(right_words:animate():next_to(right_terms, m.DOWN, m.MED_LARGE_BUFF, m.LEFT))
  scene:play(m.ReplacementTransform(right_words:copy(), right_terms))
  scene:wait()
  scene:play(m.Indicate(right), m.Indicate(right_words[2]), m.Indicate(right_terms[2]))
  scene:wait()
  scene:play(m.Indicate(left), m.Indicate(right_words[3]), m.Indicate(right_terms[3]))
  scene:wait(3)

  scene:section('Strange out of context', { source = 474 })
  staging:get_teacher():change_mode('shruggie')
  scene:play(m.Blink(staging:get_teacher()))
  scene:wait()
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(3)
end
