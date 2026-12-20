-- HerschelMaxwellTitle: the Herschel-Maxwell derivation, and John Herschel.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The Herschel-Maxwell derivation', 771)
  local title = m.VGroup(m.Text('The Herschel-Maxwell', { font_size = 72 }), m.Text('derivation for a Gaussian', { font_size = 72 }))
  title:arrange(m.DOWN, 0.2)
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:play(m.Write(title))
  scene:wait(1)
  local name = m.Text('John Herschel', { font_size = 60 })
  local years = m.Text('1792 - 1871')
  local bio = m.VGroup(name, years):arrange(m.DOWN)
  bio:to_corner(m.UL):shift(1.0 * m.RIGHT)
  scene:play(m.FadeOut(title, { lag_ratio = 0.1 }), m.FadeIn(name, { shift = 0.5 * m.DOWN }))
  scene:play(m.Write(years))
  scene:wait()
  scene.herschel_bio = bio
end
