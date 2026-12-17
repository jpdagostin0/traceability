-- Vector fields and flow
--
-- Adapted from 3Blue1Brown's vector field scenes for Khan Academy ("Vector
-- fields, introduction"; _2015/ka_playgrounds/fluid_flow.py) and the
-- opening of "Divergence and curl" (_2018/div_curl.py), github.com/3b1b/videos.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A 2D field F(x, y) = (y^3 - 9y, x^3 - 9x) is drawn as arrows, one true-size
-- vector is shrunk into the picture, then fluid particles flow along it.
-- The camera tilts up into space for the 3D field F = (yz, xz, xy), whose
-- particles fly out along the hyperbolic flow of the gradient of xyz.
-- Particles are integrated once at load and looked up by time when drawn.

local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Vector fields and flow' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.68, focus = { 0, 0.6, 0 } })

-- Fields. Speeds are divided by these factors when particles flow.
local function F2(x, y) return y ^ 3 - 9 * y, x ^ 3 - 9 * x end
local function F3(x, y, z) return y * z, x * z, x * y end
local SLOW2, SLOW3 = 10, 2.5

local COLORS = { m.BLUE_E, m.GREEN, m.YELLOW, m.RED }
local function magnitude_color(r)
  r = math.max(0, math.min(0.999, r)) * (#COLORS - 1)
  local i = math.floor(r)
  return m.interpolate_color(COLORS[i + 1], COLORS[i + 2], r - i)
end

-- The plane and its field.
local axes = m.ThreeDAxes({
  x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { -3, 3, 1 },
  x_length = 6, y_length = 6, z_length = 6,
})
local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 }, x_length = 8, y_length = 8 })
plane:fade(0.55)

local dots, arrows2 = m.VGroup(), m.VGroup()
for x = -4, 4, 0.5 do
  for y = -4, 4, 0.5 do
    local fx, fy = F2(x, y)
    local n = math.sqrt(fx * fx + fy * fy)
    dots:add(m.Dot({ x, y, 0 }, { radius = 0.04, color = m.GREY_B }))
    if n > 1e-6 then
      local len = 0.42 * math.min(1, n / 4 + 0.35)
      arrows2:add(m.Arrow({ x, y, 0 }, { x + len * fx / n, y + len * fy / n, 0 }, {
        buff = 0, color = magnitude_color(n / 40), stroke_width = 3, tip_length = 0.12,
        max_tip_length_to_length_ratio = 0.4,
      }))
    end
  end
end

local formula2 = m.Tex('\\vec F(x, y) = \\begin{bmatrix} y^3 - 9y \\\\ x^3 - 9x \\end{bmatrix}', { font_size = 34 })
formula2:to_edge(m.UP, 0.25)

-- One vector at its true size, then scaled into the picture.
local p0 = { 1, 2, 0 }
local probe = m.Dot(p0, { color = m.YELLOW, radius = 0.08 })
local true_vec = m.Arrow(p0, { 1 - 10, 2 - 8, 0 }, { buff = 0, color = m.YELLOW, stroke_width = 5 })
local small_vec = m.Arrow(p0, { 1 - 10 * 0.045, 2 - 8 * 0.045, 0 }, { buff = 0, color = m.YELLOW, stroke_width = 5,
  tip_length = 0.15, max_tip_length_to_length_ratio = 0.45 })
local probe_label = m.Tex('\\vec F(1, 2) = (-10, -8)', { color = m.YELLOW, font_size = 34 })
probe_label:next_to(m.vec(1, 2, 0), m.UL, 0.12)

-- The 3D field.
local arrows3 = m.VGroup()
for x = -2, 2, 1 do
  for y = -2, 2, 1 do
    for z = -2, 2, 1 do
      local fx, fy, fz = F3(x, y, z)
      local n = math.sqrt(fx * fx + fy * fy + fz * fz)
      if n > 1e-6 then
        local len = 0.45
        arrows3:add(m.Arrow3D({ x, y, z }, { x + len * fx / n, y + len * fy / n, z + len * fz / n }, {
          color = magnitude_color(n / 7), stroke_width = 3, tip_length = 0.15,
        }))
      end
    end
  end
end
local formula3 = m.Tex('\\vec F(x, y, z) = \\begin{bmatrix} yz \\\\ xz \\\\ xy \\end{bmatrix} = \\nabla(xyz)', { font_size = 30 })
formula3:to_edge(m.UP, 0.25)

-- LaggedStartMap adds each submobject to the scene on its own, so a later
-- FadeOut of the group would leave them behind: hand them back to the group.
local function adopt(group)
  scene:remove(unpack(group.submobjects))
  scene:add(group)
end

-- Opacities of the two particle systems, driven by the timeline.
local flow2, flow3 = m.ValueTracker(0), m.ValueTracker(0)

scene:add_fixed_in_frame_mobjects(formula2)
scene:play(m.Create(plane, { run_time = 1.5, lag_ratio = 0.05 }), m.Write(formula2))
scene:play(m.LaggedStartMap(m.GrowFromCenter, dots, { lag_ratio = 0.01, run_time = 1.5 }))
adopt(dots)
scene:play(m.FadeOut(dots, { run_time = 0.8 }), m.LaggedStartMap(m.GrowArrow, arrows2, { lag_ratio = 0.01, run_time = 2 }))
adopt(arrows2)
scene:wait(0.5)
scene:play(m.FadeIn(probe), m.GrowArrow(true_vec), m.Write(probe_label), arrows2:animate():set_opacity(0.3),
  { run_time = 1.5 })
