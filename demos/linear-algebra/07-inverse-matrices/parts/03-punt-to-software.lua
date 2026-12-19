-- PuntToSoftware: in practice software does the computing.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Let the computers compute', { source = 46 })
  scene:clear()
  scene:play(m.Write(m.TexText('Let the computers do the computing')))
  scene:wait(2)
end
