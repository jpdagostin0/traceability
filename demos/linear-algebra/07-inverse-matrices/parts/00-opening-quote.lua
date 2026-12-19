-- OpeningQuote: Cantor on asking the right question.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { 'To ask the', 'right question\\\\', 'is harder than to answer it.' },
    highlighted_quote_terms = { ['right question'] = m.BLUE },
    author = 'Georg Cantor',
    run_time = 1,
  })
end
