-- ThreeDShowParallelogramAndCrossProductVector (an empty class in
-- chapter8.py: a 3D render): v x w is as long as the parallelogram's area,
-- perpendicular to it, and follows the right hand rule.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local Space = require 'parts.space'

return function(scene)
  scene:section('The geometric properties', { source = 73 })
  scene:clear()
  local view = Space.new(scene)
  view:wait(3)
  scene:section('Area of the parallelogram', { source = 80 })
  local area = m.TexText('Length = Area of parallelogram')
  area:set_color_by_tex('parallelogram', m.BLUE)
  area:scale(0.8):to_corner(m.UL):add_background_rectangle()
  view:play({ para = 1 }, 1.5, { m.Write(area) })
  view:play({ p = 1 }, 2)
  view:wait(2)
  scene:section('Perpendicular to v and w', { source = 85 })
  local perp = m.TexText('Perpendicular to', '$' .. C.vect_tex('v') .. '$', 'and', '$' .. C.vect_tex('w') .. '$',
    { arg_separator = ' ' })
  perp[2]:set_color(C.V_COLOR)
  perp[4]:set_color(C.W_COLOR)
  perp:scale(0.8):next_to(area, m.DOWN, m.MED_SMALL_BUFF, m.LEFT):add_background_rectangle()
  view:play({ line = 1 }, 1.5, { m.Write(perp) })
  view:wait(1.5)
  scene:section('The right hand rule', { source = 88 })
  local rule = m.TexText('Right hand rule')
  rule:scale(0.8):next_to(perp, m.DOWN, m.MED_SMALL_BUFF, m.LEFT):add_background_rectangle()
  view:play({ line = 0 }, 1.5, { m.Write(rule) })
  -- Forefinger along v, middle finger along w, thumb along p: the view
  -- turns to show the three from where the right hand would hold them.
  view:play({ theta = view.theta:get_value() + 1.2 }, 6)
  view:wait(4)
end
