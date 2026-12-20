-- ReferenceTheIntegral (end) and SimpleExpToPole: rearranged, the integral
-- is the one for 1/s with s shifted by 1.5, so e^{1.5t} transforms to
-- 1/(s - 1.5), a pole at 1.5; for any a, e^{at} goes to 1/(s - a).
-- Exponentials become poles.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py, main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('Shifted by 1.5', { source = 1519 })
  scene:clear()
  L.flat(scene)
  local E = ctx.exp
  scene:add(unpack(E.stash))
  local staging, morty = E.staging, E.staging:get_teacher()
  local new_int2 = L.tex('\\int_0^\\infty e^{-({s} - 1.5){t}} d{t}', { font_size = 48, display = true }):move_to(E.new_int)
  scene:play(m.ReplacementTransform(E.new_int, new_int2, { path_arc = 90 * L.DEG }))
  scene:wait()
  local exp_int = E.exp_int
  scene:play(exp_int:animate():scale(1.5):set_opacity(1), morty:animate():look_at(exp_int))
  local rect = m.SurroundingRectangle(exp_int, { buff = m.MED_SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect))
  local ex_rhs = L.tex('= \\frac{1}{{s} - 1.5}', { font_size = 48, display = true }):next_to(new_int2, m.RIGHT)
  scene:play(m.TransformFromCopy(exp_int[2], ex_rhs), L.surround(rect, ex_rhs), { run_time = 1.5 })
  scene:section('A pole at 1.5', { source = 1531 })
  local words = m.Text('Pole at 1.5', { color = m.YELLOW }):next_to(rect, m.UP)
  scene:play(m.Write(words))
  scene:wait(4)
  scene:play(m.FadeOut(rect), m.FadeOut(words))
  -- Any constant a.
  scene:section('Any constant a', { source = 1540 })
  local srcs = { E.e1, E.e2, new_int2, ex_rhs }
  local trgs = {
    L.tex('e^{a{t}}', { font_size = 48 }), L.tex('e^{a{t}}', { font_size = 48 }),
    L.tex('\\int_0^\\infty e^{-({s} - a){t}} d{t}', { font_size = 48, display = true }),
    L.tex('= \\frac{1}{{s} - a}', { font_size = 48, display = true }),
  }
  local anims = {}
  for i, src in ipairs(srcs) do
    trgs[i]:move_to(src)
    anims[#anims + 1] = m.ReplacementTransform(src, trgs[i])
  end
  anims[#anims + 1] = { lag_ratio = 0.2, run_time = 1.5 }
  scene:play(m.LaggedStart(unpack(anims)))
  scene:wait(2)
  -- SimpleExpToPole: the one fact to remember.
  scene:section('The one fact to remember', { source = 1546 })
  local keep = scene.mobjects
  scene:clear()
  local lhs = L.tex('e^{a{t}}', { font_size = 72 })
  local arr = m.Arrow(m.ORIGIN, 1.5 * m.RIGHT, { buff = 0, stroke_width = 5 })
  local rhs = L.tex('\\frac{1}{{s} - a}', { font_size = 72, display = true })
  local group = m.VGroup(lhs, arr, rhs):arrange(m.RIGHT, m.MED_LARGE_BUFF):to_edge(m.UP, m.MED_LARGE_BUFF)
  local fl = m.Tex('\\mathcal{L}'):next_to(arr, m.UP, m.SMALL_BUFF)
  scene:play(m.FadeIn(lhs))
  scene:play(m.GrowArrow(arr), m.Write(fl))
  scene:play(m.Write(rhs))
  local s_plane = L.plane({ -3, 3 }, { -2, 2 }, { width = 6 })
  s_plane:shift(1.2 * m.DOWN)
  local pole = m.Dot(s_plane:n2p(1.5, 0), { radius = 0.1, color = m.YELLOW })
  local pl = m.Tex('a', { color = m.YELLOW }):next_to(pole, m.UR, 0.08)
  scene:play(m.FadeIn(s_plane), m.FadeIn(pole, { scale = 3 }), m.FadeIn(pl))
  scene:wait(6)
  -- Exponentials become poles.
  scene:section('Exponentials become poles', { source = 1560 })
  local words = m.TexText('Exponentials $\\longrightarrow$ Poles', { font_size = 54 }):next_to(s_plane, m.UP, 0.3)
  scene:play(m.FadeIn(words, { lag_ratio = 0.1 }))
  scene:wait(2)
  local _ = keep
end
