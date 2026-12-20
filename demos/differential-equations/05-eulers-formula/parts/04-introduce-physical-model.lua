-- IntroducePhysicalModel, ConstantEquals2 and NegativeConstant (2019): e^t
-- as a point on the number line whose velocity always equals its position,
-- e^{2t} whose velocity is double it, and e^{-0.5t} whose velocity is the
-- position flipped and squished, decaying towards 0.
--
-- Adapted from 3Blue1Brown's videos (_2019/diffyq/part5/staging.py of
-- github.com/3b1b/videos; the 2025 video shows this dynamic reading here).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local L = require 'parts.exp_line'

--- Let time pass at `rate` per second for `seconds`, zooming the number
--- line out tenfold whenever the point would leave the frame.
local function let_time_pass(scene, s, seconds, zoom_outs)
  local clock = s.t
  local step = 1
  local elapsed = 0
  while elapsed < seconds - 1e-9 do
    local dt = math.min(step, seconds - elapsed)
    local anims = {}
    local after = clock.value + dt * 0.25
    local x = C.cexp(s.a, s.b, after)
    if zoom_outs and s.zx.value + s.unit * s.zoom.value * x > m.FRAME_X_RADIUS - 0.5 then
      anims[#anims + 1] = m.ChangeValue(s.zoom, s.zoom.value * 0.1, { run_time = dt })
    end
    C.tick(scene, clock, dt, anims, 0.25)
    elapsed = elapsed + dt
  end
end

local function setup(cfg)
  local s = L.new(cfg)
  L.vectors(s)
  L.vector_labels(s)
  s.number_line = L.number_line(s)
  return s
end

return function(scene)
  -- IntroducePhysicalModel
  scene:section('e^t as position on a number line', { source = 136 })
  C.fresh(scene)
  local s = setup({ const = { 1, 0 }, unit_size = 1.5 })
  scene:play(m.VFadeIn(s.number_line, { run_time = 2 }))
  scene:wait()
  local deriv, ic = L.deriv_and_ic('')
  local rects, words = L.term_boxes(deriv, '')
  scene:add(deriv, ic)
  scene:play(m.Create(rects[3]), m.FadeIn(words[3], { shift = m.UP }), m.VFadeIn(s.position_vect))
  local tip_label = L.tip_label(s, false)
  scene:play(m.VFadeIn(s.tip), m.VFadeIn(tip_label), m.VFadeIn(s.position_label))
  scene:wait()
  scene:play(m.Create(rects[1]), m.FadeIn(words[1], { shift = m.UP }))
  scene:wait()
  scene:play(m.VFadeIn(s.velocity_vect))
  scene:play(m.VFadeIn(s.velocity_label))
  scene:wait()
  local full_label = L.tip_label(s, true)
  scene:play(m.VFadeOut(tip_label), m.VFadeIn(full_label))
  let_time_pass(scene, s, 28, true)

  -- ConstantEquals2
  scene:section('e^{2t}', { source = 180 })
  C.fresh(scene)
  s = setup({ const = { 2, 0 }, const_str = '2', unit_size = 1.5 })
  deriv, ic = L.deriv_and_ic('2')
  rects, words = L.term_boxes(deriv, 'Double')
  rects[2]:stretch(1.2, 2, { about_edge = m.DOWN })
  words[2]:next_to(rects[2], m.UP)
  tip_label = L.tip_label(s, false)
  scene:add(ic, s.number_line, s.tip, s.position_vect, s.position_label, tip_label,
    deriv[1], deriv[2], deriv[3], rects[1], words[1])
  scene:play(m.Indicate(deriv[2], { color = C.CONST_COLOR }))
  scene:wait()
  scene:play(m.FadeIn(deriv[6], { shift = m.RIGHT }), m.FadeIn(rects[3]), m.FadeIn(words[3]))
  scene:play(m.FadeIn(deriv[4]), m.FadeIn(deriv[5]))
  scene:play(m.FadeIn(rects[2]), m.FadeIn(words[2]))
  scene:wait()
  -- show_double_vector
  local p_copy = m.Arrow(s.cn2p(0), s.cn2p(1), { buff = 0, color = C.POSITION_COLOR, stroke_width = 5,
    tip_length = 0.25 })
  local target = p_copy:copy():shift(m.UR * 2)
  local times_2 = m.Tex('\\times', C.c(C.CONST_COLOR, '2')):next_to(target:get_end(), m.UP, m.MED_SMALL_BUFF)
  scene:play(m.Transform(p_copy, target), m.FadeIn(times_2))
  scene:play(p_copy:animate():scale(2, { about_edge = m.LEFT }):set_color(C.VELOCITY_COLOR))
  scene:play(m.FadeOut(times_2))
  scene:play(m.FadeOut(p_copy), m.VFadeIn(s.velocity_vect), m.VFadeIn(s.velocity_label))
  scene:wait()
  full_label = L.tip_label(s, true)
  scene:play(m.VFadeOut(tip_label), m.VFadeIn(full_label))
  let_time_pass(scene, s, 14, true)

  -- NegativeConstant
  scene:section('e^{-0.5t}', { source = 202 })
  C.fresh(scene)
  s = setup({ const = { -0.5, 0 }, const_str = '-0.5', unit_size = 2.5 })
  deriv, ic = L.deriv_and_ic('-0.5')
  rects, words = L.term_boxes(deriv, 'Flip and squish')
  rects[2]:stretch(1.2, 2, { about_edge = m.DOWN })
  words[2]:next_to(rects[2], m.UP):shift(m.RIGHT * 0.25)
  tip_label = L.tip_label(s, false)
  scene:add(ic, s.number_line, s.tip, s.position_vect, s.position_label, tip_label,
    deriv[1], deriv[2], deriv[3], rects[1], words[1])
  scene:play(m.Indicate(deriv[2], { color = C.CONST_COLOR }))
  scene:wait()
  scene:play(m.FadeIn(deriv[6], { shift = m.RIGHT }), m.FadeIn(rects[3]), m.FadeIn(words[3]))
  scene:play(m.FadeIn(deriv[4]), m.FadeIn(deriv[5]))
  scene:play(m.FadeIn(rects[2]), m.FadeIn(words[2]))
  scene:wait()
  -- show_vector_manipulation
  p_copy = m.Arrow(s.cn2p(0), s.cn2p(1), { buff = 0, color = C.POSITION_COLOR, stroke_width = 5, tip_length = 0.25 })
  target = p_copy:copy():shift(m.RIGHT * 5 + m.UP * 2)
  local terms = m.VGroup(m.Tex('\\times', C.c(C.CONST_COLOR, '0.5')), m.Tex('\\times', C.c(C.CONST_COLOR, '(-1)')))
  terms:arrange(m.LEFT, m.SMALL_BUFF)
  terms:next_to(target:get_start(), m.UP)
  scene:play(m.Transform(p_copy, target), m.FadeIn(terms[2]))
  scene:play(m.Rotate(p_copy, C.PI, { about_point = target:get_start() }))
  scene:wait()
  scene:play(p_copy:animate():scale(0.5, { about_point = target:get_start() }):set_color(C.VELOCITY_COLOR),
    m.FadeIn(terms[1]))
  scene:wait()
  scene:play(m.FadeOut(p_copy), m.FadeOut(terms), m.VFadeIn(s.velocity_vect), m.VFadeIn(s.velocity_label))
  -- let_time_pass: zoom in, tenths ticks
  scene:play(m.ChangeValue(s.zoom, 4.5))
  scene:wait()
  full_label = L.tip_label(s, true)
  scene:play(m.VFadeOut(tip_label), m.VFadeIn(full_label))
  let_time_pass(scene, s, 16, false)
end
