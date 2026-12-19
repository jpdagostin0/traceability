-- Why Laplace transforms are so useful
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful" (scenes
-- in _2025/laplace/derivatives.py, derivative_supplements.py and
-- integration.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The driven, damped oscillator x'' + 2x' + 2x = cos 2t, starting at rest,
-- solved the Laplace way. A block on a spring moves while its graph x(t) is
-- traced; the rule L{f'} = sF(s) - f(0) turns the equation into algebra; the
-- solution's transform X(s) = s / ((s^2 + 4)(s^2 + 2s + 2)) stands over the
-- s-plane as a surface |X(s)| with four poles; and partial fractions turn the
-- two pole pairs back into a decaying transient and a steady oscillation
-- whose sum is x(t).

local m = require 'manim'
local exp, sin, cos, sqrt, atan2 = math.exp, math.sin, math.cos, math.sqrt, math.atan2
local PI = math.pi

-- The solution and its two parts (checked with sympy).
local function steady(t) return (2 * sin(2 * t) - cos(2 * t)) / 10 end
local function transient(t) return exp(-t) * (cos(t) - 3 * sin(t)) / 10 end
local function x_of(t) return steady(t) + transient(t) end

local scene = m.ThreeDScene({ title = 'Why Laplace transforms are so useful', fit = 'contain' })
scene:describe('A block on a spring is driven back and forth while its position is graphed; then rules and ' ..
  'equations; a surface over the complex s-plane with four spikes at the poles; and the graph split into a ' ..
  'decaying part and a steady wave.')

local function fixed(...)
  scene:add_fixed_in_frame_mobjects(...)
  scene:remove(...)
end
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.12, fill_opacity = 0.85 })
end

local X_COLOR, S_COLOR, T_COLOR = m.TEAL, m.YELLOW, m.BLUE

