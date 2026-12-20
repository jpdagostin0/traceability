-- MentionSine: "Let's tackle sin(theta)", and a student's thought bubble
-- the scene zooms into. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Trigonometric functions', { source = 756 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says("Let's tackle $\\sin(\\theta)$")
  staging:play_student_changes({ 'pondering', 'hooray', 'erm' })
  scene:wait(2)
  -- student_thinks(''), then zoom_in_on_thought_bubble: the empty bubble
  -- grows until it fills the screen.
  local student = staging:get_students()[2]
  local bubble = student:get_bubble(m.VectorizedPoint(), { kind = 'thought' })
  bubble.shape:set_fill(m.BLACK, 1)
  scene:play(m.GrowFromCenter(bubble.shape), m.FadeOut(staging.bubbles[staging:get_teacher()]))
  staging.bubbles[staging:get_teacher()] = nil
  scene:wait()
  -- 30: past the portrait reader pane's edges too (manim pushes everything
  -- out to a circle of radius 11 around the bubble).
  scene:play(bubble.shape:animate():scale(30, { about_point = bubble.shape:get_center() }), { run_time = 2 })
end
