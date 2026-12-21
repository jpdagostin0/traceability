-- ExpFootnoteOpeningQuote: Francois le Lionnais on e^x, its own derivative.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { "``Who has not been amazed to learn that the function \\\\", '$y = e^x$,',
      'like a phoenix rising again from its own ashes, is its \\\\', "own derivative?''" },
    highlighted_quote_terms = { ['$y = e^x$,'] = m.MAROON_B },
    author = 'Francois le Lionnais',
    run_time = 4,
  })
end
