-- CommentOnFouriersImmortality (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Fourier steps out of the immortals; all the things named after him.
local m = require 'manim'
local G = require 'parts.09-fourier-gains-immortality'

return function(scene)
  scene:section("Fourier's name everywhere", { source = 356 })
  scene:clear()
  local immortals = G.get_immortals()
  immortals:to_edge(m.LEFT)
  local fourier = immortals.by_name['Joseph Fourier']
  local name = m.TexText('Joseph Fourier'):scale(1.5)
  name:move_to(m.RIGHT * (m.FRAME_WIDTH / 4))
  name:to_edge(m.DOWN)
  local things = m.VGroup(
    m.TexText('Fourier transform'), m.TexText('Fourier series'), m.TexText('Complex Fourier series'),
    m.TexText('Discrete Fourier transform'), m.TexText('Fractional Fourier transform'),
    m.TexText('Fast Fourier transform'), m.TexText('Quantum Fourier transform'),
    m.TexText('Fourier transform spectroscopy'), m.Tex('\\vdots')
  )
  things:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  things:to_corner(m.UL)
  things[9]:shift(m.RIGHT + m.UP * 0.25)
  scene:add(immortals)
  immortals.images:remove(fourier)
  scene:add(fourier)
  local big = fourier:copy():set_height(6)
  big:next_to(name, m.UP)
  scene:play(m.Transform(fourier, big), m.FadeInFromDown(name))
  scene:play(m.FadeOut(immortals))
  scene:wait(2)
  local fades = {}
  for i = 1, #things.submobjects do fades[i] = m.FadeIn(things[i], { shift = m.UP }) end
  fades[#fades + 1] = { lag_ratio = 0.3, run_time = 5 }
  scene:play(m.LaggedStart(unpack(fades)))
  scene:wait()
end
