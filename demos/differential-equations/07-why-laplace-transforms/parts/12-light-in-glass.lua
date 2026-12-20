-- A reminder of the video on why light slows down in glass, where a charge
-- in the material is the oscillator and the light wave the external force:
-- footage of another video, shown here as a titled card.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful".
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Light in glass', 458)
  local ode = C.tex('m @a + \\mu @v + k @x = F_0 \\cos(@w t)', { font_size = 36 }):to_edge(m.UP)
  scene:add(ode)
  local card = m.ImageMobject('Why_light_slows_down_in_glass', { height = 4.5,
    caption = 'A charge in the glass is the oscillator; the incoming light wave is the force' })
  card:shift(m.DOWN * 0.4)
  scene:play(m.FadeIn(card))
  scene:wait(14)
  scene:play(m.FadeOut(card))
end
