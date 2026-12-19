-- LHopitalExample, second half: the graphs of sin(pi x) and x^2 - 1, both 0
-- at x = 1; zoomed in, a nudge dx changes them by about -pi dx and 2 dx, so
-- the ratio near 1 is about -pi / 2, exactly in the limit: the height of
-- the hole.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local L = require 'parts.lhopital'
local S = require 'parts.resume'

return function(scene, ctx)
  scene:section('Numerator and denominator', { source = 705 })
  local l = ctx.lhopital
  S.resume(scene, l.saved)
  L.second_half(scene, l.s)
end
