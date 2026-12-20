-- RememberGraphDuality: an early video on graph duality.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Graph duality', { source = 736 })
  scene:clear()
  local words = m.TexText('Some of you may remember an \\\\ early video I did on graph duality')
  words:to_edge(m.UP)
  scene:play(m.Write(words))
  scene:wait()
end
