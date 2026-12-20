-- ShowComputer: a laptop drawn in, turning slowly.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A computer', { source = 19 })
  scene:clear()
  local laptop = m.Laptop({ width = 4 })
  scene:play(m.DrawBorderThenFill(laptop, { lag_ratio = 0.1, rate_func = m.smooth }))
  -- The laptop's slow turn about the vertical: a squeeze of its width.
  scene:play(m.ApplyMethod(laptop, function(l) l:stretch(0.55, 1) end, { run_time = 8, rate_func = m.there_and_back }))
  scene:play(m.FadeOut(laptop))
end
