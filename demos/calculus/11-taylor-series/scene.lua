-- Taylor series
--
-- Adapted from 3Blue1Brown's "Taylor series" (Essence of Calculus,
-- chapter 11; scenes in _2017/eoc/chapter10.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Four parts: polynomials of degree 0, 2 and 4 matching cos x at 0; partial
-- sums of the series for sin x hugging the wave further and further out;
-- partial sums for e^x with the error at x = 2 and its Lagrange bound; and
-- partial sums for ln(1 + x), which converge only on (-1, 1] and fly apart
-- beyond x = 1.
local m = require 'manim'
local clip = require 'clip'

local scene = m.Scene({ title = 'Taylor series' })
local sin, cos, exp, log, floor, abs = math.sin, math.cos, math.exp, math.log, math.floor, math.abs

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked (graph above, formulas below) inside a
-- frame 10 units tall and about 8 wide.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local function fmt(v, places) return m.format_number(v, places or 4) end
local function line(y, tex, opts)
  return m.Tex(tex, opts or { font_size = 32 }):move_to({ 0, y, 0 })
end

local function factorial(n)
  local r = 1
  for k = 2, n do r = r * k end
  return r
end

--- Axes in the upper part of the frame with numbers on both axes.
local function make_axes(xr, yr, xnums, ynums)
  local axes = m.Axes({ x_range = xr, y_range = yr, x_length = 6.8, y_length = 5.4 })
  axes:move_to({ 0.15, 2.1, 0 })
  axes.x_axis:add_numbers(xnums, { font_size = 22 })
  axes.y_axis:add_numbers(ynums, { font_size = 22, direction = m.LEFT })
  axes.xr, axes.yr = xr, yr
  return axes
end

--- A polynomial curve that morphs between partial sums: at tracker value v
--- it draws (1 - a) S_k + a S_(k+1), k = floor(v), a = v - k.
local function morphing(axes, partial, tracker, opts)
  return m.always_redraw(function()
    local v = tracker:get_value()
    local k = floor(v)
    local a = v - k
    local fn = function(x) return (1 - a) * partial(k, x) + a * partial(k + 1, x) end
    return clip.plot(axes, fn, axes.xr[1], axes.xr[2], axes.yr[1], axes.yr[2],
      { color = m.YELLOW, stroke_width = 4, samples = opts and opts.samples or 160 })
  end)
end

