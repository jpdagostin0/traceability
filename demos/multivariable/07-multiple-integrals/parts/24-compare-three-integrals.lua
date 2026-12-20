-- CompareThreeIntegrals: area C, volume C^2, volume pi, so C = sqrt(pi).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The three panels hold the graphs in the video (other footage); here they
-- are empty dark frames, as in the source scene.
local m = require 'manim'
local C = require 'parts.common'

local kw = { font_size = 48, tex_to_color_map = { C = m.PINK, ['{x}'] = m.BLUE, ['{y}'] = m.YELLOW, ['{r}'] = m.RED } }

return function(scene)
  C.start(scene, 'Three integrals', 712)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 0.5, stroke_width = 0 }))
  local buff = m.MED_LARGE_BUFF
  local rects = m.VGroup()
  for _ = 1, 3 do
    rects:add(m.Rectangle({ height = 5.0, width = (m.FRAME_WIDTH - 4 * buff) / 3, color = m.TEAL, stroke_width = 1,
      fill_color = m.BLACK, fill_opacity = 1 }))
  end
  rects:arrange(m.RIGHT, buff)
  rects:to_edge(m.DOWN, 1.0)

  local titles = {
    m.VGroup(m.TexText('Area = ', kw), m.Tex('C', kw)),
    m.VGroup(m.TexText('Volume = ', kw), m.Tex('C^2', kw)),
    m.VGroup(m.TexText('Volume = ', kw), m.Tex('\\pi', kw)),
  }
  for _, t in ipairs(titles) do t:arrange(m.RIGHT, m.SMALL_BUFF) end
  titles[3][2]:scale(1.5, { about_edge = m.DL })
  local integrals = {
    m.Tex('\\int_{-\\infty}^\\infty e^{-{x}^2}\\,d{x} = C', kw),
    m.Tex('\\int_{-\\infty}^\\infty \\int_{-\\infty}^\\infty e^{-{y}^2} e^{-{x}^2}\\,d{x}\\,d{y} = C^2', kw),
    m.Tex('\\int_0^\\infty 2\\pi {r} \\cdot e^{-{r}^2} \\,d{r} = \\pi', kw),
  }
  for i = 1, 3 do
    integrals[i]:scale(0.5)
    titles[i]:next_to(rects[i], m.UP, m.MED_LARGE_BUFF)
    integrals[i]:next_to(rects[i]:get_top(), m.DOWN)
  end

  scene:add(rects[1], rects[2])
  scene:wait()
  for i = 1, 2 do
    scene:play(m.FadeIn(titles[i], { shift = 0.5 * m.UP }), m.FadeIn(integrals[i], { shift = 0.5 * m.DOWN }))
  end
  scene:wait(2)
  scene:play(m.FadeIn(rects[3]), m.FadeIn(titles[3], { shift = 0.5 * m.UP }), m.FadeIn(integrals[3], { shift = 0.5 * m.DOWN }))
  scene:wait()

  -- Equations: C^2 = pi, so C = sqrt(pi).
  local eq_pi = m.Tex('= \\pi', kw)
  local eq_sqrt_pi = m.Tex('= \\sqrt{\\pi}', kw)
  local row2 = m.VGroup(titles[2]:copy(), eq_pi):arrange(m.RIGHT, m.SMALL_BUFF)
  row2:move_to(titles[2])
  local row1 = m.VGroup(titles[1]:copy(), eq_sqrt_pi):arrange(m.RIGHT, m.SMALL_BUFF)
  row1:move_to(titles[1])
  local pi_copy = titles[3][2]:copy()
  scene:play(m.LaggedStart(
    m.Transform(pi_copy, eq_pi),
    m.Transform(titles[2], row2[1]),
    { lag_ratio = 0.35 }
  ))
  scene:play(m.LaggedStart(
    m.TransformMatchingShapes(pi_copy:copy(), eq_sqrt_pi),
    m.Transform(titles[1], row1[1]),
    { lag_ratio = 0.35 }
  ))
  scene:wait()
  scene:play(m.FlashAround(eq_sqrt_pi, { run_time = 2, time_width = 1 }))
  scene:wait()
end
