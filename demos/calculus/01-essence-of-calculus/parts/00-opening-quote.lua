-- Chapter1OpeningQuote: Hilbert on the special case.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { "``The art of doing mathematics is finding \\\\ that", 'special case',
      "that contains all the \\\\ germs of generality.''" },
    highlighted_quote_terms = { ['special case'] = m.BLUE },
    author = 'David Hilbert',
    run_time = 4,
  })
end
