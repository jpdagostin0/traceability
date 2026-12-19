-- MoreToBeSaid: Lagrange error bounds, convergence tests, ...; more to
-- learn about everything. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('More to learn', { source = 1256 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local randy = staging:get_students()[2]
  local words = m.TexText('Lagrange error bounds, ', 'convergence tests, ', '$\\dots$')
  words[1]:set_color(m.BLUE)
  words[2]:set_color(m.GREEN)
  words:to_edge(m.UP)
  local fade_rect = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 0.7 })
  local rect = m.Rectangle({ height = 9, width = 16, color = m.WHITE })
  rect:set_height(m.FRAME_HEIGHT / 2)
  rect:to_corner(m.UR)
  staging:teacher_says("There's still \\\\ more to learn!", { target_mode = 'surprised' })
  for i = 1, 3 do
    scene:play(m.FadeIn(words[i]))
    scene:wait()
  end
  staging:teacher_says('About everything')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait()
  staging:remove_bubbles()
  scene:play(m.FadeOut(words), m.FadeIn(fade_rect))
  scene:add(randy)
  scene:play(randy:animate():change('happy', rect))
  scene:play(m.Create(rect))
  scene:wait(4)
  scene:section('The fundamental intuition', { source = 1288 })
  scene:play(m.Blink(randy))
  scene:wait(2)
end
