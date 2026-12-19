-- StaticAlgebraicObject: the infinite fraction as an algebraic object, not
-- a limit: a root of x^2 - x - 1 = 0.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local CF = require 'parts.fractions'

return function(scene)
  scene:section('A limit, or an algebraic object?', { source = 776 })
  scene:clear()
  local frac = CF.phi_continued_fraction(40)
  frac:set_width(m.FRAME_WIDTH - 1)
  -- MathJax's staircase is taller than manim's: keep it under the title.
  if frac:get_height() > 5.6 then frac:set_height(5.6) end
  frac:to_edge(m.DOWN)
  frac:set_stroke(m.WHITE, 0.5)
  local title = m.Tex('\\infty', '\\ne', '\\lim'):scale(1.5)
  title[2]:set_color(m.RED)
  title:to_edge(m.UP)
  local polynomial = m.Tex('x^2 - x - 1 = 0')
  polynomial:move_to(title)
  scene:add(title)
  scene:play(m.GrowFromCenter(frac, { run_time = 3 }))
  scene:wait()
  local factor = 1.1
  scene:play(frac:animate({ run_time = 0.5 }):scale(factor))
  scene:play(frac:animate({ run_time = 0.5, rate_func = function(t) return t ^ 5 end }):scale(1 / factor):set_color(m.GREY_B))
  scene:wait()
  scene:section('Like the roots of a polynomial', { source = 798 })
  scene:play(m.FadeOut(title), m.FadeIn(polynomial))
  scene:wait(2)
end
