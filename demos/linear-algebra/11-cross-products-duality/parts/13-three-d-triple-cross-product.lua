-- ThreeDTripleCrossProduct (an empty class: a 3D render): the
-- parallelepiped spanned by u, v and w, its volume the determinant.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Space = require 'parts.space'

return function(scene)
  scene:section('A parallelepiped', { source = 278 })
  C.beside(scene, function()
    local view = Space.new(scene, { center = C.RIGHT_HALF, scale = 1 })
    view:play({ uvec = 1 }, 1)
    view:play({ box = 1 }, 2)
    view:wait(4)
    scene:section('Signed volume', { source = 286 })
    view:play({ u = { 0.3, 0.6, -1.2 } }, 3)
    view:play({ u = { 0.4, -1.0, 1.7 } }, 3)
  end)
end
