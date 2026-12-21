-- The gradient on the graph: a hiker on the bowl z = x^2 + y^2 heads
-- straight uphill; projected onto the input plane that direction points
-- away from the origin, like every arrow of the gradient field seen from
-- below. "The gradient points in the direction of steepest ascent."
--
-- No source class (the video's graph was a live 3D grapher): built from
-- the video and its captions in manim style; the board stays on the left
-- and the note "direction of steepest ascent" goes up top right.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local sqrt = math.sqrt

--- An arrow of `length` on the bowl at (x, y) heading along the plane
--- direction (dx, dy), tangent to the surface.
local function surface_arrow(x, y, dx, dy, length, color)
  local n = sqrt(dx * dx + dy * dy)
  dx, dy = dx / n, dy / n
  local gx, gy = C.grad_f(x, y)
  local d = m.normalize(m.vec(dx, dy, C.ZS * (gx * dx + gy * dy))) * length
  local base = m.vec(x, y, C.ZS * C.f(x, y) + 0.03)
  return m.Arrow3D(base, base + d, { color = color, stroke_width = 5, tip_length = 0.2 })
end

return function(scene)
  scene:section('What does this have to do with the graph?', { source = 172 })
  local surface, field = C.bowl, C.field
  scene:move_camera(C.camera({ theta = -62 * DEG, run_time = 2.5 }))
  scene:play(m.Indicate(surface, { color = m.WHITE, scale_factor = 1, run_time = 1.2 }))
  scene:wait(1)

  -- 2:57, a hiker on a mountain, sitting at some point of the graph.
  scene:section('A hiker on the graph', { source = 177 })
  local P = { 1.05, -0.85 }
  local top = m.vec(P[1], P[2], C.ZS * C.f(P[1], P[2]) + 0.03)
  local hiker = m.Dot(top, { color = m.PINK, radius = 0.1 })
  scene:wait(5)
  scene:play(m.GrowFromCenter(hiker))
  scene:wait(2)

  -- 3:11, which way should I walk to climb fastest?
  scene:section('Which way is uphill fastest?', { source = 191 })
  scene:play(m.Indicate(hiker, { scale_factor = 1.8 }))
  scene:wait(6)
  local up = surface_arrow(P[1], P[2], P[1], P[2], 1.3, m.YELLOW)
  local around = surface_arrow(P[1], P[2], -P[2], P[1], 1.3, m.GREY_B)
  local down = surface_arrow(P[1], P[2], -P[1], -P[2], 1.3, m.MAROON_B)
  scene:play(m.GrowArrow(up))
  scene:wait(1)
  scene:play(m.GrowArrow(around))
  scene:play(m.GrowArrow(down))
  scene:play(m.FadeOut(around), m.FadeOut(down), m.Indicate(up))
  scene:wait(1)

  -- 3:27, project the point down onto the input space.
  scene:section('Project down to the input plane', { source = 207 })
  local foot = m.vec(P[1], P[2], 0.02)
  local drop = m.DashedLine(top, foot, { color = m.PINK, stroke_width = 3 })
  local foot_dot = m.Dot(foot, { color = m.PINK, radius = 0.08 })
  scene:play(m.Create(drop), m.TransformFromCopy(hiker, foot_dot), { run_time = 1.5 })
  scene:wait(4)
  local n = sqrt(P[1] * P[1] + P[2] * P[2])
  local flat = m.Arrow(foot, foot + m.vec(P[1], P[2], 0) / n * 1.1,
    { buff = 0, color = m.YELLOW, stroke_width = 5, tip_length = 0.22 })
  local radial = m.DashedLine(m.vec(0, 0, 0.02), foot, { color = m.GREY_A, stroke_width = 2 })
  scene:play(m.GrowArrow(flat))
  scene:play(m.Create(radial))
  scene:wait(5)

  -- 3:43, "I'll erase this": look at things from the very bottom.
  scene:section('Seen from the bottom', { source = 223 })
  scene:play(m.FadeOut(m.VGroup(drop, radial, up, hiker)))
  scene:wait(2)
  scene:move_camera(C.camera({ phi = 172 * DEG, theta = -70 * DEG, zoom = 1.1, focus = { 0, 0, 0.6 }, run_time = 3,
    added_anims = { field:animate():set_opacity(1), surface:animate():set_opacity(0.45),
      C.plane:animate():set_opacity(0.3) } }))
  scene:wait(3)
  local outer = m.VGroup()
  for _, arrow in ipairs(field.submobjects) do
    local q = arrow.field_point
    if q[1] * q[1] + q[2] * q[2] > 1 then outer:add(arrow) end
  end
  scene:play(m.LaggedStartMap(m.Indicate, outer, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait(3)

  -- 4:02, the gradient points in the direction of steepest ascent: the
  -- video's note top right.
  scene:section('Direction of steepest ascent', { source = 242 })
  scene:move_camera(C.camera({ run_time = 3,
    added_anims = { surface:animate():set_opacity(1), C.plane:animate():set_opacity(0.7),
      m.FadeOut(flat), m.FadeOut(foot_dot) } }))
  C.note = C.steepest_note()
  scene:play(m.Indicate(m.VGroup(C.B.nabla, C.B.partials)))
  scene:wait(3)
  scene:play(m.Write(C.note), { run_time = 2.5 })
  scene:begin_ambient_camera_rotation(0.04)
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
