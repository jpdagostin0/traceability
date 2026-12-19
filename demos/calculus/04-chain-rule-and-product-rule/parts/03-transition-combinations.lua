-- TransitionFromLastVideo, second half: sums, products and compositions,
-- why subtraction and division add nothing new, and a monstrous expression
-- peeled layer by layer.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local T = require 'parts.transition'

return function(scene)
  scene:section('Combining functions', { source = 35 })
  scene:clear()
  local s = T.new(scene)
  -- The first half, which the video left for the spring.
  scene:force_skipping()
  T.simple_rules(s)
  scene:revert_to_original_skipping_status()

  T.combination_rules(s)
  scene:section('Subtraction and division', { source = 60 })
  T.subtraction_and_division(s)
  scene:section('A monstrous expression', { source = 77 })
  T.monster(s)
  scene:section('Sum, product, composition', { source = 98 })
  T.bring_back(s)
end
