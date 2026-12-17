-- The heat equation
--
-- Adapted from 3Blue1Brown's "But what is a partial differential equation?
-- | DE2" (scenes in _2019/diffyq/part2/heat_equation.py,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A rod on [0, pi] with insulated ends starts hot on the left half (T = 1)
-- and cold on the right (T = -1); with alpha = 1 its temperature is the
-- cosine series sum a_n cos(n x) e^{-n^2 t}. The graph evolves with arrows
-- showing dT/dt, the camera tilts to show T(x, t) as a surface over the
-- (x, t) plane, and then a square plate's temperature evolves as a surface
-- made of cosine modes cos(m x) cos(n y) e^{-(m^2 + n^2) t}.

local m = require 'manim'
local PI = math.pi

local scene = m.ThreeDScene({ title = 'The heat equation' })

-- The rod: series coefficients of the step, a_n = 4 sin(n pi / 2) / (n pi).
local TERMS = 41
local coeff = {}
for n = 1, TERMS do coeff[n] = 4 * math.sin(n * PI / 2) / (n * PI) end
local function rod_temp(x, t)
  if t <= 0 then
    if math.abs(x - PI / 2) < 1e-9 then return 0 end
    return x < PI / 2 and 1 or -1
  end
  local s = 0
  for n = 1, TERMS, 2 do s = s + coeff[n] * math.cos(n * x) * math.exp(-n * n * t) end
  return s
end
local function rod_curvature(x, t)
  local s = 0
  for n = 1, TERMS, 2 do s = s - n * n * coeff[n] * math.cos(n * x) * math.exp(-n * n * t) end
  return s
end

-- Scene coordinates: x across, t into the screen (y), temperature up (z).
local XS, TS, ZS = 9 / PI, 3, 1.8
local function X(x) return -4.5 + XS * x end
local function Y(t) return TS * t end
local function Z(T) return ZS * T end
local T_MAX = 2   -- physical time shown on the surface
local ROD_Z = -3

