-- ThreeDMovingVariableVector (an empty class: a 3D render): the white
-- vector u = (x, y, z) moves around and the parallelepiped on u, v, w
-- follows.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Space = require 'parts.space'

return function(scene)
  scene:section('The volume as a function of u', { source = 340 })
  C.beside(scene, function()
    local view = Space.new(scene, { center = C.RIGHT_HALF, scale = 1, u_label = '(x, y, z)', show = { uvec = 1, box = 1 } })
    view:wait(1)
    for _, u in ipairs({ { -1.2, 0.2, 1.4 }, { 1.4, 0.8, 2.2 }, { 0.8, -1.4, 0.9 }, { 0.4, -1.0, 1.7 } }) do
      view:play({ u = u }, 3)
      view:wait(1)
    end
  end)
end
