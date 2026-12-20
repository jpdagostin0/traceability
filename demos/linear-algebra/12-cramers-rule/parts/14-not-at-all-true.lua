-- NotAtAllTrue: the verdict written over the faded dot-product scene.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Not at all true', { source = 231 })
  local rect = m.FullScreenFadeRectangle()
  rect:set_z_index(200)
  local words = m.TexText('Not at all \\\\ True')
  words:set_color(m.RED)
  words:set_width(m.FRAME_WIDTH - 2 * m.MED_LARGE_BUFF)
  words:set_height(math.min(words:get_height(), 4))
  words:set_z_index(201)
  scene:add(rect)
  scene:play(m.Write(words))
  scene:wait()
end