scene:wait(1)
scene:play(m.Transform(true_vec, small_vec, { run_time = 1.5 }))
scene:wait(1)
scene:play(m.FadeOut(probe), m.FadeOut(true_vec), m.FadeOut(probe_label),
  arrows2:animate():set_opacity(0.35), m.ChangeValue(flow2, 1), { run_time = 1 })
local flow2_start = scene:duration()
scene:wait(9)
-- Up into space.
scene:play(m.ChangeValue(flow2, 0), m.FadeOut(arrows2), m.FadeOut(formula2), { run_time = 1 })
scene:move_camera({ phi = 68 * m.DEGREES, theta = -55 * m.DEGREES, zoom = 0.78, focus = { 0, 0, 0.9 }, run_time = 2.5,
  added_anims = { m.FadeOut(plane), m.Create(axes) } })
scene:add_fixed_in_frame_mobjects(formula3)
scene:play(m.Write(formula3), m.LaggedStartMap(m.GrowArrow, arrows3, { lag_ratio = 0.01, run_time = 2.5 }))
scene:play(arrows3:animate():set_opacity(0.45), m.ChangeValue(flow3, 1), { run_time = 1 })
local flow3_start = scene:duration()
scene:begin_ambient_camera_rotation(0.12)
scene:wait(11)
scene:stop_ambient_camera_rotation()

scene:install()

-- Particles: trajectories integrated with RK4 at load, then looked up.
local function rk4(f, p, dt)
  local function add(a, b, s) local r = {} for i = 1, #a do r[i] = a[i] + s * b[i] end return r end
  local k1 = f(p)
  local k2 = f(add(p, k1, dt / 2))
  local k3 = f(add(p, k2, dt / 2))
  local k4 = f(add(p, k3, dt))
  local r = {}
  for i = 1, #p do r[i] = p[i] + dt / 6 * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]) end
  return r
end

local STEP = 1 / 30
local function trajectories(f, seeds, life, bound)
  local out = {}
  for s, seed in ipairs(seeds) do
    local p, path = seed, {}
    for k = 0, math.floor(life / STEP) do
      local inside = true
      for i = 1, #p do if math.abs(p[i]) > bound then inside = false end end
      if not inside then break end
      path[#path + 1] = p
      p = rk4(f, p, STEP)
    end
    out[s] = path
  end
  return out
end

-- A small deterministic generator, so every load flows the same way.
local seed = 12345
local function random()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end

local seeds2, seeds3 = {}, {}
for _ = 1, 420 do seeds2[#seeds2 + 1] = { -4.2 + 8.4 * random(), -4.2 + 8.4 * random() } end
for _ = 1, 300 do seeds3[#seeds3 + 1] = { -2.2 + 4.4 * random(), -2.2 + 4.4 * random(), -2.2 + 4.4 * random() } end
local LIFE2, LIFE3 = 2.4, 2.4
local paths2 = trajectories(function(p)
  local fx, fy = F2(p[1], p[2])
  return { fx / SLOW2, fy / SLOW2 }
end, seeds2, LIFE2, 4.4)
local paths3 = trajectories(function(p)
  local fx, fy, fz = F3(p[1], p[2], p[3])
  return { fx / SLOW3, fy / SLOW3, fz / SLOW3 }
end, seeds3, LIFE3, 3)

local phases2, phases3 = {}, {}
for i = 1, 170 do phases2[i] = random() end
for i = 1, 120 do phases3[i] = random() end

local TAIL = 12
local function draw_particles(pl, t, paths, phases, life, opacity, speed, dims)
  for j, phase in ipairs(phases) do
    local clock = t / life + phase
    local cycle = math.floor(clock)
    local age = (clock - cycle) * life
    local path = paths[(j * 7 + cycle * 53) % #paths + 1]
    local k = math.floor(age / STEP) + 1
    if k <= #path then
      local fade = opacity * math.min(1, 4 * math.sin(math.pi * age / life))
      local head = path[k]
      local v = speed(head)
      local color = magnitude_color(v)
      local pts = {}
      for i = math.max(1, k - TAIL), k do
        local p = path[i]
        pts[#pts + 1] = { p[1], p[2], dims == 3 and p[3] or 0 }
      end
      if #pts >= 2 then
        pl:polyline(pts, { color = color, width = 0.035, opacity = 0.7 * fade, style = 'flat' })
      end
      pl:dot(head[1], head[2], dims == 3 and head[3] or 0, { radius = 0.05, color = color, opacity = fade })
    end
  end
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local t = pipeline.timeline.getTime()
  local a2, a3 = scene:evaluate(t, function() return flow2:get_value(), flow3:get_value() end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  if a2 > 0.01 then
    draw_particles(pl, t - flow2_start, paths2, phases2, LIFE2, a2, function(p)
      local fx, fy = F2(p[1], p[2])
      return math.sqrt(fx * fx + fy * fy) / 40
    end, 2)
  end
  if a3 > 0.01 then
    draw_particles(pl, t - flow3_start, paths3, phases3, LIFE3, a3, function(p)
      local fx, fy, fz = F3(p[1], p[2], p[3])
      return math.sqrt(fx * fx + fy * fy + fz * fz) / 7
    end, 3)
  end
  pl:pop()
end
