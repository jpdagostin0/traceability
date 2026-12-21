-- IntroduceTrilogy (_2025/laplace/prequel_equations.py) over the video's
-- opening composite: three screens for the trilogy (stills of what their
-- clips show, parts/intro.lua), the Laplace transform written above them.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local I = require 'parts.intro'

return function(scene)
  scene:section('The Laplace transform', { source = 0 })
  C.fresh(scene)
  local y = C.c(m.YELLOW, 's')
  local background = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0):scale(3)
  local screens = I.trilogy_screens()
  local laplace = m.Tex('F(' .. y .. ')', '=', '\\int_0^\\infty', 'f(t)', 'e^{-' .. y .. 't}', 'dt',
    { font_size = 30 })
  local name = m.Text('Laplace Transform', { font_size = 48 })
  name:to_edge(m.UP, 0.35)
  laplace:next_to(name, m.DOWN, 0.3)
  scene:add(background, screens)
  scene:play(m.Write(name), m.Write(laplace[4]))
  scene:play(m.Write(laplace[5]))
  scene:play(m.FadeIn(laplace[3], { shift = m.RIGHT * 0.25, scale = 1.5 }),
    m.FadeIn(laplace[6], { shift = m.LEFT * 0.25, scale = 1.5 }))
  scene:play(m.TransformFromCopy(laplace[4], laplace[1], { path_arc = -C.PI / 2 }), m.Write(laplace[2]))
  -- The original section ran a second past 0:08; later sections keep that.
  scene:wait(5)
  C.intro = { background = background, screens = screens, name = name, laplace = laplace }
end
