-- The gradient on the graph: a hiker on the bowl z = x^2 + y^2 heads
-- straight uphill; projected onto the input plane that direction points
-- away from the origin, like every arrow of the gradient field seen from
-- below. "The gradient points in the direction of steepest ascent."
--
-- No source class (the video's graph was a live 3D grapher): built from
-- the captions in the manim style of the video's other scenes.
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
  scene:clear()
  C.flat_camera(scene)
  local axes, labels = C.axes()
  local surface = C.paraboloid({ opacity = 0.75 })
  local field = m.VectorField(function(p) return m.vec(C.grad_f(p[1], p[2])) end, {
    x_min = -3, x_max = 3, y_min = -3, y_max = 3, max_magnitude = 8, z = 0.01,
    vector_config = { stroke_width = 3, tip_length = 0.12, max_tip_length_to_length_ratio = 0.25 },
  })
  field:set_opacity(0.35)
  scene:add(axes, field)
  scene:move_camera({ phi = C.GRAPH_CAMERA.phi, theta = C.GRAPH_CAMERA.theta, zoom = C.GRAPH_CAMERA.zoom,
    focus = C.GRAPH_CAMERA.focus, run_time = 2.5, added_anims = { m.FadeIn(labels) } })
  scene:play(m.FadeIn(surface), { run_time = 1.2 })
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
  local question = C.hud(m.TexText('Which direction increases altitude fastest?', { font_size = 32 }), m.UP, 0.2)
  scene:play(m.Write(question))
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
  scene:play(m.FadeOut(question), m.Create(drop), m.TransformFromCopy(hiker, foot_dot), { run_time = 1.5 })
  scene:wait(4)
  local n = sqrt(P[1] * P[1] + P[2] * P[2])
  local flat = m.Arrow(foot, foot + m.vec(P[1], P[2], 0) / n * 1.1,
    { buff = 0, color = m.YELLOW, stroke_width = 5, tip_length = 0.22 })
  local radial = m.DashedLine(m.vec(0, 0, 0.02), foot, { color = m.GREY_A, stroke_width = 2 })
  local away = C.hud(m.TexText('directly away from the origin', { font_size = 32, color = m.YELLOW }), m.UP, 0.2)
  scene:play(m.GrowArrow(flat))
  scene:play(m.Create(radial), m.Write(away))
  scene:wait(5)

  -- 3:43, "I'll erase this": look at things from the very bottom.
  scene:section('Seen from the bottom', { source = 223 })
  scene:play(m.FadeOut(m.VGroup(drop, radial, up, hiker, away)))
  scene:wait(2)
  scene:move_camera({ phi = 155 * DEG, theta = -70 * DEG, zoom = 0.95, focus = { 0, 0, 0.6 }, run_time = 3,
    added_anims = { field:animate():set_opacity(1), surface:animate():set_opacity(0.45) } })
  scene:wait(3)
  local outer = m.VGroup()
  for _, arrow in ipairs(field.submobjects) do
    local q = arrow.field_point
    if q[1] * q[1] + q[2] * q[2] > 1 then outer:add(arrow) end
  end
  scene:play(m.LaggedStartMap(m.Indicate, outer, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait(3)

  -- 4:02, the gradient points in the direction of steepest ascent.
  scene:section('Direction of steepest ascent', { source = 242 })
  scene:move_camera({ phi = C.GRAPH_CAMERA.phi, theta = C.GRAPH_CAMERA.theta, zoom = C.GRAPH_CAMERA.zoom,
    focus = C.GRAPH_CAMERA.focus, run_time = 3,
    added_anims = { surface:animate():set_opacity(0.75), m.FadeOut(flat), m.FadeOut(foot_dot) } })
  local nabla = m.Tex('\\nabla f', { font_size = 44 })
  local words = m.TexText('Direction of steepest ascent', { font_size = 40, color = m.YELLOW })
  local note = m.VGroup(nabla, m.TexText('points in the', { font_size = 40 }), words)
  note:arrange(m.DOWN, m.SMALL_BUFF)
  C.hud(note)
  -- In the corner: centred at the top, its backing hid the z axis and label.
  note:to_corner(m.UL, 0.3)
  scene:play(m.FadeIn(m.VGroup(note.background_rectangle, nabla, note[3])))
  scene:wait(3)
  scene:play(m.Write(words), { run_time = 2.5 })
  scene:begin_ambient_camera_rotation(0.08)
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
