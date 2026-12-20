-- ThreeDDotProductWithCross (an empty class: a 3D render): that is the
-- dot product with a vector perpendicular to v and w, as long as the
-- parallelogram's area; with the right direction, signs agree too.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A dot product with a perpendicular vector', { source = 651 })
  local view = C.ctx.view
  view:play({ p = 1 }, 2, { m.FadeOut(C.ctx.words) })
  local words = m.TexText('Length = (Area of', 'parallelogram', ')', { arg_separator = ' ' })
  words[2]:set_color(m.BLUE)
  words:scale(0.8):to_corner(m.UL):add_background_rectangle()
  view:play({}, 1.5, { m.Write(words) })
  view:wait(4)
  scene:section('The signs line up', { source = 663 })
  view:play({ box = 1, proj = 1 }, 1.5)
  view:play({ u = { 0.3, 0.6, -1.2 } }, 4)
  view:wait(2)
  view:play({ u = { 0.4, -1.0, 1.7 } }, 4)
  view:play({}, 1, { m.FadeOut(words) })
end
