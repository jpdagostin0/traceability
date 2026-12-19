-- Chapter10OpeningQuote: John B. Conway on examples.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { 'For me, mathematics is a collection of ', 'examples', '; a \\\\ ', 'theorem',
      ' is a statement about a collection of ', 'examples', ' and the \\\\ purpose of proving ', 'theorems',
      ' is to classify and explain the ', 'examples', '.' },
    quote_arg_separator = '',
    highlighted_quote_terms = { examples = m.BLUE },
    author = 'John B. Conway',
    run_time = 7,
  })
end
