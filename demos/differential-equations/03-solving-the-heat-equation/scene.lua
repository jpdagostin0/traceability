-- Solving the heat equation
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3" (scenes in
-- _2019/diffyq/part3/temperature_graphs.py, discrete_case.py and
-- wordy_scenes.py, github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A rod on [0, pi] with alpha = 1. Four parts:
--  1. cos x and cos 2x decay in place, with arrows showing dT/dt = -k^2 T;
--     on the same clock the k = 2 wave fades four times as fast.
--  2. Boundary conditions: sin x e^{-t} (ends held at 0) next to the true
--     insulated rod starting from sin x, whose ends flatten at once and
--     which settles at the average 2/pi.
--  3. Linearity: the surfaces cos x e^{-t} and 1/2 cos 3x e^{-9t} over the
--     (x, t) plane, and their sum.
--  4. The step (two rods at 1 and -1) built from cosines, then evolved.

local m = require 'manim'
local PI = math.pi
local cos, sin, exp, abs, floor, min, max = math.cos, math.sin, math.exp, math.abs, math.floor, math.min, math.max

local scene = m.ThreeDScene({
  title = 'Solving the heat equation',
  fit = 'contain', frame_width = 10.5, frame_height = 10,
})
scene:describe('Temperature graphs along a rod decay: cosine waves shrink in place, a sine bump flattens at '
  .. 'insulated ends, two wave surfaces over position and time add up, and a step built from cosines smooths out.')

-- Scene coordinates (manim): x across, y = time (into the screen), z = temperature.
local XS = 8 / PI
local function X(x) return -4 + XS * x end

-- Colours of the waves.
local C1, C2, C3, CSUM = m.BLUE_C, m.YELLOW, m.TEAL_C, m.GREEN_C

---------------------------------------------------------------------------
-- Static pieces: axes in the x-z plane at height z0 (T scaled by zs).
local function side_axes(z0, zs, opts)
  opts = opts or {}
  local g = m.VGroup()
  g:add(m.Line({ X(0), 0, z0 }, { X(PI) + 0.4, 0, z0 }, { color = m.GREY_B, stroke_width = 2 }))
  g:add(m.Line({ X(0), 0, z0 - zs * (opts.lo or 1.2) }, { X(0), 0, z0 + zs * (opts.hi or 1.25) },
    { color = m.GREY_B, stroke_width = 2 }))
  for _, v in ipairs(opts.ticks or { -1, 1 }) do
    g:add(m.Line({ X(0) - 0.1, 0, z0 + zs * v }, { X(0) + 0.1, 0, z0 + zs * v }, { color = m.GREY_B, stroke_width = 2 }))
    g:add(m.Tex(tostring(v), { font_size = 26 }):move_to({ X(0) - 0.42, 0, z0 + zs * v }))
  end
  g:add(m.Tex('\\pi', { font_size = 28 }):move_to({ X(PI), 0, z0 - 0.32 }))
  g:add(m.Tex('x', { font_size = 30 }):move_to({ X(PI) + 0.65, 0, z0 }))
  return g
end

local function hud(tex, size)
  return m.Tex(tex, { font_size = size or 34 })
end

local function fixed(...)
  scene:add_fixed_in_frame_mobjects(...)
  scene:remove(...)
end

---------------------------------------------------------------------------
-- Part 1: cos x and cos 2x on one clock.
local A1_Z, A2_Z, A_ZS = 1.4, -2.4, 1.25
local axes_a1 = side_axes(A1_Z, A_ZS)
local axes_a2 = side_axes(A2_Z, A_ZS)
local lab_a1 = m.Tex('\\cos x \\, e^{-\\alpha t}', { font_size = 32, color = C1 }):move_to({ X(PI) - 1.1, 0, A1_Z + 0.75 })
local lab_a2 = m.Tex('\\cos 2x \\, e^{-4\\alpha t}', { font_size = 32, color = C2 }):move_to({ X(PI) - 1.3, 0, A2_Z - 0.75 })
local hud_a = hud('\\frac{\\partial^2}{\\partial x^2} \\cos kx = -k^2 \\cos kx')
hud_a:to_edge(m.UP, 0.3)

-- Part 2: sine start, insulated vs fixed ends.
local B_Z, B_ZS = -0.6, 2.6
local axes_b = side_axes(B_Z, B_ZS, { lo = 0.3, hi = 1.3, ticks = { 1 } })
local hud_b = hud('\\text{insulated ends: } \\frac{\\partial T}{\\partial x} = 0')
hud_b:to_edge(m.UP, 0.3)
local key_b = m.VGroup(
  m.Tex('\\sin x \\, e^{-\\alpha t}', { font_size = 30, color = m.GREY_B }),
  m.Tex('\\text{insulated rod}', { font_size = 30, color = m.ORANGE })
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT })
key_b:to_edge(m.DOWN, 0.5)
local avg_line_b = m.DashedLine({ X(0), 0, B_Z + B_ZS * 2 / PI }, { X(PI), 0, B_Z + B_ZS * 2 / PI },
  { color = m.ORANGE, stroke_width = 2 })
