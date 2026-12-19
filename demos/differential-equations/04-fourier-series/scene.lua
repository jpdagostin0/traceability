-- Fourier series
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series? From heat flow
-- to drawing with circles | DE4" (scenes in _2019/diffyq/part4/
-- fourier_series_scenes.py, temperature_scenes.py, complex_functions.py and
-- staging.py, github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Four parts:
--  1. The step on [0, pi] as a sum of cosines: the first four waves drawn
--     one under another, their running sum above, then 25 terms.
--  2. Rotating vectors c_n e^{2 pi i n t}, n = -N..N, chained tip to tail,
--     draw a pi-shaped outline; N = 1, 4 and 20. The c_n are computed here
--     numerically from the outline with the integral of part 3.
--  3. The integral trick: the outline multiplied by e^{-2 pi i s t} for s
--     moving through 0, 1, -1, 2; its average (centre of mass) is c_s.
--  4. The step as a complex series: pairs of vectors keep the tip on the
--     real line, and its position traced over t is the step's partial sum.

local m = require 'manim'
local PI, TAU = math.pi, 2 * math.pi
local cos, sin, abs, floor, min, max, sqrt = math.cos, math.sin, math.abs, math.floor, math.min, math.max, math.sqrt

local scene = m.Scene({ title = 'Fourier series', fit = 'contain', frame_width = 8.4, frame_height = 10.5 })
scene:describe('A step is built from cosine waves; then chains of rotating arrows trace a pi symbol, '
  .. 'the outline is wound around the origin to find each arrow, and arrows in pairs trace the step.')

