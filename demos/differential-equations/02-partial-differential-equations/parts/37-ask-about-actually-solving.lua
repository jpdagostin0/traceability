-- AskAboutActuallySolving (_2019/diffyq/part2/wordy_scenes.py): "Solve for
-- T?", "What does it mean to solve this?", a candidate solution
-- sin(a x) e^(-alpha a^2 t) and "Is this it?"; then Fourier, who found the
-- answer, as the video closes.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Fourier's portrait is a titled card.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Solving it', 931)
  local equation = C.d1_equation()
  equation:center()
  local q1 = m.TexText('Solve for $T$?')
  q1:next_to(equation, m.UP, m.LARGE_BUFF)
  local q2 = m.TexText('What does it \\textit{mean} to solve this?')
  q2:next_to(equation, m.UP, m.LARGE_BUFF)
  local formula = C.tex({ 'T({x}, {t}) = \\sin\\big(a{x}\\big) e^{-\\alpha \\cdot a^2 {t}}' })
  formula:next_to(equation, m.DOWN, m.LARGE_BUFF)
  formula:shift(m.LEFT * 1.5)
  local arrow = m.Vector(m.LEFT, { color = m.WHITE })
  arrow:next_to(formula, m.RIGHT)
  local q3 = m.TexText('Is this it?')
  q3:next_to(arrow, m.RIGHT)

  scene:add(equation)
  scene:wait(5)
  scene:play(m.FadeInFromDown(q1))
  scene:wait()
  scene:play(m.FadeInFromDown(q2), q1:animate():shift(m.UP * 1.5))
  scene:play(m.FadeIn(formula, { shift = m.UP }))
  scene:play(m.GrowArrow(arrow), m.FadeIn(q3, { shift = m.LEFT }))
  scene:wait()

  scene:section('Fourier', { source = 949 })
  local fourier = m.ImageMobject('Joseph Fourier', { height = 4 })
  fourier:to_edge(m.RIGHT)
  local everything = m.VGroup(equation, q1, q2, formula, arrow, q3)
  scene:play(everything:animate():scale(0.6):to_edge(m.LEFT), m.FadeIn(fourier, { shift = m.LEFT }))
  scene:wait(3)
end
