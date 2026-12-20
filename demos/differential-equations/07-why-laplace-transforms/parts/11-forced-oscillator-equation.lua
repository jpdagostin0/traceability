-- ForcedOscillatorEquation (derivatives.py): the oscillator with a third,
-- external force F_0 cos(omega t); a box marks the force, then its
-- frequency omega.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A third, external force', 435)
  local ode = C.tex('m @a + \\mu @v + k @x = ', 'F_0 \\cos(', '@w', ' t)'):to_edge(m.UP)
  scene:add(ode)
  local rect = C.rect({ ode[2], ode[3], ode[4] }, { buff = 0.2, color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect))
  scene:wait()
  scene:section('Its own frequency', { source = 451 })
  scene:play(m.Transform(rect, C.rect(ode[3], { buff = 0.1, color = m.YELLOW, stroke_width = 2 })))
  scene:wait()
  scene:play(m.FadeOut(rect))
  scene:wait()
end
