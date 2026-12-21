-- The GraphScene chain of chapter10.py as a state table: ExampleApproximation
-- and its subclasses (WithSine, WithExp, WithCos), whose CONFIGs the later
-- scenes (ConstructQuadraticApproximation, CubicAndQuarticApproximations,
-- TranslationOfInformation, ...) inherit, plus the file's `derivative` and
-- `taylor_approximation` helpers.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local G = {}
local PI = math.pi

local function fact(n)
  local r = 1
  for k = 2, n do r = r * k end
  return r
end
G.factorial = fact

--- The n-th derivative of `func` at `x` by repeated forward differences
--- of step `dx`, as chapter10.py computes it (a larger default step keeps
--- the high orders out of rounding noise).
function G.derivative(func, x, n, dx)
  n, dx = n or 1, dx or 0.02
  local samples = {}
  for k = 0, n do samples[#samples + 1] = func(x + (k - n / 2) * dx) end
  while #samples > 1 do
    local next_ = {}
    for i = 1, #samples - 1 do next_[i] = (samples[i + 1] - samples[i]) / dx end
    samples = next_
  end
  return samples[1]
end

--- The polynomial from `coefficients[n + 1]` (the n-th derivative at
--- `center`), divided by n!.
function G.polynomial(coefficients, center)
  center = center or 0
  local c = {}
  for i, d in ipairs(coefficients) do c[i] = d / fact(i - 1) end
  return function(x)
    local sum, power = 0, 1
    for i = 1, #c do
      sum = sum + c[i] * power
      power = power * (x - center)
    end
    return sum
  end
end

--- taylor_approximation(func, highest_term, center_point); `derivs(n, a)`
--- gives exact derivatives where they are known.
function G.taylor_approximation(func, highest_term, center, derivs)
  center = center or 0
  local d = {}
  for n = 0, highest_term do
    d[n + 1] = derivs and derivs(n, center) or G.derivative(func, center, n)
  end
  return G.polynomial(d, center)
end

--- Exact derivatives of cos, exp and log.
function G.cos_derivs(n, a)
  local k = n % 4
  if k == 0 then return math.cos(a) elseif k == 1 then return -math.sin(a)
  elseif k == 2 then return -math.cos(a) else return math.sin(a) end
end
function G.exp_derivs(_, a) return math.exp(a) end
function G.log_derivs(n, a)
  if n == 0 then return math.log(a) end
  return (n % 2 == 1 and 1 or -1) * fact(n - 1) / a ^ n
end

-- CONFIGs, each subclass over its parent.
G.CONFIG = {}
G.CONFIG.ExampleApproximation = {
  func = function(x) return math.exp(-x * x) end, function_tex = 'e^{-x^2}', function_color = m.BLUE,
  order_sequence = { 0, 2, 4 }, center_point = 0, approximation_terms = { '1 ', '-x^2', '+\\frac{1}{2}x^4' },
  approximation_color = m.GREEN, x_min = -3, x_max = 3, y_min = -1, y_max = 2, graph_origin = m.DOWN + 2 * m.LEFT,
}
local function over(parent, child)
  local c = {}
  for k, v in pairs(G.CONFIG[parent]) do c[k] = v end
  for k, v in pairs(child) do c[k] = v end
  return c
end
G.over = over
G.CONFIG.ExampleApproximationWithSine = over('ExampleApproximation', {
  func = math.sin, function_tex = '\\sin(x)', order_sequence = { 1, 3, 5 },
  approximation_terms = { 'x', '-\\frac{1}{6}x^3', '+\\frac{1}{120}x^5' },
  x_min = -2 * PI, x_max = 2 * PI, x_tick_frequency = PI / 2, y_min = -2, y_max = 2,
  derivs = function(n, a) return G.cos_derivs(n + 3, a) end,
})
G.CONFIG.ExampleApproximationWithExp = over('ExampleApproximation', {
  func = math.exp, function_tex = 'e^x', order_sequence = { 1, 2, 3, 4 },
  approximation_terms = { '1 + x', '+\\frac{1}{2}x^2', '+\\frac{1}{6}x^3', '+\\frac{1}{24}x^4' },
  x_min = -3, x_max = 4, y_min = -1, y_max = 10, graph_origin = 2 * m.DOWN + 3 * m.LEFT, derivs = G.exp_derivs,
})
G.CONFIG.ExampleApproximationWithCos = over('ExampleApproximationWithSine', {
  func = math.cos, function_tex = '\\cos(\\theta)', order_sequence = { 0, 2 },
  approximation_terms = { '1', '-\\frac{1}{2} \\theta ^2' }, x_axis_label = '$\\theta$', y_axis_label = '',
  x_axis_width = 13, graph_origin = m.DOWN, derivs = G.cos_derivs,
})
G.CONFIG.ConstructQuadraticApproximation = over('ExampleApproximationWithCos', {
  x_axis_label = '$x$', colors = { m.BLUE, m.YELLOW, m.GREEN },
})
G.CONFIG.CubicAndQuarticApproximations = over('ConstructQuadraticApproximation', {
  colors = { m.BLUE, m.YELLOW, m.GREEN, m.RED, m.MAROON_B },
})

--- A state table for the scene class `name` (its CONFIG, `extra` on top).
function G.new(name, extra)
  local p = {}
  for k, v in pairs(G.CONFIG[name]) do p[k] = v end
  for k, v in pairs(extra or {}) do p[k] = v end
  return p
end

--- GraphScene.setup_axes from the state's CONFIG; `with_pi_labels` adds
--- the -pi, pi and 2pi labels of ExampleApproximationWithCos.setup_axes.
function G.setup_axes(scene, p, with_pi_labels)
  p.axes = m.GraphAxes({
    x_min = p.x_min, x_max = p.x_max, x_axis_width = p.x_axis_width, x_tick_frequency = p.x_tick_frequency,
    y_min = p.y_min, y_max = p.y_max, y_tick_frequency = p.y_tick_frequency, graph_origin = p.graph_origin,
    x_axis_label = p.x_axis_label, y_axis_label = p.y_axis_label, x_labeled_nums = p.x_labeled_nums,
    y_labeled_nums = p.y_labeled_nums,
  })
  p.x_axis = p.axes.x_axis
  scene:add(p.axes)
  if with_pi_labels then
    p.x_axis_labels = m.VGroup()
    for _, pair in ipairs({ { -PI, '-\\pi' }, { PI, '\\pi' }, { 2 * PI, '2\\pi' } }) do
      local tex = m.Tex(pair[2])
      tex:next_to(p.axes:c2p(pair[1], 0), m.DOWN)
      scene:add(tex)
      p.x_axis_labels:add(tex)
    end
  end
  return p.axes
end

--- get_graph(func, color, x_min, x_max).
function G.graph(p, func, color, opts)
  opts = opts or {}
  local range = { opts.x_min or p.x_min, opts.x_max or p.x_max }
  return p.axes:get_graph(func, { x_range = range, color = color or m.BLUE, stroke_width = opts.stroke_width,
    samples = opts.samples or 160 })
end

--- The point of `graph` above x.
function G.point(p, x, graph) return p.axes:i2gp(x, graph) end

--- ExampleApproximation.construct: the function's graph, then its
--- approximations of the orders in `order_sequence` morphing one into the
--- next while their terms light up in the equation.
--- `pace` (optional) speeds a replay up: `{ run_time, wait, final_wait }`
--- for the graph animations and the waits (2, 1, 2 in the source).
function G.example_approximation(scene, p, pace)
  pace = pace or {}
  local run_time, step_wait = pace.run_time or 2, pace.wait or 1
  G.setup_axes(scene, p, p.with_pi_labels)
  local func_graph = G.graph(p, p.func, p.function_color)
  local near_text = m.TexText(string.format('Near %s $= %d$', p.x_axis_label or '$x$', p.center_point))
  near_text:to_corner(m.UR)
  local parts = { p.function_tex, '\\approx' }
  for _, t in ipairs(p.approximation_terms) do parts[#parts + 1] = t end
  local equation = m.Tex(unpack(parts))
  equation:next_to(near_text, m.DOWN, m.MED_LARGE_BUFF)
  equation:to_edge(m.RIGHT)
  near_text:next_to(equation, m.UP, m.MED_LARGE_BUFF)
  equation[1]:set_color(p.function_color)
  local terms = {}
  for i = 1, #p.approximation_terms do
    terms[i] = equation[i + 2]
    terms[i]:set_fill(p.approximation_color, 0)
    terms[i]:set_stroke(p.approximation_color, 0)
  end
  near_text:add_background_rectangle()
  equation:add_background_rectangle()
  local approx_graph = nil
  scene:add(equation, near_text)
  scene:play(m.Create(func_graph, { run_time = run_time }))
  for i, n in ipairs(p.order_sequence) do
    local graph = G.graph(p, G.taylor_approximation(p.func, n, p.center_point, p.derivs), p.approximation_color)
    local light = terms[i]:animate():set_fill(p.approximation_color, 1)
    if approx_graph then
      scene:play(m.Transform(approx_graph, graph, { run_time = run_time }), light)
    else
      approx_graph = graph
      scene:play(m.GrowFromPoint(approx_graph, G.point(p, p.center_point, func_graph), { run_time = run_time }), light)
    end
    scene:add(equation, near_text)
    scene:wait(step_wait)
  end
  scene:wait(pace.final_wait or 2)
  p.graph, p.approx_graph = func_graph, approx_graph
end

return G