local avg_lab_b = m.Tex('2/\\pi', { font_size = 28, color = m.ORANGE }):move_to({ X(PI) + 0.25, 0, B_Z + B_ZS * 2 / PI + 0.4 })

-- Part 3: surfaces over the (x, t) plane.
local T_MAX, YS, S_ZS = 1.5, 3, 1.4
local function Y(t) return YS * t end
local function surf(fn, color)
  return m.Surface(function(u, v) return { X(u), Y(v), S_ZS * fn(u, v) } end,
    { u_range = { 0, PI }, v_range = { 0, T_MAX }, resolution = { 56, 40 }, color = color, opacity = 0.75 })
end
local f1 = function(x, t) return cos(x) * exp(-t) end
local f2 = function(x, t) return 0.5 * cos(3 * x) * exp(-9 * t) end
local s1, s2 = surf(f1, C1), surf(f2, C2)
local ssum = surf(function(x, t) return f1(x, t) + f2(x, t) end, CSUM)
local axes_c = m.VGroup(
  m.Arrow3D({ X(0), 0, 0 }, { X(PI) + 0.6, 0, 0 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 }),
  m.Arrow3D({ X(0), 0, 0 }, { X(0), Y(T_MAX) + 0.6, 0 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 }),
  m.Arrow3D({ X(0), 0, -S_ZS * 1.6 }, { X(0), 0, S_ZS * 1.7 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 }),
  m.Tex('x', { font_size = 36 }):move_to({ X(PI) + 0.95, 0, 0 }),
  m.Tex('t', { font_size = 40, color = m.YELLOW }):move_to({ X(0), Y(T_MAX) + 1, 0 }),
  m.Tex('T', { font_size = 36, color = m.RED_C }):move_to({ X(0), 0, S_ZS * 1.7 + 0.4 })
)
local hud_c1 = hud('\\textcolor{#58C4DD}{\\cos x\\, e^{-\\alpha t}}', 32)
local hud_c2 = hud('\\textcolor{#58C4DD}{\\cos x\\, e^{-\\alpha t}} \\;\\;'
  .. '\\textcolor{#FFFF00}{\\tfrac12 \\cos 3x\\, e^{-9\\alpha t}}', 32)
local hud_c3 = hud('\\textcolor{#83C167}{\\cos x\\, e^{-\\alpha t} + \\tfrac12 \\cos 3x\\, e^{-9\\alpha t}}', 32)
for _, h in ipairs({ hud_c1, hud_c2, hud_c3 }) do h:to_edge(m.UP, 0.3) end

-- Part 4: the step from cosines.
local D_Z, D_ZS = 0, 2.2
local axes_d = side_axes(D_Z, D_ZS)
local hud_d = hud('\\frac{4}{\\pi}\\Big(\\cos x - \\frac{\\cos 3x}{3} + \\frac{\\cos 5x}{5} - \\cdots\\Big)', 32)
hud_d:to_edge(m.UP, 0.3)

---------------------------------------------------------------------------
-- Trackers the drawing reads.
local show_a, clock_a, arrows_a = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
local show_b, clock_b = m.ValueTracker(0), m.ValueTracker(0)
local slice_c = m.ValueTracker(0)
local show_d, terms_d, clock_d = m.ValueTracker(0), m.ValueTracker(1), m.ValueTracker(0)

local SIDE = { phi = 90 * m.DEGREES, theta = -90 * m.DEGREES, zoom = 0.85, focus = { 0.2, 0, 0 } }
scene:set_camera_orientation(SIDE)

-- Part 1 (0 - 12 s).
fixed(hud_a)
scene:play(m.Create(axes_a1), m.Create(axes_a2), m.Write(hud_a), m.ChangeValue(show_a, 1), { run_time = 2 })
scene:play(m.Write(lab_a1), m.Write(lab_a2), m.ChangeValue(arrows_a, 1), { run_time = 1 })
scene:play(m.ChangeValue(clock_a, 1.5, { rate_func = m.linear }), { run_time = 7 })
scene:wait(0.5)
scene:play(m.FadeOut(axes_a1), m.FadeOut(axes_a2), m.FadeOut(lab_a1), m.FadeOut(lab_a2), m.FadeOut(hud_a),
  m.ChangeValue(show_a, 0), m.ChangeValue(arrows_a, 0), { run_time = 1 })

