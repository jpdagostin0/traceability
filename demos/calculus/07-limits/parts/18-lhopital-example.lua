-- LHopitalExample, first half: sin(pi x) / (x^2 - 1), its hole at x = 1
-- (and at -1), its value near 1, and "Is there a better way?". The video
-- cuts to DerivativeLimitReciprocity, then comes back (part 20).
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local L = require 'parts.lhopital'
local S = require 'parts.resume'

return function(scene, ctx)
  scene:section("Computing limits: L'Hopital's rule", { source = 609 })
  scene:clear()
  local s = L.setup(scene)
  L.first_half(scene, s)
  ctx.lhopital = { s = s, saved = S.stash(scene) }
end