local function fade_out(list)
  local anims = {}
  for _, mob in ipairs(list) do anims[#anims + 1] = m.FadeOut(mob) end
  scene:play(unpack(anims))
  for _, mob in ipairs(list) do scene:remove(unpack(mob:get_family())) end
end

-- Part 1: cos x near 0 and the polynomials matching its derivatives.
local axes1 = make_axes({ -4, 4, 1 }, { -2, 2, 1 }, { -4, -2, 2, 4 }, { -2, -1, 1, 2 })
local cos_graph = axes1:plot(cos, { color = m.BLUE, stroke_width = 5 })
local cos_label = m.Tex('\\cos x', { font_size = 32, color = m.BLUE }):move_to(axes1:c2p(-3.2, 1.6))
-- Index k = 0, 1, 2 stands for degree 0, 2, 4.
local cos_coeffs = { 1, -1 / 2, 1 / 24, -1 / 720 }
local function cos_partial(k, x)
  local total = 0
  for j = 0, k do total = total + cos_coeffs[j + 1] * x ^ (2 * j) end
  return total
end
local k1 = m.ValueTracker(0)
local cos_poly = morphing(axes1, cos_partial, k1)
local cos_texts = {
  line(-1.6, 'P_0(x) = 1', { font_size = 34, color = m.YELLOW }),
  line(-1.6, 'P_2(x) = 1 - \\dfrac{x^2}{2}', { font_size = 34, color = m.YELLOW }),
  line(-1.6, 'P_4(x) = 1 - \\dfrac{x^2}{2!} + \\dfrac{x^4}{4!}', { font_size = 34, color = m.YELLOW }),
}
local match = m.VGroup(
  m.Tex("P(0) = 1,\\ P'(0) = 0,\\ P''(0) = -1,\\ \\ldots", { font_size = 30 }),
  m.Tex('c_n = \\dfrac{f^{(n)}(0)}{n!}', { font_size = 32 })
):arrange(m.DOWN, 0.3)
match:move_to({ 0, -3.3, 0 })

scene:play(m.Create(axes1))
scene:play(m.Create(cos_graph), m.Write(cos_label))
scene:play(m.FadeIn(cos_poly), m.Write(cos_texts[1]))
scene:wait(0.5)
scene:play(m.ChangeValue(k1, 1, { run_time = 1.5 }), m.FadeTransform(cos_texts[1], cos_texts[2]))
scene:play(m.Write(match))
scene:wait(1)
scene:play(m.ChangeValue(k1, 2, { run_time = 1.5 }), m.FadeTransform(cos_texts[2], cos_texts[3]))
scene:wait(1.5)
fade_out({ axes1, cos_graph, cos_label, cos_poly, cos_texts[3], match })

-- Part 2: sin x; index k stands for degree 2k + 1.
local axes2 = make_axes({ -10, 10, 2 }, { -3, 3, 1 }, { -8, -4, 4, 8 }, { -2, 2 })
local sin_graph = axes2:plot(sin, { color = m.BLUE, stroke_width = 5, samples = 200 })
local sin_label = m.Tex('\\sin x', { font_size = 32, color = m.BLUE }):move_to(axes2:c2p(-8.4, 2.4))
local function sin_partial(k, x)
  local total, term = 0, x
  for j = 0, k do
    total = total + term
    term = -term * x * x / ((2 * j + 2) * (2 * j + 3))
  end
  return total
end
local k2 = m.ValueTracker(0)
local sin_poly = morphing(axes2, sin_partial, k2, { samples = 240 })
local sin_series = line(-1.6, '\\sin x = x - \\dfrac{x^3}{3!} + \\dfrac{x^5}{5!} - \\dfrac{x^7}{7!} + \\cdots', { font_size = 32 })
local sin_readout = m.always_redraw(function()
  local k = floor(k2:get_value() + 0.5)
  local n = 2 * k + 1
  return m.VGroup(
    m.Tex('n = ' .. n, { font_size = 32, color = m.YELLOW }):move_to(axes2:c2p(-8, -2.4)),
    line(-2.6, 'P_{' .. n .. '}(\\pi) = ' .. fmt(sin_partial(k, math.pi), 5) .. '\\ \\ (\\sin\\pi = 0)',
      { font_size = 30, color = m.YELLOW }),
    line(-3.35, 'P_{' .. n .. '}(6) = ' .. fmt(sin_partial(k, 6), 3) .. '\\ \\ (\\sin 6 = ' .. fmt(sin(6), 3) .. ')',
      { font_size = 30, color = m.YELLOW })
  )
end)

scene:play(m.Create(axes2), m.Create(sin_graph), m.Write(sin_label))
scene:play(m.FadeIn(sin_poly), m.Write(sin_series), m.FadeIn(sin_readout))
scene:play(m.ChangeValue(k2, 8, { run_time = 7, rate_func = m.linear }))
scene:wait(1.5)
fade_out({ axes2, sin_graph, sin_label, sin_poly, sin_series, sin_readout })

-- Part 3: e^x; index k is the degree. Error at x = 2 and the Lagrange bound.
local axes3 = make_axes({ -4, 3, 1 }, { -4, 20, 4 }, { -4, -2, 2 }, { 4, 8, 12, 16, 20 })
local exp_graph = axes3:plot(exp, { color = m.BLUE, stroke_width = 5, x_range = { -4, 3 } })
local exp_label = m.Tex('e^x', { font_size = 34, color = m.BLUE }):move_to(axes3:c2p(1.6, 15))
local function exp_partial(k, x)
  local total, term = 0, 1
  for j = 0, k do
    total = total + term
    term = term * x / (j + 1)
  end
  return total
end
local k3 = m.ValueTracker(0)
local exp_poly = morphing(axes3, exp_partial, k3)
local exp_series = line(-1.6, 'e^x = 1 + x + \\dfrac{x^2}{2!} + \\dfrac{x^3}{3!} + \\cdots', { font_size = 32 })
local marker = m.DashedLine(axes3:c2p(2, -4), axes3:c2p(2, 20), { color = m.GREY_B, stroke_width = 2 })
local exp_readout = m.always_redraw(function()
  local n = floor(k3:get_value() + 0.5)
  local value = exp_partial(n, 2)
  local bound = exp(2) * 2 ^ (n + 1) / factorial(n + 1)
  return m.VGroup(
    m.Dot(axes3:c2p(2, math.min(20, value)), { color = m.YELLOW }),
    m.Tex('n = ' .. n, { font_size = 32, color = m.YELLOW }):move_to(axes3:c2p(-3, 16)),
    line(-2.6, 'P_{' .. n .. '}(2) = ' .. fmt(value, 4) .. '\\ \\ (e^2 = 7.3891)',
      { font_size = 30, color = m.YELLOW }),
    line(-3.55, '\\text{error } ' .. fmt(exp(2) - value, 4) .. ' \\le \\dfrac{e^2\\, 2^{' .. (n + 1) .. '}}{' .. (n + 1) ..
      '!} = ' .. fmt(bound, 4), { font_size = 30, color = m.RED })
  )
end)

scene:play(m.Create(axes3), m.Create(exp_graph), m.Write(exp_label))
scene:play(m.FadeIn(exp_poly), m.Write(exp_series), m.Create(marker), m.FadeIn(exp_readout))
scene:play(m.ChangeValue(k3, 10, { run_time = 8, rate_func = m.linear }))
scene:wait(1.5)
fade_out({ axes3, exp_graph, exp_label, exp_poly, exp_series, marker, exp_readout })

-- Part 4: ln(1 + x); index k is the degree. Convergence only on (-1, 1].
local axes4 = make_axes({ -1, 3, 0.5 }, { -3, 3, 1 }, { -1, 1, 2, 3 }, { -2, -1, 1, 2 })
local ln_graph = axes4:plot(function(x) return log(1 + x) end, { color = m.BLUE, stroke_width = 5, x_range = { -0.95, 3 } })
local ln_label = m.Tex('\\ln(1 + x)', { font_size = 32, color = m.BLUE }):move_to(axes4:c2p(2.4, 2.3))
local function ln_partial(k, x)
  local total, power = 0, x
  for j = 1, k do
    total = total + (j % 2 == 1 and 1 or -1) * power / j
    power = power * x
  end
  return total
end
local lo, hi = axes4:c2p(-1, -3), axes4:c2p(1, 3)
local band = m.Rectangle({ width = hi[1] - lo[1], height = hi[2] - lo[2] })
  :move_to((lo + hi) / 2):set_fill(m.GREEN, 0.07):set_stroke(m.GREEN, 0):set_z_index(-1)
local edge = m.DashedLine(axes4:c2p(1, -3), axes4:c2p(1, 3), { color = m.GREEN, stroke_width = 3 })
local k4 = m.ValueTracker(1)
local ln_poly = morphing(axes4, ln_partial, k4, { samples = 200 })
local ln_series = line(-1.6, '\\ln(1 + x) = x - \\dfrac{x^2}{2} + \\dfrac{x^3}{3} - \\dfrac{x^4}{4} + \\cdots', { font_size = 32 })
local ln_readout = m.always_redraw(function()
  local n = floor(k4:get_value() + 0.5)
  return m.VGroup(
    m.Tex('n = ' .. n, { font_size = 32, color = m.YELLOW }):move_to(axes4:c2p(-0.45, 2.4)),
    line(-2.6, 'P_{' .. n .. '}(0.5) = ' .. fmt(ln_partial(n, 0.5), 4) .. '\\ \\ (\\ln 1.5 = 0.4055)',
      { font_size = 30, color = m.YELLOW }),
    line(-3.35, 'P_{' .. n .. '}(1.5) = ' .. fmt(ln_partial(n, 1.5), 2) .. '\\ \\ (\\ln 2.5 = 0.9163)',
      { font_size = 30, color = m.RED })
  )
end)
local radius_note = line(-4.15, '\\text{converges for } -1 < x \\le 1', { font_size = 30, color = m.GREEN })

scene:play(m.Create(axes4), m.Create(ln_graph), m.Write(ln_label))
scene:play(m.FadeIn(ln_poly), m.Write(ln_series), m.FadeIn(ln_readout))
scene:play(m.ChangeValue(k4, 20, { run_time = 9, rate_func = m.linear }))
scene:play(m.FadeIn(band), m.Create(edge), m.Write(radius_note))
scene:wait(2)

scene:install()
