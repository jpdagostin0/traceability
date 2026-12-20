-- SoWeGotNowhere (_2019/diffyq/part3/pi_creature_scenes.py): "So we've
-- gotten nowhere!"; the teacher answers that sin(x) e^{-alpha t} isn't far
-- off.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'So we got nowhere?', 595)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  staging.teacher:change_mode('guilty')
  staging:student_says("So we've gotten\\\\nowhere!", { target_mode = 'angry' })
  staging:play_student_changes({ 'angry', 'angry', 'angry' })
  scene:wait()
  local text = m.VGroup(
    m.TexText('Actually,'),
    H.tex('\\sin\\left({x}\\right) e^{-\\alpha {t}}'),
    m.TexText("isn't far off.")
  ):arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  text:scale(0.8)
  staging:teacher_says(text)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = m.UP * 3 })
  scene:wait(3)
end
