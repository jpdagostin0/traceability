-- TranslationOfInformation (chapter10.py) as steps on a state table, with
-- get_polynomial for ExpPolynomial: derivative information at a point
-- (cos's cycle 1, 0, -1, 0) becomes the Taylor polynomial's coefficients,
-- then the same for any f at 0 and at a.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local Q = require 'parts.quadratic'
local C = require 'parts.cubic'

local T = {}

function T.new(extra) return C.new(extra) end

--- get_polynomial(arg, *coefficients): "P(x) = c0 + c1 arg^1/1! + ... + ...",
--- with `coefficients` and `factorials` groups.
function T.get_polynomial(p, arg, coefficients)
  local parts = { 'P(x) = ', tostring(coefficients[1]) }
  for n = 1, #coefficients - 1 do
    for _, s in ipairs({ '+', tostring(coefficients[n + 1]), '{' .. arg, '^' .. n, '\\over', n .. '!}' }) do
      parts[#parts + 1] = s
    end
  end
  parts[#parts + 1] = '+ \\cdots'
  local result = m.Tex(unpack(parts))
  result:scale(0.8)
  result.coefficients, result.factorials = m.VGroup(result[2]), m.VGroup()
  for n = 1, #coefficients - 1 do
    result.coefficients:add(result[2 + 6 * (n - 1) + 2])
    result.factorials:add(result[2 + 6 * n])
  end
  for i, coef in ipairs(result.coefficients.submobjects) do coef:set_color(p.colors[i] or m.WHITE) end
  -- The parts, kept before any backing shifts the indices.
  result.parts = {}
  for i = 1, #parts do result.parts[i] = result[i] end
  --- The parts of term n (the '+' through the factorial).
  function result.term(n)
    local g = m.VGroup()
    for i = 3 + 6 * (n - 1), 2 + 6 * n do g:add(result.parts[i]) end
    return g
  end
  result.last = result[#parts]
  return result
end

function T.add_background(scene, p)
  Q.setup_axes(scene, p)
  p.cosine_graph = G.graph(p, math.cos, p.colors[1])
  scene:add(p.cosine_graph)
end

function T.mention_information_exchange(scene, p)
  local deriv_info = m.TexText('Derivative \\\\ information \\\\ at a point')
  deriv_info:next_to(m.ORIGIN, m.LEFT, m.LARGE_BUFF)
  deriv_info:to_edge(m.UP)
  local output_info = m.TexText('Output \\\\ information \\\\ near that point')
  output_info:next_to(m.ORIGIN, m.RIGHT, m.LARGE_BUFF)
  output_info:to_edge(m.UP)
  local arrow = m.Arrow(deriv_info:get_right(), output_info:get_left())
  local center_v_line = p.axes:get_vertical_line_to_graph(0, p.cosine_graph,
    { line_class = 'DashedLine', color = m.YELLOW })
  local outer_v_lines = m.VGroup(center_v_line:copy():shift(m.LEFT), center_v_line:copy():shift(m.RIGHT))
  outer_v_lines:set_color(m.GREEN)
  local dot = m.Dot(nil, { color = m.YELLOW })
  dot:move_to(center_v_line:get_end())
  local dot_target = dot:copy()
  dot:move_to(deriv_info)
  dot:set_fill(nil, 0)
  local quadratic_graph = Q.get_quadratic_graph(p)
  scene:play(m.Write(deriv_info, { run_time = 2 }))
  scene:play(m.Transform(dot, dot_target))
  scene:play(m.Create(center_v_line))
  scene:wait()
  scene:play(m.Create(arrow))
  scene:play(m.Write(output_info, { run_time = 2 }))
  scene:play(m.ReplacementTransform(m.VGroup(center_v_line:copy(), center_v_line:copy()), outer_v_lines))
  scene:play(m.ReplacementTransform(p.cosine_graph:copy(), quadratic_graph))
  scene:add(dot)
  local start_x = 0
  for _, x in ipairs({ -1, 1, 0 }) do
    local x0 = start_x
    scene:play(m.UpdateFromAlphaFunc(dot, function(d, a)
      d:move_to(G.point(p, x0 + (x - x0) * a, p.cosine_graph))
    end, { run_time = 2 }))
    start_x = x
  end
  scene:wait()
  scene:play(m.FadeOut(deriv_info), m.FadeOut(arrow), m.FadeOut(output_info), m.FadeOut(outer_v_lines))
  p.quadratic_graph, p.v_line, p.dot = quadratic_graph, center_v_line, dot
end

function T.show_derivative_pattern(scene, p)
  local texs = { '\\cos', '-\\sin', '-\\cos', '\\sin', '\\cos' }
  local derivs_at_x, derivs_at_zero = m.VGroup(), m.VGroup()
  for i, tex in ipairs(texs) do
    derivs_at_x:add(m.Tex(tex, '(', 'x', ')'):set_color(p.colors[i]))
    derivs_at_zero:add(m.Tex(tex, '(', '0', ')'):set_color(p.colors[i]))
  end
  local arrows, group = m.VGroup(), m.VGroup()
  for i = 1, 5 do
    local arrow = m.Arrow(m.UP, m.ORIGIN, { color = m.WHITE, buff = 0, tip_length = m.MED_SMALL_BUFF })
    arrows:add(arrow)
    group:add(derivs_at_x[i], arrow)
  end
  local vdots = m.Tex('\\vdots')
  group:add(vdots)
  group:arrange(m.DOWN, m.SMALL_BUFF)
  group:set_height(m.FRAME_HEIGHT - m.MED_LARGE_BUFF)
  group:to_edge(m.LEFT)
  for i = 1, 5 do derivs_at_zero[i]:replace(derivs_at_x[i]) end
  local rhs_group, derivative_values = m.VGroup(), m.VGroup()
  for i, d in ipairs({ 1, 0, -1, 0, 1 }) do
    local rhs = m.Tex('=', tostring(d)):scale(0.7):next_to(derivs_at_zero[i], m.RIGHT)
    rhs[2]:set_color(p.colors[i])
    rhs_group:add(rhs)
    derivative_values:add(rhs[2])
  end
  scene:play(m.FadeIn(derivs_at_x[1]))
  scene:wait()
  for i = 1, 5 do
    local target = group[2 * i + 1]
    scene:play(m.ReplacementTransform(group[2 * i - 1]:copy(), target), m.Create(arrows[i]))
    scene:wait()
  end
  scene:wait()
  scene:play(m.ReplacementTransform(derivs_at_x, derivs_at_zero))
  scene:wait()
  local writes = {}
  for i = 1, 5 do writes[i] = m.Write(rhs_group[i]) end
  scene:play(unpack(writes))
  scene:wait()
  for i = 1, 5 do scene:play(m.Indicate(rhs_group[i][2], { color = m.WHITE })) end
  scene:wait()
  local flies, landed = {}, {}
  for i = 1, 5 do
    local a = 0.6 * (i - 1) / 4
    landed[i] = p.dot:copy()
    flies[i] = m.ReplacementTransform(derivs_at_zero[i][3]:copy(), landed[i],
      { run_time = 3, rate_func = m.squish_rate_func(m.smooth, a, a + 0.4) })
  end
  scene:play(unpack(flies))
  -- The copies land on the dot; only the dot itself stays (it moves later).
  scene:remove(unpack(landed))
  scene:add(p.dot)
  scene:wait()
  p.cosine_derivative_group = m.VGroup(derivs_at_zero, arrows, vdots, rhs_group)
  p.derivative_values = derivative_values
end

function T.show_polynomial(scene, p)
  local derivative_values = p.derivative_values:copy()
  local polynomial = T.get_polynomial(p, 'x', { 1, 0, -1, 0, 1 })
  polynomial:to_corner(m.UR)
  local monomial = m.Tex('\\frac{1}{4!}', 'x', '^4')
  monomial:next_to(polynomial, m.DOWN, m.LARGE_BUFF)
  local anims = {}
  for i = 1, 5 do
    anims[i] = m.Transform(derivative_values[i], polynomial.coefficients[i]:copy(), { run_time = 2, path_arc = math.pi / 2 })
  end
  scene:play(unpack(anims))
  scene:play(m.Write(polynomial, { run_time = 5 }))
  scene:remove(derivative_values)
  scene:wait(2)
  local to_fade = C.take_derivatives_of_monomial(scene, '\\frac{1}{4!}', m.WHITE, { monomial[1], monomial[2], monomial[3] }, 4)
  scene:play(m.FadeOut(to_fade))
  scene:wait()
  p.polynomial = polynomial
end

function T.name_taylor_polynomial(scene, p)
  local brace = m.Brace(m.VGroup(p.polynomial.coefficients, p.polynomial.factorials), m.DOWN)
  local name = brace:get_text("``Taylor polynomial''")
  name:shift(m.MED_SMALL_BUFF * m.RIGHT)
  local quartic_graph = G.graph(p, function(x) return 1 - x * x / 2 + x ^ 4 / 24 end, p.colors[5],
    { x_min = -3.2, x_max = 3.2 })
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(name))
  scene:wait()
  scene:play(m.Transform(p.quadratic_graph, quartic_graph, { run_time = 2 }))
  scene:add(p.dot)
  scene:wait(2)
  p.taylor_name_group = m.VGroup(brace, name)
end

function T.draw_new_function_graph(scene, p)
  local function func(x) return (math.sin(x * x + x) + 0.5) * math.exp(-x * x) end
  local graph = G.graph(p, func, p.colors[1])
  scene:play(m.FadeOut(p.cosine_derivative_group), m.FadeOut(p.cosine_graph), m.FadeOut(p.quadratic_graph),
    m.FadeOut(p.v_line), m.FadeOut(p.dot))
  scene:play(m.Create(graph))
  p.graph = graph
end

T.DERIV_TEX = { 'f', '\\frac{df}{dx}', '\\frac{d^2 f}{dx^2}', '\\frac{d^3 f}{dx^3}', '\\frac{d^4 f}{dx^4}' }

function T.write_general_function_derivative(scene, p)
  local lists = {}
  for k, arg in ipairs({ 'x', '0', 'a' }) do
    local g = m.VGroup()
    for i, tex in ipairs(T.DERIV_TEX) do
      g:add(m.Tex(tex, '(', arg, ')'):set_color(p.colors[i]))
    end
    lists[k] = g
  end
  local derivs_at_x, derivs_at_zero, derivs_at_a = lists[1], lists[2], lists[3]
  derivs_at_x:arrange(m.DOWN, m.MED_LARGE_BUFF)
  derivs_at_x:set_height(m.FRAME_HEIGHT - m.MED_LARGE_BUFF)
  derivs_at_x:to_edge(m.LEFT)
  for i = 1, 5 do
    derivs_at_zero[i]:replace(derivs_at_x[i])
    derivs_at_a[i]:replace(derivs_at_x[i])
    for _, l in ipairs(lists) do l[i]:add_background_rectangle() end
  end
  p.dot:move_to(G.point(p, 0, p.graph))
  p.v_line:put_start_and_end_on(p.axes:c2p(0, 0), p.dot:get_center())
  scene:play(m.FadeIn(derivs_at_x[1]))
  scene:wait()
  for i = 1, 4 do
    scene:play(m.ReplacementTransform(derivs_at_x[i]:copy(), derivs_at_x[i + 1]))
    scene:wait()
  end
  scene:wait()
  scene:play(m.ReplacementTransform(derivs_at_x, derivs_at_zero))
  local zeros = m.VGroup()
  for i = 1, 5 do zeros:add(derivs_at_zero[i][4]:copy()) end
  scene:play(m.ReplacementTransform(zeros, p.dot, { run_time = 2, lag_ratio = 0.5 }))
  scene:play(m.Create(p.v_line))
  scene:wait()
  p.derivs_at_zero, p.derivs_at_a = derivs_at_zero, derivs_at_a
end

local function deriv_coefs(arg, n)
  local out = {}
  for i = 1, n do out[i] = T.DERIV_TEX[i] .. '(' .. arg .. ')' end
  return out
end

function T.replace_coefficients_in_generality(scene, p)
  local new_polynomial = T.get_polynomial(p, 'x', deriv_coefs('0', 4))
  new_polynomial:to_corner(m.UR)
  local fourth = p.polynomial.term(4)
  local rest = m.VGroup()
  for i = 1, 20 do rest:add(p.polynomial.parts[i]) end
  rest:add(p.polynomial.last)
  scene:play(m.ReplacementTransform(rest, new_polynomial, { run_time = 2, lag_ratio = 0.5 }),
    m.FadeOut(fourth), m.FadeOut(p.taylor_name_group))
  p.polynomial = new_polynomial
  scene:wait(3)
end

function T.walk_through_terms(scene, p)
  local func = p.graph.underlying_function
  local approx_graphs = {}
  for n = 0, 6 do
    approx_graphs[n + 1] = G.graph(p, G.taylor_approximation(func, n), p.colors[n + 1] or m.WHITE)
  end
  local left_mob = p.polynomial.coefficients[1]
  local right_mobs = {}
  for _, f in ipairs(p.polynomial.factorials.submobjects) do right_mobs[#right_mobs + 1] = f end
  right_mobs[#right_mobs + 1] = p.polynomial.last
  local braces = {}
  for n = 0, 6 do
    local g = m.VGroup(left_mob)
    for i = 1, math.min(n, #right_mobs) do g:add(right_mobs[i]) end
    braces[n + 1] = m.Brace(g, m.DOWN)
  end
  local brace = braces[1]
  brace:stretch_to_fit_width(m.MED_LARGE_BUFF)
  local approx_graph = approx_graphs[1]
  p.polynomial:add_background_rectangle()
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Create(approx_graph))
  scene:wait()
  for n = 2, 7 do
    scene:play(m.Transform(brace, braces[n]))
    scene:play(m.Transform(approx_graph, approx_graphs[n], { run_time = 2 }))
    scene:add(p.polynomial, p.dot)
    scene:wait()
  end
  scene:play(m.FadeOut(brace))
  p.approx_graph, p.approx_order = approx_graph, 6
end

function T.show_polynomial_around_a(scene, p)
  local new_polynomial = T.get_polynomial(p, '(x-a)', deriv_coefs('a', 3))
  new_polynomial:to_corner(m.UR)
  new_polynomial:add_background_rectangle()
  local third = p.polynomial.term(3)
  local group = m.VGroup(p.approx_graph, p.dot, p.v_line)
  local func = p.graph.underlying_function
  local current = 0
  local function move(target_x, run_time)
    local x0 = current
    scene:play(m.UpdateFromAlphaFunc(group, function(g, alpha)
      local x = x0 + (target_x - x0) * alpha
      local point = G.point(p, x, p.graph)
      g[2]:move_to(point)
      g[3]:put_start_and_end_on(p.axes:c2p(x, 0), point)
      g[1]:become(G.graph(p, G.taylor_approximation(func, p.approx_order, x), g[1]:get_color()))
    end, { run_time = run_time }))
    scene:add(p.polynomial)
    current = target_x
  end
  move(1, 2)
  scene:wait()
  scene:play(m.Transform(p.derivs_at_zero, p.derivs_at_a))
  local rest = m.VGroup()
  for i = 1, 14 do rest:add(p.polynomial.parts[i]) end
  rest:add(p.polynomial.last)
  scene:play(m.ReplacementTransform(rest, new_polynomial), m.FadeOut(third),
    m.FadeOut(p.polynomial.background_rectangle))
  p.polynomial = new_polynomial
  scene:wait()
  for _, x in ipairs({ -1, math.pi / 6 }) do
    move(x, 4)
    scene:wait()
  end
end

return T
