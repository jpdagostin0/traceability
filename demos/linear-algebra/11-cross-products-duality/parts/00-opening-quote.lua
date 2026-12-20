-- OpeningQuote: Deligne on the difficulty of a proof.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  m.play_opening_quote(scene, {
    quote = {
      'From [Grothendieck], I have also learned not \\\\', 'to take glory in the ',
      'difficulty of a proof:', '\\\\ difficulty means we have not understood. \\\\',
      'The idea is to be able to ', 'paint a landscape', '\\\\ in which the proof is obvious.',
    },
    highlighted_quote_terms = { ['difficulty of a proof:'] = m.RED, ['paint a landscape'] = m.GREEN },
    author = 'Pierre Deligne',
    run_time = 4,
  })
end
