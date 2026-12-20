-- QuickRecap (derivative_supplements.py): Mortimer announces a quick recap
-- of the series so far.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Quick recap', 66)
  local morty = m.Mortimer():flip()
  morty:to_edge(m.DOWN, 1.0):shift(m.LEFT)
  scene:add(morty)
  scene:play(m.PiCreatureSays(morty, m.Text('Quick Recap', { font_size = 72 })))
  scene:play(m.Blink(morty))
  scene:wait(2)
end
