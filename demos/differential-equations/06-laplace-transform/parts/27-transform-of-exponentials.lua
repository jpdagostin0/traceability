-- ReferenceTheIntegral (middle): the integral we studied is the transform of
-- the constant function 1, namely 1/s; plugging in an exponential such as
-- e^{1.5t} merges the exponents into e^{(1.5 - s)t}.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('The transform of 1', { source = 1432 })
  scene:clear()
  L.flat(scene)
  local R = ctx.ref
  local staging, morty = R.staging, R.staging:get_teacher()
  local lt = L.row({ '\\int_0^\\infty', 'f({t})', 'e^{-{s}{t}}', 'd{t}' }, { font_size = 48, display = true, buff = 0.08 })
  lt:move_to(2 * m.UP)
  local body = m.VGroup(lt[1], lt[3], lt[4]):copy()
  body:arrange(m.RIGHT, 0.08):move_to(2 * m.UP)
  local rhs = L.tex('= \\frac{1}{{s}}', { font_size = 48, display = true }):next_to(body, m.RIGHT)
  scene:add(staging:get_pi_creatures(), body)
  scene:play(m.FadeIn(rhs, { shift = m.UP }), morty:animate():look_at(rhs))
  scene:wait(4)
  local exp_int = m.VGroup(body, rhs)
  local arrow = m.Arrow(m.ORIGIN, 1.5 * m.RIGHT, { buff = 0, stroke_width = 4 }):next_to(lt[1], m.LEFT)
  local fancy_L = m.Tex('\\mathcal{L}'):next_to(arrow, m.UP, m.SMALL_BUFF)
  local ft = L.tex('f({t})', { font_size = 48 }):next_to(arrow, m.LEFT)
  scene:play(exp_int:animate():scale(0.5):set_opacity(0.5):to_corner(m.UR), m.FadeIn(lt), m.Write(m.VGroup(ft, arrow, fancy_L)))
  staging:play_student_changes({ 'confused', 'erm', 'sassy' }, { look_at = exp_int })
  scene:wait(4)
  scene:section('Any exponential', { source = 1453 })
  scene:wait(8)
  -- Plug in e^{1.5 t}.
  scene:section('Think it through', { source = 1468 })
  scene:wait(2.6)
  scene:section('e to the 1.5 t', { source = 1470.08 })
  local e1 = L.tex('e^{1.5{t}}', { font_size = 48 }):move_to(ft)
  local e2 = L.tex('e^{1.5{t}}', { font_size = 48 }):move_to(lt[2])
  scene:play(m.FadeOut(ft, { shift = 0.5 * m.UP }), m.FadeIn(e1, { shift = 0.5 * m.UP }), m.FadeOut(lt[2], { shift = 0.5 * m.UP }),
    m.FadeIn(e2, { shift = 0.5 * m.UP }))
  staging:play_student_changes({ 'pondering', 'thinking', 'tease' }, { look_at = e2 })
  scene:wait(3)
  local new_int = L.tex('\\int_0^\\infty e^{(1.5 - {s}){t}} d{t}', { font_size = 48, display = true })
  local top = m.VGroup(e1, arrow, fancy_L, lt[1], e2, lt[3], lt[4])
  scene:play(top:animate():to_edge(m.UP), m.FadeIn(new_int:move_to(m.vec(0, 1.2, 0)), { shift = m.DOWN }),
    morty:animate():look_at(new_int))
  scene:wait(8)
  ctx.exp = { staging = staging, top = top, new_int = new_int, exp_int = exp_int, e1 = e1, e2 = e2, lt = lt }
end
