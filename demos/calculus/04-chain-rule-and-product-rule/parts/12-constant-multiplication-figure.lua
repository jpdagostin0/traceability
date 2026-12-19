-- ConstantMultiplicationFigure: the box with a constant side; a nudge adds
-- only a strip of width d(sin(x)).
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.product'

return function(scene)
  scene:section('A box with a constant side', { source = 512 })
  scene:clear()
  local s = P.new(scene, {
    side_func = function() return 1 end,
    side_func_label = '\\text{Constant}',
    side_func_nudge_label = '',
    side_func_derivative = '',
    x_unit_to_space_unit = 3,
    default_x = 0.5,
    dx = 0.1,
  })
  s.box_label_group = P.get_box_label_group(s, s.default_x)
  s.x_slider = P.get_x_slider(s, s.default_x)
  scene:add(s.box_label_group, s.x_slider)
  P.nudge_x(s)
  scene:wait(2)
end
