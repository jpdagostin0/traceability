-- ExpPolynomial: every derivative of e^x is e^x, 1 at 0, so its Taylor
-- polynomials are 1 + x + x^2/2! + x^3/3! + ...
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local T = require 'parts.translation'

return function(scene)
  scene:section('e to the x', { source = 815 })
  scene:clear()
  local p = G.new('ExampleApproximationWithExp', { x_tick_frequency = 1, graph_origin = 2 * (m.DOWN + m.LEFT),
    y_axis_label = '', colors = T.new().colors })
  G.setup_axes(scene, p)
  local graph = G.graph(p, math.exp)
  local e_to_x = p.axes:get_graph_label(graph, 'e^x')
  scene:play(m.Create(graph), m.Write(e_to_x, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }), { run_time = 2 })
  scene:wait()
  scene:section('Its derivatives', { source = 822 })
  local derivs_at_x, derivs_at_zero = m.VGroup(), m.VGroup()
  for i, c in ipairs(p.colors) do
    derivs_at_x:add(m.Tex('e^x'):set_color(c))
    derivs_at_zero:add(m.Tex('e^0'):set_color(c))
  end
  local arrows, group = m.VGroup(), m.VGroup()
  for i = 1, 5 do
    local arrow = m.Arrow(m.UP, m.ORIGIN, { color = m.WHITE, buff = m.SMALL_BUFF, tip_length = 0.2 })
    arrows:add(arrow)
    group:add(derivs_at_x[i], arrow)
  end
  group:add(m.Tex('\\vdots'))
  group:arrange(m.DOWN, 2 * m.SMALL_BUFF)
  group:set_height(m.FRAME_HEIGHT - m.MED_LARGE_BUFF)
  group:to_edge(m.LEFT)
  local rhs_group, derivative_values = m.VGroup(), m.VGroup()
  for i = 1, 5 do
    derivs_at_zero[i]:replace(derivs_at_x[i])
    derivs_at_x[i]:add_background_rectangle()
    derivs_at_zero[i]:add_background_rectangle()
    local rhs = m.Tex('=', '1'):scale(0.7):next_to(derivs_at_zero[i], m.RIGHT)
    rhs[2]:set_color(p.colors[i])
    rhs_group:add(rhs)
    derivative_values:add(rhs[2])
    local d_dx = m.Tex('d/dx'):scale(0.5)
    d_dx:next_to(arrows[i], m.RIGHT, m.SMALL_BUFF)
    d_dx:shift(m.SMALL_BUFF * m.UP)
    arrows[i]:add(d_dx)
  end
  scene:play(m.ReplacementTransform(e_to_x, derivs_at_x[1]))
  for i = 1, 5 do
    scene:play(m.ReplacementTransform(group[2 * i - 1]:copy(), group[2 * i + 1]), m.Write(arrows[i], { run_time = 1 }))
    scene:wait()
  end
  scene:wait()
  scene:play(m.ReplacementTransform(derivs_at_x, derivs_at_zero))
  scene:wait()
  local writes = {}
  for i = 1, 5 do writes[i] = m.Write(rhs_group[i]) end
  scene:play(unpack(writes))
  scene:section('The polynomial', { source = 839 })
  local polynomial = T.get_polynomial(p, 'x', { 1, 1, 1, 1, 1 })
  polynomial:to_corner(m.UR)
  local values = derivative_values:copy()
  local anims = {}
  for i = 1, 5 do
    anims[i] = m.Transform(values[i], polynomial.coefficients[i]:copy(), { run_time = 2, path_arc = math.pi / 2 })
  end
  polynomial:add_background_rectangle()
  scene:play(unpack(anims))
  scene:play(m.Write(polynomial, { run_time = 4 }))
  scene:remove(values)
  scene:section('Taylor polynomials for e to the x', { source = 859 })
  p.graph = graph
  p.polynomial = polynomial
  p.dot = m.Dot(nil, { fill_opacity = 0 })
  T.walk_through_terms(scene, p)
end
