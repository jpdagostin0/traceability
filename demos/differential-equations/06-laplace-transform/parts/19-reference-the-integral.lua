-- ReferenceTheIntegral (first half): the students react; the integral's
-- integrand takes complex values (a path in the complex plane), so what does
-- integrating it mean? To start, drop f(t).
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('Integrating complex values', { source = 643 })
  scene:clear()
  L.flat(scene)
  local staging = m.TeacherStudents(scene)
  local morty = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  staging:play_student_changes({ 'confused', 'concentrating', 'pleading' }, { look_at = 3 * m.UP })
  scene:wait(2)
  local lt_def = L.row({ 'F({s}) =', '\\int_0^\\infty', 'f({t})', 'e^{-{s}{t}}', 'd{t}' }, { font_size = 48, buff = 0.08 })
  lt_def:move_to(m.vec(1.5, 0.5, 0))
  scene:play(m.FadeIn(lt_def, { shift = m.UP }), morty:animate():look_at(lt_def))
  scene:wait(2)
  local int_rect = m.SurroundingRectangle(lt_def[2], { color = m.TEAL, stroke_width = 2 })
  local arrow = m.Arrow(int_rect:get_top() + 0.85 * m.UP, int_rect:get_top() + 0.1 * m.UP, { buff = 0, color = m.TEAL, stroke_width = 6 })
  scene:play(m.Create(int_rect), m.GrowArrow(arrow))
  scene:wait(2)
  -- The integrand wanders the complex plane.
  scene:section('A complex valued function', { source = 655 })
  local body = m.VGroup(lt_def[3], lt_def[4])
  local body_rect = m.SurroundingRectangle(body, { color = m.TEAL, stroke_width = 2 })
  local plane = L.plane({ -2, 2 }, { -2, 2 }, { width = 2.5, font_size = 12 })
  plane:next_to(body_rect, m.UP, m.LARGE_BUFF)
  plane:to_edge(m.UP, m.SMALL_BUFF)
  local T = m.ValueTracker(0.001)
  local path = m.always_redraw(function()
    local t1 = T:get_value()
    local pts = {}
    local n = math.max(2, math.floor(t1 * 8))
    for k = 0, n do
      local t = math.max(t1 - 5, 0) + (t1 - math.max(t1 - 5, 0)) * k / n
      local x, y = L.cexp(-0.1 * t, 1.5 * t)
      pts[#pts + 1] = plane:n2p(2 * math.cos(t) * x, 2 * math.cos(t) * y)
    end
    local x, y = L.cexp(-0.1 * t1, 1.5 * t1)
    return m.VGroup(m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 }),
      m.Dot(plane:n2p(2 * math.cos(t1) * x, 2 * math.cos(t1) * y), { radius = 0.06, color = m.YELLOW }))
  end)
  scene:play(m.ReplacementTransform(int_rect, body_rect), arrow:animate():rotate(math.pi):next_to(body_rect, m.UP),
    morty:animate():look_at(plane))
  scene:add(path)
  scene:play(m.FadeIn(plane), m.ChangeValue(T, 10, { rate_func = m.linear }), { run_time = 5 })
  -- "Where we're going": the video cuts to the finished machine on a grey
  -- card for a moment, then comes back.
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  local B = require 'parts.breakdown'
  local st = B.core({ F = L.COS, func_tex = '\\cos({t})', s0 = { 0.2, 1 }, places = 2, t_max = 60 })
  B.add(scene, st)
  L.reorient(scene, 28, 69, { -0.42, 0.29, 1.36 }, 7.45)
  local card = require('parts.opening').card_over_3d("Where we're going")
  scene:add(card)
  L.reorient(scene, -38, 81, { -0.24, 0.38, 1.05 }, 8.77, 11, { st.ct.to(0.02, -1, { run_time = 11 }) })
  scene:clear()
  L.flat(scene)
  for _, mob in ipairs(saved) do scene:add(mob) end
  scene:play(m.ChangeValue(T, 20, { rate_func = m.linear }), { run_time = 3 })
  scene:section('Start easy', { source = 675 })
  scene:remove(path)
  scene:play(m.FadeOut(body_rect), m.FadeOut(arrow), m.FadeOut(plane), lt_def:animate():move_to(2 * m.UP),
    morty:animate():look_at(2 * m.UP))
  scene:wait(3)
  -- Drop f(t).
  scene:section('Ignore f(t)', { source = 680 })
  local ft_rect = m.SurroundingRectangle(lt_def[3], { buff = 0.05, color = m.RED, stroke_width = 2 })
  scene:play(m.Create(ft_rect))
  local ft_group = m.VGroup(ft_rect, lt_def[3])
  scene:play(ft_group:animate():scale(0.7):to_corner(m.UL):set_opacity(0.4),
    m.VGroup(lt_def[4], lt_def[5]):animate():shift(lt_def[3]:get_width() * m.LEFT), lt_def[1]:animate():set_opacity(0))
  scene:wait(4)
  ctx.ref = { staging = staging, lt_def = lt_def, ft_group = ft_group }
end
