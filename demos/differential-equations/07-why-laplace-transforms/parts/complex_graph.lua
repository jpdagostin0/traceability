-- get_complex_graph (integration.py): |f(s)| as a surface over an s-plane,
-- coloured by the phase of f(s), with a faint mesh.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/integration.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local G = {}

--- Complex arithmetic on { re, im } pairs, enough for rational functions.
function G.mul(a, b) return { a[1] * b[1] - a[2] * b[2], a[1] * b[2] + a[2] * b[1] } end
function G.add(a, b) return { a[1] + b[1], a[2] + b[2] } end
function G.sub(a, b) return { a[1] - b[1], a[2] - b[2] } end
function G.div(a, b)
  local d = b[1] * b[1] + b[2] * b[2]
  if d < 1e-18 then return { 1e9, 0 } end
  return { (a[1] * b[1] + a[2] * b[2]) / d, (a[2] * b[1] - a[1] * b[2]) / d }
end
function G.abs(a) return math.sqrt(a[1] * a[1] + a[2] * a[2]) end
function G.exp(a)
  local r = math.exp(a[1])
  return { r * math.cos(a[2]), r * math.sin(a[2]) }
end

--- z_to_color: hue from the phase, saturation 0.5, lightness 0.5.
function G.phase_rgb(z, sat, lum)
  sat, lum = sat or 0.5, lum or 0.5
  local h = (math.atan2(z[2], z[1]) / (2 * math.pi)) % 1
  local function f(n)
    local k = (n + h * 12) % 12
    return lum - sat * math.min(lum, 1 - lum) * math.max(-1, math.min(k - 3, 9 - k, 1))
  end
  return { f(0), f(8), f(4) }
end

--- An s-plane (manim's ComplexPlane with coordinate labels): `plane.n2p`.
function G.s_plane(opts)
  opts = opts or {}
  local xr, yr = opts.x_range or { -3, 3 }, opts.y_range or { -3, 3 }
  local unit = opts.unit or 1
  local plane = m.NumberPlane({
    x_range = { xr[1], xr[2], 1 }, y_range = { yr[1], yr[2], 1 },
    x_length = (xr[2] - xr[1]) * unit, y_length = (yr[2] - yr[1]) * unit,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2, stroke_opacity = 1 },
    faded_line_ratio = opts.faded_line_ratio or 1,
  })
  if opts.center then plane:move_to(opts.center) end
  local labels = m.VGroup()
  local fs = opts.font_size or 20
  for x = xr[1], xr[2] do
    if x ~= 0 then
      labels:add(m.Tex(tostring(x), { font_size = fs, color = m.GREY_A }):next_to(plane:c2p(x, 0), m.DR, 0.05))
    end
  end
  for y = yr[1], yr[2] do
    if y ~= 0 then
      local s = (y == 1 and '' or y == -1 and '-' or tostring(y)) .. 'i'
      labels:add(m.Tex(s, { font_size = fs, color = m.GREY_A }):next_to(plane:c2p(0, y), m.DL, 0.05))
    end
  end
  local group = m.VGroup(plane, labels)
  group.plane, group.labels, group.unit = plane, labels, unit
  group.x_range, group.y_range = xr, yr
  function group.n2p(z)
    if type(z) == 'number' then z = { z, 0 } end
    return plane:c2p(z[1], z[2])
  end
  return group
end

--- The graph of `func({ re, im })` over `s_plane`: Group(surface, mesh).
--- Heights are capped smoothly at `cap` so poles stay spikes.
function G.complex_graph(s_plane, func, opts)
  opts = opts or {}
  local xr, yr = s_plane.x_range, s_plane.y_range
  local unit = s_plane.unit
  local cap = opts.cap or 6
  local res = opts.resolution or 61
  local o = s_plane.n2p({ 0, 0 })
  local function height(z)
    local a = unit * G.abs(func(z)) * (opts.scale or 1)
    return cap * (1 - math.exp(-a / cap))
  end
  local surface = m.Surface(function(u, v)
    return { o[1] + u * unit, o[2] + v * unit, height({ u, v }) }
  end, { u_range = { opts.min_real or xr[1], xr[2] }, v_range = { yr[1], yr[2] },
    resolution = { res, res }, color = m.BLUE_D, opacity = opts.opacity or 0.7 })
  surface:set_color_by_function(function(p)
    return G.phase_rgb(func({ (p[1] - o[1]) / unit, (p[2] - o[2]) / unit }))
  end)
  local graph = m.Group(surface)
  if opts.mesh ~= false then
    local mesh = m.SurfaceMesh(surface, { resolution = opts.mesh_resolution or 31,
      stroke_color = m.WHITE, stroke_width = 1, stroke_opacity = 0.15 })
    graph:add(mesh)
  end
  graph.surface = surface
  return graph
end

--- A yellow dot with a glow (TrueDot + GlowDot).
function G.glow_dot(point, color)
  color = color or m.YELLOW
  return m.VGroup(
    m.Dot(point, { radius = 0.2, color = color, fill_opacity = 0.25 }),
    m.Dot(point, { radius = 0.06, color = color })
  )
end

return G
