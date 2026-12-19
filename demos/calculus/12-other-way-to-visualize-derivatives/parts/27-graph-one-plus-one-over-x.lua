-- GraphOnePlusOneOverX: solving 1 + 1/x = x on a graph: phi = 1.618...
-- and phi's little brother -0.618....
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-one-plus-one-over-x'

return function(scene)
  scene:section('Two solutions', { source = 387 })
  scene:clear()
  local s = G.setup(scene)
  G.add_title(s)
  G.draw_graphs(s, true)
  G.show_solutions(s)
  local _ = m
end