local HEAT = { m.BLUE_E, m.BLUE_C, m.TEAL_C, m.YELLOW_C, m.ORANGE, m.RED_C }
local function heat_color(T)
  local r = math.max(0, math.min(0.999, (T + 1) / 2)) * (#HEAT - 1)
  local i = math.floor(r)
  return m.interpolate_color(HEAT[i + 1], HEAT[i + 2], r - i)
end

-- Axes in the x-T plane.
local x_axis = m.Arrow3D({ X(0), 0, 0 }, { X(PI) + 0.6, 0, 0 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local T_axis = m.Arrow3D({ X(0), 0, Z(-1.25) }, { X(0), 0, Z(1.35) }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local t_axis = m.Arrow3D({ X(0), 0, 0 }, { X(0), Y(T_MAX) + 0.6, 0 }, { color = m.GREY_B, stroke_width = 2, tip_length = 0.2 })
local x_label = m.Tex('x', { font_size = 40 }):move_to({ X(PI) + 0.95, 0, 0 })
local T_label = m.Tex('T', { font_size = 40, color = m.RED_C }):move_to({ X(0), 0, Z(1.35) + 0.4 })
local t_label = m.Tex('t', { font_size = 56, color = m.YELLOW }):move_to({ X(0), Y(T_MAX) + 1.1, 0 })
local ticks = m.VGroup()
for _, v in ipairs({ -1, 1 }) do
  ticks:add(m.Line({ X(0) - 0.1, 0, Z(v) }, { X(0) + 0.1, 0, Z(v) }, { color = m.GREY_B, stroke_width = 2 }))
  ticks:add(m.Tex(tostring(v), { font_size = 28 }):move_to({ X(0) - 0.45, 0, Z(v) }))
end
ticks:add(m.Tex('\\pi', { font_size = 30 }):move_to({ X(PI), 0, -0.35 }))
local axes = m.VGroup(x_axis, T_axis, x_label, T_label, ticks)

-- T(x, t) as a surface over the (x, t) plane.
local surface = m.Surface(function(u, v)
  local t = math.max(v, 0.004)
  return { X(u), Y(v), Z(rod_temp(u, t)) }
end, { u_range = { 0, PI }, v_range = { 0, T_MAX }, resolution = { 64, 40 }, color = m.BLUE_D, opacity = 0.6 })
local slices = m.VGroup()
for _, t in ipairs({ 0.05, 0.2, 0.5, 1, 1.5 }) do
  slices:add(m.ParametricCurve(function(x) return { X(x), Y(t), Z(rod_temp(x, t)) } end,
    { t_range = { 0, PI }, samples = 80, color = m.BLUE_B, stroke_width = 1.5 }))
end

local heat1 = m.Tex('\\frac{\\partial T}{\\partial t} = \\alpha\\,\\frac{\\partial^2 T}{\\partial x^2}', { font_size = 40 })
heat1:to_edge(m.UP, 0.25)
local heat2 = m.Tex('\\frac{\\partial T}{\\partial t} = \\alpha \\left( \\frac{\\partial^2 T}{\\partial x^2}' ..
  ' + \\frac{\\partial^2 T}{\\partial y^2} \\right)', { font_size = 38 })
heat2:to_edge(m.UP, 0.25)

local rod, clock, arrows, sweep, plate, plate_clock = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0),
  m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
local function fixed(...)
  scene:add_fixed_in_frame_mobjects(...)
  scene:remove(...)
end

local SIDE = { phi = 90 * m.DEGREES, theta = -90 * m.DEGREES, zoom = 0.56, focus = { 0.3, 0, -0.6 } }
scene:set_camera_orientation(SIDE)
fixed(heat1)
scene:play(m.Create(axes), m.Write(heat1), m.ChangeValue(rod, 1), { run_time = 2 })
scene:wait(0.5)
scene:play(m.ChangeValue(arrows, 1), { run_time = 0.5 })
local ROD_SECONDS = 10
scene:play(m.ChangeValue(clock, 1, { rate_func = function(a) return a * a end }), { run_time = ROD_SECONDS })
scene:play(m.ChangeValue(arrows, 0), m.ChangeValue(rod, 0), { run_time = 1 })
-- Tilt to see time as a direction.
scene:move_camera({ phi = 66 * m.DEGREES, theta = -62 * m.DEGREES, zoom = 0.46, focus = { 0, Y(T_MAX) / 2, 0 }, run_time = 3,
  added_anims = { m.Create(t_axis), m.Write(t_label), m.ChangeValue(clock, 0) } })
scene:play(m.Create(surface), m.Create(slices, { lag_ratio = 0.1 }), { run_time = 2 })
scene:begin_ambient_camera_rotation(0.05)
scene:play(m.ChangeValue(sweep, 1, { rate_func = m.linear }), { run_time = 9 })
scene:stop_ambient_camera_rotation()
-- The plate.
scene:play(m.FadeOut(surface), m.FadeOut(slices), m.FadeOut(axes), m.FadeOut(t_axis), m.FadeOut(t_label),
  m.FadeOut(heat1), m.ChangeValue(sweep, 0), { run_time = 1.5 })
fixed(heat2)
scene:move_camera({ phi = 58 * m.DEGREES, theta = -50 * m.DEGREES - 0.05 * 9, zoom = 0.6, focus = { 0, 0, 0 }, run_time = 2.5,
  added_anims = { m.Write(heat2), m.ChangeValue(plate, 1) } })
scene:begin_ambient_camera_rotation(0.08)
scene:play(m.ChangeValue(plate_clock, 1, { rate_func = function(a) return a * a end }), { run_time = 12 })
scene:wait(1.5)
scene:stop_ambient_camera_rotation()

scene:install()

-- The plate: cosine modes on [0, pi]^2 with insulated edges.
local MODES = {
  { 1, 0, 0.55 }, { 0, 1, -0.35 }, { 1, 1, 0.45 }, { 2, 1, 0.3 }, { 1, 2, -0.3 },
  { 2, 2, 0.25 }, { 3, 0, 0.2 }, { 0, 3, -0.2 }, { 3, 3, 0.15 }, { 4, 1, -0.12 },
}
local GRID = 32
local PLATE_HALF, PLATE_ZS, PLATE_T = 3, 0.75, 0.9
local cosx, cosy = {}, {}
for _, mode in ipairs(MODES) do
  local mx, ny = mode[1], mode[2]
  cosx[mx] = cosx[mx] or {}
  cosy[ny] = cosy[ny] or {}
  for i = 0, GRID do
    local s = PI * i / GRID
    cosx[mx][i] = math.cos(mx * s)
    cosy[ny][i] = math.cos(ny * s)
  end
end
local function draw_plate(pl, t, opacity)
  local decay = {}
  for k, mode in ipairs(MODES) do decay[k] = mode[3] * math.exp(-(mode[1] ^ 2 + mode[2] ^ 2) * t) end
  local T = {}
  for i = 0, GRID do
    local row = {}
    for j = 0, GRID do
      local s = 0
      for k, mode in ipairs(MODES) do s = s + decay[k] * cosx[mode[1]][i] * cosy[mode[2]][j] end
      row[j] = s
    end
    T[i] = row
  end
  local step = 2 * PLATE_HALF / GRID
  for i = 0, GRID - 1 do
    for j = 0, GRID - 1 do
      local a, b, c, d = T[i][j], T[i + 1][j], T[i][j + 1], T[i + 1][j + 1]
      local col = heat_color((a + b + c + d) / 4 / PLATE_T)
      pl:setColor(col, opacity)
      local x0, y0 = -PLATE_HALF + i * step, -PLATE_HALF + j * step
      pl:surface(function(u, v)
        local h = (u < 0.5) and ((v < 0.5) and a or c) or ((v < 0.5) and b or d)
        -- manim (x, y, z) to world (x, z, -y)
        return x0 + u * step, PLATE_ZS * h, -(y0 + v * step)
      end, { segments = { 1, 1 }, name = 'plate' })
    end
  end
  pl:setColor(1, 1, 1, 1)
end

local SAMPLES = 120
local function rod_curve(t, y, color, width, opacity)
  local pts = {}
  for k = 0, SAMPLES do
    local x = PI * k / SAMPLES
    pts[#pts + 1] = { X(x), y, Z(rod_temp(x, t)) }
  end
  return pts
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local now = pipeline.timeline.getTime()
  local r, c, a, sw, p, pc = scene:evaluate(now, function()
    return rod:get_value(), clock:get_value(), arrows:get_value(), sweep:get_value(), plate:get_value(),
      plate_clock:get_value()
  end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  if r > 0.01 then
    local t = c * T_MAX
    pl:polyline(rod_curve(t, 0), { color = m.WHITE, width = 0.06, opacity = r, style = 'flat' })
    -- The rod, coloured by temperature.
    local N = 60
    for k = 0, N - 1 do
      local x0, x1 = PI * k / N, PI * (k + 1) / N
      pl:line(X(x0), 0, ROD_Z, X(x1), 0, ROD_Z,
        { color = heat_color(rod_temp((x0 + x1) / 2, t)), width = 0.4, opacity = r, style = 'flat' })
    end
    if a > 0.01 and t > 0.003 then
      for k = 1, 15 do
        local x = PI * (k - 0.5) / 15
        local T = rod_temp(x, t)
        local dT = 0.45 * rod_curvature(x, t)
        dT = math.max(-1.3, math.min(1.3, dT))
        if math.abs(dT) > 0.04 then
          pl:arrow(X(x), -0.05, Z(T), X(x), -0.05, Z(T) + dT, {
            color = dT > 0 and m.RED_C or m.BLUE_C, width = 0.05, opacity = a, tipLength = 0.18, style = 'flat',
          })
        end
      end
    end
  end
  if sw > 0 then
    local t = math.max(0.004, sw * T_MAX)
    pl:polyline(rod_curve(t, Y(t)), { color = m.YELLOW, width = 0.06, opacity = 1 })
  end
  pl:pop()
  if p > 0.01 then draw_plate(pl, pc * 1.2, p) end
end
