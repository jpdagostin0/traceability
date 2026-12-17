-- Limits, L'Hopital's rule and epsilon-delta
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (Essence of Calculus, chapter 7; scenes in
-- _2017/eoc/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Three parts: the difference quotient of x^3 at 2 as a function of h, with
-- a hole at h = 0 that the graph approaches from both sides; the
-- epsilon-delta game played on that graph, the delta band shrinking with the
-- epsilon band; and L'Hopital's rule for sin(pi x) / (x^2 - 1) at x = 1.
local m = require 'manim'

local scene = m.Scene({ title = "Limits and L'Hopital's rule" })
local sqrt, sin, cos, PI = math.sqrt, math.sin, math.cos, math.pi

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked (figure above, formulas below) inside a
-- frame 10 units tall and about 8 wide.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local TEXT_TOP = -1.45
local function below(group)
  group:move_to({ 0, 0, 0 })
  group:shift({ 0, TEXT_TOP - group:get_top()[2], 0 })
  return group
end
local function fmt(v, places) return m.format_number(v, places or 2) end

-- FadeOut of a fresh VGroup leaves its separately added members on screen,
-- so fade each one out and remove its family.
local function fade_out(list)
  local anims = {}
  for _, mob in ipairs(list) do anims[#anims + 1] = m.FadeOut(mob) end
  anims[#anims + 1] = { run_time = 1 }
  scene:play(unpack(anims))
  for _, mob in ipairs(list) do scene:remove(unpack(mob:get_family())) end
end

local function hole(point, color)
  return m.Circle({ radius = 0.09, color = color, stroke_width = 3, fill_color = m.BLACK, fill_opacity = 1 })
    :move_to(point):set_z_index(5)
end

-- Part 1: the difference quotient of x^3 at x = 2.
local function q(h) return ((2 + h) ^ 3 - 8) / h end
local axes = m.Axes({ x_range = { -2, 2, 0.5 }, y_range = { 0, 28, 4 }, x_length = 7, y_length = 5.4 })
axes:move_to({ 0, 2.05, 0 })
axes.x_axis:add_numbers({ -2, -1, 1, 2 }, { font_size = 22 })
axes.y_axis:add_numbers({ 4, 8, 12, 16, 20, 24 }, { font_size = 22, direction = m.LEFT })
local labels = axes:get_axis_labels('h', '')
local graph = axes:plot(function(h) return 12 + 6 * h + h * h end, { color = m.BLUE, stroke_width = 5 })
local gap = hole(axes:c2p(0, 12), m.BLUE)
local quotient = m.Tex('\\frac{(2 + h)^3 - 2^3}{h}', { font_size = 40, color = m.BLUE })
local limit = m.Tex('\\lim_{h \\to 0} \\frac{(2 + h)^3 - 2^3}{h} = 12', { font_size = 38, color = m.YELLOW })
below(quotient)
limit:move_to(quotient)

local h = m.ValueTracker(1.6)
local probes = m.always_redraw(function()
  local v = h:get_value()
  local group = m.VGroup()
  for _, s in ipairs({ -1, 1 }) do
    local x = s * v
    local p = axes:c2p(x, q(x))
    group:add(m.DashedLine(axes:c2p(x, 0), p, { color = m.GREY_B, stroke_width = 2 }))
    group:add(m.Dot(p, { color = s < 0 and m.GREEN or m.RED }))
  end
  group:add(m.Tex('h = \\pm' .. fmt(v, 3) .. ':\\quad ' .. fmt(q(-v), 3) .. ',\\ ' .. fmt(q(v), 3),
    { font_size = 32 }):move_to({ 0, TEXT_TOP - 1.5, 0 }))
  return group
end)

scene:play(m.Create(axes), m.Write(labels))
scene:play(m.Create(graph), m.Write(quotient))
scene:play(m.FadeIn(gap, { scale = 2 }), m.Flash(axes:c2p(0, 12), { color = m.YELLOW }))
scene:play(m.FadeIn(probes))
scene:play(m.ChangeValue(h, 0.02, { run_time = 4 }))
scene:play(m.FadeTransform(quotient, limit))
scene:wait(1)

-- Part 2: epsilon and delta on the same graph.
local eps = m.ValueTracker(6)
local function delta_of(e) return sqrt(9 + e) - 3 end
local bands = m.always_redraw(function()
  local e = eps:get_value()
  local d = delta_of(e)
  local lo, hi = axes:c2p(-2, 12 - e), axes:c2p(2, 12 + e)
  local dlo, dhi = axes:c2p(-d, 0), axes:c2p(d, 28)
  local eband = m.Rectangle({ width = hi[1] - lo[1], height = hi[2] - lo[2] })
    :move_to((lo + hi) / 2):set_fill(m.RED, 0.22):set_stroke(m.RED, 1.5, 0.8)
  local dband = m.Rectangle({ width = dhi[1] - dlo[1], height = dhi[2] - dlo[2] })
    :move_to((dlo + dhi) / 2):set_fill(m.GREEN, 0.22):set_stroke(m.GREEN, 1.5, 0.8)
  local inside = axes:plot(function(x) return 12 + 6 * x + x * x end,
    { x_range = { -d, d }, color = m.YELLOW, stroke_width = 7, samples = 24 })
  return m.VGroup(eband, dband, inside,
    m.Tex('\\varepsilon = ' .. fmt(e, 2) .. '\\qquad \\delta = \\sqrt{9 + \\varepsilon} - 3 = ' .. fmt(d, 3),
      { font_size = 32 }):move_to({ 0, TEXT_TOP - 1.5, 0 }))
end)
local rule = m.VGroup(
  m.Tex('0 < |h| < \\delta \\;\\Rightarrow\\; |q(h) - 12| < \\varepsilon', { font_size = 34 }),
  m.Tex('\\text{for every } \\varepsilon > 0 \\text{ some } \\delta > 0 \\text{ works}', { font_size = 30, color = m.GREY_A })
):arrange(m.DOWN, 0.25)
rule:move_to({ 0, TEXT_TOP - 2.6, 0 })

scene:play(m.FadeOut(probes), m.FadeIn(bands))
scene:play(m.Write(rule))
scene:play(m.ChangeValue(eps, 1, { run_time = 4 }))
scene:play(m.ChangeValue(eps, 0.3, { run_time = 2 }))
scene:wait(1)
fade_out({ axes, labels, graph, gap, limit, bands, rule })

-- Part 3: L'Hopital's rule for sin(pi x) / (x^2 - 1) at x = 1.
local function f(x) return sin(PI * x) end
local function g(x) return x * x - 1 end
local axes2 = m.Axes({ x_range = { 0, 2, 0.5 }, y_range = { -3, 3, 1 }, x_length = 6.6, y_length = 5.6 })
axes2:move_to({ 0.3, 1.95, 0 })
axes2.x_axis:add_numbers({ 0.5, 1, 1.5, 2 }, { font_size = 22, num_decimal_places = 1 })
axes2.y_axis:add_numbers({ -3, -2, -1, 1, 2, 3 }, { font_size = 22, direction = m.LEFT })
local fg = axes2:plot(f, { color = m.GREEN, stroke_width = 5 })
local gg = axes2:plot(g, { color = m.RED, stroke_width = 5 })
local ratio = axes2:plot(function(x) return f(x) / g(x) end, { color = m.YELLOW, stroke_width = 5, x_range = { 0.02, 2 } })
local ratio_gap = hole(axes2:c2p(1, -PI / 2), m.YELLOW)
local legend = m.VGroup(
  m.Tex('\\sin(\\pi x)', { font_size = 32, color = m.GREEN }),
  m.Tex('x^2 - 1', { font_size = 32, color = m.RED }),
  m.Tex('\\frac{\\sin(\\pi x)}{x^2 - 1}', { font_size = 34, color = m.YELLOW })
):arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT })
legend:move_to(axes2:c2p(0.4, 2.05))
local lhopital = m.VGroup(
  m.Tex('\\frac{\\sin(\\pi x)}{x^2 - 1} \\approx \\frac{\\pi\\cos(\\pi)\\,dx}{2\\,dx} \\;\\to\\; -\\frac{\\pi}{2}', { font_size = 36 })
)
below(lhopital)

local x = m.ValueTracker(1.8)
local near = m.always_redraw(function()
  local v = x:get_value()
  local pf, pg = axes2:c2p(v, f(v)), axes2:c2p(v, g(v))
  return m.VGroup(
    m.DashedLine(axes2:c2p(v, -3), axes2:c2p(v, 3), { color = m.GREY_B, stroke_width = 2 }),
    m.Dot(pf, { color = m.GREEN }), m.Dot(pg, { color = m.RED }),
    m.Dot(axes2:c2p(v, f(v) / g(v)), { color = m.YELLOW }),
    m.Tex('x = ' .. fmt(v, 3) .. ':\\ \\frac{' .. fmt(f(v), 4) .. '}{' .. fmt(g(v), 4) .. '} = ' .. fmt(f(v) / g(v), 4),
      { font_size = 32 }):move_to({ 0, TEXT_TOP - 1.65, 0 })
  )
end)
local answer = m.Tex('-\\frac{\\pi}{2} \\approx -1.5708', { font_size = 34, color = m.YELLOW })
answer:move_to({ 0, TEXT_TOP - 2.65, 0 })

scene:play(m.Create(axes2))
scene:play(m.Create(fg), m.Create(gg), m.FadeIn(legend))
scene:play(m.Create(ratio), m.FadeIn(ratio_gap))
scene:play(m.FadeIn(near), m.Write(lhopital))
scene:play(m.ChangeValue(x, 1.002, { run_time = 4 }))
scene:play(m.Write(answer))
scene:play(m.ChangeValue(x, 0.5, { run_time = 2 }))
scene:play(m.ChangeValue(x, 0.998, { run_time = 3 }))
scene:wait(1.5)

scene:install()
