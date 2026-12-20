-- get_complex_graph: |F(s)| as a surface over a complex plane, coloured by
-- the phase of F(s) (3Blue1Brown's 2025 Laplace videos, _2025/laplace/
-- integration.py `get_complex_graph`, `z_to_color`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan2, sqrt, PI = math.atan2, math.sqrt, math.pi

--- HSL (each 0..1) to an `{ r, g, b }` colour.
function M.hsl_to_rgb(h, s, l)
  h = h % 1
  local function f(n)
    local k = (n + h * 12) % 12
    local a = s * math.min(l, 1 - l)
    return l - a * math.max(-1, math.min(k - 3, 9 - k, 1))
  end
  return { f(0), f(8), f(4) }
end

--- The colour of the complex number `re + i im` by its phase: hue = angle /
--- tau at saturation `sat` (0.5) and luminance `lum` (0.5), as the videos'
--- `z_to_color`.
function M.z_to_color(re, im, sat, lum)
  return M.hsl_to_rgb(atan2(im, re) / (2 * PI), sat or 0.5, lum or 0.5)
end

--- Softly caps `h` at `cap` (nearly `h` below it, never above it).
local function soft_cap(h, cap)
  if not cap then return h end
  local r = h / cap
  return h / (1 + r ^ 4) ^ 0.25
end

--- The graph of `|func(s)|` over `plane` (a ComplexPlane): `func(x, y)`
--- returns the real and imaginary parts of F(x + iy). A Group of the surface
--- (`graph[1]`, heights `unit_size * |F|`, coloured by phase unless
--- `color_by_phase = false`) and its SurfaceMesh (`graph[2]`, white, width 1,
--- opacity 0.15; `mesh_resolution` { 21, 21 }, false for none). Options as
--- the videos': `min_real` (+ `pole_buff`, 1e-3) cuts the domain at that real
--- part, `opacity` 0.7, `resolution` { 61, 61 }, `saturation`/`luminance`
--- 0.5. Extensions: `max_height` softly caps the spikes (default 6 units, so
--- poles stay drawable), `z_scale` (1) stretches heights (the videos'
--- `graph.stretch(0.25, 2)`), `x_range`/`y_range` override the plane's.
function M.get_complex_graph(plane, func, opts)
  opts = opts or {}
  local xr = opts.x_range or plane.x_range
  local yr = opts.y_range or plane.y_range
  local u0, u1 = xr[1], xr[2]
  local v0, v1 = yr[1], yr[2]
  if opts.min_real then u0 = opts.min_real + (opts.pole_buff or 1e-3) end
  local unit = plane.x_axis:get_unit_size()
  local z_scale = opts.z_scale or 1
  local cap = opts.max_height
  if cap == nil then cap = 6 end
  if cap == false then cap = nil end
  local res = opts.resolution or { 61, 61 }
  if type(res) == 'number' then res = { res, res } end
  local o = plane:c2p(0, 0)
  local ux = (plane:c2p(1, 0) - o)
  local uy = (plane:c2p(0, 1) - o)
  local values = {}
  local function value(x, y)
    local key = x .. ',' .. y
    local v = values[key]
    if not v then
      local re, im = func(x, y)
      if re ~= re or im ~= im then re, im = 1e9, 0 end
      v = { re, im }
      values[key] = v
    end
    return v[1], v[2]
  end
  local graph = M.Surface(function(x, y)
    local re, im = value(x, y)
    local h = sqrt(re * re + im * im) * unit
    if h ~= h or h > 1e9 then h = 1e9 end
    h = soft_cap(h * z_scale, cap)
    return { o[1] + ux[1] * x + uy[1] * y, o[2] + ux[2] * x + uy[2] * y, (o[3] or 0) + h }
  end, { u_range = { u0, u1 }, v_range = { v0, v1 }, resolution = res, opacity = opts.opacity or 0.7,
    color = opts.color or M.GREY_B })
  if opts.color_by_phase ~= false then
    local colors = {}
    local nu, nv = res[1], res[2]
    for j = 0, nv do
      for i = 0, nu do
        local re, im = value(u0 + (u1 - u0) * i / nu, v0 + (v1 - v0) * j / nv)
        colors[#colors + 1] = M.z_to_color(re, im, opts.saturation, opts.luminance)
      end
    end
    graph.vertex_colors = colors
  end
  local group = M.Group(graph)
  local mesh_res = opts.mesh_resolution
  if mesh_res == nil then mesh_res = { 21, 21 } end
  if mesh_res then
    local style = opts.mesh_stroke_style or {}
    local mesh = M.SurfaceMesh(graph, { resolution = mesh_res, stroke_color = style.color or M.WHITE,
      stroke_width = style.width or 1, stroke_opacity = style.opacity or 0.15 })
    group:add(mesh)
    group.mesh = mesh
  end
  group.graph = graph
  return group
end

I.soft_cap = soft_cap
