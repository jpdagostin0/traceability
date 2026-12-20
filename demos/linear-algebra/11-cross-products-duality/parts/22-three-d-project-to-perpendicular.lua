-- ThreeDProjectToPerpendicular (an empty class: a 3D render): back to
-- the parallelepiped on (x, y, z), v and w.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The volume, another way', { source = 613 })
  local view = C.ctx.view
  view:play({ p = 0, line = 0, proj = 0, box = 1, para = 1 }, 2, { m.FadeOut(C.ctx.words) })
  view:wait(3)
end
