-- GaussianIntegral, the base class of CylinderSlices and CartesianSlices:
-- the function e^{-(x^2 + y^2)}, its axes and graph, cylinders under it and
-- slices of it. Plus manimgl's frame angles for the shared scene's camera.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local exp, sin, cos, TAU = math.exp, math.sin, math.cos, 2 * math.pi
local G = {}

function G.func(x, y) return exp(-x * x - y * y) end

--- manimgl's `frame.reorient(theta, phi)` (degrees) as camera angles: its
--- theta 0 looks along +y like manim CE's -90 degrees.
function G.orient(theta, phi, extra)
  local o = { theta = (theta - 90) * m.DEGREES, phi = phi and phi * m.DEGREES }
  for k, v in pairs(extra or {}) do o[k] = v end
  return o
end

--- Animates the camera over `opts.run_time` without waiting (so adds and
--- waits can run during the move, as manimgl's frame animations do).
function G.camera_to(scene, opts)
  local c = scene.camera_state
  local from = { phi = c.phi, theta = c.theta, focus = m.vec(c.focus[1], c.focus[2], c.focus[3]), height = c.height }
  scene:set_camera_orientation(opts)
  local e = scene.camera_events[#scene.camera_events]
  e.from, e.t1, e.rate_func = from, scene.time + (opts.run_time or 1), opts.rate_func or m.smooth
end

--- get_axes: 3D axes 8 x 8 x 3 for x, y in [-3, 3], z in [0, 1.5], their
--- origin 0.5 below the scene's; `axes.labels` are x, y, z.
function G.get_axes()
  local axes = m.ThreeDAxes({
    x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { 0, 1.5, 0.5 },
    width = 8, height = 8, z_length = 3, axis_config = { color = m.GREY_C },
  })
  axes:shift(m.vec(0, 0, -0.5) - axes:c2p(0, 0, 0))
  local labels = m.VGroup(
    m.Tex('x'):move_to(axes:c2p(3, 0, 0) + 0.4 * m.RIGHT),
    m.Tex('y'):move_to(axes:c2p(0, 3, 0) + 0.4 * m.UP),
    m.Tex('z'):move_to(axes:c2p(0, 0, 1.5) + 0.4 * m.OUT)
  )
  axes.labels = labels
  axes:add(labels)
  return axes
end

local GRAPH_COLOR = m.interpolate_color(m.BLUE_E, m.BLACK, 0.6)

--- get_gaussian_graph: the surface z = e^{-(x^2 + y^2)} over the axes.
function G.get_gaussian_graph(axes, opts)
  opts = opts or {}
  return m.Surface(function(x, y) return axes:c2p(x, y, G.func(x, y)) end, {
    u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = opts.resolution or { 48, 48 },
    color = opts.color or GRAPH_COLOR, opacity = opts.opacity or 1,
  })
end

--- The mesh over the graph (21 x 21 lines, faint white).
function G.get_mesh(graph)
  return m.SurfaceMesh(graph, { resolution = { 21, 21 }, stroke_color = m.WHITE, stroke_width = 0.5, stroke_opacity = 0.25 })
end

--- get_cylinder: radius r, as tall as the graph there, standing on the xy plane.
function G.get_cylinder(axes, r, opts)
  opts = opts or {}
  r = math.max(r, 1e-5)
  local xu, zu = axes.x_axis:get_unit_size(), axes.z_axis:get_unit_size()
  local h = G.func(r, 0) * zu
  local cyl = m.Cylinder({ radius = r * xu, height = h, color = opts.color or m.BLUE_E, opacity = opts.opacity or 1,
    resolution = { 1, 48 } })
  cyl:shift(axes:c2p(0, 0, 0) + m.vec(0, 0, h / 2))
  return cyl
end

--- get_thick_cylinder: the cylinder at r, a ring on its top `dr` wide (in
--- coordinates) and the cylinder at r + dr of the same height.
function G.get_thick_cylinder(axes, r, dr, opts)
  opts = opts or {}
  local xu, zu = axes.x_axis:get_unit_size(), axes.z_axis:get_unit_size()
  local h = G.func(r, 0) * zu
  local o = axes:c2p(0, 0, 0)
  local color, opacity = opts.color or m.BLUE_E, opts.opacity or 1
  local function side(radius)
    return m.Surface(function(u, v) return o + m.vec(radius * cos(v), radius * sin(v), u * h) end,
      { u_range = { 0, 1 }, v_range = { 0, TAU }, resolution = { 1, 48 }, color = color, opacity = opacity })
  end
  local R, D = r * xu, dr * xu
  local annulus = m.Surface(function(u, v) return o + m.vec((R + u * D) * cos(v), (R + u * D) * sin(v), h) end,
    { u_range = { 0, 1 }, v_range = { 0, TAU }, resolution = { 1, 48 }, color = color, opacity = opacity })
  return m.Group(side(R), annulus, side(R + D))
end

--- get_x_slice: the graph's cross-section at y: a filled face under the
--- curve and the curve itself.
function G.get_x_slice(axes, y, opts)
  opts = opts or {}
  local h = G.func(0, y)
  local face = m.Surface(function(x, v) return axes:c2p(x, y, v * h * exp(-x * x)) end, {
    u_range = { -3, 3 }, v_range = { 0, 1 }, resolution = { 60, 1 },
    color = opts.fill_color or m.BLUE_E, opacity = opts.fill_opacity or 0.5,
  })
  local pts = {}
  for i = 0, 60 do
    local x = -3 + 6 * i / 60
    pts[#pts + 1] = axes:c2p(x, y, G.func(x, y))
  end
  local curve = m.VMobject(pts, { color = opts.stroke_color or m.BLUE, stroke_width = opts.stroke_width or 2 })
  local slice = m.Group(face, curve)
  slice.face, slice.curve = face, curve
  return slice
end

--- ShowIncreasingSubsets: the members appear one after another over `run_time`.
function G.show_increasing_subsets(scene, members, run_time)
  local n = #members
  for i = 1, n do
    scene:add(members[i])
    scene:wait(run_time / n)
  end
end

return G
