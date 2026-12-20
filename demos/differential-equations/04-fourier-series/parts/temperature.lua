-- TemperatureGraphScene (_2019/diffyq/part3/temperature_graphs.py) for a
-- flat scene: 3D axes x (position on the rod), t (time) and temperature,
-- seen from the side as the video's graphs are, projected by hand; a
-- temperature surface T(x, t) drawn as its mesh, the t = const slice
-- coloured blue (cold) to red (hot), and the constant-time plane.
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local cos, exp, PI, TAU = math.cos, math.exp, math.pi, 2 * math.pi

local T = {}

local Axes = {}
Axes.__index = Axes

--- Axes `opts`: x_max (TAU), y_max (time, 10), z_min/z_max (-3, 3),
--- `width` of the x axis on screen (4), `z_unit` (screen units per degree,
--- width * 0.12), `depth` (the time axis on screen, { width * 0.3, width * 0.2 }),
--- `temp_text` ('Temperature'), `labels` (true).
function T.axes(opts)
  opts = opts or {}
  local a = setmetatable({}, Axes)
  a.x_min, a.x_max = 0, opts.x_max or TAU
  a.y_min, a.y_max = 0, opts.y_max or 10
  a.z_min, a.z_max = opts.z_min or -3, opts.z_max or 3
  local w = opts.width or 4
  a.ux = m.vec(w / (a.x_max - a.x_min), -0.02 * w / (a.x_max - a.x_min), 0)
  local d = opts.depth or { 0.3 * w, 0.2 * w }
  a.ut = m.vec(d[1] / a.y_max, d[2] / a.y_max, 0)
  a.uz = m.vec(0, opts.z_unit or 0.12 * w, 0)
  a.origin = m.vec(0, 0, 0)
  local g = m.VGroup()
  local style = { color = m.GREY_A, stroke_width = 2 }
  a.x_axis = m.Line(a:c2p(0, 0, 0), a:c2p(a.x_max, 0, 0), style)
  a.y_axis = m.Line(a:c2p(0, 0, 0), a:c2p(0, a.y_max, 0), style)
  a.z_axis = m.Line(a:c2p(0, 0, a.z_min), a:c2p(0, 0, a.z_max), style)
  g:add(a.x_axis, a.y_axis, a.z_axis)
  if opts.labels ~= false then
    local fs = opts.label_size or 24
    a.x_label = m.Tex('x', { font_size = fs }):next_to(a:c2p(a.x_max, 0, 0), m.RIGHT, 0.1)
    a.t_label = m.TexText('Time', { font_size = fs }):next_to(a:c2p(0, a.y_max, 0), m.UR, 0.05)
    a.z_label = m.TexText(opts.temp_text or 'Temperature', { font_size = fs })
      :next_to(a:c2p(0, 0, a.z_max), m.UP, 0.1)
    g:add(a.x_label, a.t_label, a.z_label)
  end
  a.group = g
  return a
end

--- The screen point of (x, t, temperature z).
function Axes:c2p(x, t, z)
  local p = self.origin + self.ux * x + self.ut * t + self.uz * (z or 0)
  return m.vec(p[1], p[2], 0)
end

--- Moves the axes (and everything drawn from them later) by `v`.
function Axes:shift(v)
  v = m.tovec(v)
  self.origin = self.origin + v
  self.group:shift(v)
  return self
end

function Axes:move_to(p, edge)
  local c = self.group:get_center()
  if edge then
    local lo, hi = self.group:get_bounds()
    c = m.vec(edge[1] < 0 and lo[1] or (edge[1] > 0 and hi[1] or c[1]), edge[2] < 0 and lo[2] or (edge[2] > 0 and hi[2] or c[2]), 0)
  end
  return self:shift(m.tovec(p) - c)
end

--- Blue (cold) to red (hot) for temperature `z` in [z_min, z_max].
local function temp_color(a, z)
  local u = (z - a.z_min) / (a.z_max - a.z_min)
  u = math.max(0, math.min(1, u))
  return m.interpolate_color(m.BLUE, m.RED, u)
end

