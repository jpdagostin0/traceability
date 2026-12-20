-- FootnoteOnSwappingIntegralAndSum (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A footnote: swapping sums and integrals needs care with infinities.
local m = require 'manim'

return function(scene)
  scene:section('Footnote on swapping', { source = 1205 })
  local words = m.TexText('Typically in math, you have to be more\\\\careful swapping the order of sums like\\\\'
    .. 'this when infinities are involved. Again,\\\\such questions are what real analysis\\\\is built for.')
  words:scale(0.8)
  words:to_corner(m.DL)
  words:add_background_rectangle({ fill_opacity = 0.9 })
  scene:play(m.FadeIn(words))
  scene:wait(3)
  scene:play(m.FadeOut(words))
end
