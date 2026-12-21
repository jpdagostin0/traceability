-- LabeledThreeDVector: three dimensions. The class is empty in the source
-- (its clip was rendered separately in 3D); this draws the xy-plane in
-- perspective-free 3D, where the z-axis comes in (parts/07).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.three-d'

return function(scene)
  scene:section('Three dimensions', { source = 244 })
  scene:clear()
  T.build()
  scene:play(m.ShowCreation(T.x_axis), m.ShowCreation(T.y_axis), m.Write(T.x_label), m.Write(T.y_label),
    m.ShowCreation(T.vector), m.ShowCreation(T.shadow), { run_time = 2 })
end
