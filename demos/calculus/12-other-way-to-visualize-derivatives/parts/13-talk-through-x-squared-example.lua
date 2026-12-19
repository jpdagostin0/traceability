-- TalkThroughXSquaredExample: x^2 takes 1 to 1, 2 to 4, 3 to 9, ..., and
-- every point in between.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local X = require 'parts.x-squared'

return function(scene)
  scene:section('x squared as a transformation', { source = 179 })
  local s = X.setup(scene)
  X.add_title(s)
  X.show_specific_points_mapping(s)
end
