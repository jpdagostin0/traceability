-- DefiningProperty: take the two properties to define a Gaussian.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local H = require 'parts.herschel'

return function(scene)
  C.start(scene, 'The defining property', 1315)
  local prop = m.VGroup(m.Text('1. Radial symmetry', { font_size = 36 }),
    m.VGroup(m.Text('2. Independence of', { font_size = 36 }), m.Text('each coordinate', { font_size = 36 })))
  prop[2]:arrange(m.DOWN, 0.1, { aligned_edge = m.LEFT })
  prop:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  prop[2]:align_to(prop[1], m.LEFT)
  local implies = m.Tex('\\Downarrow', { font_size = 72 })
  local form = H.tex('e^{-{c} {r}^2}', { font_size = 72 })
  local derivation = m.VGroup(prop, implies, form):arrange(m.DOWN, m.MED_LARGE_BUFF)
  form:shift(0.25 * m.UP)
  derivation:to_edge(m.LEFT, 1.0):shift(0.5 * m.DOWN)
  local derivation_box = m.SurroundingRectangle(derivation, { buff = 0.5, color = m.YELLOW, stroke_width = 2,
    fill_color = m.YELLOW, fill_opacity = 0.05 })
  local title = m.VGroup(m.Text('Herschel-Maxwell'), m.Text('Derivation')):arrange(m.DOWN, 0.1)
  title:next_to(derivation_box, m.UP, m.MED_LARGE_BUFF)
  scene:add(derivation_box, derivation, title)
  scene:wait()
  local second = m.VGroup(m.Text('to'), m.Text('define', { color = m.TEAL }), m.Text('a Gaussian...'))
  second:arrange(m.RIGHT, 0.15)
  local words = m.VGroup(m.Text('Suppose we take this'), second)
  words:arrange(m.DOWN, 0.1, { aligned_edge = m.LEFT })
  second:align_to(words[1], m.LEFT)
  if words:get_width() > derivation_box:get_width() then words:set_width(derivation_box:get_width()) end
  words:next_to(derivation_box, m.UP)
  scene:play(m.LaggedStart(m.FadeIn(words, { shift = 0.5 * m.UP }), m.FadeOut(title, { shift = m.UP }), { lag_ratio = 0.2 }))
  scene:wait()
  scene:section('Circular symmetry was part of it', { source = 1323 })
  scene:play(m.FlashAround(prop[1], { color = m.TEAL, time_width = 1, run_time = 2 }))
  scene:wait()
end
