-- LurkingQuestion: why is the numerical process connected to projection?
-- The most satisfying answer comes from duality.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why does it have to do with projection?', { source = 236 })
  local staging = C.teacher_students(scene)
  staging:play_student_changes({ 'raise_right_hand', 'confused', 'raise_left_hand' })
  C.blinks(staging, 5)
  scene:section('Duality', { source = 250 })
  local answer = m.TexText('The most satisfactory \\\\ answer comes from', 'duality', { arg_separator = ' ' })
  answer[2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  staging:teacher_says(answer)
  C.blinks(staging, 2)
  staging:says(staging:get_teacher(), m.VectorizedPoint(), { kind = 'thought' })
  local everything = m.VGroup(unpack(C.snapshot(scene)))
  scene:play(m.ApplyPointwiseFunction(function(p)
    local q = m.tovec(p) + m.DOWN * 2
    local n = math.sqrt(q[1] * q[1] + q[2] * q[2] + q[3] * q[3])
    if n < 1e-6 then return q end
    return q * (10 / n)
  end, everything))
end
