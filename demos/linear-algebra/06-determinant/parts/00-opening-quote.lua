-- OpeningQuote: Hamming on insight, not numbers.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { '“The purpose of computation is \\\\', 'insight', ', not ', 'numbers.', '”' },
    quote_arg_separator = '',
    highlighted_quote_terms = { insight = m.BLUE, ['numbers.'] = m.GREEN },
    author = 'Richard Hamming',
    run_time = 3,
  })
end
