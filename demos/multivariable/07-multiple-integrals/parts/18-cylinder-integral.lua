-- CylinderIntegral: pi times the integral of 2r e^{-r^2}, which has an
-- antiderivative, so the volume is pi.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- In the video these equations sit over the shells from CylinderSlices as
-- the camera sways; here they are a panel fixed in the frame over that 3D
-- view. Each term is its own Tex so boxes and arrows find it.
local m = require 'manim'
local G = require 'parts.gauss'
local C = require 'parts.common'

-- manim's t2c: {r}, {0} and {\\infty} in red.
local function T(tex)
  return C.ctex(tex, { font_size = 48, display = true },
    { ['{r}'] = '#FC6255', ['{0}'] = '#FC6255', ['{\\infty}'] = '#FC6255' })
end

local function row(...)
  local g = m.VGroup(...)
  g:arrange(m.RIGHT, m.SMALL_BUFF)
  return g
end

return function(scene)
  scene:section('The volume, by shells', { source = 481 })
  -- The ambient sway: frame.reorient(20 cos(0.1 t)).
  G.camera_to(scene, G.orient(-20, nil, { run_time = 31, rate_func = m.smooth }))

  local e0 = row(T('\\int_0^\\infty'), T('2\\pi'), T('{r} \\cdot e^{-{r}^2} \\, d{r}'))
  local e1 = row(T('\\pi'), T('\\int_0^\\infty'), T('2 {r} \\cdot e^{-{r}^2}\\, d{r}'))
  local e2 = row(T('='), T('\\pi'), T('\\Big['), T('-e^{-{\\infty}^2}'), T('- \\Big('), T('-e^{-{0}^2}'), T('\\Big)'), T('\\Big]'))
  local e3 = row(T('='), T('\\pi'))
  local all = m.VGroup(e1, e2, e3)
  all:arrange(m.RIGHT, m.SMALL_BUFF)
  all:to_corner(m.UL)
  e0:move_to(e1, m.LEFT)
  for _, e in ipairs({ e0, e1, e2, e3 }) do e:fix_in_frame() end
  local backing = m.BackgroundRectangle(m.VGroup(all, m.Line(all:get_corner(m.DL), all:get_corner(m.DL) + 3.4 * m.DOWN)),
    { opacity = 0.85, buff = 0.3 })
  backing:fix_in_frame()

  -- Factor out
  scene:add(backing, e0)
  scene:wait()
  scene:section('Factor out pi', { source = 491 })
  scene:play(
    m.ReplacementTransform(e0[1], e1[2]),
    m.ReplacementTransform(e0[2], e1[1], { path_arc = 30 * m.DEGREES }),
    m.ReplacementTransform(e0[3], e1[3])
  )
  scene:wait()

  -- Show antiderivative
  scene:section('An antiderivative', { source = 494 })
  local integrand = e1[3]
  local integrand_rect = m.SurroundingRectangle(integrand, { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  local anti = T('-e^{-{r}^2}')
  anti:next_to(integrand_rect, m.DOWN, 1.5):fix_in_frame()
  local arrow = m.Arrow(anti:get_top(), integrand_rect:get_bottom(), { color = m.YELLOW }):fix_in_frame()
  local arrow_label = m.Tex('d \\over dr', { font_size = 48, display = true }):scale(0.75):next_to(arrow, m.RIGHT, m.MED_SMALL_BUFF):fix_in_frame()
  scene:play(m.Create(integrand_rect), m.GrowArrow(arrow), m.FadeIn(arrow_label, { shift = m.UP }))
  scene:wait()
  scene:section('Its derivative', { source = 503 })
  scene:play(m.TransformMatchingShapes(integrand:copy(), anti))
  scene:wait()

  -- Evaluate
  scene:section('Evaluate', { source = 510 })
  scene:play(
    m.Write(e2[1]),
    m.TransformFromCopy(e1[1], e2[2]),
    m.TransformFromCopy(e1[2], e2[3]),
    m.TransformFromCopy(e1[2], e2[8])
  )
  scene:wait()
  scene:play(m.LaggedStart(
    m.FadeTransform(anti:copy(), e2[4]),
    m.FadeIn(m.VGroup(e2[5], e2[7])),
    m.FadeTransform(anti:copy(), e2[6]),
    { lag_ratio = 0.7 }
  ))
  scene:wait()

  -- Simplify
  scene:section('The upper bound gives 0', { source = 516 })
  local rects = m.VGroup(
    m.SurroundingRectangle(e2[4], { color = m.TEAL, stroke_width = 1 }),
    m.SurroundingRectangle(e2[6], { color = m.TEAL, stroke_width = 1 })
  ):fix_in_frame()
  local zero = m.Integer(0, { color = m.TEAL }):next_to(rects[1], m.DOWN):fix_in_frame()
  local one = m.Integer(-1, { color = m.TEAL }):next_to(rects[2], m.DOWN):fix_in_frame()
  scene:play(
    m.TransformFromCopy(integrand_rect, rects[1]),
    m.ApplyMethod(integrand_rect, function(r) r:set_stroke(m.YELLOW, 1, 0.5) end)
  )
  scene:play(m.FadeIn(zero, { shift = 0.5 * m.DOWN }))
  scene:wait()
  scene:section('The lower bound gives -1', { source = 526 })
  scene:play(m.TransformFromCopy(rects[1], rects[2]))
  scene:play(m.FadeIn(one, { shift = 0.5 * m.DOWN }))
  scene:wait()
  scene:section('All that is left is pi', { source = 532 })
  scene:play(m.Write(e3))
  scene:wait()

  -- Highlight answer
  local answer = e3[2]
  scene:play(
    m.LaggedStartMap(m.FadeOut, m.VGroup(integrand_rect, arrow, arrow_label, anti, rects, zero, one)),
    m.ApplyMethod(answer, function(a) a:scale(2, { about_edge = m.LEFT }) end)
  )
  scene:play(m.FlashAround(answer, { run_time = 2, time_width = 1.5, color = m.TEAL }))
  scene:wait()
end
