-- IntroduceTransform (first half): what "transform" means. A function takes
-- a number to a number; a transform takes a function f(t) to a new function
-- F(s) of a new, complex variable s.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('Laplace transform', { source = 342 })
  scene:clear()
  L.flat(scene)
  local laplace_word = m.Text('Laplace', { font_size = 72 })
  local transform_word = m.Text('Transform', { font_size = 72 })
  m.VGroup(laplace_word, transform_word):arrange(m.RIGHT, 0.4)
  local rect = m.SurroundingRectangle(transform_word, { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  local randy = m.Randolph({ height = 2.5, flip = true })
  randy:next_to(m.VGroup(laplace_word, transform_word), m.DR)
  randy:shift_onto_screen()
  local q_marks = m.Tex('???', { font_size = 72, color = m.YELLOW }):next_to(rect, m.UP)
  -- The video recalls the machine first (x(t), the equation, the box, the
  -- exponential pieces), then names it.
  local mach = L.machine()
  local fancy_L = m.Tex('\\mathcal{L}', { font_size = 120 }):move_to(mach)
  local x_in = L.tex('x({t})', { font_size = 60 })
  local ode = L.tex("m x''({t}) + \\mu x'({t}) + k x({t}) = F_0 \\cos({w}{t})", { font_size = 40 })
  local y, a = L.hex(m.YELLOW), L.hex(m.GREY_A)
  local texs = { 'x({t}) =' }
  for n = 1, 4 do
    if n > 1 then texs[#texs + 1] = '+' end
    texs[#texs + 1] = '\\textcolor{' .. a .. '}{c_' .. n .. '}'
    texs[#texs + 1] = 'e^{\\textcolor{' .. y .. '}{s_' .. n .. '} {t}}'
  end
  local out = L.row(texs, { font_size = 48 })
  local recall = m.VGroup(x_in, ode, m.VGroup(mach, fancy_L), out):arrange(m.DOWN, 0.35)
  recall:set_height(7)
  x_in:set_opacity(0.5)
  ode:set_opacity(0.5)
  scene:add(recall)
  scene:wait(4)
  scene:play(m.FadeOut(recall), m.FadeIn(m.VGroup(laplace_word, transform_word)))
  scene:wait(3)
  scene:section('A funny word', { source = 353 })
  scene:play(m.FadeIn(randy), randy:animate():look_at(transform_word), m.Create(rect),
    laplace_word:animate():set_opacity(0.5), m.FadeIn(q_marks, { shift = 0.5 * m.UP }))
  scene:wait()
  -- A function: t maps to f(t).
  local t_mob = L.tex('{t}', { font_size = 48 })
  local mapsto = m.Arrow(m.UP * 0.6, m.DOWN * 0.6, { buff = 0, stroke_width = 4 })
  local ft_mob = L.tex('f({t})', { font_size = 48 })
  local func_group = m.VGroup(t_mob, mapsto, ft_mob):arrange(m.DOWN, 0.2)
  local func_name = m.Text('function', { font_size = 36 }):next_to(mapsto, m.LEFT, m.SMALL_BUFF)
  scene:play(m.VGroup(laplace_word, transform_word):animate():scale(0.5):to_edge(m.UP), m.FadeOut(rect), m.FadeOut(q_marks),
    randy:animate():look_at(func_group), m.FadeIn(func_name, { lag_ratio = 0.1 }))
  scene:play(m.GrowArrow(mapsto), m.FadeIn(t_mob, { shift = 0.1 * m.UP }))
  scene:play(m.TransformFromCopy(t_mob, ft_mob, { path_arc = 45 * L.DEG }))
  scene:wait(2)
  -- The meta-notion: a whole function goes in.
  scene:section('A transform', { source = 362 })
  local target_center = 4 * m.LEFT
  local f_short = L.tex('f', { font_size = 48 })
  local f_group = m.VGroup(t_mob, mapsto, ft_mob)
  scene:play(f_group:animate():move_to(target_center), m.ReplacementTransform(func_name, f_short:next_to(target_center, m.LEFT, 0.25)))
  local box = m.VGroup(f_group, f_short)
  local braces = m.VGroup(m.Brace(box, m.LEFT), m.Brace(box, m.RIGHT))
  local right_arrow = m.Arrow(m.vec(-2.2, 0, 0), m.vec(0.8, 0, 0), { buff = 0, stroke_width = 6 })
  scene:play(m.FadeIn(braces), m.GrowArrow(right_arrow))
  scene:play(transform_word:animate():scale(1.5):next_to(right_arrow, m.UP))
  scene:play(m.Blink(randy))
  -- The output function F(s).
  local F_group = m.VGroup(braces:copy(), L.tex('{s}', { font_size = 48 }), mapsto:copy(), L.tex('F({s})', { font_size = 48 }),
    L.tex('F', { font_size = 48 }))
  F_group[2]:move_to(t_mob)
  F_group[3]:move_to(mapsto)
  F_group[4]:move_to(ft_mob)
  F_group[5]:move_to(f_short)
  F_group:shift(right_arrow:get_right() - braces[1]:get_left() + m.vec(0.5, 0, 0))
  local srcs = { braces, t_mob, mapsto, ft_mob, f_short }
  local anims = {}
  for i, src in ipairs(srcs) do anims[#anims + 1] = m.TransformFromCopy(src, F_group[i], { path_arc = -60 * L.DEG }) end
  anims[#anims + 1] = { lag_ratio = 0.1, run_time = 4 }
  scene:play(m.LaggedStart(unpack(anims)), randy:animate():scale(0.75):to_corner(m.DR))
  scene:wait()
  -- Naming: capital F; new input s.
  scene:section('Naming conventions', { source = 371 })
  scene:play(laplace_word:animate():set_opacity(1):scale(1.5):next_to(transform_word, m.UP, m.MED_SMALL_BUFF, m.LEFT))
  local frect = m.SurroundingRectangle(F_group[4], { buff = 0.05, color = m.RED, stroke_width = 3 })
  scene:play(m.Create(frect), randy:animate():look_at(frect))
  scene:wait()
  scene:play(L.surround(frect, ft_mob, { buff = 0.05 }))
  scene:wait()
  scene:section('A new kind of input', { source = 380 })
  scene:play(L.surround(frect, t_mob, { buff = 0.05, path_arc = -90 * L.DEG }))
  scene:wait()
  scene:play(L.surround(frect, F_group[2], { buff = 0.05, path_arc = -90 * L.DEG }), randy:animate():look_at(F_group))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.FadeOut(frect))
  ctx.intro = {
    laplace_word = laplace_word, transform_word = transform_word, randy = randy, f_group = f_group, f_short = f_short,
    braces = braces, right_arrow = right_arrow, F_group = F_group,
  }
end
