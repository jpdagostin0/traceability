-- Chapter9OpeningQuote: Gian-Carlo Rota on proving theorems.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { 'We often hear that mathematics consists mainly of', 'proving theorems.',
      'Is a writer\'s job mainly that of\\\\', 'writing sentences?' },
    highlighted_quote_terms = { ['proving theorems.'] = m.MAROON_B, ['writing sentences?'] = m.MAROON_B },
    author = 'Gian-Carlo Rota',
  })
end
