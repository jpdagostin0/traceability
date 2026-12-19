-- SingleVectorToOutput: a point of space stands for the vector with its tip
-- there; the transformation moves that input vector to its output. (An
-- empty class in footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('A vector and its output', { source = 73 })
  scene:clear()
  S.three_d_camera(scene)
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.3 })
  local dot = m.Dot({ 1, 2, 1 }, { color = m.YELLOW, radius = 0.1 })
  scene:add(axes, lattice, dot)
  scene:wait()
  local v = m.Arrow3D(m.ORIGIN, { 1, 2, 1 }, { color = m.YELLOW })
  scene:play(m.GrowArrow(v), m.FadeOut(dot))
  scene:wait()
  S.apply(scene, S.EXAMPLE, { lattice, v }, { run_time = 4 })
  scene:move_camera({ theta = -70 * m.DEGREES, run_time = 2 })
end
