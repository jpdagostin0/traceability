-- PendulumWithBetterApprox: the pendulum again, its cosine now
-- approximated by 1 - theta^2/2 + theta^4/24.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.pendulum'

return function(scene)
  scene:section('A better approximation for the pendulum', { source = 493 })
  scene:clear()
  local p = P.new({
    approx_tex = { '\\approx 1 - ', '{\\theta', '^2', '\\over', '2}', '+', '{\\theta', '^4', '\\over', '24}' },
    leave_original_cosine = true, perform_substitution = false,
  })
  P.draw_pendulum(scene, p)
  P.show_oscillation(scene, p)
  P.show_height(scene, p)
  P.get_angry_at_cosine(scene, p)
  P.substitute_approximation(scene, p)
end
