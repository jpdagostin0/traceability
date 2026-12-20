-- ThreeDMovingVariableVectorWithCrossShowing (an empty class: a 3D
-- render): the white vector moves around with the red p present; p . u is
-- the signed volume every time.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('We found p', { source = 679 })
  local view = C.ctx.view
  view:play({ proj = 0, line = 0, box = 1 }, 1.5)
  for _, u in ipairs({ { -1.2, 0.2, 1.4 }, { 1.4, 0.8, 2.2 }, { 0.8, -1.4, -0.9 }, { -0.5, 1.2, 0.8 }, { 0.4, -1.0, 1.7 } }) do
    view:play({ u = u }, 3)
    view:wait(1)
  end
  scene:section('Computation meets geometry', { source = 703 })
  view:wait(6)
end
