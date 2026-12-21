-- CompareThreeIntegrals: area C, volume C^2, volume pi, so C = sqrt(pi).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The three panels hold stills of the three integrals' scenes in the video
-- (footage composited in editing); flat drawings of them stand in here: the
-- bell curve's area, the 3D bell cut into slices, the 3D bell on its disc.
local m = require 'manim'
local C = require 'parts.common'

local exp = math.exp
local unpack = unpack or table.unpack

--- The bell curve e^{-x^2} under a small plane, filled: panel 1's still.
local function bell_still()
  local plane = m.NumberPlane({ x_range = { -2, 2, 1 }, y_range = { 0, 1.5, 0.5 }, width = 3.8, height = 2.6,
    background_line_style = { stroke_color = m.GREY_C, stroke_width = 1, stroke_opacity = 0.6 } })
  local pts = { plane:c2p(-2, 0) }
  for i = 0, 80 do
    local x = -2 + 4 * i / 80
    pts[#pts + 1] = plane:c2p(x, exp(-x * x))
  end
  pts[#pts + 1] = plane:c2p(2, 0)
  local bell = m.Polygon(unpack(pts))
  bell:set_fill(m.BLUE_D, 0.85):set_stroke(m.BLUE_B, 2)
  local label = m.Tex('e^{-x^2}', { font_size = 36 })
  label:move_to(plane:c2p(1.25, 1.0))
  return m.VGroup(plane, bell, label)
end

--- A 3D bell seen from above the side: a ground of grid lines in
--- perspective and the bell's silhouette (`slices`: vertical lines on it).
local function surface_still(slices)
  local g = m.VGroup()
  local function ground(u, v) return m.vec(1.9 * u + 0.5 * v, -0.75 + 0.45 * v, 0) end
  if slices then
    for k = -10, 10 do
      local v = k / 10
      g:add(m.Line(ground(-1, v), ground(1, v)):set_stroke(m.GREY_B, 1, 0.7))
    end
    for k = -6, 6 do
      local u = k / 6
      g:add(m.Line(ground(u, -1), ground(u, 1)):set_stroke(m.GREY_B, 1, 0.7))
    end
  else
    local disc = m.Ellipse({ width = 4.0, height = 1.1 })
    disc:set_fill(m.BLUE_E, 0.6):set_stroke(m.BLUE_D, 1)
    disc:move_to(ground(0, 0))
    g:add(disc)
  end
  local base = ground(0, 0)
  local pts = {}
  for i = 0, 80 do
    local x = -1.6 + 3.2 * i / 80
    pts[#pts + 1] = base + m.vec(x, 1.6 * exp(-2.2 * x * x), 0)
  end
  local bell = m.Polygon(unpack(pts))
  bell:set_fill(m.BLUE_D, slices and 0.55 or 0.85):set_stroke(m.BLUE_B, 1)
  g:add(bell)
  if slices then
    for k = -8, 8 do
      local x = k / 5
      g:add(m.Line(base + m.vec(x, 0, 0), base + m.vec(x, 1.6 * exp(-2.2 * x * x), 0)):set_stroke(m.BLUE_A, 1, 0.8))
    end
  end
  return g
end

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
  local stills = { bell_still(), surface_still(true), surface_still(false) }
  for i = 1, 3 do
    integrals[i]:scale(0.5)
    titles[i]:next_to(rects[i], m.UP, m.MED_LARGE_BUFF)
    integrals[i]:next_to(rects[i]:get_top(), m.DOWN)
    stills[i]:set_width(rects[i]:get_width() - 0.2)
    stills[i]:move_to(rects[i]:get_bottom() + m.UP * (0.15 + stills[i]:get_height() / 2))
    rects[i]:add(stills[i])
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
  -- FeelsLikeATrick shows this picture in its screen.
  C.three_integrals = m.VGroup(rects, titles[1], titles[2], titles[3], integrals[1], integrals[2], integrals[3],
    eq_pi, eq_sqrt_pi, pi_copy):copy()
end
