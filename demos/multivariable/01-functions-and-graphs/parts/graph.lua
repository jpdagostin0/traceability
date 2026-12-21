-- The video's 3D graph: f(x, y) = x^2 + y^2 over a disc of inputs, drawn on
-- 3D axes, with the camera views the 3D parts share. The video (drawn for
-- Khan Academy) has no scene code in 3b1b/videos; this is built in the
-- manim style of its 3D graphs (axes, a meshed surface, a turning camera).
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local G = {}

local DEG = m.DEGREES
local cos, sin, TAU = math.cos, math.sin, 2 * math.pi

G.R = 2.5          -- inputs fill the disc x^2 + y^2 <= R^2
G.Z_UNIT = 0.6     -- screen units per unit of height

function G.f(x, y) return x * x + y * y end

-- The camera on the graph: x comes towards the viewer, y runs right, z up;
-- the focus sits left of the origin so the graph stands right of the
-- formulas in the upper left.
G.VIEW = { phi = 72 * DEG, theta = 22 * DEG, zoom = 0.95, focus = { 1.0, -2.3, 1.7 } }

--- Keeps `mob` in frame coordinates over the 3D scene (the 2D parts and
--- the formulas beside the graph).
function G.hud(mob)
  mob:fix_in_frame()
  return mob
end

--- The axes: x and y from -3 to 3, z from -1 to 7 at `Z_UNIT`, with labels.
function G.axes()
  local axes = m.ThreeDAxes({
    x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { -1, 7, 1 },
    x_length = 6, y_length = 6, z_length = 8 * G.Z_UNIT,
    -- The video's 3D axes are drawn in a dim yellow.
    axis_config = { color = m.YELLOW_E },
  })
  local labels = m.VGroup(
    m.Tex('x', { font_size = 40 }):move_to(axes:c2p(3.5, 0, 0)),
    m.Tex('y', { font_size = 40 }):move_to(axes:c2p(0, 3.5, 0)),
    m.Tex('z', { font_size = 40 }):move_to(axes:c2p(0, 0, 7.6))
  )
  return axes, labels
end

--- The graph of `scale * (x^2 + y^2)` over the disc, a surface and its mesh
--- (circles of constant radius, rays of constant angle).
function G.graph(axes, scale, color, mesh_color)
  scale = scale or 1
  local surface = m.Surface(function(r, t)
    local x, y = r * cos(t), r * sin(t)
    return axes:c2p(x, y, scale * G.f(x, y))
  end, { u_range = { 0, G.R }, v_range = { 0, TAU }, resolution = { 20, 48 },
    color = color or m.BLUE_D, opacity = 0.75 })
  local mesh = m.SurfaceMesh(surface, { resolution = { 6, 17 }, stroke_color = mesh_color or m.BLUE_B,
    stroke_width = 1, stroke_opacity = 0.7 })
  return m.VGroup(surface, mesh)
end

--- A point (x, y, f) of space with the path to it: x along the x axis,
--- y parallel to the y axis, then straight up.
function G.plotted_point(axes, x, y, z, opts)
  opts = opts or {}
  local width = opts.stroke_width or 3
  local lines = m.VGroup(
    m.Line(axes:c2p(0, 0, 0), axes:c2p(x, 0, 0), { color = opts.x_color or m.GREEN, stroke_width = width }),
    m.Line(axes:c2p(x, 0, 0), axes:c2p(x, y, 0), { color = opts.y_color or m.RED, stroke_width = width }),
    -- Heights (outputs) are red, as on the video's 2D graph.
    m.Line(axes:c2p(x, y, 0), axes:c2p(x, y, z), { color = opts.z_color or m.RED, stroke_width = width })
  )
  local dot = m.Dot(axes:c2p(x, y, z), { color = opts.color or m.YELLOW, radius = opts.radius or 0.08 })
  return lines, dot
end

return G
