-- BrownianMotion (_2019/diffyq/part2/staging.py): "Brownian motion" over a
-- box of bouncing particles, the big one's path traced in blue.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local B = require 'parts.brownian'

return function(scene)
  C.start(scene, 'Brownian motion', 84)
  local L, duration = 3, 4
  local square = m.Square({ side_length = 2 * L })
  local title = m.TexText('Brownian motion', { font_size = 72 })
  title:next_to(square, m.UP)
  local frames = B.simulate({ L = L, duration = duration, random_seed = 2 })
  local clock = m.ValueTracker(0)
  local path = m.always_redraw(function() return B.path(frames, clock:get_value(), m.ORIGIN) end)
  local particles = m.always_redraw(function() return B.particles(frames, clock:get_value(), m.ORIGIN) end)
  scene:add(square, title, particles, path)
  scene:play(m.ChangeValue(clock, duration, { run_time = duration, rate_func = m.linear }))
end
