-- Shared pieces of the "Gradient and graphs" port: the two functions the
-- video graphs, their gradients, the surfaces and the camera set-ups.
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}
local DEG = m.DEGREES
local cos, sin, PI = math.cos, math.sin, math.pi

C.X_COLOR, C.Y_COLOR = m.BLUE, m.RED

-- f(x, y) = x^2 + y^2, drawn with heights scaled by ZS so the bowl fits.
C.ZS = 0.45
function C.f(x, y) return x * x + y * y end
function C.grad_f(x, y) return 2 * x, 2 * y end

-- The second example: all below the xy plane, two peaks at (+-1, 0),
-- falling off steeply (a quartic) away from them.
C.GS = 0.6
function C.g(x, y)
  local a = (x - 1) ^ 2 + y * y
  local b = (x + 1) ^ 2 + y * y
  return -a * b / 2 - 0.4
end
function C.grad_g(x, y)
  local a = (x - 1) ^ 2 + y * y
  local b = (x + 1) ^ 2 + y * y
  return -((x - 1) * b + (x + 1) * a), -(y * b + y * a)
end

--- manim's 2D camera inside the chapter's ThreeDScene.
function C.flat_camera(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN })
end

--- The camera the video's graph scenes look from.
C.GRAPH_CAMERA = { phi = 64 * DEG, theta = -58 * DEG, zoom = 1.05, focus = { 0, 0, 0.9 } }

--- x, y and z axes with letter labels (z up).
function C.axes(opts)
  opts = opts or {}
  local r, zr = opts.radius or 3, opts.z_range or { -0.5, 3.5, 1 }
  local axes = m.ThreeDAxes({
    x_range = { -r, r, 1 }, y_range = { -r, r, 1 }, z_range = zr,
    x_length = 2 * r, y_length = 2 * r, z_length = zr[2] - zr[1],
    axis_config = { color = m.GREY_B },
  })
  local labels = m.VGroup(
    m.Tex('x', { font_size = 36, color = C.X_COLOR }):move_to({ r + 0.35, 0, 0 }),
    m.Tex('y', { font_size = 36, color = C.Y_COLOR }):move_to({ 0, r + 0.35, 0 }),
    m.Tex('z', { font_size = 36 }):move_to({ 0, 0, zr[2] + 0.35 })
  )
  return axes, labels
end

--- Height colours: deep blue at the bottom through green to yellow.
local function height_color(t)
  return m.color_by_magnitude(t, 0, 1, { m.BLUE_E, m.TEAL, m.GREEN, m.YELLOW })
end

--- The bowl z = ZS (x^2 + y^2) over the disc of radius `r` (2).
function C.paraboloid(opts)
  opts = opts or {}
  local r = opts.radius or 2
  local s = m.Surface(function(u, v) return { u * cos(v), u * sin(v), C.ZS * u * u } end, {
    u_range = { 0, r }, v_range = { 0, 2 * PI }, resolution = { 24, 48 },
    color = m.BLUE_D, opacity = opts.opacity or 0.8,
  })
  local top = C.ZS * r * r
  s:set_color_by_function(function(p) return height_color(p[3] / top) end)
  return s
end

--- The graph z = GS g(x, y) over [-x_r, x_r] x [-y_r, y_r], cut off below
--- `floor` (the video's graph runs off screen there).
function C.two_peaks(opts)
  opts = opts or {}
  local xr, yr, floor = opts.x_radius or 1.6, opts.y_radius or 0.9, opts.floor or -3.4
  local s = m.Surface(function(u, v)
    local z = C.GS * C.g(u, v)
    -- Bend the cliff edges smoothly into the floor instead of clamping.
    if z < floor + 1 then z = floor + math.exp(z - floor - 1) end
    return { u, v, z }
  end, {
    u_range = { -xr, xr }, v_range = { -yr, yr }, resolution = { 48, 40 },
    color = m.BLUE_D, opacity = opts.opacity or 0.85,
  })
  s:set_color_by_function(function(p) return height_color((p[3] - floor) / (C.GS * -0.4 - floor)) end)
  return s
end

--- A HUD label (fixed in the frame) with a dark backing.
function C.hud(mob, where, buff)
  mob:to_edge(where or m.UP, buff or 0.4)
  mob:add_background_rectangle({ fill_opacity = 0.8, buff = 0.1 })
  mob:fix_in_frame()
  return mob
end

return C
