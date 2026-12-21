-- Chapter2OpeningQuote: Einstein on mathematics and reality.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  m.play_opening_quote(scene, {
    quote = { "``So far as the theories of mathematics are about", 'reality,', '\\\\ they are not', 'certain;',
      'so far as they are', 'certain,', 'they are not \\\\ about', "reality.''" },
    highlighted_quote_terms = { ['reality,'] = m.BLUE, ['certain;'] = m.GREEN, ['certain,'] = m.GREEN,
      ["reality.''"] = m.BLUE },
    author = 'Albert Einstein',
    run_time = 5,
  })
end
