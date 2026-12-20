-- IntroduceTrilogy: the Laplace transform written piece by piece, three
-- screens for the trilogy, and its inverse in the third.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The Laplace transform', { source = 0 })
  C.fresh(scene)
  local y = C.c(m.YELLOW, 's')
  local laplace = m.Tex('F(' .. y .. ')', '=', '\\int_0^\\infty', 'f(t)', 'e^{-' .. y .. 't}', 'dt',
    { font_size = 72, display = true })
  local name = m.Text('Laplace Transform', { font_size = 72 })
  name:next_to(laplace, m.UP, m.LARGE_BUFF)

  C.frame_at(scene, laplace[4]:get_center())
  scene:play(m.Write(laplace[4]))
  C.frame_to(scene, (laplace[4]:get_center() + laplace[5]:get_center()) / 2, nil,
    { added_anims = { m.Write(laplace[5]) } })
  scene:play(m.FadeIn(laplace[3], { shift = m.RIGHT * 0.25, scale = 1.5 }),
      m.FadeIn(laplace[6], { shift = m.LEFT * 0.25, scale = 1.5 }))
  C.frame_to(scene, m.ORIGIN, nil, { added_anims = {
    m.TransformFromCopy(laplace[4], laplace[1], { path_arc = -C.PI / 2 }), m.Write(laplace[2]) } })
  scene:play(m.Write(name))
  scene:wait()

  -- Show trilogy
  local background = m.FullScreenRectangle():set_fill(m.GREY_E, 1):scale(3)
  local screens = m.VGroup()
  for _ = 1, 3 do
    screens:add(m.ScreenRectangle({ height = 0.3 * m.FRAME_WIDTH * 9 / 16 }):set_fill(m.BLACK, 1):set_stroke(m.WHITE, 2))
  end
  screens:arrange(m.RIGHT, 0.25 * (m.FRAME_WIDTH - 3 * 0.3 * m.FRAME_WIDTH))
  screens:set_width(m.FRAME_WIDTH - 1)
  screens:to_edge(m.UP)
  local terms = m.VGroup(name, laplace)
  local middle = screens[2]:get_center()
  screens[2]:save_state()
  screens[2]:replace(background):set_stroke(m.WHITE, 0)
  scene:add(background, screens, terms)
  scene:play(m.FadeIn(background), m.Restore(screens[2]),
    terms:animate():scale(0.4):move_to(middle))
  scene:wait()

  -- Inverse
  local ilp_name = m.Text('Inverse Laplace Transform')
  local ilp = m.Tex('f(t) = \\frac{1}{2\\pi i} \\int_{a - i \\infty}^{a + i \\infty} F(' .. y .. ') e^{' .. y .. 't} d' .. y,
    { display = true })
  ilp_name:match_height(name)
  ilp:match_height(laplace)
  local inverse = m.VGroup(ilp_name, ilp):arrange(m.DOWN, m.MED_SMALL_BUFF)
  inverse:move_to(screens[3])
  scene:play(m.TransformFromCopy(name, ilp_name, { path_arc = -20 * C.DEG }),
    m.TransformFromCopy(laplace, ilp, { path_arc = -20 * C.DEG }))
  scene:wait()
end
