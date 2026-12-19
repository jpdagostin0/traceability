-- LeadIntoASpecificExample: "An example should help", with the derivative
-- definition in the corner. A TeacherStudentsScene with stand-ins.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.secant'

return function(scene)
  scene:section('An example should help', { source = 625 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local dot = m.Dot():to_corner(m.UL, m.SMALL_BUFF)
  local deriv_def = S.derivative_definition(dot:get_center())
  staging:teacher_says('An example \\\\ should help.')
  scene:wait()
  local anims = { m.Write(deriv_def) }
  for _, student in ipairs(staging:get_students()) do anims[#anims + 1] = student:animate():change('thinking', dot) end
  scene:play(unpack(anims))
  for _, k in ipairs({ 2, 1, 3 }) do
    scene:play(m.Blink(staging:get_students()[k]))
    scene:wait()
  end
end