local FS = 30 -- HUD font size
-- HUD line near the top of the 10.5 tall frame (to_edge places against manim's 8 unit frame).
local HUD_Y = 4.7

---------------------------------------------------------------------------
-- Part 1: the step from cosines.
local function step(x) -- on [0, pi]
  if abs(x - PI / 2) < 1e-9 then return 0 end
  return x < PI / 2 and 1 or -1
end
local function wave(j, x) -- j-th nonzero term, n = 2j - 1
  local n = 2 * j - 1
  local sign = (j % 2 == 1) and 1 or -1
  return sign * 4 / (PI * n) * cos(n * x)
end
local function partial(k, x) -- first k terms, k may be fractional
  local s, whole = 0, floor(k)
  for j = 1, whole do s = s + wave(j, x) end
  if k > whole then s = s + (k - whole) * wave(whole + 1, x) end
  return s
end

local A_W, A_X0 = 5.0, -3.3 -- x in [0, pi] maps to [A_X0, A_X0 + A_W]
local function AX(x) return A_X0 + A_W * x / PI end
local MAIN_Y, MAIN_S = 2.3, 1.05
local MINI_Y, MINI_S = { -0.1, -1.35, -2.6, -3.85 }, 0.85
local function axes_at(y0, s, lo, hi, opts)
  opts = opts or {}
  local g = m.VGroup(
    m.Line({ AX(0), y0, 0 }, { AX(PI) + 0.25, y0, 0 }, { color = m.GREY_B, stroke_width = 2 }),
    m.Line({ AX(0), y0 - lo * s, 0 }, { AX(0), y0 + hi * s, 0 }, { color = m.GREY_B, stroke_width = 2 })
  )
  if opts.ticks then
    for _, v in ipairs({ -1, 1 }) do
      g:add(m.Line({ AX(0) - 0.08, y0 + v * s, 0 }, { AX(0) + 0.08, y0 + v * s, 0 }, { color = m.GREY_B, stroke_width = 2 }))
      g:add(m.Tex(tostring(v), { font_size = 24 }):move_to({ AX(0) - 0.35, y0 + v * s, 0 }))
    end
    g:add(m.Tex('\\pi', { font_size = 26 }):move_to({ AX(PI), y0 - 0.3, 0 }))
    g:add(m.Tex('x', { font_size = 28 }):move_to({ AX(PI) + 0.5, y0, 0 }))
  end
  return g
end
local main_axes = axes_at(MAIN_Y, MAIN_S, 1.35, 1.35, { ticks = true })
local step_graph = m.VGroup(
  m.Line({ AX(0), MAIN_Y + MAIN_S, 0 }, { AX(PI / 2), MAIN_Y + MAIN_S, 0 }, { color = m.GREY_B, stroke_width = 3 }),
  m.Line({ AX(PI / 2), MAIN_Y - MAIN_S, 0 }, { AX(PI), MAIN_Y - MAIN_S, 0 }, { color = m.GREY_B, stroke_width = 3 })
)
local WAVE_COLORS = { m.BLUE_C, m.TEAL_C, m.GREEN_C, m.GOLD_C }
local WAVE_TEX = { '\\tfrac{4}{\\pi}\\cos x', '-\\tfrac{4}{3\\pi}\\cos 3x', '\\tfrac{4}{5\\pi}\\cos 5x', '-\\tfrac{4}{7\\pi}\\cos 7x' }
local minis = {}
for j = 1, 4 do
  local y0 = MINI_Y[j]
  local g = m.VGroup(axes_at(y0, MINI_S, 0.6, 0.6))
  g:add(m.ParametricCurve(function(u) return { AX(u), y0 + MINI_S * wave(j, u), 0 } end,
    { t_range = { 0, PI }, samples = 120, color = WAVE_COLORS[j], stroke_width = 3 }))
  g:add(m.Tex(WAVE_TEX[j], { font_size = 24, color = WAVE_COLORS[j] }):move_to({ AX(PI) + 0.4, y0, 0 }, m.LEFT))
  minis[j] = g
end
local hud_a = m.Tex('f(x) = \\sum a_n \\cos nx', { font_size = FS }):move_to({ 0, HUD_Y, 0 }):add_background_rectangle({ buff = 0.12 })

-- Part 2: an outline of pi, its coefficients and the rotating vectors.
local PI_POLY = {
  { -2.2, 1.7 }, { 2.3, 1.7 }, { 2.3, 1.1 }, { 1.25, 1.1 }, { 1.25, -1.2 }, { 1.55, -1.7 }, { 0.9, -1.7 },
  { 0.6, -1.25 }, { 0.6, 1.1 }, { -0.65, 1.1 }, { -1.15, -1.7 }, { -1.8, -1.7 }, { -1.3, 1.1 }, { -2.2, 1.1 },
}
local PS, POX, POY = 1.15, 0.25, 0.1 -- scale and offset of the outline in the plane
local B_Y, B_UNIT = 0.4, 1 -- plane centre (screen y) and unit
local M = 1024 -- samples of f(t), t in [0, 1)
local fx, fy = {}, {}
do
  local verts, len = {}, { 0 }
  for i, p in ipairs(PI_POLY) do verts[i] = { POX + PS * p[1], POY + PS * p[2] } end
  verts[#verts + 1] = verts[1]
  for i = 2, #verts do
    local dx, dy = verts[i][1] - verts[i - 1][1], verts[i][2] - verts[i - 1][2]
    len[i] = len[i - 1] + sqrt(dx * dx + dy * dy)
  end
  local total, seg = len[#len], 2
  for k = 0, M - 1 do
    local d = total * k / M
    while len[seg] < d do seg = seg + 1 end
    local a = (d - len[seg - 1]) / (len[seg] - len[seg - 1])
    fx[k], fy[k] = verts[seg - 1][1] + a * (verts[seg][1] - verts[seg - 1][1]),
      verts[seg - 1][2] + a * (verts[seg][2] - verts[seg - 1][2])
  end
end
-- c_n = integral of f(t) e^{-2 pi i n t} dt, as a Riemann sum over the samples.
local NMAX = 20
local cre, cim = {}, {}
for n = -NMAX, NMAX do
  local sr, si = 0, 0
  for k = 0, M - 1 do
    local a = -TAU * n * k / M
    local c, s = cos(a), sin(a)
    sr = sr + fx[k] * c - fy[k] * s
    si = si + fx[k] * s + fy[k] * c
  end
  cre[n], cim[n] = sr / M, si / M
end
local ORDER = { 0 }
for n = 1, NMAX do ORDER[#ORDER + 1] = n; ORDER[#ORDER + 1] = -n end

-- The partial sums' paths for the three passes.
local PATH_SAMPLES = 400
local paths = {}
for _, N in ipairs({ 1, 4, NMAX }) do
  local pts = {}
  for k = 0, PATH_SAMPLES do
    local t = k / PATH_SAMPLES
    local x, y = 0, 0
    for n = -N, N do
      local a = TAU * n * t
      x = x + cre[n] * cos(a) - cim[n] * sin(a)
      y = y + cre[n] * sin(a) + cim[n] * cos(a)
    end
    pts[#pts + 1] = { B_UNIT * x, B_Y + B_UNIT * y, 0 }
  end
  paths[N] = pts
end
local outline = m.VMobject((function()
  local pts = {}
  for _, p in ipairs(PI_POLY) do pts[#pts + 1] = { B_UNIT * (POX + PS * p[1]), B_Y + B_UNIT * (POY + PS * p[2]), 0 } end
  return pts
end)(), { closed = true, color = m.GREY_C, stroke_width = 2 })
local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 }, x_length = 8, y_length = 8,
  background_line_style = { stroke_color = m.BLUE_E, stroke_width = 1, stroke_opacity = 0.5 } })
plane:move_to({ 0, B_Y, 0 })
local hud_b = m.Tex('f(t) = \\sum_{n=-N}^{N} c_n\\, e^{2\\pi i n t}', { font_size = FS }):move_to({ 0, HUD_Y, 0 }):add_background_rectangle({ buff = 0.12 })
local hud_c = m.Tex('c_n = \\int_0^1 f(t)\\, e^{-2\\pi i n t}\\, dt', { font_size = FS }):move_to({ 0, HUD_Y, 0 }):add_background_rectangle({ buff = 0.12 })

-- Part 4: the step as a complex series.
local function step_c(n) -- coefficients of f(t) = 1 near t = 0, -1 for 1/4 < t < 3/4
  if n == 0 then return 0 end
  return 2 / (PI * n) * sin(n * PI / 2)
end
local D_N = 15
local D_PLANE_Y, D_UNIT = 2.1, 1.6
local D_GRAPH_Y, D_GX0, D_GW, D_GS = -2.6, -3.3, 6.4, 1.05
local d_plane = m.NumberPlane({ x_range = { -2, 2, 1 }, y_range = { -1, 1, 1 }, x_length = 4 * D_UNIT, y_length = 2 * D_UNIT,
  background_line_style = { stroke_color = m.BLUE_E, stroke_width = 1, stroke_opacity = 0.5 } })
d_plane:move_to({ 0, D_PLANE_Y, 0 })
local d_axes = m.VGroup(
  m.Line({ D_GX0, D_GRAPH_Y, 0 }, { D_GX0 + D_GW + 0.25, D_GRAPH_Y, 0 }, { color = m.GREY_B, stroke_width = 2 }),
  m.Line({ D_GX0, D_GRAPH_Y - 1.35 * D_GS, 0 }, { D_GX0, D_GRAPH_Y + 1.35 * D_GS, 0 }, { color = m.GREY_B, stroke_width = 2 }),
  m.Tex('t', { font_size = 28 }):move_to({ D_GX0 + D_GW + 0.5, D_GRAPH_Y, 0 }),
  m.Tex('1', { font_size = 24 }):move_to({ D_GX0 + D_GW, D_GRAPH_Y - 0.3, 0 }),
  m.Tex('\\mathrm{Re}\\, f(t)', { font_size = 26 }):move_to({ D_GX0 + 0.9, D_GRAPH_Y + 1.6 * D_GS, 0 })
)
local d_step = m.VGroup(
  m.Line({ D_GX0, D_GRAPH_Y + D_GS, 0 }, { D_GX0 + D_GW / 4, D_GRAPH_Y + D_GS, 0 }, { color = m.GREY_C, stroke_width = 2 }),
  m.Line({ D_GX0 + D_GW / 4, D_GRAPH_Y - D_GS, 0 }, { D_GX0 + 3 * D_GW / 4, D_GRAPH_Y - D_GS, 0 }, { color = m.GREY_C, stroke_width = 2 }),
  m.Line({ D_GX0 + 3 * D_GW / 4, D_GRAPH_Y + D_GS, 0 }, { D_GX0 + D_GW, D_GRAPH_Y + D_GS, 0 }, { color = m.GREY_C, stroke_width = 2 })
)
local hud_d = m.Tex('c_n = \\frac{2}{\\pi n}\\sin\\frac{\\pi n}{2}', { font_size = FS }):move_to({ 0, HUD_Y, 0 }):add_background_rectangle({ buff = 0.12 })

---------------------------------------------------------------------------
local show_a, terms_a = m.ValueTracker(0), m.ValueTracker(0)
local show_b, pass_b, tau_b = m.ValueTracker(0), m.ValueTracker(1), m.ValueTracker(0)
local show_c, s_c = m.ValueTracker(0), m.ValueTracker(0)
local show_d, tau_d = m.ValueTracker(0), m.ValueTracker(0)

-- Part 1.
scene:play(m.Create(main_axes), m.Create(step_graph), m.Write(hud_a), m.ChangeValue(show_a, 1), { run_time = 1.5 })
for j = 1, 4 do
  scene:play(m.FadeIn(minis[j]), m.ChangeValue(terms_a, j), { run_time = 1.4 })
end
scene:play(m.ChangeValue(terms_a, 25, { rate_func = m.linear }), { run_time = 3 })
scene:wait(1)
local fade_a = { m.FadeOut(main_axes), m.FadeOut(step_graph), m.FadeOut(hud_a), m.ChangeValue(show_a, 0) }
for j = 1, 4 do fade_a[#fade_a + 1] = m.FadeOut(minis[j]) end
fade_a[#fade_a + 1] = { run_time = 1 }
scene:play(unpack(fade_a))

-- Part 2.
scene:play(m.Create(plane), m.Write(hud_b), m.Create(outline), m.ChangeValue(show_b, 1), { run_time = 1.5 })
for i, N in ipairs({ 1, 4, NMAX }) do
  scene:play(m.ChangeValue(pass_b, N, { rate_func = m.linear }), m.ChangeValue(tau_b, 0), { run_time = 0.01 })
  scene:play(m.ChangeValue(tau_b, 1, { rate_func = m.linear }), { run_time = i == 3 and 6 or 4 })
  scene:wait(0.5)
end
scene:wait(0.5)
scene:play(m.FadeOut(hud_b), m.ChangeValue(show_b, 0), m.FadeOut(outline), { run_time = 1 })

-- Part 3 (the plane stays).
local C_START = scene:duration()
scene:play(m.Write(hud_c), m.ChangeValue(show_c, 1), { run_time = 1.5 })
scene:wait(1.5)
for _, s in ipairs({ 1, -1, 2 }) do
  scene:play(m.ChangeValue(s_c, s), { run_time = 2.2 })
  scene:wait(1.5)
end
scene:play(m.FadeOut(hud_c), m.FadeOut(plane), m.ChangeValue(show_c, 0), { run_time = 1 })

-- Part 4.
scene:play(m.Create(d_plane), m.Create(d_axes), m.Create(d_step), m.Write(hud_d), m.ChangeValue(show_d, 1), { run_time = 1.5 })
scene:play(m.ChangeValue(tau_d, 1, { rate_func = m.linear }), { run_time = 9 })
scene:wait(1.5)

scene:install()

---------------------------------------------------------------------------
-- Drawing.
local function chain(pl, coeffs_re, coeffs_im, order, t, ox, oy, unit, opacity)
  local x, y = ox, oy
  for idx, n in ipairs(order) do
    local cr, ci = coeffs_re(n), coeffs_im(n)
    local a = TAU * n * t
    local dx = unit * (cr * cos(a) - ci * sin(a))
    local dy = unit * (cr * sin(a) + ci * cos(a))
    local r = sqrt(dx * dx + dy * dy)
    if r > 0.004 then
      if idx > 1 and r > 0.03 then
        local circ = {}
        for k = 0, 40 do
          local u = TAU * k / 40
          circ[#circ + 1] = { x + r * cos(u), y + r * sin(u), 0 }
        end
        pl:polyline(circ, { color = m.BLUE_B, width = 0.012, opacity = 0.45 * opacity })
      end
      pl:arrow(x, y, 0, x + dx, y + dy, 0, { color = m.WHITE, width = max(0.012, min(0.035, 0.25 * r)),
        opacity = opacity, tipLength = min(0.18, 0.4 * r), maxTipRatio = 0.35 })
    end
    x, y = x + dx, y + dy
  end
  return x, y
end

local function sub_path(pts, frac)
  local k = max(1, floor(frac * (#pts - 1)) + 1)
  local out = {}
  for i = 1, k do out[i] = pts[i] end
  return out
end

local function C_RE(n) return cre[n] end
local function C_IM(n) return cim[n] end
local function S_RE(n) return step_c(n) end
local function S_IM() return 0 end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local now = pipeline.timeline.getTime()
  local sa, ka, sb, nb, tb, sc, ssc, sd, td = scene:evaluate(now, function()
    return show_a:get_value(), terms_a:get_value(), show_b:get_value(), pass_b:get_value(), tau_b:get_value(),
      show_c:get_value(), s_c:get_value(), show_d:get_value(), tau_d:get_value()
  end)

  if sa > 0.01 and ka > 0.001 then
    local pts = {}
    local SAMP = ka > 6 and 360 or 160
    for k = 0, SAMP do
      local x = PI * k / SAMP
      pts[#pts + 1] = { AX(x), MAIN_Y + MAIN_S * partial(ka, x), 0 }
    end
    pl:polyline(pts, { color = m.YELLOW, width = 0.05, opacity = sa })
    local label = string.format('$%d$ term%s', floor(ka + 0.5), floor(ka + 0.5) == 1 and '' or 's')
    pl:text(AX(PI) - 0.5, MAIN_Y + 1.55, 0, label, { size = 0.36, color = m.YELLOW, opacity = sa })
  end

  if sb > 0.01 then
    local N = floor(nb + 0.5)
    local order = {}
    for i = 1, 2 * N + 1 do order[i] = ORDER[i] end
    pl:polyline(sub_path(paths[N] or paths[NMAX], tb), { color = m.YELLOW, width = 0.045, opacity = sb })
    chain(pl, C_RE, C_IM, order, tb, 0, B_Y, B_UNIT, sb)
    pl:text(-3.1, -3.6, 0, string.format('$N = %d$', N), { size = 0.4, color = m.YELLOW, opacity = sb, anchor = 'left' })
    pl:text(-3.1, -4.2, 0, string.format('$%d$ arrows', 2 * N + 1), { size = 0.34, color = m.GREY_A, opacity = sb, anchor = 'left' })
  end

  if sc > 0.01 then
    -- f(t) e^{-2 pi i s t} and its average.
    local s = ssc
    local pts, mx, my = {}, 0, 0
    local STEP = 1
    for k = 0, M - 1, STEP do
      local a = -TAU * s * k / M
      local c, sn = cos(a), sin(a)
      local x, y = fx[k] * c - fy[k] * sn, fx[k] * sn + fy[k] * c
      mx, my = mx + x, my + y
      pts[#pts + 1] = { B_UNIT * x, B_Y + B_UNIT * y, 0 }
    end
    local cnt = M / STEP
    mx, my = mx / cnt, my / cnt
    pl:polyline(pts, { color = m.TEAL_C, width = 0.03, opacity = sc, closed = abs(s - floor(s + 0.5)) < 0.01 })
    local n = floor(s + 0.5)
    local settled = abs(s - n) < 0.02
    if settled and cre[n] then
      pl:arrow(0, B_Y, 0, B_UNIT * cre[n], B_Y + B_UNIT * cim[n], 0,
        { color = m.YELLOW, width = 0.04, opacity = sc, tipLength = 0.22, maxTipRatio = 0.4 })
    end
    pl:dot(B_UNIT * mx, B_Y + B_UNIT * my, 0, { radius = 0.1, color = m.RED_C, opacity = sc })
    local label = settled and string.format('$n = %d$', n) or string.format('$n = %.2f$', s)
    pl:text(-3.1, -3.6, 0, label, { size = 0.4, color = m.TEAL_C, opacity = sc, anchor = 'left' })
    pl:text(-3.1, -4.25, 0, '$\\textcolor{#FC6255}{\\bullet}$ average', { size = 0.34, color = m.GREY_A, opacity = sc, anchor = 'left' })
    if settled then
      pl:text(0.6, -4.25, 0, string.format('$|c_{%d}| = %.3f$', n, sqrt(cre[n] ^ 2 + cim[n] ^ 2)),
        { size = 0.34, color = m.YELLOW, opacity = sc, anchor = 'left' })
    end
  end

  if sd > 0.01 then
    local order = { 0 }
    for n = 1, D_N do order[#order + 1] = n; order[#order + 1] = -n end
    local tx = chain(pl, S_RE, S_IM, order, td, 0, D_PLANE_Y, D_UNIT, sd)
    pl:dot(tx, D_PLANE_Y, 0, { radius = 0.08, color = m.YELLOW, opacity = sd })
    -- The traced graph of the real part over t.
    local pts = {}
    local SAMP = 300
    local kmax = floor(td * SAMP)
    for k = 0, kmax do
      local t = k / SAMP
      local v = 0
      for n = 1, D_N, 2 do v = v + 2 * step_c(n) * cos(TAU * n * t) end
      pts[#pts + 1] = { D_GX0 + D_GW * t, D_GRAPH_Y + D_GS * v, 0 }
    end
    if #pts > 1 then pl:polyline(pts, { color = m.YELLOW, width = 0.045, opacity = sd }) end
    local gx = D_GX0 + D_GW * td
    local gy = D_GRAPH_Y + D_GS * (tx / D_UNIT)
    pl:line(tx, D_PLANE_Y, 0, gx, gy, 0, { color = m.GREY_B, width = 0.012, opacity = 0.6 * sd })
    pl:dot(gx, gy, 0, { radius = 0.07, color = m.YELLOW, opacity = sd })
  end
end
