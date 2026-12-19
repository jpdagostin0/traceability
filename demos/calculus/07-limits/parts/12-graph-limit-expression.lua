-- GraphLimitExpression: the difference quotient of x cubed at 2 as a
-- function of h, its hole at h = 0, its limit 12, the skeptic's question
-- and the shrinking ranges of inputs and outputs (see
-- graph-limit-expression.lua).
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local P = require 'parts.graph-limit-expression'

return function(scene)
  scene:section('A function with a hole', { source = 300 })
  scene:clear()
  P.construct(scene, true)
end
