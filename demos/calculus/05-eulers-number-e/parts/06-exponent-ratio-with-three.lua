-- ExponentRatioWithThree: AnalyzeExponentRatio for 3^t, from the calculator
-- on: the constant is 1.0986...
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local E = require 'parts.exponent-ratio'

return function(scene)
  scene:section('The constant for 3^t', { source = 389 })
  scene:clear()
  E.play(scene, { base = 3, base_str = '3', skip_to_values = true })
end
