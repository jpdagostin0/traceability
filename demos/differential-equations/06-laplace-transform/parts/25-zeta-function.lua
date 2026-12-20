-- ZetaFunctionPlot and WriteZetaPrimeFact: the same theme elsewhere in
-- maths, the poles of zeta'(s)/zeta(s) and the primes. The zeta plot itself
-- (an hour of mpmath in the original) is a titled card here.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Hidden information in poles', { source = 1347 })
  scene:clear()
  L.flat(scene)
  local card = L.card('Plot of zeta prime over zeta above the s-plane', 'poles at the primes\' signature: s = 1 and the zeros of zeta')
  card:set_height(4.5)
  card:shift(0.6 * m.DOWN)
  local formula = L.tex('\\frac{\\zeta\'({s})}{\\zeta({s})} = -\\sum_{p \\text{ prime}} \\sum_{k=1}^\\infty \\frac{\\ln p}{p^{k{s}}}',
    { display = true, font_size = 44 }):to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(card))
  scene:play(m.Write(formula))
  scene:wait(8)
end
