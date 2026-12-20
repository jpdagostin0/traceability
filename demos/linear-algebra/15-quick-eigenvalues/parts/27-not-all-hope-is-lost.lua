-- NotAllHopeIsLost: "There's still a good example here."
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'There is still a good example here', 564)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says(m.TexText("There's still a\\\\ good example here"), { target_mode = 'speaking',
    added_anims = C.change_students(staging, { 'erm', 'sassy', 'hesitant' }) })
  scene:wait(2)
end
