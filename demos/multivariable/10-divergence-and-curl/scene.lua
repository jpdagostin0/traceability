-- Divergence and curl
--
-- Adapted from 3Blue1Brown's "Divergence and curl: The language of Maxwell's
-- equations, fluid flow, and more" (scenes in _2018/div_curl.py, with the
-- fluid playgrounds of _2015/ka_playgrounds/fluid_flow.py,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Part one: the field (sin x, sin y) as a fluid with sources and sinks, then
-- the camera tilts to raise its divergence cos x + cos y as a surface.
-- Part two: the arrows turn into the rotating field (-sin y, sin x); paddle
-- wheels spin at half the curl, and the curl stands up as vectors along z.
-- Particles are integrated once at load and looked up by time when drawn.

local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Divergence and curl' })
local TOP = { phi = 0, theta = -90 * m.DEGREES, zoom = 0.68, focus = { 0, 0.6, 0 } }
scene:set_camera_orientation(TOP)

local PI = math.pi
local function Fdiv(x, y) return math.sin(x), math.sin(y) end
local function Fcurl(x, y) return -math.sin(y), math.sin(x) end
local SPEED = 1.3

local COLORS = { m.BLUE_E, m.GREEN, m.YELLOW, m.RED }
local function magnitude_color(r)
  r = math.max(0, math.min(0.999, r)) * (#COLORS - 1)
  local i = math.floor(r)
  return m.interpolate_color(COLORS[i + 1], COLORS[i + 2], r - i)
end

local function field_arrows(F)
  local group = m.VGroup()
  for x = -4, 4, 0.5 do
    for y = -4, 4, 0.5 do
      local fx, fy = F(x, y)
      local n = math.sqrt(fx * fx + fy * fy)
      local len = 0.42 * math.max(0.05, math.min(1, n / 1.2))
      local dx, dy = 1, 0
      if n > 1e-9 then dx, dy = fx / n, fy / n end
      group:add(m.Arrow({ x, y, 0 }, { x + len * dx, y + len * dy, 0 }, {
        buff = 0, color = magnitude_color(n / 1.45), stroke_width = 3, tip_length = 0.12,
        max_tip_length_to_length_ratio = 0.4, opacity = n > 1e-3 and 1 or 0,
      }))
    end
  end
  return group
end

local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 }, x_length = 8, y_length = 8 })
plane:fade(0.55)
local arrows = field_arrows(Fdiv)
local curl_arrows = field_arrows(Fcurl)

local formula_div = m.Tex('\\vec F = \\begin{bmatrix} \\sin x \\\\ \\sin y \\end{bmatrix}', { font_size = 34 })
formula_div:to_edge(m.UP, 0.25)
local formula_curl = m.Tex('\\vec F = \\begin{bmatrix} -\\sin y \\\\ \\sin x \\end{bmatrix}', { font_size = 34 })
formula_curl:to_edge(m.UP, 0.25)

-- A source and a sink, circled.
local source_ring = m.Circle({ radius = 0.75, color = m.GREEN, stroke_width = 4 }):move_to({ 0, 0, 0 })
local sink_ring = m.Circle({ radius = 0.75, color = m.RED, stroke_width = 4 }):move_to({ PI, PI, 0 })
-- The labels sit under the plane, fixed in the frame, where no arrows cross them.
local source_label = m.Tex('\\text{source: } \\nabla \\cdot \\vec F > 0', { color = m.GREEN, font_size = 28 })
local sink_label = m.Tex('\\text{sink: } \\nabla \\cdot \\vec F < 0', { color = m.RED, font_size = 28 })
m.VGroup(source_label, sink_label):arrange(m.RIGHT, 0.5):to_edge(m.DOWN, 0.12)

-- The divergence as a surface over the plane.
local DIV_SCALE = 0.7
local div_surface = m.Surface(function(u, v)
  return { u, v, DIV_SCALE * (math.cos(u) + math.cos(v)) }
end, { u_range = { -4, 4 }, v_range = { -4, 4 }, resolution = { 48, 48 }, color = m.BLUE_D, opacity = 0.75 })
local div_mesh = m.VGroup()
for k = -4, 4, 0.5 do
  div_mesh:add(m.ParametricCurve(function(s) return { k, s, DIV_SCALE * (math.cos(k) + math.cos(s)) } end,
    { t_range = { -4, 4 }, samples = 48, color = m.BLUE_B, stroke_width = 1.5 }))
  div_mesh:add(m.ParametricCurve(function(s) return { s, k, DIV_SCALE * (math.cos(s) + math.cos(k)) } end,
    { t_range = { -4, 4 }, samples = 48, color = m.BLUE_B, stroke_width = 1.5 }))
