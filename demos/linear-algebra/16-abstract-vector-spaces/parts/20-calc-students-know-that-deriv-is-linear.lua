-- CalcStudentsKnowThatDerivIsLinear: calculus students already know d/dx is linear.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('The derivative is linear', { source = 378 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  local words = C.text('Calc students subconsciously \\\\ know that', '$\\dfrac{d}{dx}$', 'is linear')
  words[2]:set_color(m.BLUE)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'confused', 'erm' })
  C.random_blink(scene, cast, 3)
end
