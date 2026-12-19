-- But what is a partial differential equation?
--
-- Adapted from 3Blue1Brown's "But what is a partial differential equation?
-- | DE2" (scenes in _2019/diffyq/part2/heat_equation.py and
-- wordy_scenes.py, github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A rod on [0, pi] with insulated ends starts in three pieces at 90, 20 and
-- 40 degrees (average 45). First it is 8 cells, each warming or cooling at a
-- rate kappa times (left + right - 2 self), drawn as arrows; three
-- neighbours show that rate as the gap between a cell and its neighbours'
-- average. Then the cells shrink (8, 16, 64) with kappa = alpha / dx^2 and
-- the profile evolves under the heat equation (alpha = 1). Finally the
-- camera tilts so that T(x, t) stands as a surface over the (x, t) plane,
-- with a slice at fixed t and one at fixed x sweeping across it.
--
-- Every rod is solved exactly in the eigenvectors of its discrete
-- Laplacian (cosines with mirrored ends), so a frame only sums modes.

local m = require 'manim'
local PI = math.pi

local scene = m.ThreeDScene({ title = 'But what is a partial differential equation?', frame_width = 10,
  frame_height = 10, fit = 'contain' })

local HOT, COLD, WARM = 90, 20, 40
local function initial(x)
  if x < PI / 4 then return HOT end
  if x < 5 * PI / 8 then return COLD end
  return WARM
end

-- Scene coordinates: x across, t into the screen (y), temperature up (z).
local T_MAX = 1.2
local XS, TS = 8.4 / PI, 3.6
local function X(x) return -4.2 + XS * x end
local function Y(t) return TS * t end
local function Z(T) return -1.75 + 0.035 * T end
local ROD_Z = -2.35