-- Part 2 (12 - 25 s).
fixed(hud_b, key_b)
scene:play(m.Create(axes_b), m.Write(hud_b), m.FadeIn(key_b), m.ChangeValue(show_b, 1), { run_time = 2 })
scene:wait(0.5)
scene:play(m.ChangeValue(clock_b, 1.5, { rate_func = function(a) return a * a end }), { run_time = 8 })
scene:play(m.Create(avg_line_b), m.Write(avg_lab_b), { run_time = 1 })
scene:wait(1)
scene:play(m.FadeOut(axes_b), m.FadeOut(hud_b), m.FadeOut(key_b), m.FadeOut(avg_line_b), m.FadeOut(avg_lab_b),
  m.ChangeValue(show_b, 0), { run_time = 1 })

-- Part 3 (25 - 42 s).
local TILT = { phi = 68 * m.DEGREES, theta = -58 * m.DEGREES, zoom = 0.66, focus = { 0, Y(T_MAX) / 2, -0.3 } }
fixed(hud_c1)
scene:move_camera({ phi = TILT.phi, theta = TILT.theta, zoom = TILT.zoom, focus = TILT.focus, run_time = 2.5,
  added_anims = { m.Create(axes_c), m.Write(hud_c1) } })
scene:play(m.Create(s1), { run_time = 2 })
scene:play(m.ChangeValue(slice_c, 1, { rate_func = m.linear }), { run_time = 2.5 })
fixed(hud_c2)
local SLICE_2 = scene:duration()
scene:play(m.FadeTransform(hud_c1, hud_c2), m.FadeIn(s2), s1:animate():set_fill(C1, 0.12),
  m.ChangeValue(slice_c, 0), { run_time = 1.5 })
scene:play(m.ChangeValue(slice_c, 1, { rate_func = m.linear }), { run_time = 2.5 })
fixed(hud_c3)
local SLICE_3 = scene:duration()
scene:play(m.FadeTransform(hud_c2, hud_c3), m.Transform(s2, ssum), m.FadeOut(s1), m.ChangeValue(slice_c, 0),
  { run_time = 2 })
scene:begin_ambient_camera_rotation(0.06)
scene:play(m.ChangeValue(slice_c, 1, { rate_func = m.linear }), { run_time = 3 })
scene:stop_ambient_camera_rotation()
scene:play(m.FadeOut(s2), m.FadeOut(axes_c), m.FadeOut(hud_c3), m.ChangeValue(slice_c, 0), { run_time = 1 })

-- Part 4 (42 - 60 s).
fixed(hud_d)
scene:move_camera({ phi = SIDE.phi, theta = SIDE.theta, zoom = SIDE.zoom, focus = SIDE.focus, run_time = 2,
  added_anims = { m.Create(axes_d), m.Write(hud_d), m.ChangeValue(show_d, 1) } })
scene:play(m.ChangeValue(terms_d, 12, { rate_func = m.linear }), { run_time = 7 })
scene:wait(0.5)
scene:play(m.ChangeValue(clock_d, 1, { rate_func = function(a) return a * a end }), { run_time = 7 })
scene:wait(1)

scene:install()

---------------------------------------------------------------------------
-- Drawing of the moving curves, in manim coordinates mapped to the world.
local SAMPLES = 120

