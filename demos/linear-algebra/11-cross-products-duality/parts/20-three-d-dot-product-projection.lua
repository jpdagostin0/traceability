-- ThreeDDotProductProjection (an empty class: a 3D render): the dot
-- product with p projects onto p's line.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Dot product as projection', { source = 597 })
  local view = C.ctx.view
  view:play({ box = 0, para = 0 }, 1.5, { m.FadeOut(C.ctx.words) })
  view:play({ p = 1, line = 1 }, 2)
  view:play({ proj = 1 }, 2)
  view:wait(2)
end
