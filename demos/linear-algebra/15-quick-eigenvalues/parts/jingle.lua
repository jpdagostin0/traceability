-- JingleAnimation: Tim's jingle, "m plus or minus squared root of m squared
-- minus p", the formula built up beat by beat.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function snap(t) return t ^ 5 end

return function(scene)
  local form = m.Tex(C.M, '\\pm', '\\sqrt{\\,', C.M, '^2', '-', C.P, '}', { font_size = 48 })
  form:set_height(2)
  local mm, pm, sqrt, m2, squared, minus, p = form[1], form[2], form[3], form[4], form[5], form[6], form[7]
  local mean = m.Text('mean', { color = m.WHITE })
  mean:next_to(mm, m.DOWN)
  mean:shift(m.vec(mm:get_center()[1] - mean:get_center()[1], 0, 0))
  local product = m.Text('product', { color = m.WHITE })
  product:move_to(p:get_center() + m.vec(0, -1.6, 0))
  local plus = m.Tex('+')
  local minus_sign = m.Tex('-')
  local signs = m.VGroup(plus, minus_sign)
  signs:scale(2.5)
  signs:arrange(m.DOWN, 2)
  signs:move_to(pm:get_center())
  local plus_word = m.Text('plus', { color = m.YELLOW })
  plus_word:next_to(plus, m.UP)
  local minus_word = m.Text('minus', { color = m.YELLOW })
  minus_word:next_to(minus_sign, m.DOWN)

  scene:play(m.FadeIn(mm, { scale = 0.5, rate_func = snap, run_time = 0.5 }))
  scene:add(mean)
  scene:wait(0.4)
  scene:add(plus, plus_word)
  scene:wait(0.2)
  scene:add(minus_sign, minus_word)
  scene:wait(0.2)
  scene:play(m.ReplacementTransform(signs, pm, { run_time = 0.5 }),
    m.FadeOut(m.VGroup(plus_word, minus_word, mean), { run_time = 0.5 }))

  local outline = sqrt:copy()
  outline:set_color(m.YELLOW)
  scene:play(m.FadeIn(sqrt, { rate_func = m.squish_rate_func(m.smooth, 0.25, 0.75) }),
    m.VShowPassingFlash(outline, { time_width = 2 }), { run_time = 1 })
  scene:play(m.TransformFromCopy(mm, m2, { path_arc = -120 * m.DEGREES, run_time = 0.6 }))
  scene:play(m.FadeTransform(m2:copy(), squared, { run_time = 0.5 }))
  scene:play(m.FadeIn(minus, { run_time = 0.5 }))
  scene:wait(0.2)
  scene:play(m.FadeIn(p, { scale = 0.5, rate_func = snap, run_time = 0.5 }))
  scene:add(product)
  scene:wait(0.4)
  scene:play(m.Flash(p, { flash_radius = 1, run_time = 0.5, color = C.PROD_COLOR }))
  scene:wait(0.3)
  scene:remove(product)
  scene:wait()
  return form
end