end
local div_formula = m.Tex('\\nabla \\cdot \\vec F = \\cos x + \\cos y', { font_size = 34, color = m.BLUE_B })
div_formula:to_edge(m.UP, 0.25)

-- The curl stands up along z.
local curl_vectors = m.VGroup()
for x = -4, 4, 1 do
  for y = -4, 4, 1 do
    local c = math.cos(x) + math.cos(y)
    if math.abs(c) > 0.08 then
      curl_vectors:add(m.Arrow3D({ x, y, 0 }, { x, y, 0.6 * c }, {
        color = c > 0 and m.YELLOW or m.PURPLE_B, stroke_width = 3, tip_length = 0.18,
      }))
    end
  end
end
local curl_formula = m.Tex('\\nabla \\times \\vec F = (\\cos x + \\cos y)\\,\\hat k', { font_size = 34, color = m.YELLOW })
curl_formula:to_edge(m.UP, 0.25)

-- Opacities of the particles and paddle wheels, driven by the timeline.
local flow_div, flow_curl, wheels = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)

local function adopt(group)
  -- LaggedStartMap adds each submobject on its own; hand them back to the group.
  scene:remove(unpack(group.submobjects))
  scene:add(group)
end

scene:add_fixed_in_frame_mobjects(formula_div)
scene:remove(formula_div)
scene:play(m.Create(plane, { run_time = 1.5, lag_ratio = 0.05 }), m.Write(formula_div))
scene:play(m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.01, run_time = 2 }))
adopt(arrows)
scene:play(arrows:animate():set_opacity(0.35), m.ChangeValue(flow_div, 1), { run_time = 1 })
local div_start = scene:duration()
scene:wait(2)
scene:add_fixed_in_frame_mobjects(source_label, sink_label)
scene:remove(source_label, sink_label)
scene:play(m.Create(source_ring), m.Write(source_label), m.Create(sink_ring), m.Write(sink_label))
scene:wait(4)
-- Tilt up and raise the divergence.
scene:play(m.ChangeValue(flow_div, 0), m.FadeOut(source_ring), m.FadeOut(source_label), m.FadeOut(sink_ring),
  m.FadeOut(sink_label), m.FadeOut(formula_div), { run_time = 1 })
scene:move_camera({ phi = 62 * m.DEGREES, theta = -60 * m.DEGREES, zoom = 0.6, focus = { 0, 0, 0.2 }, run_time = 2.5 })
scene:add_fixed_in_frame_mobjects(div_formula)
scene:remove(div_formula)
scene:play(m.Create(div_surface), m.Create(div_mesh, { lag_ratio = 0.02 }), m.Write(div_formula), { run_time = 2 })
local SPIN = 0.15
scene:begin_ambient_camera_rotation(SPIN)
scene:wait(3.5)
scene:stop_ambient_camera_rotation()
-- Back down for the curl. The ambient turn stays added to every later
-- camera angle, so the target theta takes it off again.
local turned = SPIN * 3.5
scene:play(m.FadeOut(div_surface), m.FadeOut(div_mesh), m.FadeOut(div_formula), { run_time = 1 })
scene:move_camera({ phi = TOP.phi, theta = TOP.theta - turned, zoom = TOP.zoom, focus = TOP.focus, run_time = 2 })
scene:add_fixed_in_frame_mobjects(formula_curl)
scene:remove(formula_curl)
scene:play(m.Transform(arrows, curl_arrows), m.Write(formula_curl), { run_time = 2 })
scene:play(arrows:animate():set_opacity(0.35), m.ChangeValue(flow_curl, 1), m.ChangeValue(wheels, 1), { run_time = 1 })
local curl_start = scene:duration()
scene:wait(7)
-- Tilt up and stand the curl on the plane.
scene:play(m.ChangeValue(flow_curl, 0.35), m.FadeOut(formula_curl), { run_time = 1 })
scene:add_fixed_in_frame_mobjects(curl_formula)
scene:remove(curl_formula)
scene:move_camera({ phi = 64 * m.DEGREES, theta = -50 * m.DEGREES - turned, zoom = 0.56, focus = { 0, 0, 0.2 }, run_time = 2.5,
  added_anims = { m.LaggedStartMap(m.GrowArrow, curl_vectors, { lag_ratio = 0.01 }), m.Write(curl_formula) } })
