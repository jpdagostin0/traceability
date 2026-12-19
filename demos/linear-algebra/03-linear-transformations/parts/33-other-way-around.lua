-- OtherWayAround: what about going from a matrix to its transformation?
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('The other way around', { source = 535 })
  scene:clear()
  scene:play(m.Write(m.TexText('What about the other way around?')))
  scene:wait(2)
end
