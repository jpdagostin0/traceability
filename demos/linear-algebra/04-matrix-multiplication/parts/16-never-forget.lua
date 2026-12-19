-- NeverForget: "Never forget what this represents!"
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Never forget what it represents', { source = 429 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Never forget what \\\\ this represents!')
  C.random_blink(staging)
  local student = staging:get_students()[1]
  local bubble = student:get_bubble(m.VectorizedPoint(), { kind = 'thought' })
  scene:play(m.GrowFromCenter(bubble))
  -- The video holds here while the narration goes on.
  scene:wait(10)
  local function warp(p)
    p = p + m.DOWN * 2 + m.RIGHT
    return p * (20 / m.norm(p))
  end
  local all = m.VGroup(unpack(C.others(scene)))
  scene:play(m.ApplyPointwiseFunction(warp, all))
  scene:clear()
end
