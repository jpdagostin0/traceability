-- FromKAWrapper: the teacher points to Khan Academy videos on the 3D curl;
-- the focus here is the 2D version. A TeacherStudentsScene: the pi
-- creatures are stand-ins (see manim/creatures.lua).
--
-- Change: the screen held Khan Academy footage; it is a titled card here.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Curl in three dimensions', { source = 319 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  local screen = staging:get_screen()
  local card = m.ImageMobject('Khan Academy', { caption = 'Curl in three dimensions', height = screen:get_height() * 0.9,
    aspect = screen:get_width() / screen:get_height() })
  card:move_to(screen)
  scene:add(staging:get_pi_creatures(), screen, card)
  teacher:change_mode('raise_right_hand')
  for i, mode in ipairs({ 'pondering', 'confused', 'hooray' }) do students[i]:change_mode(mode) end
  staging:look_at(screen)
  scene:wait(2)
  staging:play_student_changes({ 'erm', 'happy', 'confused' }, { look_at = screen })
  scene:wait(3)
  for i, mode in ipairs({ 'happy', 'hooray', 'happy' }) do students[i]:change_mode(mode) end
  staging:teacher_says(m.TexText('Our focus is \\\\ the 2d version'))
  scene:wait()
end
