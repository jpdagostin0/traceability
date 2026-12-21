-- TimeForAnActualParadox: "instantaneous rate of change" leads to
-- paradoxes. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Time for an actual paradox', { source = 858 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local words = m.TexText("``Instantaneous rate of change''")
  local paradoxes = m.TexText('Paradoxes')
  local arrow = m.Arrow(m.ORIGIN, m.DOWN, { buff = 0, color = m.YELLOW })
  local group = m.VGroup(words, arrow, paradoxes)
  group:arrange(m.DOWN)
  group:to_edge(m.UP)
  local teacher = staging:get_teacher()
  scene:play(teacher:animate():change('raise_right_hand', words), m.Write(words))
  scene:play(m.Write(arrow), m.Write(paradoxes))
  local anims = {}
  for i, mode in ipairs({ 'pondering', 'happy', 'hesitant' }) do
    anims[#anims + 1] = staging:get_students()[i]:animate():change(mode, words)
  end
  scene:play(unpack(anims))
  scene:wait(4)
end
