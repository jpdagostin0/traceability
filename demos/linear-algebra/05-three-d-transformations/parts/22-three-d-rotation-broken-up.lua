-- ThreeDRotationBrokenUp: the same rotation as two easier ones, a quarter
-- turn about the z axis and then a quarter turn about the x axis.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local R = require 'parts.rotation'
local S = require 'parts.space'

return function(scene)
  scene:section('Broken into easier rotations', { source = 236 })
  local body = R.setup(scene)
  local steps = m.VGroup(
    m.TexText('1. 90$^\\circ$ about $z$', { color = S.Z_COLOR, font_size = 32 }),
    m.TexText('2. 90$^\\circ$ about $x$', { color = S.X_COLOR, font_size = 32 }))
  steps:arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT })
  steps:to_corner(m.UL, 0.4)
  S.hud(steps)
  scene:wait()
  scene:play(m.FadeIn(steps[1]))
  scene:play(R.rotate(body, math.pi / 2, m.OUT, 2.5))
  scene:play(m.FadeIn(steps[2]))
  scene:play(R.rotate(body, math.pi / 2, m.RIGHT, 2.5))
  scene:wait()
end
