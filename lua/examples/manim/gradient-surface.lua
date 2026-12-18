-- A surface z = f(x, y) with its gradient field, after 3Blue1Brown's
-- multivariable calculus scenes: arrows on the floor point uphill, longest
-- where the surface is steepest, while the camera swings round.
local m = require 'manim'

local function f(x, y) return 1.2 * math.exp(-(x * x + y * y) / 3) * math.cos(x) + 0.15 * y end
local function gradient(x, y)
  local e = math.exp(-(x * x + y * y) / 3)
  local fx = 1.2 * e * (-2 * x / 3 * math.cos(x) - math.sin(x))
  local fy = 1.2 * e * (-2 * y / 3) * math.cos(x) + 0.15
  return fx, fy
end

local scene = m.ThreeDScene({
  title = 'Gradient of a surface',
  description = 'A hilly surface over a floor of arrows pointing uphill, longest where it is steepest, while the camera swings round.',
})
scene:set_camera_orientation({ phi = 70 * m.DEGREES, theta = -60 * m.DEGREES, zoom = 0.8 })

local axes = m.ThreeDAxes({ x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { -2, 2, 1 } })
local surface = m.Surface(function(u, v) return { u, v, f(u, v) } end, {
  u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = { 40, 40 }, color = m.BLUE_D, opacity = 0.8,
})
local arrows = m.VGroup()
for x = -2.5, 2.5, 0.833 do
  for y = -2.5, 2.5, 0.833 do
    local gx, gy = gradient(x, y)
    local scale = 0.5
    arrows:add(m.Arrow3D({ x, y, -2 }, { x + scale * gx, y + scale * gy, -2 }, {
      color = m.interpolate_color(m.BLUE, m.YELLOW, math.min(1, math.sqrt(gx * gx + gy * gy))),
      stroke_width = 3, tip_length = 0.15,
    }))
  end
end
local title = m.Tex('\\nabla f = \\left(\\frac{\\partial f}{\\partial x}, \\frac{\\partial f}{\\partial y}\\right)')
title:to_corner(m.UL)

scene:add_fixed_in_frame_mobjects(title)
scene:play(m.Create(axes))
scene:play(m.Create(surface, { run_time = 2 }))
scene:play(m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.02, run_time = 2 }))
scene:move_camera({ phi = 40 * m.DEGREES, theta = 30 * m.DEGREES, run_time = 4 })
scene:begin_ambient_camera_rotation(0.2)
scene:wait(3)
scene:stop_ambient_camera_rotation()

scene:install()
