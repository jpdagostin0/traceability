-- NotTheMostComputationallyEfficient: the warning written over a faded
-- screen.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Not the most efficient', { source = 51 })
  scene:clear()
  scene:add(m.FullScreenFadeRectangle())
  local words = m.TexText('Not the most \\\\ computationally efficient')
  words:set_color(m.RED)
  words:set_width(m.FRAME_WIDTH - 2 * m.MED_LARGE_BUFF)
  scene:play(m.Write(words))
  scene:wait()
end
