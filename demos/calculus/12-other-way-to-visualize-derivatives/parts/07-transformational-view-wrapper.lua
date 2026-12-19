-- TransformationalViewWrapper: "Transformational view" over a frame.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('The transformational view', { source = 78 })
  scene:clear()
  local card = m.TexText('(preview of the transformational view)', { color = m.GREY_B, font_size = 32 })
  card:move_to(m.DOWN * 0.4)
  scene:add(card)
  W.play(scene, 'Transformational view')
end
