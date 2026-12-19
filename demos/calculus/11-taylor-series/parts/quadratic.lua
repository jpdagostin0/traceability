-- ConstructQuadraticApproximation (chapter10.py) as steps on a state
-- table, with the helpers its subclasses (CubicAndQuarticApproximations,
-- ApproximateNearNewPoint, TranslationOfInformation, ...) reuse: the
-- quadratic c0 + c1 x + c2 x^2 whose constants are fixed one at a time by
-- matching cos(x)'s value, slope and second derivative at 0.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local Q = {}
local PI = math.pi

function Q.new(name, extra)
  return G.new(name or 'ConstructQuadraticApproximation', extra)
end

function Q.setup_axes(scene, p) return G.setup_axes(scene, p, true) end

-- Helpers (the class's methods after `######`).

function Q.get_quadratic_graph(p, c0, c1, c2)
  c0, c1, c2 = c0 or 1, c1 or 0, c2 or -0.5
  local g = G.graph(p, function(x) return c0 + c1 * x + c2 * x * x end, p.colors[3])
  g.consts = { c0, c1, c2 }
  return g
end

--- change_quadratic_graph(graph, c0, c1, c2): any constant left nil keeps
--- the graph's current one, as the keyword arguments of the original do.
function Q.change_quadratic_graph(scene, p, graph, c0, c1, c2, opts)
  opts = opts or {}
  local cur = graph.consts or { 1, 0, -0.5 }
  local new_graph = Q.get_quadratic_graph(p, c0 or cur[1], c1 or cur[2], c2 or cur[3])
  scene:play(m.Transform(graph, new_graph, { run_time = opts.run_time or 2, rate_func = opts.rate_func or m.smooth }))
  graph.underlying_function = new_graph.underlying_function
  graph.consts = new_graph.consts
end

function Q.get_quadratic_tex(p, c0, c1, c2, arg)
  arg = arg or 'x'
  local tex_mob = m.Tex('P(', arg, ')', '=', c0, '+', c1, arg, '+', c2, arg, '^2')
  for i, idx in ipairs({ 5, 7, 10 }) do tex_mob[idx]:set_color(p.colors[i]) end
  tex_mob:to_corner(m.UR)
  return tex_mob
end

function Q.get_quadratic_derivative(p, c1, c2, arg)
  arg = arg or 'x'
  local result = m.Tex('{dP \\over dx}', '(', arg, ')', '=', c1, '+', '2', c2, arg)
  result[1]:scale(0.7, { about_point = result[1]:get_right() })
  result[6]:set_color(p.colors[2])
  result[9]:set_color(p.colors[3])
  if p.quadratic_tex then
    result:next_to(p.quadratic_tex, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  end
  return result
end

function Q.get_arrow_x_equals_0_group()
  local arrow = m.Arrow(m.LEFT, m.RIGHT)
  local x_equals_0 = m.Tex('x = 0')
  x_equals_0:scale(0.75)
  x_equals_0:next_to(arrow:get_center(), m.UP, 2 * m.SMALL_BUFF)
  x_equals_0:shift(m.SMALL_BUFF * m.LEFT)
  return m.VGroup(arrow, x_equals_0)
end

function Q.get_tangent_line(p, x, graph, color)
  return p.axes:get_tangent_line(x, graph, { color = color or m.YELLOW })
end

--- get_tangent_line_change_anim: the tangent line slides along `graph` to
--- `new_x`.
function Q.get_tangent_line_change_anim(p, tangent_line, new_x, graph, opts)
  opts = opts or {}
  local start_x = p.x_axis:point_to_number(tangent_line:get_center())
  local color = tangent_line:get_color()
  return m.UpdateFromAlphaFunc(tangent_line, function(line, alpha)
    line:become(Q.get_tangent_line(p, start_x + (new_x - start_x) * alpha, graph, color))
  end, opts)
end

function Q.get_cosine_derivative(p)
  if not p.cosine_label then
    p.cosine_label = m.Tex('\\cos(x)')
    p.cosine_label:to_corner(m.UL)
  end
  local derivative = m.Tex('{d(', '\\cos', ')', '\\over', 'dx}', '(0)')
  derivative[2]:set_color(p.colors[1])
  derivative:scale(0.7)
  derivative:next_to(p.cosine_label, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local rhs = m.Tex('=', '-\\sin(0)', '=', '0')
  rhs[2]:set_color(p.colors[2])
  rhs:scale(0.75)
  rhs:next_to(derivative, m.RIGHT)
  p.cosine_derivative = m.VGroup(derivative, rhs)
  return p.cosine_derivative
end

function Q.get_cosine_second_derivative(p)
  if not p.cosine_derivative then Q.get_cosine_derivative(p) end
  local second_deriv = m.Tex('{d^2(', '\\cos', ')', '\\over', 'dx^2}', '(', '0', ')')
  second_deriv[2]:set_color(p.colors[1])
  second_deriv:scale(0.75)
  second_deriv:add_background_rectangle()
  second_deriv:next_to(p.cosine_derivative, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local rhs = m.Tex('=', '-\\cos(0)', '=', '-1')
  rhs[2]:set_color(p.colors[3])
  rhs:scale(0.8)
  rhs:next_to(second_deriv, m.RIGHT)
  rhs:add_background_rectangle()
  p.cosine_second_derivative = m.VGroup(second_deriv, rhs)
  return p.cosine_second_derivative
end

-- construct's steps.

function Q.add_cosine_graph(scene, p)
  local cosine_label = m.Tex('\\cos(x)')
  cosine_label:to_corner(m.UL)
  local cosine_graph = G.graph(p, math.cos)
  local dot = m.Dot(nil, { color = m.WHITE })
  dot:move_to(cosine_label)
  cosine_label:set_color(p.colors[1])
  cosine_graph:set_color(p.colors[1])
  scene:play(m.Write(cosine_label, { run_time = 1 }))
  scene:play(dot:animate():move_to(G.point(p, p.x_min, cosine_graph)))
  local x0, x1 = p.x_min, p.x_max
  scene:play(m.Create(cosine_graph), m.UpdateFromAlphaFunc(dot, function(d, alpha)
    d:move_to(G.point(p, x0 + (x1 - x0) * alpha, cosine_graph))
  end, { rate_func = m.smooth }), { run_time = 4 })
  scene:play(m.FadeOut(dot))
  p.cosine_label, p.cosine_graph = cosine_label, cosine_graph
end

function Q.add_quadratic_graph(scene, p)
  local quadratic_graph = Q.get_quadratic_graph(p)
  scene:play(m.ReplacementTransform(p.cosine_graph:copy(), quadratic_graph, { run_time = 3 }))
  p.quadratic_graph = quadratic_graph
end

function Q.introduce_quadratic_constants(scene, p)
  local quadratic_tex = Q.get_quadratic_tex(p, 'c_0', 'c_1', 'c_2')
  local const_terms = { quadratic_tex[5], quadratic_tex[7], quadratic_tex[10] }
  local free_to_change = m.TexText('Free to change')
  free_to_change:next_to(m.VGroup(unpack(const_terms)), m.DOWN, m.LARGE_BUFF)
  local arrows = m.VGroup()
  for _, const in ipairs(const_terms) do
    arrows:add(m.Arrow(free_to_change:get_top(), const:get_bottom(),
      { tip_length = 0.75 * 0.35, color = const:get_color() }))
  end
  scene:play(m.FadeIn(quadratic_tex, { run_time = 3, lag_ratio = 0.5 }))
  scene:play(m.FadeIn(free_to_change), m.Create(arrows[1]), m.Create(arrows[2]), m.Create(arrows[3]))
  local anims = {}
  for i, const in ipairs(const_terms) do
    local a = 0.125 * (i - 1)
    anims[#anims + 1] = m.ApplyMethod(const, function(c) c:scale(0.8) end, { run_time = 2,
      rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.75) })
  end
  scene:play(unpack(anims))
  for _, consts in ipairs({ { 0, -1, -0.25 }, { 1, -1, -0.25 }, { 1, 0, -0.25 }, {} }) do
    Q.change_quadratic_graph(scene, p, p.quadratic_graph, consts[1] or 1, consts[2] or 0, consts[3] or -0.5)
    scene:wait()
  end
  p.quadratic_tex = quadratic_tex
  p.free_arrows = arrows
  p.free_to_change_group = m.VGroup(free_to_change, arrows[1], arrows[2], arrows[3])
end

--- The "Free to change" words with the arrows to constants not yet fixed.
local function free_group(p, from)
  local g = m.VGroup(p.free_to_change_group[1])
  for i = from, 3 do g:add(p.free_arrows[i]) end
  p.free_to_change_group = g
  return g
end

function Q.show_value_at_zero(scene, p)
  local ax0_group = Q.get_arrow_x_equals_0_group()
  local arrow, x_equals_0 = ax0_group[1], ax0_group[2]
  ax0_group:next_to(p.cosine_label, m.RIGHT)
  local one = m.Tex('1')
  one:next_to(arrow, m.RIGHT)
  local one_target = one:copy()
  one:move_to(p.cosine_label)
  one:set_fill(nil, 0)
  local v_line = p.axes:get_vertical_line_to_graph(0, p.cosine_graph, { line_class = 'DashedLine', color = m.YELLOW })
  scene:play(m.Create(v_line))
  scene:play(m.Create(arrow), m.Write(x_equals_0, { run_time = 2 }))
  scene:play(m.Transform(one, one_target))
  scene:wait()
  p.v_line = v_line
  p.equals_one_group = m.VGroup(arrow, x_equals_0, one)
end

function Q.set_c0_to_one(scene, p)
  local poly_at_zero = Q.get_quadratic_tex(p, 'c_0', 'c_1', 'c_2', '0')
  poly_at_zero:next_to(p.quadratic_tex, m.DOWN)
  local equals_c0 = m.Tex('=', 'c_0', '+0')
  equals_c0[2]:set_color(p.colors[1])
  equals_c0:next_to(poly_at_zero[4], m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local targets = {
    m.Tex('=', '1', '+0'), Q.get_quadratic_tex(p, '1', 'c_1', 'c_2', '0'), Q.get_quadratic_tex(p, '1', 'c_1', 'c_2'),
  }
  targets[1][2]:set_color(p.colors[1])
  local starts = { equals_c0, poly_at_zero, p.quadratic_tex }
  for i, t in ipairs(targets) do t:move_to(starts[i]) end
  scene:play(m.FadeOut(p.free_to_change_group))
  scene:play(m.ReplacementTransform(p.quadratic_tex:copy(), poly_at_zero))
  scene:wait(2)
  scene:play(m.FadeIn(equals_c0))
  scene:wait(2)
  scene:play(m.Transform(m.VGroup(unpack(starts)), m.VGroup(unpack(targets)), { run_time = 2, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(poly_at_zero), m.FadeOut(equals_c0))
  scene:play(m.FadeIn(free_group(p, 2)))
end

function Q.let_c1_and_c2_vary(scene, p)
  for _, c in ipairs({ { 1, 1, -0.25 }, { 1, -1, -0.25 }, { 1, -1, 0.25 }, { 1, 1, -0.1 } }) do
    Q.change_quadratic_graph(scene, p, p.quadratic_graph, c[1], c[2], c[3])
    scene:wait()
  end
end

function Q.show_tangent_slope(scene, p)
  local tangent_line = Q.get_tangent_line(p, 0, p.cosine_graph)
  scene:play(m.Create(tangent_line))
  Q.change_quadratic_graph(scene, p, p.quadratic_graph, 1, 0, -0.1)
  scene:wait()
  Q.change_quadratic_graph(scene, p, p.quadratic_graph, 1, 1, -0.1)
  scene:wait(2)
  Q.change_quadratic_graph(scene, p, p.quadratic_graph, 1, 0, -0.1)
  scene:wait(2)
  p.tangent_line = tangent_line
end

function Q.compute_cosine_derivative(scene, p)
  local group = Q.get_cosine_derivative(p)
  local derivative, rhs = group[1], group[2]
  scene:play(m.FadeIn(m.VGroup(derivative, rhs[1], rhs[2]), { run_time = 2, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.Write(m.VGroup(rhs[3], rhs[4])), { run_time = 2 })
  scene:wait()
  scene:play(m.Rotate(p.tangent_line, PI / 12, { run_time = 3, rate_func = m.wiggle }))
  scene:wait()
end

function Q.compute_polynomial_derivative(scene, p)
  local derivative = Q.get_quadratic_derivative(p, 'c_1', 'c_2')
  local derivative_at_zero = Q.get_quadratic_derivative(p, 'c_1', 'c_2', '0')
  local equals_c1 = m.Tex('=', 'c_1', '+0')
  equals_c1:next_to(derivative_at_zero[5], m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  equals_c1[2]:set_color(p.colors[2])
  local zero = m.Tex('=', '0', '+0')
  zero[2]:set_color(p.colors[2])
  local starts = { equals_c1, derivative, p.quadratic_tex }
  local targets = { zero, Q.get_quadratic_derivative(p, '0', 'c_2', '0'), Q.get_quadratic_tex(p, '1', '0', 'c_2') }
  for i, t in ipairs(targets) do t:move_to(starts[i]) end
  scene:play(m.FadeOut(p.free_to_change_group))
  scene:play(m.FadeIn(derivative, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.Transform(derivative, derivative_at_zero, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.Write(equals_c1))
  scene:wait(2)
  scene:play(m.Transform(m.VGroup(unpack(starts)), m.VGroup(unpack(targets)), { run_time = 3, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(equals_c1), m.FadeOut(derivative))
  scene:play(m.FadeIn(free_group(p, 3)))
end

function Q.let_c2_vary(scene, p)
  for _, c2 in ipairs({ -1, -0.05, 1, -0.2 }) do
    Q.change_quadratic_graph(scene, p, p.quadratic_graph, 1, 0, c2)
    scene:wait()
  end
end

function Q.point_out_negative_concavity(scene, p)
  local partial = G.graph(p, math.cos, m.PINK, { x_min = -1, x_max = 1 })
  scene:play(m.Create(partial, { run_time = 2 }))
  scene:wait()
  for _, pair in ipairs({ { -1, 2 }, { 1, 4 } }) do
    scene:play(Q.get_tangent_line_change_anim(p, p.tangent_line, pair[1], p.cosine_graph, { run_time = pair[2] }))
    scene:wait()
  end
  scene:play(m.FadeOut(partial), m.FadeOut(p.tangent_line))
end

function Q.compute_cosine_second_derivative(scene, p)
  local group = Q.get_cosine_second_derivative(p)
  local second_deriv, rhs = group[1], group[2]
  -- rhs[1] is its backing.
  scene:play(m.FadeIn(m.VGroup(second_deriv, rhs[1], rhs[2]), { run_time = 2, lag_ratio = 0.5 }))
  scene:wait(3)
  scene:play(m.Write(m.VGroup(rhs[3], rhs[4], rhs[5]), { run_time = 2 }))
  scene:wait()
end

function Q.show_matching_curvature(scene, p)
  for _, c in ipairs({ { 1, 1, -0.2 }, { 1, 0, -0.2 }, { 1, 0, -0.5 } }) do
    Q.change_quadratic_graph(scene, p, p.quadratic_graph, c[1], c[2], c[3])
    scene:wait()
  end
end

function Q.show_matching_tangent_lines(scene, p)
  local graphs = { p.quadratic_graph, p.cosine_graph }
  local lines = { Q.get_tangent_line(p, 0, graphs[1], m.WHITE), Q.get_tangent_line(p, 0, graphs[2], m.YELLOW) }
  scene:play(m.Create(lines[1]), m.Create(lines[2]))
  scene:play(
    Q.get_tangent_line_change_anim(p, lines[1], PI / 2, graphs[1], { run_time = 6, rate_func = m.there_and_back }),
    Q.get_tangent_line_change_anim(p, lines[2], PI / 2, graphs[2], { run_time = 6, rate_func = m.there_and_back }))
  scene:play(m.FadeOut(lines[1]), m.FadeOut(lines[2]))
end

Q.HALF = '\\left(-\\tfrac{1}{2}\\right)'

function Q.compute_polynomial_second_derivative(scene, p)
  local c2s = { 'c_2', Q.HALF }
  local derivs, second_derivs = {}, {}
  for i, c2 in ipairs(c2s) do
    derivs[i] = Q.get_quadratic_derivative(p, '0', c2)
    second_derivs[i] = m.Tex('{d^2 P \\over dx^2}', '(x)', '=', '2', c2)
    second_derivs[i][1]:scale(0.7, { about_point = second_derivs[i][1]:get_right() })
    second_derivs[i][5]:set_color(p.colors[3])
    second_derivs[i]:next_to(derivs[i], m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  end
  local target_poly = Q.get_quadratic_tex(p, '1', '0', Q.HALF)
  scene:play(m.FadeOut(p.free_to_change_group))
  scene:play(m.FadeIn(derivs[1]))
  scene:wait(2)
  scene:play(m.Write(second_derivs[1]))
  scene:wait(2)
  scene:play(m.Transform(m.VGroup(second_derivs[1], derivs[1], p.quadratic_tex),
    m.VGroup(second_derivs[2], derivs[2], target_poly), { run_time = 3, lag_ratio = 0.5 }))
  scene:wait(3)
  p.poly_derivs = m.VGroup(second_derivs[1], derivs[1])
end

function Q.box_final_answer(scene, p)
  local box = m.Rectangle({ width = p.quadratic_tex:get_width() + m.MED_LARGE_BUFF,
    height = p.quadratic_tex:get_height() + m.MED_LARGE_BUFF, stroke_color = m.PINK, color = m.PINK })
  box:move_to(p.quadratic_tex)
  scene:play(m.Create(box, { run_time = 2 }))
  scene:wait(2)
  p.box = box
end

return Q
