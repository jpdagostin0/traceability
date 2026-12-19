-- ExponentRatioWithE: AnalyzeExponentRatio for e^t, from the calculator
-- (the video shows only the calculator): the constant is 1, so e^t is its
-- own derivative.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local E = require 'parts.exponent-ratio'

return function(scene)
  scene:section('The constant for e^t', { source = 502 })
  scene:clear()
  E.play(scene, { base = math.exp(1), base_str = 'e', skip_to_values = true, values_only = true })
end
