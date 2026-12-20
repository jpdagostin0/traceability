-- ExplanationOneTitle (derivative_supplements.py) over the end of
-- DerivativeFormula: "Explanation #1: Try it for e^{at}" becomes any
-- combination of exponentials, and the square of arrows is redrawn for a
-- sum of c_n e^{a_n t}.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py and derivative_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Any combination of exponentials', { source = 1193 })
  C.restore('derivative2', scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 8 / 11.38, focus = { -1.1, -1.43, 0 } })
  local D = C.derivative
  local kw = { font_size = 72 }
  local eat, clean, minus_one, low = D.eat, D.clean, D.minus_one, D.low

  -- ExplanationOneTitle, in the frame's upper left.
  local title = m.VGroup(m.Text('Explanation #1: Try it for'), C.tex('e^{a@t}'))
  title:arrange(m.RIGHT)
  title[2]:shift(m.SMALL_BUFF * m.UP)
  -- The video shrinks the diagram into a screen under the title (an edit,
  -- not in the code); over the full-size diagram the title is smaller.
  title:scale(0.75)
  title:fix_in_frame()
  title:to_corner(m.UL, m.MED_SMALL_BUFF)
  local alt = C.tex('c_1 e^{a_1 @t} + c_2 e^{a_2 @t} + \\cdots + c_n e^{a_n @t}')
  alt:scale(0.75)
  alt:fix_in_frame()
  alt:move_to(title[2], m.LEFT)
  local ponder = m.Text('(Pause and ponder to taste)', { color = m.GREY_B })
  ponder:scale(0.75)
  ponder:fix_in_frame()
  ponder:move_to(title)
  ponder:to_edge(m.RIGHT, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(title))
  scene:play(m.Write(ponder))
  scene:wait()
  scene:play(m.TransformMatchingShapes(title[2], alt), m.FadeOut(ponder, { lag_ratio = 0.1 }))
  scene:wait()

  -- Maybe show more generally.
  scene:section('Linearity, twice', { source = 1201 })
  local sums = {
    C.tex('f(@t) = \\sum_{n=1}^N @c_n e^{a_n @t}', kw),
    C.dtex('F(@s) = \\sum_{n=1}^N {@c_n \\over @s - a_n}', kw),
    C.tex("f'(@t) = \\sum_{n=1}^N @c_n \\cdot a_n e^{a_n @t}", kw),
    C.dtex('\\sum_{n=1}^N \\left( @c_n {@s \\over @s - a_n} - @c_n \\right)', kw),
  }
  for i, corner in ipairs({ m.DR, m.UR, m.DL, m.UL }) do sums[i]:move_to(eat[i], corner) end
  local lt_arrows, deriv_arrow, s_mult_arrow = D.lt_arrows, D.deriv_arrow, D.s_mult_arrow
  local anims = {}
  for i = 1, 3 do anims[#anims + 1] = m.TransformMatchingShapes(eat[i], sums[i]) end
  anims[#anims + 1] = m.FadeTransform(m.VGroup(clean, minus_one), sums[4])
  anims[#anims + 1] = m.VGroup(lt_arrows[1], lt_arrows[1].label):animate():shift(m.LEFT)
  anims[#anims + 1] = m.VGroup(deriv_arrow, deriv_arrow.label):animate():shift(m.UP * 0.5)
  anims[#anims + 1] = m.VGroup(lt_arrows[2], lt_arrows[2].label):animate():shift(m.RIGHT)
  anims[#anims + 1] = m.VGroup(s_mult_arrow, s_mult_arrow.label):animate():shift(m.DOWN * 0.5)
  anims[#anims + 1] = low:animate():shift(m.DR)
  C.frame_to(scene, { -0.15, -0.39 }, 13.58, { run_time = 3, added_anims = anims })
  scene:wait(4)
end
