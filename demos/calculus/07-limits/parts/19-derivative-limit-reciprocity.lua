-- DerivativeLimitReciprocity: limits define derivatives, and derivatives
-- return the favour.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Derivatives return the favour', { source = 696 })
  scene:clear()
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local lim = m.Tex('\\lim', '_{h', '\\to 0}')
  lim:set_color_by_tex('h', m.GREEN)
  lim:next_to(arrow, m.LEFT)
  local deriv = m.Tex('{df', '\\over\\,', 'dx}')
  deriv:set_color_by_tex('dx', m.GREEN)
  deriv:set_color_by_tex('df', m.YELLOW)
  deriv:next_to(arrow, m.RIGHT)

  scene:play(m.FadeIn(lim, { lag_ratio = 0.5 }))
  scene:play(m.Create(arrow))
  scene:play(m.FadeIn(deriv, { lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.Rotate(arrow, math.pi, { run_time = 2 }))
  scene:wait()
end
