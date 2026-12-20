-- PolynomialsHaveArbitrarilyLargeDegree: polynomials of any degree: infinitely many basis functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local P = require 'parts.polynomial-space'

return function(scene)
  scene:section('Arbitrarily large degree', { source = 482 })
  P.stash(scene)
  local polys = m.VGroup(m.Tex('x^{300} + 9x^2'), m.Tex('4x^{4{,}000{,}000{,}000} + 1'),
    m.Tex('3x^{\\left(10^{100}\\right)}'), m.Tex('\\vdots'))
  polys:set_color_by_gradient(m.BLUE_B, m.BLUE_D)
  polys:arrange(m.DOWN, m.MED_LARGE_BUFF)
  polys:scale(1.3)
  local arrow = m.Tex('\\Rightarrow'):scale(1.5)
  local brace = m.Brace(m.Line(m.UP, m.DOWN):scale(m.FRAME_Y_RADIUS):shift(m.RIGHT * m.FRAME_X_RADIUS), m.LEFT)
  local words = m.TexText('Infinitely many')
  words:scale(1.5)
  words:next_to(brace, m.LEFT)
  arrow:next_to(words, m.LEFT)
  polys:next_to(arrow, m.LEFT)

  scene:play(m.Write(polys))
  scene:wait()
  scene:play(m.FadeIn(arrow), m.Write(words), m.GrowFromCenter(brace))
  scene:wait()
end
