-- TranslateDifferentialEquationAndInvert: the transform turns the driven
-- oscillator's differential equation into algebra in the s domain; solve
-- for X(s) and transform back.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Differential equations to algebra', { source = 274 })
  scene:clear()
  L.flat(scene)
  local colors = m.color_gradient({ m.TEAL, m.RED }, 3)
  local function ode(tex)
    tex = tex:gsub("x''%(t%)", '{\\textcolor{' .. L.hex(colors[3]) .. "}{x''(t)}}")
    tex = tex:gsub("x'%(t%)", '{\\textcolor{' .. L.hex(colors[2]) .. "}{x'(t)}}")
    tex = tex:gsub(' x%(t%)', ' {\\textcolor{' .. L.hex(colors[1]) .. '}{x(t)}}')
    return L.tex(tex, { font_size = 50, display = true })
  end
  local time_domain = m.Rectangle({ width = 15, height = 4, stroke_color = m.BLUE, stroke_width = 2,
    fill_color = m.BLACK, fill_opacity = 1 }):move_to(2 * m.UP)
  local s_domain = m.Rectangle({ width = 15, height = 4, stroke_color = m.YELLOW, stroke_width = 2,
    fill_color = m.GREY_E, fill_opacity = 1 }):move_to(2 * m.DOWN)
  local time_label = m.Text('Time domain', { font_size = 32 }):move_to(m.vec(-5.6, 3.6, 0))
  local s_label = m.Text('s domain', { font_size = 32 }):move_to(m.vec(-5.9, -0.4, 0))
  -- Behind the equations (one plane in the 3D view: avoid z-fighting).
  time_domain:shift(0.02 * m.IN)
  s_domain:shift(0.02 * m.IN)
  scene:add(time_domain, time_label, s_domain, s_label)
  local lhs = ode("m x''(t) + \\mu x'(t) + k x(t) = F_0 \\cos({w} t)"):move_to(2 * m.UP)
  local rhs = {
    L.tex('m {s}^2 X({s}) + \\mu {s} X({s}) + k X({s}) = \\frac{F_0 {s}}{{s}^2 + {w}^2}', { font_size = 46, display = true }),
    L.tex('X({s}) \\left( m {s}^2 + \\mu {s} + k \\right) = \\frac{F_0 {s}}{{s}^2 + {w}^2}', { font_size = 46, display = true }),
    L.tex('X({s}) = \\frac{F_0 {s}}{\\left({s}^2 + {w}^2\\right) \\left( m {s}^2 + \\mu {s} + k \\right)}',
      { font_size = 46, display = true }),
  }
  for _, r in ipairs(rhs) do r:move_to(2 * m.DOWN) end
  local arrow = m.Arrow(lhs:get_bottom(), rhs[1]:get_top(), { buff = 0.4, stroke_width = 6 })
  local arrow_label = m.Tex('\\mathcal{L}', { font_size = 72 }):next_to(arrow, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.FadeIn(lhs, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.GrowArrow(arrow), m.FadeIn(arrow_label, { shift = m.DOWN }))
  scene:play(m.TransformFromCopy(lhs, rhs[1], { path_arc = -10 * L.DEG }))
  scene:wait()
  scene:play(m.ReplacementTransform(rhs[1], rhs[2], { path_arc = -30 * L.DEG }))
  scene:play(m.ReplacementTransform(rhs[2], rhs[3], { path_arc = -10 * L.DEG }))
  scene:wait()
  local inv_L = m.Tex('\\mathcal{L}^{-1}', { font_size = 72 }):next_to(arrow, m.LEFT, 0.1)
  local solution = m.Text('Solution', { font_size = 72 }):next_to(arrow, m.UP, m.MED_LARGE_BUFF)
  scene:play(m.Rotate(arrow, math.pi), m.ReplacementTransform(arrow_label, inv_L),
    lhs:animate():scale(0.5):to_corner(m.UR))
  scene:play(m.FadeIn(solution, { shift = 2 * m.UP }))
  scene:wait()
end
