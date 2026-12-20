-- LaplaceTransformOfCosineSymbolically (first half) with Linearity: split
-- cos t into two exponentials, pull the sum out of the integral (the
-- transform is linear), and each piece collapses to a simple pole: at i and
-- at -i.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

local function lt_string(inner) return '\\int_0^\\infty ' .. inner .. ' e^{-{s}{t}} d{t}' end

return function(scene)
  scene:section('Combinations: cos t again', { source = 1569 })
  scene:clear()
  L.flat(scene)
  local kw = { display = true }
  local cos_t = L.tex('\\cos({t})', kw):to_corner(m.UL, m.LARGE_BUFF)
  local arrow = m.Arrow(m.ORIGIN, 1.5 * m.RIGHT, { buff = 0, stroke_width = 4 }):next_to(cos_t, m.RIGHT)
  local fancy_L = m.Tex('\\mathcal{L}'):next_to(arrow, m.UP, m.SMALL_BUFF)
  local lt_def = L.tex(lt_string('\\cos({t})'), kw):next_to(arrow, m.RIGHT)
  scene:add(cos_t)
  scene:wait(4)
  scene:play(m.LaggedStart(m.GrowArrow(arrow), m.Write(fancy_L), m.TransformFromCopy(cos_t, lt_def, { path_arc = 45 * L.DEG }),
    { lag_ratio = 0.2 }))
  scene:wait(4)
  -- Split up into exponential parts.
  scene:section('Symbolically', { source = 1590 })
  -- manimgl's isolated `+` has no binary spacing; this row fits the frame like the video's.
  local split_inside = L.tex('=' .. lt_string('\\left(\\frac{1}{2} e^{i{t}} {+} \\frac{1}{2} e^{-i{t}}\\right)'), kw)
  split_inside:next_to(lt_def, m.RIGHT)
  local cos_rect = m.SurroundingRectangle(lt_def, { color = m.TEAL, stroke_width = 2 })
  scene:play(m.Create(cos_rect))
  scene:play(m.TransformFromCopy(lt_def, split_inside, { path_arc = 30 * L.DEG }), L.surround(cos_rect, split_inside), { run_time = 1.5 })
  scene:play(m.FadeOut(cos_rect))
  scene:wait(3)
  -- Linearity: two pieces.
  scene:section('Two pieces', { source = 1599 })
  local side_eq = m.Tex('=', { font_size = 72 }):rotate(math.pi / 2):next_to(split_inside, m.DOWN, m.MED_LARGE_BUFF)
  local outside = L.row({ '\\frac{1}{2}', lt_string('e^{i{t}}'), '+', '\\frac{1}{2}', lt_string('e^{-i{t}}') },
    { display = true, buff = 0.15 })
  outside:next_to(side_eq, m.DOWN, m.MED_LARGE_BUFF)
  outside:shift_onto_screen()
  scene:play(m.Write(side_eq), m.TransformFromCopy(split_inside, m.VGroup(outside[2], outside[3], outside[5])), { run_time = 2 })
  scene:wait(2)
  scene:play(m.FadeIn(outside[1], { shift = 0.2 * m.DOWN }))
  scene:wait(2)
  scene:play(m.FadeIn(outside[4], { shift = 0.2 * m.DOWN }))
  scene:wait(2)
  -- Linearity (a cutaway).
  scene:section('The transform is linear', { source = 1614 })
  local stash = {}
  for _, mob in ipairs(scene.mobjects) do stash[#stash + 1] = mob end
  scene:clear()
  local green, blue = L.hex(m.GREEN), L.hex(m.BLUE)
  local lhs = m.Tex('\\mathcal{L}\\big\\{\\textcolor{' .. L.hex(m.GREEN_A) .. '}{a} \\cdot \\textcolor{' .. green .. '}{f}(t) + '
    .. '\\textcolor{' .. L.hex(m.BLUE_A) .. '}{b} \\cdot \\textcolor{' .. blue .. '}{g}(t)\\big\\}')
  local rhs = m.Tex('\\textcolor{' .. L.hex(m.GREEN_A) .. '}{a} \\cdot \\mathcal{L}\\big\\{\\textcolor{' .. green .. '}{f}(t)\\big\\} + '
    .. '\\textcolor{' .. L.hex(m.BLUE_A) .. '}{b} \\cdot \\mathcal{L}\\big\\{\\textcolor{' .. blue .. '}{g}(t)\\big\\}')
  local arr = m.Arrow(m.ORIGIN, m.RIGHT, { buff = 0, stroke_width = 4 })
  m.VGroup(lhs, arr, rhs):arrange(m.RIGHT)
  scene:add(lhs)
  scene:wait()
  scene:play(m.GrowArrow(arr), m.TransformFromCopy(lhs, rhs, { path_arc = 45 * L.DEG }), { run_time = 3 })
  scene:wait(8)
  scene:clear()
  scene:add(unpack(stash))
  -- Collapse to poles.
  scene:section('Collapse to poles', { source = 1628 })
  local pole_sum = L.row({ '\\frac{1}{2}', '\\frac{1}{{s} - i}', '+', '\\frac{1}{2}', '\\frac{1}{{s} + i}' },
    { font_size = 60, display = true, buff = 0.15 })
  pole_sum:move_to(outside):shift(0.2 * m.LEFT)
  local r1 = m.SurroundingRectangle(outside[2], { color = m.TEAL, stroke_width = 2 })
  scene:play(m.Create(r1))
  scene:play(m.ReplacementTransform(outside[2], pole_sum[2]), m.ReplacementTransform(outside[1], pole_sum[1]),
    L.surround(r1, pole_sum[2]), m.ReplacementTransform(outside[3], pole_sum[3]))
  scene:wait(8)
  local r2 = m.SurroundingRectangle(outside[5], { color = m.TEAL, stroke_width = 2 })
  scene:play(m.ReplacementTransform(r1, r2))
  scene:play(m.ReplacementTransform(outside[5], pole_sum[5]), m.ReplacementTransform(outside[4], pole_sum[4]),
    L.surround(r2, pole_sum[5]))
  scene:play(m.FadeOut(r2))
  scene:wait(3)
  -- Read it as poles at i and -i.
  scene:section('Poles at i and -i', { source = 1648 })
  local last
  for k, idx in ipairs({ 2, 5 }) do
    local rect = m.SurroundingRectangle(pole_sum[idx], { color = m.YELLOW, stroke_width = 2 })
    local word = m.TexText(k == 1 and 'Pole at\\\\ $s = i$' or 'Pole at\\\\ $s = -i$', { font_size = 60, color = m.YELLOW })
    word:next_to(rect, m.DOWN, m.MED_LARGE_BUFF)
    local anims = { m.FadeIn(word, { lag_ratio = 0.1 }), m.Create(rect) }
    if last then anims[#anims + 1] = m.FadeOut(last) end
    scene:play(unpack(anims))
    scene:wait(2)
    last = m.VGroup(word, rect)
  end
  scene:play(m.FadeOut(last))
  ctx.sym = { cos_t = cos_t, lt_def = lt_def, split_inside = split_inside, pole_sum = pole_sum, side_eq = side_eq,
    arrow = arrow, fancy_L = fancy_L }
end
