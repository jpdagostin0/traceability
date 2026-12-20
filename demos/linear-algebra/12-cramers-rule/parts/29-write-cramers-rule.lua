-- WriteCramersRule: the name over the solved system.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section("Cramer's rule", { source = 613 })
  local words = m.TexText('“Cramer’s Rule”')
  words:set_width(m.FRAME_WIDTH - m.LARGE_BUFF)
  words:add_background_rectangle()
  words:set_z_index(300)
  scene:play(m.Write(words))
  scene:wait()
  scene:play(m.FadeOut(words))
end
