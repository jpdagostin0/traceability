-- Chapter3OpeningQuote: a quote on imagination, attributed to Hilbert.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = {
      "``You know, for a mathematician, he did not have \\\\ enough",
      'imagination.',
      "But he has become a poet and \\\\ now he is fine.''",
    },
    highlighted_quote_terms = { ['imagination.'] = m.BLUE },
    author = 'David Hilbert',
  })
end
