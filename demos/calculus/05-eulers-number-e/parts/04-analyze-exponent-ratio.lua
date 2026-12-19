-- AnalyzeExponentRatio: the derivative of 2^t as a ratio, the exponential
-- property turning 2^(t + dt) into 2^t 2^dt, 2^t factored out, and the
-- rest, which only depends on dt, approaching 0.6931... in a calculator.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local E = require 'parts.exponent-ratio'

return function(scene)
  scene:section('The ratio for 2^t', { source = 248 })
  scene:clear()
  E.play(scene, {
    base = 2, base_str = '2',
    sections = {
      property = { 'Additive to multiplicative', 264 },
      factor = { 'Factoring out 2^t', 280 },
      dt0 = { 'As dt approaches 0', 290 },
      who = { 'Who cares?', 298 },
      separate = { 'Independent of t', 302 },
      values = { 'Small values of dt', 314 },
      constant = { 'Some constant', 338 },
      final = { 'Proportional to itself', 352 },
    },
  })
end
