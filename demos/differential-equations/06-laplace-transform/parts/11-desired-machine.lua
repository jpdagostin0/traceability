-- DesiredMachine: a machine that takes in a function, or even a
-- differential equation, and reveals its exponential pieces: which s and
-- which coefficients.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

local function machine()
  local square = m.Rectangle({ width = 1.5, height = 2, fill_color = m.GREY_D, fill_opacity = 1, stroke_color = m.WHITE,
    stroke_width = 2 })
  local tri_in = m.Polygon(m.vec(-0.25, 0.5, 0), m.vec(0.25, 0, 0), m.vec(-0.25, -0.5, 0),
    { fill_color = m.GREY_D, fill_opacity = 1, stroke_color = m.WHITE, stroke_width = 2 })
  tri_in:move_to(square:get_left())
  local tri_out = tri_in:copy():move_to(square:get_right())
  local g = m.VGroup(tri_in, tri_out, square)
  g:rotate(-math.pi / 2)
  g:center()
  return g
end

return function(scene)
  scene:section('The machine we want', { source = 236 })
  scene:clear()
  L.flat(scene)
  local mach = machine()
  local fancy_L = m.Tex('\\mathcal{L}', { font_size = 120 }):move_to(mach)
  scene:add(mach, fancy_L)
  local in_func = L.tex('x({t})', { font_size = 90 }):next_to(mach, m.UP, m.MED_LARGE_BUFF)
  local ghost = in_func:copy():set_opacity(0.5)
  scene:play(m.Write(in_func))
  scene:add(ghost)
  scene:play(in_func:animate():scale(0.05):move_to(mach:get_top()):set_opacity(0))
  scene:remove(in_func)
  local ode = L.tex("m x''({t}) + \\mu x'({t}) + k x({t}) = F_0 \\cos({w}{t})", { font_size = 54 })
  ode:next_to(mach, m.UP, m.MED_LARGE_BUFF)
  scene:play(ghost:animate():to_edge(m.UP, m.MED_SMALL_BUFF), m.FadeIn(ode, { lag_ratio = 0.1 }))
  scene:wait()
  local ode_ghost = ode:copy():set_opacity(0.5)
  scene:add(ode_ghost)
  scene:play(ode:animate():scale(0.05):move_to(mach:get_top() + 0.5 * m.DOWN):set_opacity(0), { run_time = 2 })
  scene:remove(ode)
  -- Result.
  local y, a = L.hex(m.YELLOW), L.hex(m.GREY_A)
  local texs = { 'x({t}) =' }
  for n = 1, 4 do
    if n > 1 then texs[#texs + 1] = '+' end
    texs[#texs + 1] = '\\textcolor{' .. a .. '}{c_' .. n .. '}'
    texs[#texs + 1] = 'e^{\\textcolor{' .. y .. '}{s_' .. n .. '} {t}}'
  end
  local out = L.row(texs, { font_size = 60 })
  out:next_to(mach, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.FadeIn(out, { shift = 0.5 * m.DOWN, lag_ratio = 0.05 }), { run_time = 2 })
  scene:section('Which s, which c', { source = 248 })
  local s_rects, c_rects = m.VGroup(), m.VGroup()
  for _, idx in ipairs({ 2, 5, 8, 11 }) do
    s_rects:add(m.SurroundingRectangle(out[idx + 1], { buff = 0.05, color = m.YELLOW, stroke_width = 2 }))
    c_rects:add(m.SurroundingRectangle(out[idx], { buff = 0.05, color = m.WHITE, stroke_width = 2 }))
  end
  scene:play(m.Create(s_rects), out:animate():set_opacity(0.75))
  scene:wait()
  scene:play(m.ReplacementTransform(s_rects, c_rects, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.FadeOut(c_rects), out:animate():set_opacity(1))
  -- Why exponential pieces?
  local randy = m.Randolph({ height = 2.5 })
  randy:move_to(5 * m.LEFT + 3 * m.DOWN, m.DL)
  local piece = L.tex('e^{{s}{t}}', { font_size = 90 }):next_to(randy, m.UR, m.LARGE_BUFF):shift(0.5 * m.DOWN)
  randy:look_at(piece)
  scene:play(m.FadeOut(m.VGroup(mach, fancy_L, ghost, ode_ghost)), m.ReplacementTransform(out[3]:copy(), piece),
    m.FadeOut(out), m.FadeIn(randy), { run_time = 2 })
  scene:play(m.Blink(randy))
  scene:wait(2)
end
