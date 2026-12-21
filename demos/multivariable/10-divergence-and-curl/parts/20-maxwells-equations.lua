-- MaxwellsEquations (first part): the four equations of electricity and
-- magnetism in the language of divergence and curl; Gauss's law singled
-- out, its rho the charge density.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

return function(scene, ctx)
  scene:section("Maxwell's equations", { source = 360 })
  scene:clear()
  local M_ = X.build()
  local equations = M_.equations
  scene:add(M_.title, M_.defs)
  scene:play(m.LaggedStartMap(m.FadeIn, equations, { run_time = 3, lag_ratio = 0.4 }))
  scene:wait()

  -- circle_gauss_law
  scene:section("Gauss's law", { source = 367 })
  local equation = equations[1]
  local rect = m.SurroundingRectangle(equation, { color = m.RED })
  local gauss_law = m.TexText("Gauss's law")
  gauss_law:next_to(rect, m.RIGHT)
  local rest = m.VGroup(equations[2], equations[3], equations[4])
  scene:play(m.Create(rect), m.Write(gauss_law, { run_time = 1 }), rest:animate():set_opacity(X.FADED_OPACITY))
  scene:wait(2)
  -- rho, the numerator at the right end of the equation.
  local sub_rect = m.Rectangle({ width = 0.45, height = 0.45, color = m.RED })
  sub_rect:move_to(equation:get_right() + m.vec(-0.3, 0.27, 0))
  local rho_label = m.TexText('Charge density')
  rho_label:set_color(m.RED)
  rho_label:next_to(sub_rect, m.RIGHT)
  -- rho.match_color(sub_rect): the charge density turns red for good.
  local red = m.Tex(X.colored('\\text{div} \\, \\textbf{E} = {\\textcolor{' .. string.format('#%06X', m.RED)
    .. '}{\\rho} \\over \\varepsilon_0}'))
  red:move_to(equation)
  scene:play(m.ReplacementTransform(rect, sub_rect), m.FadeOut(gauss_law), m.FadeIn(rho_label),
    m.Transform(equation, red))
  scene:wait()
  local shift = m.vec(-m.FRAME_WIDTH / 2 + m.MED_LARGE_BUFF - equations:get_left()[1], 0, 0)
  scene:play(equations:animate():shift(shift), m.FadeOut(rho_label, { shift = shift }),
    m.FadeOut(sub_rect, { shift = shift }))
  scene:wait()
  ctx.maxwell = { title = M_.title, defs = M_.defs, equations = equations }
end