local HEAT = { m.BLUE_E, m.BLUE_C, m.TEAL_C, m.YELLOW_C, m.ORANGE, m.RED_C }
local function heat_color(T)
  local r = math.max(0, math.min(0.999, (T - 20) / 70)) * (#HEAT - 1)
  local i = math.floor(r)
  return m.interpolate_color(HEAT[i + 1], HEAT[i + 2], r - i)
end

-- Rods of N cells ------------------------------------------------------------
-- Cell i covers [(i-1) dx, i dx] with its temperature at the centre x_i.
-- With mirrored ends the second difference has eigenvectors cos(k x_i) and
-- eigenvalues -4 sin^2(k dx / 2); times alpha / dx^2 they decay like
-- exp(-(4 / dx^2) sin^2(k dx / 2) t), close to exp(-k^2 t) for small k.
local function make_rod(N)
  local dx = PI / N
  local rod = { N = N, dx = dx, x = {}, cos = {}, c = {}, rate = {} }
  local T0 = {}
  for i = 1, N do
    rod.x[i] = (i - 0.5) * dx
    T0[i] = initial(rod.x[i])
  end
  for k = 0, N - 1 do
    local row, s = {}, 0
    for i = 1, N do
      row[i] = math.cos(k * rod.x[i])
      s = s + T0[i] * row[i]
    end
    rod.cos[k] = row
    rod.c[k] = (k == 0 and 1 or 2) * s / N
    rod.rate[k] = 4 / (dx * dx) * math.sin(k * dx / 2) ^ 2
  end
  return rod
end
--- Temperatures and their rates of change at time t.
local function rod_state(rod, t)
  local T, dT = {}, {}
  for i = 1, rod.N do T[i], dT[i] = 0, 0 end
  for k = 0, rod.N - 1 do
    local a = rod.c[k] * math.exp(-rod.rate[k] * t)
    if math.abs(a) > 1e-9 then
      local row, r = rod.cos[k], rod.rate[k]
      for i = 1, rod.N do
        T[i] = T[i] + a * row[i]
        dT[i] = dT[i] - r * a * row[i]
      end
    end
  end
  return T, dT
end
local RODS = { make_rod(8), make_rod(16), make_rod(64) }

-- The continuous solution, a cosine series, for the surface.
local TERMS = 80
local coeff = {}
for k = 1, TERMS do
  coeff[k] = 2 / (PI * k) * ((HOT - COLD) * math.sin(k * PI / 4) + (COLD - WARM) * math.sin(5 * k * PI / 8))
end
local MEAN = (HOT * 2 + COLD * 3 + WARM * 3) / 8
local function temp(x, t)
  local s = MEAN
  for k = 1, TERMS do s = s + coeff[k] * math.cos(k * x) * math.exp(-k * k * t) end
  return s
end

-- Mobjects ------------------------------------------------------------------

local x_axis = m.Arrow3D({ X(0), 0, Z(0) }, { X(PI) + 0.5, 0, Z(0) }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local T_axis = m.Arrow3D({ X(0), 0, Z(0) }, { X(0), 0, Z(100) + 0.3 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local t_axis = m.Arrow3D({ X(0), 0, Z(0) }, { X(0), Y(T_MAX) + 0.5, Z(0) }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local x_label = m.Tex('x', { font_size = 40 }):move_to({ X(PI) + 0.85, 0, Z(0) })
local T_label = m.Tex('T', { font_size = 40, color = m.RED_C }):move_to({ X(0) + 0.35, 0, Z(100) + 0.35 })
local t_label = m.Tex('t', { font_size = 56, color = m.YELLOW }):move_to({ X(0), Y(T_MAX) + 0.9, Z(0) })
local ticks = m.VGroup()
for _, v in ipairs({ 50, 100 }) do
  ticks:add(m.Line({ X(0) - 0.1, 0, Z(v) }, { X(0) + 0.1, 0, Z(v) }, { color = m.GREY_B, stroke_width = 2 }))
  ticks:add(m.Tex(v .. '^\\circ', { font_size = 28 }):move_to({ X(0) - 0.55, 0, Z(v) }))
end
ticks:add(m.Tex('\\pi', { font_size = 30 }):move_to({ X(PI), 0, Z(0) - 0.3 }))
ticks:add(m.Tex('0', { font_size = 28 }):move_to({ X(0), 0, Z(0) - 0.3 }))
local axes = m.VGroup(x_axis, T_axis, x_label, T_label, ticks)

local surface = m.Surface(function(u, v)
  return { X(u), Y(v), Z(temp(u, math.max(v, 0.004))) }
end, { u_range = { 0, PI }, v_range = { 0, T_MAX }, resolution = { 72, 48 }, opacity = 0.75 })
surface:set_color_by_function(function(p) return heat_color((p[3] + 1.75) / 0.035) end)
local slices = m.VGroup()
for _, t in ipairs({ 0.02, 0.08, 0.2, 0.45, 0.9 }) do
  slices:add(m.ParametricCurve(function(x) return { X(x), Y(t), Z(temp(x, t)) } end,
    { t_range = { 0, PI }, samples = 100, color = m.GREY_A, stroke_width = 1.5 }))
end

local discrete_eq = m.Tex('\\frac{dT_i}{dt} = \\kappa\\,\\big(T_{i-1} - 2T_i + T_{i+1}\\big)', { font_size = 36 })
discrete_eq:move_to({ 0, 4.3, 0 })
local scaled_eq = m.Tex('\\frac{dT_i}{dt} = \\alpha\\,\\frac{T_{i-1} - 2T_i + T_{i+1}}{(\\Delta x)^2}', { font_size = 36 })
scaled_eq:move_to({ 0, 4.2, 0 })
local heat_eq = m.Tex('\\frac{\\partial T}{\\partial t} = \\alpha\\,\\frac{\\partial^2 T}{\\partial x^2}', { font_size = 40 })
heat_eq:move_to({ 0, 4.2, 0 })
local n_labels = {}
for s, rod in ipairs(RODS) do
  n_labels[s] = m.Tex('N = ' .. rod.N, { font_size = 30, color = m.GREY_A }):move_to({ 3.6, 3.3, 0 })
end
local slice_t_label = m.Tex('t \\text{ fixed}', { font_size = 30, color = m.YELLOW }):move_to({ -3.4, 3.4, 0 })
local slice_x_label = m.Tex('x \\text{ fixed}', { font_size = 30, color = m.BLUE_B }):move_to({ -3.4, 2.85, 0 })

-- Timeline ------------------------------------------------------------------

local stage, shown, arrows, triple = m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
local clock, sweep, xslice = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
local function fixed(...)
  scene:add_fixed_in_frame_mobjects(...)
  scene:remove(...)
end

local SIDE = { phi = 90 * m.DEGREES, theta = -90 * m.DEGREES, zoom = 0.92, focus = { 0.2, 0, 0.15 } }
scene:set_camera_orientation(SIDE)
fixed(discrete_eq, n_labels[1])
scene:play(m.Create(axes), m.Write(discrete_eq), m.FadeIn(n_labels[1]), m.ChangeValue(shown, 1), { run_time = 2 })
scene:play(m.ChangeValue(arrows, 1), { run_time = 1 })
scene:play(m.ChangeValue(triple, 1), { run_time = 1 })
scene:wait(2.5)
-- Physical time 0 to 0.12 (the clock runs over [0, 1] = [0, T_MAX]).
scene:play(m.ChangeValue(clock, 0.1, { rate_func = m.linear }), { run_time = 5 })
scene:play(m.ChangeValue(triple, 0), { run_time = 0.8 })
-- Finer cells, back to the start.
fixed(scaled_eq, n_labels[2])
scene:play(m.FadeTransform(discrete_eq, scaled_eq), m.FadeTransform(n_labels[1], n_labels[2]),
  m.ChangeValue(stage, 2), m.ChangeValue(clock, 0), { run_time = 2 })
fixed(n_labels[3])
scene:play(m.FadeTransform(n_labels[2], n_labels[3]), m.ChangeValue(stage, 3), { run_time = 1.5 })
fixed(heat_eq)
scene:play(m.FadeTransform(scaled_eq, heat_eq), m.FadeOut(n_labels[3]), { run_time = 1.5 })
-- Slow at first, when the profile changes fastest: physical time grows
-- exponentially, from 0 to T_MAX.
local function early(a) return (math.exp(4 * a) - 1) / (math.exp(4) - 1) end
scene:play(m.ChangeValue(clock, 1, { rate_func = early }), { run_time = 9 })
scene:wait(0.5)
scene:play(m.ChangeValue(arrows, 0), m.ChangeValue(shown, 0), m.ChangeValue(clock, 0), { run_time = 1 })
-- Time as a direction.
scene:move_camera({ phi = 60 * m.DEGREES, theta = -100 * m.DEGREES, zoom = 0.78, focus = { -0.5, Y(T_MAX) / 2, -0.2 },
  run_time = 3, added_anims = { m.Create(t_axis), m.Write(t_label) } })
scene:play(m.Create(surface), m.Create(slices, { lag_ratio = 0.1 }), { run_time = 2 })
fixed(slice_t_label, slice_x_label)
scene:play(m.FadeIn(slice_t_label), m.FadeIn(slice_x_label), m.ChangeValue(xslice, 1), { run_time = 1 })
scene:begin_ambient_camera_rotation(0.04)
scene:play(m.ChangeValue(sweep, 1, { rate_func = m.linear }), { run_time = 8 })
scene:wait(1)
scene:stop_ambient_camera_rotation()

scene:install()

-- Drawing -------------------------------------------------------------------

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

local function draw_rod_cells(pl, rod, T, opacity)
  for i = 1, rod.N do
    local x0, x1 = (i - 1) * rod.dx, i * rod.dx
    pl:line(X(x0), 0, ROD_Z, X(x1), 0, ROD_Z, { color = heat_color(T[i]), width = 0.35, opacity = opacity, style = 'flat' })
  end
end

local ARROW_SCALE = 0.004   -- scene units per (degree per unit time)
local function draw_discrete(pl, rod, t, opacity, arrow_opacity, as_curve)
  local T, dT = rod_state(rod, t)
  draw_rod_cells(pl, rod, T, opacity)
  if as_curve then
    local pts = { { X(0), -0.02, Z(T[1]) } }
    for i = 1, rod.N do pts[#pts + 1] = { X(rod.x[i]), -0.02, Z(T[i]) } end
    pts[#pts + 1] = { X(PI), -0.02, Z(T[rod.N]) }
    pl:polyline(pts, { color = m.WHITE, width = 0.06, opacity = opacity, style = 'flat' })
  else
    for i = 1, rod.N do
      local x = X(rod.x[i])
      pl:line(x, 0, Z(0), x, 0, Z(T[i]), { color = m.GREY_C, width = 0.03, opacity = 0.7 * opacity, style = 'flat' })
      pl:dot(x, -0.03, Z(T[i]), { radius = 0.13, color = heat_color(T[i]), opacity = opacity, style = 'flat' })
    end
  end
  if arrow_opacity > 0.01 then
    local every = math.max(1, math.floor(rod.N / 16))
    for i = math.ceil(every / 2), rod.N, every do
      local d = clamp(ARROW_SCALE * dT[i], -1.2, 1.2)
      if math.abs(d) > 0.05 then
        local x = X(rod.x[i])
        pl:arrow(x, -0.06, Z(T[i]), x, -0.06, Z(T[i]) + d, {
          color = d > 0 and m.RED_C or m.BLUE_C, width = 0.05, opacity = opacity * arrow_opacity, tipLength = 0.16,
          maxTipRatio = 0.5, style = 'flat',
        })
      end
    end
  end
end

-- Cells 2, 3, 4 of the 8-cell rod: the dashed chord joins the neighbours,
-- its midpoint is their average, and cell 3 moves toward it.
local function draw_triple(pl, t, opacity)
  local rod = RODS[1]
  local T = rod_state(rod, t)
  local a = { X(rod.x[2]), -0.1, Z(T[2]) }
  local b = { X(rod.x[4]), -0.1, Z(T[4]) }
  local n = 12
  for k = 0, n - 1, 2 do
    local f0, f1 = k / n, (k + 1) / n
    pl:line(a[1] + (b[1] - a[1]) * f0, -0.1, a[3] + (b[3] - a[3]) * f0, a[1] + (b[1] - a[1]) * f1, -0.1, a[3] + (b[3] - a[3]) * f1,
      { color = m.YELLOW, width = 0.035, opacity = opacity, style = 'flat' })
  end
  local mid = (T[2] + T[4]) / 2
  local x = X(rod.x[3])
  pl:dot(x, -0.12, Z(mid), { radius = 0.08, color = m.YELLOW, opacity = opacity, style = 'flat' })
  pl:text(x + 0.25, -0.12, Z(mid) + 0.3, '$\\tfrac{T_2 + T_4}{2}$', { size = 0.4, color = m.YELLOW, opacity = opacity,
    anchor = 'left', billboard = true })
  pl:text(x + 0.25, -0.12, Z(T[3]) - 0.25, '$T_3$', { size = 0.4, color = m.WHITE, opacity = opacity, anchor = 'left',
    billboard = true })
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local now = pipeline.timeline.getTime()
  local st, sh, ar, tr, c, sw, xs = scene:evaluate(now, function()
    return stage:get_value(), shown:get_value(), arrows:get_value(), triple:get_value(), clock:get_value(),
      sweep:get_value(), xslice:get_value()
  end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  if sh > 0.01 then
    local t = c * T_MAX
    local lo = math.floor(st)
    local f = st - lo
    if f < 0.99 then draw_discrete(pl, RODS[lo], t, sh * (1 - f), ar, lo == 3) end
    if f > 0.01 and RODS[lo + 1] then draw_discrete(pl, RODS[lo + 1], t, sh * f, ar, lo + 1 == 3) end
    if tr > 0.01 then draw_triple(pl, t, tr * sh) end
  end
  if xs > 0.01 then
    local t = math.max(0.004, sw * T_MAX)
    local pts = {}
    for k = 0, 120 do
      local x = PI * k / 120
      pts[#pts + 1] = { X(x), Y(t), Z(temp(x, t)) + 0.02 }
    end
    pl:polyline(pts, { color = m.YELLOW, width = 0.08, opacity = xs })
    -- T against t at the hot end's middle, x = pi / 8.
    local x0 = PI / 8
    local pts2 = {}
    for k = 0, 80 do
      local tt = math.max(0.004, T_MAX * k / 80)
      pts2[#pts2 + 1] = { X(x0), Y(tt), Z(temp(x0, tt)) + 0.02 }
    end
    pl:polyline(pts2, { color = m.BLUE_B, width = 0.08, opacity = xs })
    pl:dot(X(x0), Y(t), Z(temp(x0, t)) + 0.02, { radius = 0.1, color = m.WHITE, opacity = xs })
  end
  pl:pop()
end
