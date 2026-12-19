-- DomainColoringWrapper: "Complex -> Complex" over a frame (the
-- domain-coloured clip it framed is not ported: a placeholder card).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('Complex to complex', { source = 50 })
  scene:clear()
  local card = m.TexText('(a domain-coloured complex function)', { color = m.GREY_B, font_size = 32 })
  card:move_to(m.DOWN * 0.4)
  scene:add(card)
  W.play(scene, 'Complex $\\rightarrow$ Complex', { wait_time = 1 })
end