------------------------------------------------------------------------------
-- 1. The oscillator and its graph.
local ode = m.Tex([[x'' + 2x' + 2x = \cos 2t]], { font_size = 44 })
ode:to_edge(m.UP, 0.3)
local ics = m.Tex([[x(0) = 0,\quad x'(0) = 0]], { font_size = 30, color = m.GREY_B })
ics:next_to(ode, m.DOWN, 0.15)

local T_MAX = 12
local clock = m.ValueTracker(0)
local EQ_X, BLOCK_Y, SX = -1.2, 1.25, 6
local wall = m.VGroup(
  m.Line({ -6.6, BLOCK_Y - 0.6, 0 }, { -6.6, BLOCK_Y + 0.6, 0 }, { color = m.GREY_B, stroke_width = 4 }),
  m.Line({ -6.6, BLOCK_Y - 0.42, 0 }, { 6.2, BLOCK_Y - 0.42, 0 }, { color = m.GREY_D, stroke_width = 3 })
)
for k = 0, 5 do
  local y = BLOCK_Y - 0.55 + 0.22 * k
  wall:add(m.Line({ -6.6, y, 0 }, { -6.85, y - 0.18, 0 }, { color = m.GREY_C, stroke_width = 2 }))
end
local eq_mark = m.DashedLine({ EQ_X, BLOCK_Y - 0.65, 0 }, { EQ_X, BLOCK_Y + 0.75, 0 },
  { color = m.GREY_C, stroke_width = 2 })
local eq_label = m.Tex('x = 0', { font_size = 26, color = m.GREY_B }):next_to(eq_mark, m.DOWN, 0.05)

local oscillator = m.always_redraw(function()
  local t = clock:get_value() * T_MAX
  local bx = EQ_X + SX * x_of(t)
  local left = bx - 0.4
  local pts = { { -6.6, BLOCK_Y, 0 }, { -6.3, BLOCK_Y, 0 } }
  local n = 14
  for k = 1, n do
    local px = -6.3 + (left - 0.2 - -6.3) * (k - 0.5) / n
    pts[#pts + 1] = { px, BLOCK_Y + (k % 2 == 0 and 0.22 or -0.22), 0 }
  end
  pts[#pts + 1] = { left - 0.2, BLOCK_Y, 0 }
  pts[#pts + 1] = { left, BLOCK_Y, 0 }
  local g = m.VGroup(m.VMobject(pts, { color = m.GREY_A, stroke_width = 3 }))
  g:add(m.Square({ side_length = 0.8, fill_color = m.BLUE_E, fill_opacity = 1, stroke_color = m.WHITE, stroke_width = 3 })
    :move_to({ bx, BLOCK_Y, 0 }))
  local f = cos(2 * t)
  if math.abs(f) > 0.05 then
    g:add(m.Arrow({ bx, BLOCK_Y + 0.65, 0 }, { bx + 1.1 * f, BLOCK_Y + 0.65, 0 },
      { buff = 0, color = m.PINK, stroke_width = 5, tip_length = 0.16, max_tip_length_to_length_ratio = 0.5 }))
  end
  return g
end)
local force_label = m.Tex([[\text{force } \cos 2t]], { font_size = 28, color = m.PINK })
force_label:move_to({ 4.2, BLOCK_Y + 0.65, 0 })

local axes = m.Axes({
  x_range = { 0, T_MAX, 1 }, y_range = { -0.3, 0.3, 0.1 }, x_length = 12, y_length = 3.2,
  axis_config = { include_tip = false, stroke_width = 2 },
})
axes:move_to({ 0, -1.85, 0 })
local t_label = m.Tex('t', { font_size = 32, color = T_COLOR }):next_to(axes:c2p(T_MAX, 0), m.RIGHT, 0.15)
local x_label = m.Tex('x(t)', { font_size = 32, color = X_COLOR }):next_to(axes:c2p(0, 0.3), m.RIGHT, 0.15)
local ticks = m.VGroup()
for _, v in ipairs({ -0.2, 0.2 }) do
  ticks:add(m.Tex(m.format_number(v, 1), { font_size = 22, color = m.GREY_B }):next_to(axes:c2p(0, v), m.LEFT, 0.12))
end
for _, v in ipairs({ 4, 8 }) do
  ticks:add(m.Tex(tostring(v), { font_size = 22, color = m.GREY_B }):next_to(axes:c2p(v, 0), m.DOWN, 0.12))
end

local trace = m.always_redraw(function()
  local t1 = clock:get_value() * T_MAX
  local g = m.VGroup()
  if t1 > 0.02 then
    g:add(m.ParametricCurve(function(u) return axes:c2p(u, x_of(u)) end,
      { t_range = { 0, t1 }, samples = math.max(8, math.floor(t1 * 16)), color = X_COLOR, stroke_width = 4 }))
  end
  g:add(m.Dot(axes:c2p(t1, x_of(t1)), { color = X_COLOR, radius = 0.07 }))
  return g
end)

local act1 = m.VGroup(wall, eq_mark, eq_label, force_label, axes, t_label, x_label, ticks)

fixed(ode)
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
scene:play(m.Write(ode), m.Create(wall), { run_time = 1.2 })
fixed(ics)
scene:play(m.FadeIn(ics), m.FadeIn(oscillator), m.Create(eq_mark), m.FadeIn(eq_label), { run_time = 0.8 })
scene:play(m.Create(axes), m.FadeIn(t_label), m.FadeIn(x_label), m.FadeIn(ticks), m.FadeIn(force_label),
  m.FadeIn(trace), { run_time = 1 })
-- 3 - 12: run the clock.
scene:play(m.ChangeValue(clock, 1, { rate_func = m.linear }), { run_time = 9 })
scene:wait(0.5)

------------------------------------------------------------------------------
-- 2. Derivatives become multiplication by s.
scene:play(m.FadeOut(act1), m.FadeOut(oscillator), m.FadeOut(trace), m.FadeOut(ics), { run_time = 0.8 })

local function tex(s, size, color) return m.Tex(s, { font_size = size or 40, color = color }) end
local ft, Fs = tex('f(t)'), tex('F(s)')
local dft, sFs = tex("f'(t)"), tex('sF(s) - f(0)')
ft:move_to({ -3.6, 2.2, 0 }); Fs:move_to({ 2.4, 2.2, 0 })
dft:move_to({ -3.6, 0.2, 0 }); sFs:move_to({ 2.4, 0.2, 0 })
local L1 = m.Arrow({ -2.7, 2.2, 0 }, { 1.4, 2.2, 0 }, { buff = 0, color = m.GREY_A, stroke_width = 4 })
local L2 = m.Arrow({ -2.7, 0.2, 0 }, { 0.6, 0.2, 0 }, { buff = 0, color = m.GREY_A, stroke_width = 4 })
local L1l = tex([[\mathcal{L}]], 34):next_to(L1, m.UP, 0.08)
local L2l = tex([[\mathcal{L}]], 34):next_to(L2, m.UP, 0.08)
local D1 = m.Arrow({ -3.6, 1.75, 0 }, { -3.6, 0.65, 0 }, { buff = 0, color = X_COLOR, stroke_width = 4 })
local D1l = tex([[\tfrac{d}{dt}]], 32, X_COLOR):next_to(D1, m.LEFT, 0.12)
local D2 = m.Arrow({ 2.4, 1.75, 0 }, { 2.4, 0.65, 0 }, { buff = 0, color = S_COLOR, stroke_width = 4 })
local D2l = tex([[\times s,\ -f(0)]], 30, S_COLOR):next_to(D2, m.RIGHT, 0.12)
local diagram = m.VGroup(ft, Fs, dft, sFs, L1, L2, L1l, L2l, D1, D1l, D2, D2l)

local ex1 = tex([[e^{at} \;\longrightarrow\; \frac{1}{s - a}]], 36)
local ex2 = tex([[a e^{at} \;\longrightarrow\; \frac{a}{s - a} = \frac{s}{s - a} - 1]], 36)
local examples = m.VGroup(ex1, ex2):arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT })
examples:move_to({ -0.6, -1.9, 0 })

scene:play(m.FadeIn(ft), m.FadeIn(Fs), m.GrowArrow(L1), m.FadeIn(L1l), { run_time = 1 })
scene:play(m.GrowArrow(D1), m.FadeIn(D1l), m.FadeIn(dft), { run_time = 0.8 })
scene:play(m.GrowArrow(L2), m.FadeIn(L2l), m.GrowArrow(D2), m.FadeIn(D2l), m.FadeIn(sFs), { run_time = 1 })
scene:play(m.Indicate(sFs, { color = S_COLOR }), { run_time = 0.8 })
scene:play(m.FadeIn(ex1, { shift = m.UP * 0.3 }), { run_time = 0.8 })
scene:play(m.FadeIn(ex2, { shift = m.UP * 0.3 }), { run_time = 0.8 })
scene:wait(1.4)

-- The whole equation in the s-domain.
local step1 = tex([[s^2X - s\,x_0 - v_0 + 2\big(sX - x_0\big) + 2X = \frac{s}{s^2 + 4}]], 36)
local step2 = tex([[(s^2 + 2s + 2)\,X(s) = \frac{s}{s^2 + 4}]], 40)
local step3 = tex([[X(s) = \frac{s}{(s^2 + 4)(s^2 + 2s + 2)}]], 44)
local steps = m.VGroup(step1, step2, step3):arrange(m.DOWN, 0.45)
steps:move_to({ 0, -0.3, 0 })
local zero_ic = tex([[x_0 = v_0 = 0]], 30, m.GREY_B):next_to(step1, m.DOWN, 0.12):align_to(step1, m.RIGHT)
scene:play(m.FadeOut(diagram), m.FadeOut(examples), { run_time = 0.7 })
scene:play(m.FadeIn(step1, { shift = m.DOWN * 0.3 }), { run_time = 1 })
scene:play(m.FadeIn(zero_ic), { run_time = 0.5 })
scene:play(m.FadeOut(zero_ic), m.FadeIn(step2, { shift = m.DOWN * 0.3 }), { run_time = 0.9 })
scene:play(m.FadeIn(step3, { shift = m.DOWN * 0.3 }), { run_time = 0.9 })
scene:play(m.Indicate(step3, { color = S_COLOR, scale_factor = 1.05 }), { run_time = 1 })
scene:wait(0.6)

------------------------------------------------------------------------------
-- 3. X(s) over the s-plane: four poles.
local function X_of(sr, si)
  -- s / ((s^2 + 4)(s^2 + 2s + 2)) for s = sr + i si.
  local ar, ai = sr * sr - si * si + 4, 2 * sr * si
  local br, bi = sr * sr - si * si + 2 * sr + 2, 2 * sr * si + 2 * si
  local dr, di = ar * br - ai * bi, ar * bi + ai * br
  local d2 = dr * dr + di * di
  if d2 < 1e-24 then return 1e6, 0 end
  return (sr * dr + si * di) / d2, (si * dr - sr * di) / d2
end
local H_CAP, H_GAIN = 3.2, 9
local function height(sr, si)
  local re, im = X_of(sr, si)
  local a = sqrt(re * re + im * im)
  return H_CAP * math.tanh(H_GAIN * a / H_CAP)
end
local function hue_rgb(h)
  -- A soft hue wheel (saturation 0.55, lightness 0.55), h in turns.
  local function f(n)
    local k = (n + h * 12) % 12
    return 0.55 - 0.55 * 0.45 * math.max(-1, math.min(k - 3, 9 - k, 1))
  end
  return { f(0), f(8), f(4) }
end

local s_plane = m.NumberPlane({
  x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, x_length = 6, y_length = 6,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.5 },
})
local s_ticks = m.VGroup()
for _, v in ipairs({ -2, -1, 1, 2 }) do
  s_ticks:add(m.Tex(tostring(v), { font_size = 22, color = m.GREY_B }):next_to(s_plane:c2p(v, 0), m.DR, 0.06))
  s_ticks:add(m.Tex(tostring(v) .. 'i', { font_size = 22, color = m.GREY_B }):next_to(s_plane:c2p(0, v), m.LEFT, 0.08))
end
s_ticks:set_z(0.03)
local s_group = m.VGroup(s_plane, s_ticks)

local surface = m.Surface(function(u, v)
  return { u, v, height(u, v) }
end, { u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = { 90, 90 }, color = m.BLUE_D, opacity = 0.8 })
local function phase_color(p)
  local re, im = X_of(p[1], p[2])
  return hue_rgb((atan2(im, re) / (2 * PI)) % 1)
end
surface:set_color_by_function(phase_color)
-- The same colours laid flat: the phase of X(s), all hues meeting at each pole.
local flat = m.Surface(function(u, v) return { u, v, 0.01 } end,
  { u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = { 90, 90 }, color = m.BLUE_D, opacity = 0.55 })
flat:set_color_by_function(phase_color)

local x_hud = boxed(tex([[X(s) = \frac{s}{(s^2 + 4)(s^2 + 2s + 2)}]], 34))
x_hud:to_corner(m.UL, 0.3)
local height_hud = boxed(tex([[\text{height} = |X(s)|]], 28, m.GREY_A))
height_hud:next_to(x_hud, m.DOWN, 0.15):align_to(x_hud, m.LEFT)

scene:play(m.FadeOut(steps), m.FadeOut(ode), { run_time = 0.7 })
fixed(x_hud, height_hud)
scene:play(m.Create(s_plane, { lag_ratio = 0.02 }), m.FadeIn(s_ticks), m.FadeIn(x_hud), { run_time = 1.2 })
scene:move_camera({ phi = 64 * m.DEGREES, theta = -70 * m.DEGREES, zoom = 0.95, focus = { 0, 0, 1.0 }, run_time = 2.5,
  added_anims = { m.FadeIn(surface), m.FadeIn(height_hud) } })
scene:begin_ambient_camera_rotation(0.09)
scene:wait(6)
scene:stop_ambient_camera_rotation()

-- Look straight down on the poles.
local poles = {
  { -1, 1, X_COLOR, '-1 + i' }, { -1, -1, X_COLOR, '-1 - i' },
  { 0, 2, S_COLOR, '2i' }, { 0, -2, S_COLOR, '-2i' },
}
local pole_dots, pole_labels = m.VGroup(), m.VGroup()
for _, p in ipairs(poles) do
  pole_dots:add(m.Dot(s_plane:c2p(p[1], p[2]), { color = p[3], radius = 0.11 }):set_z(0.05))
  local label = m.Tex(p[4], { font_size = 30, color = p[3] })
    :next_to(s_plane:c2p(p[1], p[2]), p[1] < 0 and m.LEFT or m.RIGHT, 0.18)
  -- Backing and text at separate heights over the flat surface (no z-fighting).
  local back = m.Rectangle({ width = label:get_width() + 0.12, height = label:get_height() + 0.12,
    fill_color = m.BLACK, fill_opacity = 0.75, stroke_width = 0 }):move_to(label:get_center())
  pole_labels:add(m.VGroup(back:set_z(0.04), label:set_z(0.08)))
end
local roots_hud = boxed(m.VGroup(
  tex([[s^2 + 4 = 0:\ s = \pm 2i]], 26, S_COLOR),
  tex([[s^2 + 2s + 2 = 0:\ s = -1 \pm i]], 26, X_COLOR)
):arrange(m.DOWN, 0.12, { aligned_edge = m.LEFT }))
roots_hud:to_corner(m.UR, 0.3)
fixed(roots_hud)
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 }, run_time = 2.5,
  added_anims = { m.Transform(surface, flat), m.FadeOut(height_hud) } })
scene:play(m.FadeIn(pole_dots, { scale = 0.3 }), m.FadeIn(pole_labels), m.FadeIn(roots_hud), { run_time = 1 })
scene:wait(2)

------------------------------------------------------------------------------
-- 4. Back to time: each pole pair is one part of x(t).
local plane_group = m.VGroup(s_group, pole_dots, pole_labels)
scene:play(m.FadeOut(surface), m.FadeOut(roots_hud), m.FadeOut(x_hud), { run_time = 0.7 })
scene:play(plane_group:animate():scale(0.66):move_to({ -4.75, -0.55, 0 }), { run_time = 1.2 })

local axes2 = m.Axes({
  x_range = { 0, 10, 1 }, y_range = { -0.3, 0.3, 0.1 }, x_length = 8, y_length = 4.2,
  axis_config = { include_tip = false, stroke_width = 2 },
})
axes2:move_to({ 2.7, -0.55, 0 })
local t2_label = m.Tex('t', { font_size = 30, color = T_COLOR }):next_to(axes2:c2p(10, 0), m.DR, 0.1)
local pfd = boxed(tex([[X(s) = \frac{1}{10}\Big(\frac{4 - s}{s^2 + 4} + \frac{s - 2}{(s + 1)^2 + 1}\Big)]], 34))
pfd:to_edge(m.UP, 0.25)
local xt = boxed(m.VGroup(
  tex([[x(t) = \textcolor{#FFFF00}{\tfrac{2\sin 2t - \cos 2t}{10}}]] ..
    [[ + \textcolor{#5CD0B3}{e^{-t}\,\tfrac{\cos t - 3\sin t}{10}}]], 34)
))
xt:next_to(pfd, m.DOWN, 0.2)
fixed(pfd, xt)

local function curve(f, color, width)
  return axes2:plot(f, { x_range = { 0, 10 }, samples = 220, color = color, stroke_width = width })
end
local steady_curve = curve(steady, S_COLOR, 3.5)
local transient_curve = curve(transient, X_COLOR, 3.5)
local sum_curve = curve(x_of, m.WHITE, 5)
local link1 = m.DashedLine(pole_dots[3]:get_center(), axes2:c2p(0.6, 0.27),
  { color = S_COLOR, stroke_width = 2, stroke_opacity = 0.7 })
local link2 = m.DashedLine(pole_dots[1]:get_center(), axes2:c2p(0.6, -0.27),
  { color = X_COLOR, stroke_width = 2, stroke_opacity = 0.7 })

scene:play(m.FadeIn(pfd), m.Create(axes2), m.FadeIn(t2_label), { run_time = 1 })
scene:play(m.Create(link2), m.Create(transient_curve), { run_time = 1.6 })
scene:play(m.Create(link1), m.Create(steady_curve), { run_time = 1.8 })
scene:play(m.FadeIn(xt), m.FadeOut(link1), m.FadeOut(link2), { run_time = 0.8 })
scene:play(m.Create(sum_curve), { run_time = 2 })
scene:wait(2.5)

scene:install()
