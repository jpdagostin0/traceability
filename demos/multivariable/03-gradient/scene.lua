-- The gradient and directional derivatives
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient", "Gradient and graphs", "Gradient and contour maps"),
-- drawing on _2017/gradient.py (ShowGradient, TakePartialDerivatives,
-- ShowDerivativeAtExamplePoint) of github.com/3b1b/videos. CC BY-NC-SA 4.0,
-- see demos/LICENSE.
--
-- f(x, y) = exp(-x^2 + cos 2y), the function of gradient.py, over [-2, 2]^2.
-- First from above: its contour map and gradient field; at P = (1, 0.5) the
-- gradient and its components, a unit vector u turning round P with the
-- directional derivative grad f . u read off as a projection, largest along
-- the gradient and zero along the level curve. Then the graph rises out of
-- the map and a point climbs it along the path of steepest ascent. The
-- "Rotate u" parameter turns u further by hand while it is on screen.

local m = require 'manim'
local contours = require 'contours'

local DEG = m.DEGREES
local exp, cos, sin, sqrt, atan2, PI = math.exp, math.cos, math.sin, math.sqrt, math.atan2, math.pi

local function f(x, y) return exp(-x * x + cos(2 * y)) end
local function grad(x, y)
  local v = f(x, y)
  return -2 * x * v, -2 * sin(2 * y) * v
end

local R = 2
local FLOOR = -1.5 -- where the map goes once the graph rises
local X_COLOR, Y_COLOR = m.GREEN, m.RED

local P = { 1, 0.5 }
local GX, GY = grad(P[1], P[2])
local GN = sqrt(GX * GX + GY * GY)
local G_ANGLE = atan2(GY, GX)
local SHOW = 0.6 -- gradient arrows at P are drawn at 0.6 times their length

local scene = m.ThreeDScene({ title = 'The gradient' })
scene:set_camera_orientation({ phi = 1 * DEG, theta = -90 * DEG, zoom = 1.1, focus = { 0, 0.15, 0 } })

local formula = m.Tex('f(x, y) = e^{-x^2 + \\cos 2y}', { font_size = 30 })
formula:move_to({ 0, 3.45, 0 })
formula:fix_in_frame()

local axes = m.Axes({ x_range = { -R, R, 1 }, y_range = { -R, R, 1 }, x_length = 2 * R, y_length = 2 * R })
local labels = m.VGroup(
  m.Tex('x', { font_size = 32, color = X_COLOR }):move_to({ R + 0.35, 0, 0 }),
  m.Tex('y', { font_size = 32, color = Y_COLOR }):move_to({ 0, R + 0.35, 0 })
)

