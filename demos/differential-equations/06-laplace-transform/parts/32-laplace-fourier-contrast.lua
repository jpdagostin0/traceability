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
    L.tex('F({s}) = \\int_0^\\infty f({t}) e^{-{s}{t}} d{t}', { font_size = 44 }),
    L.tex('\\hat f(\\textcolor{' .. xi .. '}{\\xi}) = \\int_{-\\infty}^{\\infty} f({t}) e^{-2\\pi i \\textcolor{' .. xi .. '}{\\xi} {t}} d{t}',
      { font_size = 44 })
  )
  for i, sign in ipairs({ -1, 1 }) do
    titles[i]:move_to(m.vec(sign * 3.55, 2, 0))
    formulas[i]:move_to(m.vec(sign * 3.55, 1.6, 0))
  end
  scene:play(m.LaggedStartMap(m.FadeIn, titles, { lag_ratio = 0.5 }))
  scene:wait(6)
  -- Under each formula the video shows a screen of that transform at work.
  local function fourier_still()
    local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -1, 1, 1 }, x_length = 5, y_length = 1.2,
      axis_config = { include_tip = false, stroke_width = 1.5 } })
    local wave = axes:plot(function(t) return math.cos(3 * t) end, { samples = 200 }):set_stroke(m.YELLOW, 2)
    local pts = {}
    for k = 0, 600 do
      local t = k / 600 * 2 * math.pi * 2
      local r = 1.1 * math.cos(3 * t)
      pts[#pts + 1] = m.vec(r * math.cos(t * 1.1), r * math.sin(t * 1.1), 0)
    end
    local flower = m.VMobject(pts, { stroke_color = m.YELLOW, stroke_width = 1.5 })
    return m.VGroup(m.VGroup(axes, wave), flower):arrange(m.DOWN, 0.3)
  end
  local screens = m.VGroup(m.Screen({ height = 3.2, content = require('parts.opening').spikes }),
    m.Screen({ height = 3.2, content = fourier_still }))
  for i, sign in ipairs({ -1, 1 }) do screens[i]:move_to(m.vec(sign * 3.55, 0.1, 0)) end
  formulas[1]:move_to(m.vec(-3.55, 2.45, 0))
  formulas[2]:move_to(m.vec(3.55, 2.45, 0))
  scene:play(titles[1]:animate():to_edge(m.UP), titles[2]:animate():to_edge(m.UP), m.FadeIn(formulas, { shift = 0.5 * m.UP }),
    m.FadeIn(screens))
  scene:section('Not quite the same', { source = 1842 })
  local r1 = m.SurroundingRectangle(formulas[1], { color = m.YELLOW, stroke_width = 2 })
  local r2 = m.SurroundingRectangle(formulas[2], { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(r1), m.Create(r2))
  scene:wait(8)
  scene:play(m.FadeOut(r1), m.FadeOut(r2))
  scene:section('A generalization', { source = 1857 })
  local words = m.Text('Any exponential, not just pure oscillation', { font_size = 36, color = m.YELLOW }):move_to(2.6 * m.DOWN)
  scene:play(m.Write(words))
  scene:wait(8)
end
