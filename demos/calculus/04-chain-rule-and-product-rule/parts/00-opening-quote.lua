-- Chapter4OpeningQuote: peeling an onion.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = {
      "``Using the chain rule is like peeling an onion: you have to \\\\",
      'deal with each layer at a time, and if it is too big you will \\\\',
      "start crying.''",
    },
    author = '(Anonymous professor)',
  })
end
