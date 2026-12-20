-- ThreeDMovingVariableVector again (an empty class: a 3D render): which
-- p gives p . (x, y, z) = the signed volume of the parallelepiped on
-- (x, y, z), v and w? The shot continues through part 25.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Space = require 'parts.space'

return function(scene)
  scene:section('The same question, geometrically', { source = 576 })
  scene:clear()
  local view = Space.new(scene, { u_label = '(x, y, z)', show = { uvec = 1, para = 1, box = 1 } })
  C.ctx.view = view
  local question = m.TexText('What', '$' .. C.vect_tex('p') .. '$', 'has the property that', { arg_separator = ' ' })
  question:set_color(m.YELLOW)
  question[2]:set_color(C.P_COLOR)
  local p_dot = m.Tex(C.ctex(C.vect_tex('p'), C.P_COLOR) .. '\\cdot\\begin{bmatrix}x\\\\y\\\\z\\end{bmatrix} = \\text{(signed volume)}')
  p_dot:scale(0.8)
  local words = m.VGroup(question, p_dot)
  words:arrange(m.DOWN, m.MED_SMALL_BUFF)
  words:to_edge(m.UP, 0.2)
  words:add_background_rectangle()
  view:play({}, 2, { m.Write(question) })
  view:play({}, 2, { m.Write(p_dot) })
  for _, u in ipairs({ { -1.0, 0.4, 1.4 }, { 1.2, 0.9, 2.0 }, { 0.6, -1.2, 1.0 } }) do
    view:play({ u = u }, 3)
    view:wait(1)
  end
  view:play({ u = { 0.4, -1.0, 1.7 } }, 2)
  C.ctx.words = words
end
