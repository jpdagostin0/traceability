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

-- The video lays chapter8.py's WriteCrossProductProperties over the left
-- half, the render on the right.
return function(scene)
  scene:section('The geometric properties', { source = 73 })
  scene:clear()
  local view = Space.new(scene, { center = m.vec(3.6, -0.6, 0), scale = 1.05 })
  local v_tex, w_tex, p_tex = C.vect_tex('v', 'w', 'p')
  local cross_product = m.Tex(v_tex, '\\times', w_tex, '=', p_tex)
  cross_product:set_color_by_tex(v_tex, C.V_COLOR)
  cross_product:set_color_by_tex(w_tex, C.W_COLOR)
  cross_product:set_color_by_tex(p_tex, C.P_COLOR)
  cross_product:move_to(m.vec(-3.5, 2.95, 0))
  local brace = m.Brace(cross_product[5])
  brace:stretch_to_fit_width(0.7)
  local vector = brace:get_text('vector')
  vector:set_color(C.P_COLOR)
  scene:play(m.Write(cross_product), m.GrowFromCenter(brace), m.Write(vector))
  view:wait(2)
  scene:section('Area of the parallelogram', { source = 80 })
  local area = m.TexText('Length of ', '$' .. p_tex .. '$', '\\\\ = ', "(parallelogram's area)")
  area:set_color_by_tex('$' .. p_tex .. '$', C.P_COLOR)
  area:set_color_by_tex("(parallelogram's area)", m.BLUE)
  area:set_width(m.FRAME_X_RADIUS - 1)
  area:next_to(m.VGroup(cross_product, vector), m.DOWN, m.LARGE_BUFF)
  view:play({ para = 1 }, 1.5, { m.Write(area, { run_time = 1 }) })
  view:play({ p = 1 }, 2)
  view:wait(2)
  scene:section('Perpendicular to v and w', { source = 85 })
  local perp = m.TexText('Perpendicular to', '$' .. v_tex .. '$', 'and', '$' .. w_tex .. '$',
    { arg_separator = ' ' })
  perp:set_color_by_tex('$' .. v_tex .. '$', C.V_COLOR)
  perp:set_color_by_tex('$' .. w_tex .. '$', C.W_COLOR)
  perp:next_to(area, m.DOWN, m.LARGE_BUFF)
  view:play({ line = 1 }, 1.5, { m.Write(perp) })
  view:wait(1.5)
  scene:section('The right hand rule', { source = 88 })
  local rule = m.TexText('Right hand rule')
  rule:next_to(perp, m.DOWN, m.LARGE_BUFF)
  view:play({ line = 0 }, 1.5, { m.Write(rule) })
  -- Forefinger along v, middle finger along w, thumb along p: the view
  -- turns to show the three from where the right hand would hold them.
  view:play({ theta = view.theta:get_value() + 1.2 }, 6)
  view:wait(4)
end
