-- The graph every part of the video works on: f(x, y) = x^2 y + sin(y)
-- over [-1.6, 1.6]^2, the point (-1, 1) on it, slicing planes, slice curves,
-- tangent lines and rise-over-run nudges. The video ("Partial derivatives
-- and graphs", Khan Academy) was drawn in graphing software, not manim, so
-- these pieces are built from its captions in manim's 3D style.
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The module is the state the parts share (one require per chapter).
local m = require 'manim'

local G = {}

G.DEG = m.DEGREES
G.R = 1.6
-- z at full scale, as the video's grapher: the graph is a tall, steep
-- valley that runs past the top and bottom of the frame.
G.Z_UNIT = 1
G.X0, G.Y0 = -1, 1
G.CURVE_COLOR = m.RED
G.TANGENT_COLOR = 0x3050F8 -- the video's deep blue
G.X_COLOR, G.Y_COLOR = m.BLUE_C, m.RED_C
-- The video's colours: light blue graph, yellow axes, white formula, the
-- x work in green and the y work in yellow.
G.SURFACE_COLOR = m.BLUE_B
G.MESH_OPACITY = 0.12
G.AXES_COLOR = m.YELLOW
G.X_WORK, G.Y_WORK = 0x66E04F, m.YELLOW
G.WORK_SIZE = 34

function G.f(x, y) return x * x * y + math.sin(y) end
function G.fx(x, y) return 2 * x * y end
function G.fy(x, y) return x * x + math.cos(y) end

--- The point on screen for graph coordinates (x, y, z).
function G.p(x, y, z) return m.vec(x, y, (z or 0) * G.Z_UNIT) end

--- The point on the graph above (x, y).
function G.on_graph(x, y) return G.p(x, y, G.f(x, y)) end

G.P = G.on_graph(G.X0, G.Y0)

-- The camera the video mostly looks from.
G.HOME = { phi = 76 * G.DEG, theta = -70 * G.DEG, zoom = 0.8, focus = { 0, 0, 0.4 } }

function G.camera(over)
  local c = {}
  for k, v in pairs(G.HOME) do c[k] = v end
  for k, v in pairs(over or {}) do c[k] = v end
  return c
end

--- `G.camera(over)` with the graph moved `dx` frame units right on screen,
--- leaving the left of the frame to the algebra.
function G.camera_right(dx, over)
  local c = G.camera(over)
  local right = m.vec(-math.sin(c.theta), math.cos(c.theta), 0)
  c.focus = m.vec(c.focus[1], c.focus[2], c.focus[3]) - right * (dx / c.zoom)
  return c
end

--- Facing the plane x = -1 a little from the side (y to the right), the
--- graph between the x work on the left and the y work on the right.
function G.face_x(over)
  local c = { phi = 80 * G.DEG, theta = -12 * G.DEG, zoom = 0.6, focus = m.vec(G.X0, 0.05, 0.6) }
  for k, v in pairs(over or {}) do c[k] = v end
  return c
end

--- Axes with x, y labels.
function G.axes()
  local R = G.R
  local axes = m.ThreeDAxes({
    x_range = { -R - 0.5, R + 0.5, 1 }, y_range = { -R - 0.5, R + 0.5, 1 }, z_range = { -6, 6, 2 },
    x_length = 2 * R + 1, y_length = 2 * R + 1, z_length = 12 * G.Z_UNIT,
    axis_config = { color = G.AXES_COLOR },
  })
  local labels = m.VGroup(
    m.Tex('x', { font_size = 36, color = G.AXES_COLOR }):move_to({ R + 0.85, 0, 0 }),
    m.Tex('y', { font_size = 36, color = G.AXES_COLOR }):move_to({ 0, R + 0.85, 0 }),
    m.Tex('z', { font_size = 36, color = G.AXES_COLOR }):move_to({ 0, 0, 6 * G.Z_UNIT + 0.35 })
  )
  return axes, labels
end

--- The graph: a smooth light blue surface (the video's grapher draws no
--- grid lines; the mesh stays faint).
function G.surface()
  local R = G.R
  local surface = m.Surface(function(u, v) return G.on_graph(u, v) end, {
    u_range = { -R, R }, v_range = { -R, R }, resolution = { 40, 40 }, color = G.SURFACE_COLOR, opacity = 0.9,
  })
  local mesh = m.VGroup()
  for k = 0, 8 do
    local c = -R + 2 * R * k / 8
    local a, b = {}, {}
    for s = 0, 40 do
      local t = -R + 2 * R * s / 40
      a[#a + 1] = G.on_graph(t, c)
      b[#b + 1] = G.on_graph(c, t)
    end
    mesh:add(m.VMobject(a, { color = m.BLUE_A, stroke_width = 1, stroke_opacity = G.MESH_OPACITY }))
    mesh:add(m.VMobject(b, { color = m.BLUE_A, stroke_width = 1, stroke_opacity = G.MESH_OPACITY }))
  end
  return surface, mesh
end

--- A vertical plane: `y = c` when `along_x` (it cuts the graph along x),
--- else `x = c`.
function G.plane(along_x, c, opts)
  opts = opts or {}
  local R = G.R + 0.3
  return m.Surface(function(u, v)
    if along_x then return G.p(u, c, v) end
    return G.p(c, u, v)
  end, { u_range = { -R, R }, v_range = { -3, 3.2 }, resolution = { 1, 1 },
    color = opts.color or m.GREY_A, opacity = opts.opacity or 0.45 })
end

--- The curve the plane `G.plane(along_x, c)` cuts from the graph.
function G.slice(along_x, c, opts)
  opts = opts or {}
  local pts = {}
  for s = 0, 60 do
    local t = -G.R + 2 * G.R * s / 60
    pts[#pts + 1] = along_x and G.on_graph(t, c) or G.on_graph(c, t)
  end
  return m.VMobject(pts, { color = opts.color or G.CURVE_COLOR, stroke_width = opts.stroke_width or 6 })
end

--- The tangent line at P along x (`along_x`) or y, of graph slope `slope`.
function G.tangent(along_x, slope, opts)
  opts = opts or {}
  local h = opts.half_length or 2
  local d = along_x and G.p(1, 0, slope) or G.p(0, 1, slope)
  d = d * (h / math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3]))
  return m.Line(G.P - d, G.P + d, { color = opts.color or G.TANGENT_COLOR, stroke_width = opts.stroke_width or 7 })
end

--- The nudge from P by `h` along x (or y): the run, the rise to the graph
--- and the secant through both, with their labels.
function G.nudge(along_x, h)
  local x1, y1 = G.X0, G.Y0
  if along_x then x1 = x1 + h else y1 = y1 + h end
  local corner = G.p(x1, y1, G.f(G.X0, G.Y0))
  local top = G.on_graph(x1, y1)
  local run = m.Line(G.P, corner, { color = m.WHITE, stroke_width = 4 })
  local rise = m.Line(corner, top, { color = m.YELLOW, stroke_width = 5 })
  local d = top - G.P
  local secant = m.Line(G.P - d * 0.6, top + d * 0.6, { color = m.GREEN, stroke_width = 3 })
  local run_label = m.Tex(along_x and '\\partial x' or '\\partial y', { font_size = 34 })
  -- Along y the rise sits right above the run's end: label the run below it.
  run_label:move_to(G.P + (corner - G.P) * 0.5 + m.vec(0, 0, along_x and 0.3 or -0.35))
  local rise_label = m.Tex('\\partial f', { font_size = 34, color = m.YELLOW })
  rise_label:move_to(corner + (top - corner) * 0.5 + (along_x and m.vec(0.35, 0, 0) or m.vec(0, 0.4, 0)))
  return m.VGroup(run, rise, secant, run_label, rise_label)
end

--- A HUD expression, fixed in frame.
function G.hud(...)
  local t = m.Tex(...)
  t:fix_in_frame()
  return t
end

--- The function's formula, white in the top left corner as the video
--- writes it.
function G.formula()
  local t = m.Tex('f(', 'x', ',', 'y', ')', '=', 'x', '^2', 'y', '+', '\\sin(', 'y', ')', { font_size = 38 })
  t:to_corner(m.UL, 0.3)
  t:fix_in_frame()
  return t
end

--- The video's hand-drawn underline (a small bracket) under a Tex part.
function G.underline(part, color, width)
  local c = part:get_center()
  local w = (width or 0.4) / 2
  local y = c[2] - 0.3
  local u = m.VMobject({ m.vec(c[1] - w, y + 0.1, 0), m.vec(c[1] - w, y, 0), m.vec(c[1] + w, y, 0), m.vec(c[1] + w, y + 0.1, 0) },
    { color = color or G.X_WORK, stroke_width = 3 })
  u:fix_in_frame()
  return u
end

return G
