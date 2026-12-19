-- ExponentRatioWithEight: AnalyzeExponentRatio for 8^t, from the calculator
-- on: the constant is 2.0794...
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local E = require 'parts.exponent-ratio'

return function(scene)
  scene:section('The constant for 8^t', { source = 411 })
  scene:clear()
  E.play(scene, { base = 8, base_str = '8', skip_to_values = true })
end
