-- ReferenceKhanVideo (_2019/diffyq/part2/pi_scenes.py): the teacher points
-- the students to the Khan Academy videos on the Laplacian.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The Khan Academy logo is a titled card.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Khan Academy videos', 915)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()
  local screen = staging:get_screen()
  scene:add(screen)
  local logo = m.ImageMobject('Khan Academy', { height = 1 })
  logo:next_to(teacher, m.UP, 2)
  logo:shift(m.LEFT * 2)
  scene:play(teacher:animate():change('raise_right_hand', screen))
  staging:play_student_changes({ 'thinking', 'pondering', 'thinking' }, { look_at = screen })
  scene:wait(5)
  scene:section('The Khan Academy logo', { source = 920 })
  scene:play(m.FadeInFromDown(logo))
  staging:look_at(screen)
  scene:wait(8)
end
