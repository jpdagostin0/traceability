-- WhyTortureMatrices (a TeacherStudentsScene): question marks, and "Why
-- would you ever want to do that?". Stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Why torture matrices?', { source = 326 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local students = staging:get_students()
  scene:add(staging:get_pi_creatures())
  local screen = m.ScreenRectangle({ height = 3.5 }):to_corner(m.UL)
  -- The video's screen shows the Theorem / Definition frame (2:59).
  local backing = m.BackgroundRectangle(screen, { fill_color = m.BLACK, fill_opacity = 1, buff = 0 })
  scene:add(backing, screen)
  local still = scene.theorem_still
  if still then
    still = still:copy()
    still:set_height(screen:get_height() - 0.3)
    if still:get_width() > screen:get_width() - 0.3 then still:set_width(screen:get_width() - 0.3) end
    still:move_to(screen)
    scene:add(still)
  end
  staging:play_student_changes({ 'maybe', 'confused', 'erm' }, { look_at = screen })
  local q_marks = m.VGroup()
  for _, student in ipairs(students) do
    q_marks:add(m.Tex('???'):next_to(student, m.UP))
  end
  scene:play(m.FadeIn(q_marks, { shift = m.UP * 0.25, lag_ratio = 0.1, run_time = 2 }))
  scene:wait(2)
  staging:student_says(m.TexText('Why...would you\\\\ever want\\\\to do that?'), { index = 3,
    added_anims = { m.FadeOut(q_marks) } })
  staging:play_student_changes({ 'confused', 'pondering', 'raise_left_hand' }, { look_at = screen })
  scene:wait(2)
  scene:play(students[1]:animate():change('erm'))
  scene:wait(7)
end
