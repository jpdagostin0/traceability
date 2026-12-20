-- ShowSpringInWindGraph (opening): a mass on a spring pushed by a wind that
-- blows back and forth (F_0 cos(omega t)), its position traced over time in
-- a graph across the top: irregular at first, then a steady rhythm.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/shm.py, SpringInTheWind / ShowSpringInWindGraph, of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.spring'

local W = S.W

return function(scene)
  C.start(scene, 'A spring in the wind', 0)
  W.frame(scene)
  local set = W.build()
  scene:add(set.spring)
  scene:play(m.FadeIn(set.wind))
  scene:add(set.block, set.axes, set.time_label, set.trace)
  -- self.wait(t_max): the wind keeps blowing while the narration asks its questions.
  scene:play(m.ChangeValue(set.clock, 51, { rate_func = m.linear }), { run_time = 51 })
  W.set = set
end
