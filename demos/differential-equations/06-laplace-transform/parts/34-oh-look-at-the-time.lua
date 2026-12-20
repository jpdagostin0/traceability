-- OhLookAtTheTime and TimePassing: the worked example will wait for the next
-- chapter.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('A test drive next time', { source = 1986 })
  scene:clear()
  L.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local clock = m.Clock():scale(0.8):to_corner(m.UL)
  staging:play_student_changes({ 'dejected', 'tired', 'pondering' }, { look_at = 3 * m.UP })
  scene:play(m.FadeIn(clock))
  scene:play(m.ClockPassesTime(clock, { hours_passed = 2, run_time = 6 }))
  staging:play_student_changes({ 'tease', 'well', 'happy' }, { look_at = staging:get_teacher() })
  scene:wait(3)
end