--- `get_time_slice_graph`: the curve x -> T(x, t) at time t, coloured by
--- temperature (the video's VerticalTempGradient).
function Axes:time_slice(func, t, opts)
  opts = opts or {}
  local n = opts.samples or 32
  local g = m.VGroup()
  local prev = self:c2p(0, t, func(0, t))
  local pz = func(0, t)
  for k = 1, n do
    local x = self.x_max * k / n
    local z = func(x, t)
    local p = self:c2p(x, t, z)
    g:add(m.Line(prev, p, { color = opts.color or temp_color(self, (z + pz) / 2), stroke_width = opts.stroke_width or 3 }))
    prev, pz = p, z
  end
  return g
end

--- `get_surface`: the surface's mesh, constant-time curves and constant-x
--- lines (`resolution` { nt, nx }, 16 x 16).
function Axes:surface(func, opts)
  opts = opts or {}
  local nt, nx = (opts.resolution or { 16, 16 })[1], (opts.resolution or { 16, 16 })[2]
  local style = { color = opts.color or m.GREY_B, stroke_width = opts.stroke_width or 0.75,
    stroke_opacity = opts.stroke_opacity or 0.55 }
  local g = m.VGroup()
  local samples = 32
  for i = 0, nt do
    local t = self.y_max * i / nt
    local pts = {}
    for k = 0, samples do
      local x = self.x_max * k / samples
      pts[#pts + 1] = self:c2p(x, t, func(x, t))
    end
    g:add(m.VMobject(pts, style))
  end
  for j = 0, nx do
    local x = self.x_max * j / nx
    local pts = {}
    for k = 0, samples do
      local t = self.y_max * k / samples
      pts[#pts + 1] = self:c2p(x, t, func(x, t))
    end
    g:add(m.VMobject(pts, style))
  end
  return g
end

--- `get_const_time_plane` at time `t`: a translucent white rectangle.
function Axes:const_time_plane(t)
  return m.Polygon(self:c2p(0, t, self.z_min), self:c2p(self.x_max, t, self.z_min), self:c2p(self.x_max, t, self.z_max),
    self:c2p(0, t, self.z_max), { stroke_width = 0, fill_color = m.WHITE, fill_opacity = 0.2 })
end

--- ShowLinearity's `get_graph`: sum of s_k cos(k x) e^{-alpha k^2 t},
--- k = freq * pi / L, with s_k read from `trackers` (ValueTrackers).
local KEYS = setmetatable({}, { __mode = 'k' })

function T.graph_func(a, freqs, trackers, alpha)
  alpha = alpha or 0.1
  local L = a.x_max
  local f
  -- What the function depends on, to redraw the surface only on a change.
  f = function(x, t)
    local s = 0
    for i, f in ipairs(freqs) do
      local k = f * PI / L
      s = s + trackers[i]:get_value() * cos(k * x) * exp(-alpha * k * k * t)
    end
    return s
  end
  KEYS[f] = function()
    local parts = {}
    for i, tr in ipairs(trackers) do parts[i] = string.format('%.4f', tr:get_value()) end
    return table.concat(parts, ',')
  end
  return f
end

--- A redrawn surface and its t = 0 slice (or the slice at `t_tracker`).
function T.graph(a, func, opts)
  opts = opts or {}
  local cache = {}
  local key_of = KEYS[func]
  return m.always_redraw(function()
    local t = opts.t_tracker and opts.t_tracker:get_value() or 0
    local key = key_of and key_of() or ''
    local g = m.VGroup()
    if opts.surface ~= false then
      if cache.key ~= key or not key_of then cache = { key = key, surface = a:surface(func, opts) } end
      g:add(cache.surface)
    end
    if cache.slice_key ~= key .. '@' .. t then
      cache.slice, cache.slice_key = a:time_slice(func, t), key .. '@' .. t
    end
    g:add(cache.slice)
    return g
  end)
end

--- `get_d1_equation`: dT/dt (x, t) = alpha d^2T/dx^2 (x, t), t yellow, x green.
function T.d1_equation(opts)
  local Y = m.interpolate_color(m.YELLOW, m.YELLOW, 0)
  local G = m.interpolate_color(m.GREEN, m.GREEN, 0)
  local x, t = '{\\textcolor{' .. G .. '}{x}}', '{\\textcolor{' .. Y .. '}{t}}'
  return m.Tex('{\\partial T \\over \\partial ' .. t .. '}(' .. x .. ', ' .. t .. ') = \\alpha \\cdot '
    .. '{\\partial^2 T \\over \\partial ' .. x .. '^2}(' .. x .. ', ' .. t .. ')', { display = true })
end

return T
