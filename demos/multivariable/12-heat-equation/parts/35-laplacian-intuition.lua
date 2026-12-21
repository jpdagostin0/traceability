-- LaplacianIntuition (_2019/diffyq/part2/staging.py): a temperature
-- surface over a plate; a point, the line up to the surface, and a small
-- circle of neighbours around it carried onto the surface as the point
-- moves around a rectangle.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Neighbours all around', 896, true)
  -- The video keeps ShowLaplacian's formula on top and shows this surface
  -- small in the lower half.
  local eq = C.d3_equation()
  eq:to_edge(m.UP, m.MED_SMALL_BUFF)
  local group = m.VGroup(eq[4], eq[5], eq[6], eq[7], eq[8])
  local brace = m.Brace(group, m.DOWN)
  local laplacian = m.Tex('\\nabla^2 T', { font_size = 60 })
  laplacian:next_to(brace, m.DOWN)
  local name = m.TexText('“Laplacian”')
  name:next_to(laplacian, m.DOWN)
  local hud = m.VGroup(eq, brace, laplacian, name)
  hud:fix_in_frame()
  scene:add(hud)
  scene:set_camera_orientation({ phi = 70 * C.DEG, theta = -110 * C.DEG, zoom = 0.55, focus = m.vec(0, 0, 4.5) })
  scene:begin_ambient_camera_rotation(0.02)
  local axes = m.ThreeDAxes({ x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 }, z_range = { -4, 4, 1 },
    x_length = 5, y_length = 5, z_length = 4 })
  local function f(x, y) return 2.7 + 0.5 * (math.sin(x) + math.cos(y)) - 0.025 * (x * x + y * y) end
  local plane = m.Surface(function(u, v) return { u, v, 0 } end,
    { u_range = { -5, 5 }, v_range = { -5, 5 }, resolution = { 1, 1 }, color = m.WHITE, opacity = 0.1 })
  local surface = m.Surface(function(u, v) return { u, v, f(u, v) } end,
    { u_range = { -5, 5 }, v_range = { -5, 5 }, resolution = 32, color = m.BLUE, opacity = 0.25 })
  local mesh = m.SurfaceMesh(surface, { resolution = 33, stroke_color = m.BLUE, stroke_width = 0.3 })
  scene:add(axes, plane, surface, mesh)

  local px, py = m.ValueTracker(2), m.ValueTracker(-2)
  local function point() return m.vec(px:get_value(), py:get_value(), 0) end
  local dot = m.always_redraw(function() return m.Dot(point(), { color = m.GREEN, radius = 0.08 }) end)
  local line = m.always_redraw(function()
    local p = point()
    return m.DashedLine(p, m.vec(p[1], p[2], f(p[1], p[2])), { color = m.YELLOW, stroke_width = 2 })
  end)
  local function ring(lift)
    local p, pts = point(), {}
    for k = 0, 40 do
      local a = 2 * math.pi * k / 40
      local x, y = p[1] + 0.25 * math.cos(a), p[2] + 0.25 * math.sin(a)
      pts[#pts + 1] = m.vec(x, y, lift and f(x, y) + 0.02 or 0.01)
    end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 })
  end
  local circle = m.always_redraw(function() return ring(false) end)
  local surface_circle = m.always_redraw(function() return ring(true) end)

  scene:play(m.FadeIn(dot, { scale = 5 }))
  scene:play(m.Create(line))
  scene:play(m.FadeIn(circle))
  -- Lift the ring onto the surface (a transformed copy of a one-off ring
  -- stayed behind as a stray circle once the point moved on).
  scene:play(m.FadeIn(surface_circle, { shift = m.OUT }))
  for _, v in ipairs({ { -4, 0 }, { 0, -1 }, { 4, 0 }, { 0, 1 } }) do
    scene:play(m.ChangeValue(px, px:get_value() + v[1], { run_time = 3 }),
      m.ChangeValue(py, py:get_value() + v[2], { run_time = 3 }))
  end
  scene:stop_ambient_camera_rotation()
end
