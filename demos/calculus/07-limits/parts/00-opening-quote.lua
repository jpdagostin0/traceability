-- Chapter7OpeningQuote: Bertrand Russell on continuity and the infinitely
-- little.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = {
      ' Calculus required ', 'continuity', ', and ', 'continuity ',
      'was supposed to require \\\\ the ', 'infinitely little', '; but nobody could \\\\ discover what the ',
      'infinitely little', ' might be. ',
    },
    quote_arg_separator = '',
    highlighted_quote_terms = { continuity = m.BLUE, infinitely = m.GREEN },
    author = 'Bertrand Russell',
  })
end
