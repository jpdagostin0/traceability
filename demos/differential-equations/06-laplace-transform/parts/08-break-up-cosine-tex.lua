-- BreakUpCosineTex: cos(t) = 1/2 e^{+it} + 1/2 e^{-it}, each piece
-- highlighted in turn.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Cosine as two exponentials', { source = 161 })
  scene:clear()
  local y = L.hex(m.YELLOW)
  local pieces = L.row({ '\\cos({t})', '=', '\\frac{1}{2}', 'e^{\\textcolor{' .. y .. '}{+i}t}', '+', '\\frac{1}{2}',
    'e^{\\textcolor{' .. y .. '}{-i}t}' }, { font_size = 48 })
  pieces:to_edge(m.UP, m.MED_SMALL_BUFF):shift(0.5 * m.RIGHT)
  local pure = L.tex('\\cos({t})', { font_size = 72 }):to_edge(m.UP)
  scene:add(pure)
  local rest = m.VGroup()
  for i = 2, 7 do rest:add(pieces[i]) end
  scene:play(m.ReplacementTransform(pure, pieces[1]), m.Write(rest))
  scene:wait()
  scene:play(pieces:animate():set_opacity(0.35))
  scene:play(pieces[4]:animate():set_opacity(1))
  scene:play(m.VGroup(pieces[5], pieces[7]):animate():set_opacity(1))
  scene:play(pieces:animate():set_opacity(1))
end
