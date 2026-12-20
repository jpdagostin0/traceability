-- ReactToDefiningProperty: but that assumes we're in 2D; what about the CLT?
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Still not entirely satisfying', 1380)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local stds = staging:get_students()
  staging:play_student_changes({ 'sassy', 'hesitant', 'erm' }, { look_at = 3 * m.UP + 3 * m.LEFT })
  scene:wait(2)
  scene:section('That assumes we are in 2D', { source = 1386 })
  staging:says(stds[2], m.TexText('But that assumes', '\\\\', 'we\'re in 2D'):scale(0.7), { target_mode = 'angry' })
  scene:wait(3)
  scene:section('What about the central limit theorem?', { source = 1398 })
  staging:says(stds[3], m.TexText('What about', '\\\\', 'the Central', '\\\\', 'Limit Theorem?'):scale(0.7))
  scene:wait(3)
  staging:look_at(3 * m.UP + 3 * m.LEFT)
  scene:wait(3)
end
