-- MaxwellsEquations (second part): div B = 0 singled out.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

return function(scene, ctx)
  scene:section('No magnetic sources', { source = 403 })
  scene:clear()
  local s = ctx.maxwell
  scene:add(s.title, s.defs, s.equations)
  local equations = s.equations
  -- circle_magnetic_divergence
  scene:play(equations[1]:animate():set_opacity(X.FADED_OPACITY), equations[2]:animate():set_opacity(1))
  local rect = m.SurroundingRectangle(equations[2])
  scene:play(m.Create(rect))
  scene:wait(3)
  -- The video keeps the box through the inset that follows (part 23).
  ctx.div_b_rect = rect
end