-- The contour map.
local grid = contours.grid(f, -R, R, -R, R, 64)
local levels = { 0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2, 2.25, 2.5 }
local colors = m.color_gradient({ m.BLUE_E, m.TEAL, m.GREEN, m.YELLOW }, #levels)
local function level_group(level, z, opts)
  local g = m.VGroup()
  for _, c in ipairs(contours.curves(grid, level)) do
    local pts = {}
    for k, p in ipairs(c) do pts[k] = { p[1], p[2], z } end
    if #pts >= 2 then g:add(m.VMobject(pts, opts)) end
  end
  return g
end
local map = m.VGroup()
for k, lv in ipairs(levels) do map:add(level_group(lv, 0, { color = colors[k], stroke_width = 3 })) end

scene:play(m.Create(axes), m.Write(labels), m.Write(formula), { run_time = 1.5 })
scene:play(m.Create(map, { lag_ratio = 0.08, run_time = 2.5 }))

-- The gradient field: lengths compressed as |g| / (|g| + 1).
local field = m.VGroup()
for i = -4, 4 do
  for j = -4, 4 do
    local x, y = i * 0.5, j * 0.5
    local gx, gy = grad(x, y)
    local n = sqrt(gx * gx + gy * gy)
    if n > 0.05 then
      local len = 0.42 * n / (n + 1)
      field:add(m.Arrow({ x, y, 0.02 }, { x + gx / n * len, y + gy / n * len, 0.02 }, {
        buff = 0, stroke_width = 2.5, tip_length = 0.12,
        color = m.interpolate_color(m.BLUE_B, m.YELLOW, math.min(1, n / 3)),
      }))
    end
  end
end
local field_label = m.Tex('\\nabla f = \\left( \\tfrac{\\partial f}{\\partial x},\\ \\tfrac{\\partial f}{\\partial y} \\right)',
  { font_size = 28 })
field_label:move_to({ 0, -3.35, 0 })
field_label:fix_in_frame()
scene:play(m.LaggedStartMap(m.GrowArrow, field, { lag_ratio = 0.01, run_time = 2.5 }), m.Write(field_label))
scene:wait(2)

-- The gradient at P and its two components.
local p3 = { P[1], P[2], 0.03 }
local tip = { P[1] + SHOW * GX, P[2] + SHOW * GY, 0.03 }
local p_dot = m.Dot(p3, { color = m.WHITE, radius = 0.06 })
local p_label = m.Tex('P', { font_size = 30 }):move_to({ P[1] + 0.2, P[2] + 0.22, 0 })
local g_arrow = m.Arrow(p3, tip, { buff = 0, color = m.YELLOW, stroke_width = 5, tip_length = 0.18 })
local gx_arrow = m.Arrow(p3, { tip[1], P[2], 0.03 }, { buff = 0, color = X_COLOR, stroke_width = 4, tip_length = 0.14 })
local gy_arrow = m.Arrow({ tip[1], P[2], 0.03 }, tip, { buff = 0, color = Y_COLOR, stroke_width = 4, tip_length = 0.14 })
local g_value = m.Tex('\\nabla f(1, 0.5) \\approx (-1.26,\\ -1.06)', { font_size = 28, color = m.YELLOW })
g_value:move_to({ 0, -3.35, 0 })
g_value:fix_in_frame()

scene:play(field:animate():set_opacity(0.25), m.GrowFromCenter(p_dot), m.Write(p_label))
scene:play(m.GrowArrow(gx_arrow), m.FadeOut(field_label))
scene:play(m.GrowArrow(gy_arrow))
scene:play(m.GrowArrow(g_arrow), m.Write(g_value))
scene:wait(1.5)

-- A unit vector u turning round P; grad f . u is the shadow of the
-- gradient on u.
local angle = m.ValueTracker(0)
local turn = scene:param('turn', { label = 'Rotate u by (degrees)', min = -180, max = 180, step = 5, default = 0 })
local turning = m.always_redraw(function()
  local a = angle:get_value() + turn:get_value() * DEG
  local ux, uy = cos(a), sin(a)
  local d = GX * ux + GY * uy
  if math.abs(d) < 0.005 then d = 0 end
  local foot = { P[1] + SHOW * d * ux, P[2] + SHOW * d * uy, 0.04 }
  return m.VGroup(
    m.Arrow(p3, { P[1] + ux, P[2] + uy, 0.03 }, { buff = 0, color = m.WHITE, stroke_width = 4, tip_length = 0.15 }),
    m.DashedLine(tip, foot, { color = m.GREY_A, stroke_width = 2 }),
    m.Line({ P[1], P[2], 0.04 }, foot, { color = d >= 0 and m.YELLOW or m.MAROON_B, stroke_width = 8 }),
    m.Tex(string.format('D_{\\mathbf u} f = \\nabla f \\cdot \\mathbf u = %.2f', d), { font_size = 28 })
      :move_to({ 0, -3.35, 0 }):fix_in_frame()
  )
end)
scene:play(m.FadeOut(gx_arrow), m.FadeOut(gy_arrow), m.FadeOut(g_value), m.FadeIn(turning))
scene:play(m.ChangeValue(angle, G_ANGLE + 2 * PI, { run_time = 5 }))
scene:wait(1.5)
scene:play(m.ChangeValue(angle, G_ANGLE + 2 * PI + PI / 2, { run_time = 2 }))

-- The level curve through P is perpendicular to the gradient.
local level_p = level_group(f(P[1], P[2]), 0.03, { color = m.WHITE, stroke_width = 5 })
local tx, ty = -GY / GN, GX / GN
local tangent = m.DashedLine({ P[1] - 0.9 * tx, P[2] - 0.9 * ty, 0.03 }, { P[1] + 0.9 * tx, P[2] + 0.9 * ty, 0.03 },
  { color = m.WHITE, stroke_width = 2 })
local gxn, gyn = GX / GN, GY / GN
local s = 0.14
local corner = m.VMobject({
  { P[1] + s * tx, P[2] + s * ty, 0.03 },
  { P[1] + s * tx + s * gxn, P[2] + s * ty + s * gyn, 0.03 },
  { P[1] + s * gxn, P[2] + s * gyn, 0.03 },
}, { color = m.WHITE, stroke_width = 2 })
local level_text = m.Tex('f = f(P) \\approx 0.63', { font_size = 28 })
level_text:move_to({ 0, 2.95, 0 })
level_text:fix_in_frame()
scene:play(m.Create(level_p), m.Write(level_text), { run_time = 1.5 })
scene:play(m.Create(tangent), m.Create(corner))
scene:wait(2)

-- The graph rises out of the map; the map drops below it.
local flat = m.Surface(function(u, v) return { u, v, 0 } end, {
  u_range = { -R, R }, v_range = { -R, R }, resolution = { 40, 40 }, color = m.BLUE_E, opacity = 0.85,
})
local surface = m.Surface(function(u, v) return { u, v, f(u, v) } end, {
  u_range = { -R, R }, v_range = { -R, R }, resolution = { 40, 40 }, color = m.BLUE_E, opacity = 0.85,
})
local lifted = m.VGroup()
for k, lv in ipairs(levels) do lifted:add(level_group(lv, lv + 0.01, { color = colors[k], stroke_width = 3 })) end
local floor_group = m.VGroup(map, field, p_dot, g_arrow, level_p, tangent, corner)

scene:play(m.FadeOut(turning), m.FadeOut(level_text), m.FadeOut(p_label), m.FadeOut(axes), m.FadeOut(labels))
scene:move_camera({
  phi = 70 * DEG, theta = -62 * DEG, zoom = 1.0, focus = { 0, 0, 0.6 }, run_time = 2.5,
  added_anims = { floor_group:animate():shift({ 0, 0, FLOOR }), field:animate():set_opacity(0.45) },
})
scene:add(flat)
scene:play(m.Transform(flat, surface), m.TransformFromCopy(map, lifted), { run_time = 3 })
scene:wait(1)

-- Steepest ascent: follow the gradient from a start point to the top.
local path = { { 1.75, -1.45 } }
for _ = 1, 600 do
  local x, y = path[#path][1], path[#path][2]
  local gx, gy = grad(x, y)
  local n = sqrt(gx * gx + gy * gy)
  if n < 1e-6 then break end
  local nx, ny = x + 0.02 * gx / n, y + 0.02 * gy / n
  -- Stop once a step no longer climbs: the top is within a step.
  if f(nx, ny) <= f(x, y) then break end
  path[#path + 1] = { nx, ny }
end
local floor_pts, surf_pts = {}, {}
for k, p in ipairs(path) do
  floor_pts[k] = { p[1], p[2], FLOOR + 0.03 }
  surf_pts[k] = { p[1], p[2], f(p[1], p[2]) + 0.03 }
end
local floor_path = m.VMobject(floor_pts, { color = m.YELLOW, stroke_width = 4 })
local surf_path = m.VMobject(surf_pts, { color = m.YELLOW, stroke_width = 6 })
local climb = m.ValueTracker(1)
local climber = m.always_redraw(function()
  local k = math.max(1, math.min(#path, math.floor(climb:get_value() + 0.5)))
  local x, y = path[k][1], path[k][2]
  local z = f(x, y)
  local gx, gy = grad(x, y)
  local n = sqrt(gx * gx + gy * gy)
  local g = m.VGroup(m.Dot({ x, y, z + 0.04 }, { color = m.YELLOW, radius = 0.08 }))
  if n > 0.15 then
    -- Uphill along the surface: one step along grad f / |grad f| rises |grad f|.
    local d = m.normalize(m.vec(gx / n, gy / n, n)) * 0.7
    g:add(m.Arrow({ x, y, z + 0.04 }, { x + d[1], y + d[2], z + 0.04 + d[3] },
      { buff = 0, color = m.YELLOW, stroke_width = 4, tip_length = 0.16 }))
  end
  return g
end)
local ascent_text = m.Text('steepest ascent: follow $\\nabla f$', { font_size = 28, color = m.YELLOW })
ascent_text:move_to({ 0, 2.95, 0 })
ascent_text:fix_in_frame()
scene:play(m.FadeIn(climber), m.Write(ascent_text))
scene:play(m.Create(floor_path), m.Create(surf_path), m.ChangeValue(climb, #path),
  { run_time = 5, rate_func = m.linear })
scene:wait(1)
scene:begin_ambient_camera_rotation(0.18)
scene:wait(6)
scene:stop_ambient_camera_rotation()

scene:install()