local function graph(fn, z0, zs)
  local pts = {}
  for k = 0, SAMPLES do
    local x = PI * k / SAMPLES
    pts[#pts + 1] = { X(x), 0, z0 + zs * fn(x) }
  end
  return pts
end

local function dashed(pl, pts, opts)
  -- Every other run of four segments.
  for k = 1, #pts - 4, 8 do
    local run = {}
    for j = k, min(k + 4, #pts) do run[#run + 1] = pts[j] end
    pl:polyline(run, opts)
  end
end

-- Insulated rod from sin x: 2/pi - 4/pi sum cos(2 m x) e^{-4 m^2 t} / (4 m^2 - 1).
local B_TERMS = 40
local function insulated_sine(x, t)
  if t <= 0 then return sin(x) end
  local s = 2 / PI
  for mm = 1, B_TERMS do
    local d = exp(-4 * mm * mm * t)
    if d < 1e-7 then break end
    s = s - 4 / PI * cos(2 * mm * x) * d / (4 * mm * mm - 1)
  end
  return s
end

-- Step: 4/pi sum over odd n of (-1)^((n-1)/2) cos(n x) / n, partial sums blended.
local function step_partial(count, x, t)
  local s = 0
  for j = 1, count do
    local n = 2 * j - 1
    local sign = (j % 2 == 1) and 1 or -1
    s = s + sign * 4 / (PI * n) * cos(n * x) * exp(-n * n * t)
  end
  return s
end

local function step_exact(x)
  if abs(x - PI / 2) < 1e-9 then return 0 end
  return x < PI / 2 and 1 or -1
end

local function wave_arrows(pl, k, amp, z0, zs, opacity, color)
  for j = 1, 15 do
    local x = PI * (j - 0.5) / 15
    local T = amp * cos(k * x)
    local dT = -0.6 * k * k * T
    if abs(dT) > 0.05 then
      pl:arrow(X(x), -0.05, z0 + zs * T, X(x), -0.05, z0 + zs * T + zs * dT,
        { color = color, width = 0.045, opacity = opacity, tipLength = 0.16, style = 'flat' })
    end
  end
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local now = pipeline.timeline.getTime()
  local sa, ca, aa, sb, cb, sc, sd, nd, cd = scene:evaluate(now, function()
    return show_a:get_value(), clock_a:get_value(), arrows_a:get_value(), show_b:get_value(), clock_b:get_value(),
      slice_c:get_value(), show_d:get_value(), terms_d:get_value(), clock_d:get_value()
  end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  if sa > 0.01 then
    local a1, a2 = exp(-ca), exp(-4 * ca)
    pl:polyline(graph(function(x) return a1 * cos(x) end, A1_Z, A_ZS), { color = C1, width = 0.06, opacity = sa, style = 'flat' })
    pl:polyline(graph(function(x) return a2 * cos(2 * x) end, A2_Z, A_ZS), { color = C2, width = 0.06, opacity = sa, style = 'flat' })
    if aa > 0.01 then
      wave_arrows(pl, 1, a1, A1_Z, A_ZS, aa * sa, m.RED_C)
      wave_arrows(pl, 2, a2, A2_Z, A_ZS, aa * sa, m.RED_C)
    end
    -- Amplitude readouts on the right edge.
    pl:dot(X(0), -0.05, A1_Z + A_ZS * a1, { radius = 0.08, color = C1, opacity = sa, style = 'flat' })
    pl:dot(X(0), -0.05, A2_Z + A_ZS * a2, { radius = 0.08, color = C2, opacity = sa, style = 'flat' })
  end
  if sb > 0.01 then
    local t = cb
    local ideal = graph(function(x) return sin(x) * exp(-t) end, B_Z, B_ZS)
    dashed(pl, ideal, { color = m.GREY_B, width = 0.05, opacity = sb, style = 'flat' })
    local real = graph(function(x) return insulated_sine(x, t) end, B_Z, B_ZS)
    pl:polyline(real, { color = m.ORANGE, width = 0.07, opacity = sb, style = 'flat' })
    if t > 0.004 then
      -- Flat tangents at the insulated ends.
      for _, x in ipairs({ 0, PI }) do
        local z = B_Z + B_ZS * insulated_sine(x, t)
        pl:line(X(x) - 0.45, -0.05, z, X(x) + 0.45, -0.05, z, { color = m.WHITE, width = 0.035, opacity = sb, style = 'flat' })
      end
    end
  end
  if sc > 0.001 and sc < 0.999 then
    local t = sc * T_MAX
    local fn
    -- The slice follows whichever surface is current.
    if now < SLICE_2 then fn = f1 elseif now < SLICE_3 then fn = f2 else fn = function(x, tt) return f1(x, tt) + f2(x, tt) end end
    local pts = {}
    for k = 0, SAMPLES do
      local x = PI * k / SAMPLES
      pts[#pts + 1] = { X(x), Y(t), S_ZS * fn(x, t) }
    end
    pl:polyline(pts, { color = m.WHITE, width = 0.05, opacity = 1 })
  end
  if sd > 0.01 then
    local count = floor(nd)
    local frac = nd - count
    local t = cd * 0.6
    local fn
    if t > 0 then
      fn = function(x) return step_partial(40, x, t) end
    else
      fn = function(x) return (1 - frac) * step_partial(count, x, 0) + frac * step_partial(count + 1, x, 0) end
    end
    if t == 0 then
      dashed(pl, graph(step_exact, D_Z, D_ZS), { color = m.GREY_B, width = 0.04, opacity = sd, style = 'flat' })
    end
    pl:polyline(graph(fn, D_Z, D_ZS), { color = m.YELLOW, width = 0.06, opacity = sd, style = 'flat' })
    -- The rod, coloured by temperature.
    local N = 48
    for k = 0, N - 1 do
      local x0, x1 = PI * k / N, PI * (k + 1) / N
      local v = max(-1, min(1, fn((x0 + x1) / 2)))
      local col = m.interpolate_color(m.BLUE_E, m.RED_C, (v + 1) / 2)
      pl:line(X(x0), 0, D_Z - 3.1, X(x1), 0, D_Z - 3.1, { color = col, width = 0.35, opacity = sd, style = 'flat' })
    end
    local label = t > 0 and string.format('t = %.2f', t) or string.format('%d\\text{ terms}', min(12, count))
    pl:text(X(PI) - 0.6, -0.05, D_Z + D_ZS * 1.25, '$' .. label .. '$', { size = 0.42, color = m.YELLOW, opacity = sd })
  end
  pl:pop()
end