adopt(curl_vectors)
scene:begin_ambient_camera_rotation(0.15)
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()

-- Particles: trajectories integrated with RK4 at load, then looked up.
local STEP = 1 / 30
local function trajectories(F, seeds, life)
  local out = {}
  for s, p in ipairs(seeds) do
    local x, y, path = p[1], p[2], {}
    for _ = 0, math.floor(life / STEP) do
      if math.abs(x) > 4.3 or math.abs(y) > 4.3 then break end
      path[#path + 1] = { x, y }
      local function f(a, b) local u, v = F(a, b) return SPEED * u, SPEED * v end
      local k1x, k1y = f(x, y)
      local k2x, k2y = f(x + STEP / 2 * k1x, y + STEP / 2 * k1y)
      local k3x, k3y = f(x + STEP / 2 * k2x, y + STEP / 2 * k2y)
      local k4x, k4y = f(x + STEP * k3x, y + STEP * k3y)
      x = x + STEP / 6 * (k1x + 2 * k2x + 2 * k3x + k4x)
      y = y + STEP / 6 * (k1y + 2 * k2y + 2 * k3y + k4y)
    end
    out[s] = path
  end
  return out
end

local seed = 2024
local function random()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end
local seeds = {}
for _ = 1, 400 do seeds[#seeds + 1] = { -4.2 + 8.4 * random(), -4.2 + 8.4 * random() } end
local LIFE = 3
local paths_div = trajectories(Fdiv, seeds, LIFE)
local paths_curl = trajectories(Fcurl, seeds, LIFE)
local phases = {}
for i = 1, 180 do phases[i] = random() end

local TAIL = 14
local function draw_particles(pl, t, paths, F, opacity)
  for j, phase in ipairs(phases) do
    local clock = t / LIFE + phase
    local cycle = math.floor(clock)
    local age = (clock - cycle) * LIFE
    local path = paths[(j * 7 + cycle * 53) % #paths + 1]
    local k = math.floor(age / STEP) + 1
    if k <= #path then
      local fade = opacity * math.min(1, 4 * math.sin(PI * age / LIFE))
      local head = path[k]
      local fx, fy = F(head[1], head[2])
      local color = magnitude_color(math.sqrt(fx * fx + fy * fy) / 1.45)
      local pts = {}
      for i = math.max(1, k - TAIL), k do pts[#pts + 1] = { path[i][1], path[i][2], 0.02 } end
      if #pts >= 2 then pl:polyline(pts, { color = color, width = 0.035, opacity = 0.7 * fade, style = 'flat' }) end
      pl:dot(head[1], head[2], 0.02, { radius = 0.05, color = color, opacity = fade })
    end
  end
end

-- A paddle wheel turns with the fluid's local angular velocity: half the curl.
local WHEELS = { { 0, 0 }, { PI, PI }, { PI, 0 }, { -PI, -PI } }
local function draw_wheels(pl, t, opacity)
  for _, w in ipairs(WHEELS) do
    local x, y = w[1], w[2]
    local curl = math.cos(x) + math.cos(y)
    local angle = SPEED * curl / 2 * t
    local color = curl > 0.01 and m.YELLOW or (curl < -0.01 and m.PURPLE_B or m.WHITE)
    for k = 0, 3 do
      local a = angle + k * PI / 2
      pl:line(x, y, 0.06, x + 0.45 * math.cos(a), y + 0.45 * math.sin(a), 0.06,
        { color = color, width = 0.06, opacity = opacity, style = 'flat' })
    end
    pl:dot(x, y, 0.06, { radius = 0.08, color = color, opacity = opacity })
  end
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local t = pipeline.timeline.getTime()
  local a, b, w = scene:evaluate(t, function() return flow_div:get_value(), flow_curl:get_value(), wheels:get_value() end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  if a > 0.01 then draw_particles(pl, t - div_start, paths_div, Fdiv, a) end
  if b > 0.01 then draw_particles(pl, t - curl_start, paths_curl, Fcurl, b) end
  if w > 0.01 then draw_wheels(pl, math.max(0, t - curl_start), w) end
  pl:pop()
end
