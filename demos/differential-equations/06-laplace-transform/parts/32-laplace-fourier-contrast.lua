-- LaplaceFourierContrast: for imaginary s the Laplace transform is nearly
-- the Fourier transform; the Laplace transform probes alignment with every
-- exponential, not just pure oscillations.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Like the Fourier transform', { source = 1824 })
  scene:clear()
  L.flat(scene)
  scene:add(m.FullScreenRectangle({ fill_opacity = 1 }):set_fill(m.GREY_E, 1):shift(0.02 * m.IN))
  local titles = m.VGroup(m.Text('Laplace Transform'), m.Text('Fourier Transform'))
  local xi = L.hex(m.RED)
  local formulas = m.VGroup(
    L.tex('F({s}) = \\int_0^\\infty f({t}) e^{-{s}{t}} d{t}', { display = true, font_size = 44 }),
    L.tex('\\hat f(\\textcolor{' .. xi .. '}{\\xi}) = \\int_{-\\infty}^{\\infty} f({t}) e^{-2\\pi i \\textcolor{' .. xi .. '}{\\xi} {t}} d{t}',
      { display = true, font_size = 44 })
  )
  for i, sign in ipairs({ -1, 1 }) do
    titles[i]:move_to(m.vec(sign * 3.55, 2, 0))
    formulas[i]:move_to(m.vec(sign * 3.55, 1.6, 0))
  end
  scene:play(m.LaggedStartMap(m.FadeIn, titles, { lag_ratio = 0.5 }))
  scene:wait(6)
  scene:play(titles[1]:animate():to_edge(m.UP), titles[2]:animate():to_edge(m.UP), m.FadeIn(formulas, { shift = 0.5 * m.UP }))
  scene:section('Not quite the same', { source = 1842 })
  local r1 = m.SurroundingRectangle(formulas[1], { color = m.YELLOW, stroke_width = 2 })
  local r2 = m.SurroundingRectangle(formulas[2], { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(r1), m.Create(r2))
  scene:wait(8)
  scene:play(m.FadeOut(r1), m.FadeOut(r2))
  scene:section('A generalization', { source = 1857 })
  local words = m.Text('Any exponential, not just pure oscillation', { font_size = 36, color = m.YELLOW }):move_to(1.5 * m.DOWN)
  scene:play(m.Write(words))
  scene:wait(8)
end
