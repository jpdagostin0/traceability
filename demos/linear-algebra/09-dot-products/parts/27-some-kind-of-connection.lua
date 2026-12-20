-- SomeKindOfConnection: the 1x2 matrix [2 3] squishes the plane onto the
-- line, and the vector (2, 3) sits in the plane.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.separate'

return function(scene)
  scene:section('Some kind of connection', { source = 425 })
  scene:clear()
  local s = S.build({ 2, 3 }, 4, 6, 'yx')
  scene:play(m.ShowCreation(s.plane), m.ShowCreation(s.number_line), m.ShowCreation(s.v_line),
    m.Write(s.numbers, { run_time = 2 }))
  scene:play(m.Write(s.matrix, { run_time = 1 }))
  S.squish(scene, s)
  scene:wait()
  scene:play(m.ShowCreation(s.vect))
  scene:play(m.TransformFromCopy(s.matrix, s.coords))
  scene:wait()
end
