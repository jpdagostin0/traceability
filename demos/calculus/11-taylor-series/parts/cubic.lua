-- CubicAndQuarticApproximations (chapter10.py) as steps on a state table:
-- a cubic term c3 x^3 whose third derivative 1*2*3*c3 must match cos's
-- third derivative 0, and a quartic term whose fourth derivative 24 c4 must
-- match 1, giving 1 - x^2/2 + x^4/24. FactorialTerms and
-- ApproximateNearNewPoint reuse its helpers.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local Q = require 'parts.quadratic'

local C = {}

function C.new(extra) return Q.new('CubicAndQuarticApproximations', extra) end

--- take_derivatives_of_monomial: the power rule applied `n` times to
--- `coef x^n`, given as its parts (`coef`, `x`, `exp`, laid out as one
--- Tex): each exponent hops down in front as a factor. `added_anims[i]`
--- plays along with step i. Returns the factors and the coefficient left.
function C.take_derivatives_of_monomial(scene, coef_tex, color, parts, n, added_anims)
  added_anims = added_anims or {}
  local fronts, coef, x, exp = {}, parts[1], parts[2], parts[3]
  local step = 0
  for k = n, 1, -1 do
    step = step + 1
    local list = { tostring(k), '\\cdot' }
    for _, f in ipairs(fronts) do list[#list + 1] = f.tex_string end
    list[#list + 1] = coef_tex
    list[#list + 1] = 'x'
    list[#list + 1] = '^{' .. (k - 1) .. '}'
    local new = m.Tex(unpack(list))
    local nf = #fronts
    new[nf + 3]:set_color(color)
    new:shift(m.vec(fronts[1] and fronts[1]:get_left()[1] or coef:get_left()[1], 0, 0) - m.vec(new:get_left()[1], 0, 0))
    new:shift(m.UP * (coef:get_center()[2] - new[nf + 3]:get_center()[2]))
    local anims = {
      m.ReplacementTransform(exp:copy(), new[1], { path_arc = math.pi }),
      m.Write(new[2], { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    }
    for i, f in ipairs(fronts) do anims[#anims + 1] = m.ReplacementTransform(f, new[i + 2]) end
    anims[#anims + 1] = m.ReplacementTransform(coef, new[nf + 3])
    anims[#anims + 1] = m.ReplacementTransform(x, new[nf + 4])
    anims[#anims + 1] = m.ReplacementTransform(exp, new[nf + 5])
    if added_anims[step] then anims[#anims + 1] = added_anims[step] end
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
    local new_fronts = { new[1], new[2] }
    for i = 1, nf do new_fronts[#new_fronts + 1] = new[i + 2] end
    fronts, coef, x, exp = new_fronts, new[nf + 3], new[nf + 4], new[nf + 5]
  end
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(x, exp)))
  local result = m.VGroup(unpack(fronts))
  result:add(coef)
  result.coef = coef
  return result
end

function C.get_cosine_third_derivative(p)
  if not p.cosine_second_derivative then Q.get_cosine_second_derivative(p) end
  local third_deriv = m.Tex('{d^3(', '\\cos', ')', '\\over', 'dx^3}', '(', '0', ')')
  third_deriv[2]:set_color(p.colors[1])
  third_deriv:scale(0.75)
  third_deriv:add_background_rectangle()
  third_deriv:next_to(p.cosine_second_derivative, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local rhs = m.Tex('=', '\\sin(0)', '=', '0')
  rhs[2]:set_color(p.colors[4])
  rhs:scale(0.8)
  rhs:next_to(third_deriv, m.RIGHT)
  rhs:add_background_rectangle({ buff = 0.15 })
  p.cosine_third_derivative = m.VGroup(third_deriv, rhs)
  return p.cosine_third_derivative
end

function C.get_cosine_fourth_derivative(p)
  if not p.cosine_third_derivative then C.get_cosine_third_derivative(p) end
  local fourth_deriv = m.Tex('{d^4(', '\\cos', ')', '\\over', 'dx^4}', '(', '0', ')')
  fourth_deriv[2]:set_color(p.colors[1])
  fourth_deriv:scale(0.75)
  fourth_deriv:add_background_rectangle()
  fourth_deriv:next_to(p.cosine_third_derivative, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local rhs = m.Tex('=', '\\cos(0)', '=', '1')
  rhs[2]:set_color(p.colors[5])
  rhs:scale(0.8)
  rhs:next_to(fourth_deriv, m.RIGHT)
  rhs:add_background_rectangle({ buff = 0.15 })
  p.cosine_fourth_derivative = m.VGroup(fourth_deriv, rhs)
  return p.cosine_fourth_derivative
end

function C.add_background(scene, p)
  Q.setup_axes(scene, p)
  p.cosine_graph = G.graph(p, math.cos, p.colors[1])
  p.quadratic_graph = Q.get_quadratic_graph(p)
  p.big_rect = m.Rectangle({ height = m.FRAME_HEIGHT, width = m.FRAME_WIDTH, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 0.5 })
  scene:add(p.cosine_graph, p.quadratic_graph, p.big_rect)
  p.cosine_label = m.Tex('\\cos', '(0)', '=1')
  p.cosine_label[1]:set_color(p.colors[1])
  p.cosine_label:scale(0.75)
  p.cosine_label:to_corner(m.UL)
  scene:add(p.cosine_label)
  scene:add(Q.get_cosine_derivative(p))
  scene:add(Q.get_cosine_second_derivative(p))
  p.polynomial = m.Tex('P(x)=', '1', '-\\frac{1}{2}', 'x^2')
  p.polynomial[2]:set_color(p.colors[1])
  p.polynomial[3]:set_color(p.colors[3])
  p.polynomial:to_corner(m.UR)
  p.polynomial.quadratic_part = m.VGroup(p.polynomial[2], p.polynomial[3], p.polynomial[4])
  scene:add(p.polynomial)
end

function C.take_third_derivative_of_cubic(scene, p)
  local polynomial = p.polynomial
  local plus_cubic_term = m.Tex('+\\,', 'c_3', 'x', '^3')
  plus_cubic_term:next_to(polynomial, m.RIGHT)
  plus_cubic_term:to_edge(m.RIGHT, m.LARGE_BUFF)
  plus_cubic_term[2]:set_color(p.colors[4])
  local plus_cubic_copy = plus_cubic_term:copy()
  scene:play(m.Indicate(polynomial))
  scene:play(polynomial:animate():next_to(plus_cubic_term, m.LEFT), m.GrowFromCenter(plus_cubic_term))
  scene:wait()
  local brace = m.Brace(polynomial.quadratic_part, m.DOWN)
  local third_derivative = m.Tex('\\frac{d^3 P}{dx^3}(x) = ', '0')
  third_derivative:shift(brace:get_bottom() + m.MED_SMALL_BUFF * m.DOWN - third_derivative[2]:get_top())
  scene:play(m.Write(third_derivative[1]))
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.ReplacementTransform(polynomial.quadratic_part:copy(), third_derivative[2]))
  scene:wait(2)
  scene:play(plus_cubic_copy:animate():next_to(third_derivative, m.RIGHT))
  local term = C.take_derivatives_of_monomial(scene, 'c_3', p.colors[4],
    { plus_cubic_copy[2], plus_cubic_copy[3], plus_cubic_copy[4] }, 3)
  p.plus_cubic_term = plus_cubic_term
  p.polynomial_third_derivative = m.VGroup(third_derivative, plus_cubic_copy[1], term)
  p.cubic_c3 = term.coef
  p.polynomial_third_derivative_brace = brace
end

function C.show_third_derivative_of_cosine(scene, p)
  local cosine_third_derivative = C.get_cosine_third_derivative(p)
  local dot = m.Dot(nil, { fill_opacity = 0.5 })
  dot:move_to(p.polynomial_third_derivative)
  scene:play(dot:animate():move_to(cosine_third_derivative):set_fill(nil, 0))
  scene:play(m.ReplacementTransform(p.cosine_second_derivative:copy(), cosine_third_derivative))
  scene:wait(2)
  dot:set_fill(nil, 0.5)
  scene:play(dot:animate():move_to(p.polynomial_third_derivative:get_right()):set_fill(nil, 0))
  scene:remove(dot)
  scene:wait()
end

function C.set_c3_to_zero(scene, p)
  local c3s = { p.cubic_c3, p.plus_cubic_term[2] }
  local anims = {}
  for i, c3 in ipairs(c3s) do
    local zero = m.Tex('0'):move_to(c3):set_color(p.colors[4])
    zero:shift(m.SMALL_BUFF * m.UP)
    if i == 1 then zero:shift(0.25 * m.SMALL_BUFF * (m.UP + m.LEFT)) end
    anims[i] = m.Transform(c3, zero, { run_time = 2,
      rate_func = m.squish_rate_func(m.smooth, 0.25 * (i - 1), 0.75 + 0.25 * (i - 1)) })
  end
  scene:play(anims[1], anims[2])
  scene:wait(2)
end

function C.show_cubic_curves(scene, p)
  local real_graph = p.quadratic_graph
  local graph = real_graph:copy()
  local saved = real_graph:copy()
  local alt = {
    G.graph(p, function(x) return x * (x - 1) * (x + 1) end, real_graph:get_color()),
    G.graph(p, function(x) return 1 - 0.5 * x * x + 0.2 * x ^ 3 end, real_graph:get_color()),
  }
  scene:play(m.FadeIn(graph))
  real_graph:set_stroke(nil, 0)
  for _, g in ipairs(alt) do
    scene:play(m.Transform(graph, g, { run_time = 2 }))
    scene:wait()
  end
  scene:play(m.Transform(graph, saved, { run_time = 2 }))
  -- The real graph stays under the dimming rectangle; the bright copy fades
  -- out with the cubic term (manim's own FadeOut(graph) play, merged so the
  -- timing stays).
  real_graph:set_stroke(nil, 4)
  p.cubic_ghost = graph
end

function C.add_quartic_term(scene, p)
  local plus_quartic_term = m.Tex('+\\,', 'c_4', 'x', '^4')
  plus_quartic_term:next_to(p.polynomial, m.RIGHT)
  plus_quartic_term[2]:set_color(p.colors[5])
  scene:play(m.FadeOut(p.plus_cubic_term), m.FadeOut(p.polynomial_third_derivative),
    m.FadeOut(p.polynomial_third_derivative_brace), p.cubic_ghost and m.FadeOut(p.cubic_ghost) or nil)
  scene:play(m.Write(plus_quartic_term))
  scene:wait()
  p.plus_quartic_term = plus_quartic_term
end

function C.show_fourth_derivative_of_cosine(scene, p)
  local cosine_fourth_derivative = C.get_cosine_fourth_derivative(p)
  scene:play(m.Indicate(p.cosine_third_derivative))
  scene:play(m.ReplacementTransform(p.cosine_third_derivative:copy(), cosine_fourth_derivative))
  scene:wait(3)
end

function C.take_fourth_derivative_of_quartic(scene, p)
  local q = p.plus_quartic_term:copy()
  local quartic_term = m.VGroup(q[2], q[3], q[4])
  local fourth_deriv_lhs = m.Tex('{d^4 P \\over dx^4}(x)', '=')
  fourth_deriv_lhs:next_to(p.polynomial, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local alt_rhs = m.Tex('=', '24 \\cdot', 'c_4')
  alt_rhs:next_to(fourth_deriv_lhs[2], m.DOWN, m.LARGE_BUFF, m.LEFT)
  alt_rhs[3]:set_color(p.colors[5])
  scene:play(m.Write(fourth_deriv_lhs))
  scene:play(quartic_term:animate():next_to(fourth_deriv_lhs, m.RIGHT))
  scene:wait()
  local rhs = C.take_derivatives_of_monomial(scene, 'c_4', p.colors[5], { q[2], q[3], q[4] }, 4)
  scene:wait()
  scene:play(m.Write(alt_rhs))
  scene:wait()
  p.fourth_deriv_lhs, p.fourth_deriv_rhs, p.fourth_deriv_alt_rhs = fourth_deriv_lhs, rhs, alt_rhs
end

function C.solve_for_c4(scene, p)
  local c4s = { p.fourth_deriv_alt_rhs[3], p.fourth_deriv_rhs.coef, p.plus_quartic_term[2] }
  local anims = {}
  for i, c4 in ipairs(c4s) do
    local fraction = m.Tex('\\frac{1}{24}'):set_color(p.colors[5])
    fraction:move_to(c4, m.LEFT)
    fraction:shift(m.SMALL_BUFF * m.UP)
    local a = 0.5 * (i - 1) / 3
    anims[i] = m.Transform(c4, fraction, { run_time = 3, rate_func = m.squish_rate_func(m.smooth, a, a + 2 / 3) })
  end
  -- manim moves x^4 as one piece; here x and ^4 are two parts.
  local x_to_4 = m.VGroup(p.plus_quartic_term[3], p.plus_quartic_term[4])
  anims[#anims + 1] = m.ApplyMethod(x_to_4, function(x) x:shift(m.MED_SMALL_BUFF * m.RIGHT) end, { run_time = 2 })
  scene:play(unpack(anims))
  scene:wait(3)
end

function C.show_quartic_approximation(scene, p)
  local real_graph = p.quadratic_graph
  local graph = real_graph:copy()
  local quartic_graph = G.graph(p, function(x) return 1 - x * x / 2 + x ^ 4 / 24 end, graph:get_color())
  for _, tex_mob in ipairs({ p.polynomial, p.plus_quartic_term, p.fourth_deriv_rhs, p.fourth_deriv_alt_rhs,
    p.fourth_deriv_lhs, p.cosine_label, p.cosine_derivative }) do
    tex_mob:add_background_rectangle()
  end
  scene:play(m.FadeIn(graph))
  real_graph:set_stroke(nil, 0)
  scene:play(m.Transform(graph, quartic_graph, { run_time = 3 }))
  -- Text stays over the graph.
  scene:add(p.polynomial, p.plus_quartic_term, p.fourth_deriv_lhs, p.fourth_deriv_rhs, p.fourth_deriv_alt_rhs,
    p.cosine_label, p.cosine_derivative, p.cosine_second_derivative, p.cosine_third_derivative,
    p.cosine_fourth_derivative)
  scene:wait(3)
  p.quartic_graph = graph
end

--- get_quartic_approximation(a): the degree 4 Taylor polynomial of cos at a.
function C.get_quartic_approximation(p, a)
  return G.graph(p, G.taylor_approximation(math.cos, 4, a, G.cos_derivs), m.GREEN)
end

return C
