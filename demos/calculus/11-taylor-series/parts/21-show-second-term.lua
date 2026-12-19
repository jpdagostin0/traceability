-- ShowSecondTerm: "Now for something fun!", a geometric view of the
-- second-order term. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Something fun', { source = 866 })
  scene:clear()
  local colors = { m.BLUE, m.YELLOW, m.GREEN }
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()
  local polynomial = m.Tex('f(a)', '+', '\\frac{df}{dx}(a)', '(x - a)', '+', '\\frac{d^2 f}{dx^2}(a)', '(x - a)^2')
  polynomial[1]:set_color(colors[1])
  polynomial[3]:set_color(colors[2])
  polynomial[6]:set_color(colors[3])
  polynomial:next_to(teacher, m.UL)
  polynomial:shift(m.MED_LARGE_BUFF * m.UP)
  local second_term = m.VGroup(polynomial[6], polynomial[7])
  local box = m.Rectangle({ color = colors[3], stroke_color = colors[3], width = second_term:get_width() * 1.1,
    height = second_term:get_height() * 1.2 })
  box:move_to(second_term)
  local words = m.TexText('Geometric view')
  words:next_to(box, m.UP)
  staging:teacher_says('Now for \\\\ something fun!', { target_mode = 'hooray' })
  scene:wait(2)
  teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  scene:play(m.Write(polynomial))
  scene:play(m.Create(box), m.FadeIn(words))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = polynomial })
  scene:wait(3)
end
