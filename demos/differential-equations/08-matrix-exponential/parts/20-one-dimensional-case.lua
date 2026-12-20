-- From2DTo1D, second half: e to the rt, the plane collapses to a number
-- line, d/dt x = r x, and a value growing ever faster while the line zooms
-- out.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('The one-dimensional case', { source = 879 })
  scene:clear()
  local s = ctx.from2d
  local equation, plane = s.equation, s.plane
  local x, y = s.get_xy()
  local vector = m.Arrow(plane:c2p(0, 0), plane:c2p(x, y), { buff = 0, color = m.YELLOW })
  scene:add(plane, s.vector_field, vector, equation, s.mat_exp, s.arrows)

  local normal_exp = m.Tex('e^', '{r', 't}')
  normal_exp:set_height(1.0)
  normal_exp[2]:set_color(m.BLUE)
  normal_exp:move_to(s.mat_exp)
  scene:play(m.FadeTransform(s.mat_exp, normal_exp), m.FadeOut(s.arrows))
  scene:wait()

  -- Transition to 1D
  local max_x, mult = 50, 50
  local number_line = m.NumberLine({ x_range = { 0, max_x, 1 }, length = max_x })
  number_line:add_numbers()
  number_line:move_to(plane)
  number_line:to_edge(m.LEFT)
  local nl = number_line
  local nl2 = m.NumberLine({ x_range = { 0, mult * max_x, mult }, length = max_x * mult })
  nl2:add_numbers()
  nl2:shift(nl:n2p(0) - nl2:n2p(0))
  nl2:set_opacity(0)
  number_line:add(nl2)
  local new_equation = m.Tex('{d \\over dt}', 'x(t)', '=', 'r \\cdot ', 'x(t)', { display = true })
  new_equation[4]:set_color(m.BLUE)
  new_equation:match_height(equation)
  new_equation:move_to(equation)

  scene:play(normal_exp:animate():scale(0.5):to_corner(m.UR),
    m.Transform(vector, m.Arrow(nl:n2p(0), nl:n2p(1), { buff = 0, color = m.YELLOW })),
    m.FadeOut(m.VGroup(plane, s.vector_field)),
    m.FadeIn(number_line, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    m.FadeTransform(equation, new_equation), { run_time = 2 })
  scene:remove(vector)

  -- x grows like e^{0.2 t}, the rate arrow half its length.
  local t1 = scene.time
  local function value()
    return math.exp(0.2 * (m.frame_time(t1) - t1))
  end
  local arrows = m.always_redraw(function()
    local v = value()
    local tip = nl:n2p(v)
    return m.VGroup(m.Arrow(nl:n2p(0), tip, { buff = 0, color = m.YELLOW }),
      m.Arrow(tip, tip + (tip - nl:n2p(0)) * 0.5, { buff = 0, color = m.RED }))
  end)
  scene:add(arrows)
  scene:wait(5)
  scene:section('Faster as it grows', { source = 889 })
  scene:play(number_line:animate():scale(0.3, { about_point = nl:n2p(0) }))
  scene:wait(3)
  local target = number_line:copy():scale(0.1, { about_point = nl:n2p(0) })
  target.submobjects[#target.submobjects]:set_opacity(1)
  scene:play(m.Transform(number_line, target))
  scene:wait(1)
end
