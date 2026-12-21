-- Shared pieces of the Laplace scenes: complex numbers as (re, im) pairs, a
-- complex value tracker, the SPlane base class (s-plane, s dot and label,
-- exp plane, output paths) and IntegrateComplexExponential's helpers (mean
-- vectors, dynamic paths and vector sums), plus the camera's `reorient`.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/
-- exponentials.py SPlane, integration.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local exp, cos, sin, sqrt, floor = math.exp, math.cos, math.sin, math.sqrt, math.floor
local PI = math.pi
local unpack = unpack or table.unpack

local L = {}
L.TAU = 2 * PI
L.DEG = PI / 180

-- Complex arithmetic on pairs.
function L.cexp(re, im) local r = exp(re) return r * cos(im), r * sin(im) end
function L.cmul(a, b, c, d) return a * c - b * d, a * d + b * c end
function L.cdiv(a, b, c, d)
  local q = c * c + d * d
  if q == 0 then return 1e9, 0 end
  return (a * c + b * d) / q, (b * c - a * d) / q
end
function L.cabs(a, b) return sqrt(a * a + b * b) end

--- Hex string of a manim colour, for `\textcolor`.
function L.hex(c) return string.format('#%06X', m.interpolate_color(c, c, 0)) end
L.S_HEX, L.T_HEX = L.hex(m.YELLOW), L.hex(m.BLUE)

--- The videos' t2c = { "{s}": YELLOW, "{t}": BLUE }: `{s}`/`{t}` (and
--- `{w}` = omega in pink) are coloured inside one Tex.
function L.color_tex(str)
  str = str:gsub('{s}', '{\\textcolor{' .. L.S_HEX .. '}{s}}')
  str = str:gsub('{t}', '{\\textcolor{' .. L.T_HEX .. '}{t}}')
  str = str:gsub('{w}', '{\\textcolor{' .. L.hex(m.PINK) .. '}{\\omega}}')
  return str
end
function L.tex(str, opts) return m.Tex(L.color_tex(str), opts) end

--- A complex value over time: two ValueTrackers.
function L.ComplexTracker(re, im)
  local t = { re = m.ValueTracker(re or 0), im = m.ValueTracker(im or 0) }
  function t.get() return t.re:get_value(), t.im:get_value() end
  --- Animation to `re + i im`.
  function t.to(re2, im2, opts)
    opts = opts or {}
    return m.AnimationGroup(m.ChangeValue(t.re, re2, { rate_func = opts.rate_func }),
      m.ChangeValue(t.im, im2, { rate_func = opts.rate_func }), { run_time = opts.run_time or 1 })
  end
  function t.set(re2, im2) t.re:set_value(re2) t.im:set_value(im2) end
  return t
end

--- The camera: manimgl's `frame.reorient(theta, phi, gamma, center, height)`
--- (degrees; theta 0, phi 0 looks straight down with x to the right).
function L.reorient(scene, theta, phi, center, height, run_time, added)
  local opts = { theta = (theta - 90) * L.DEG, phi = phi * L.DEG, focus = center or { 0, 0, 0 },
    zoom = 8 / (height or 8), run_time = run_time, added_anims = added }
  if run_time and run_time > 0 then
    scene:move_camera(opts)
  else
    scene:set_camera_orientation(opts)
    if added and #added > 0 then
      local list = { unpack(added) }
      scene:play(unpack(list))
    end
  end
end

--- Back to the flat 2D camera (start of every 2D part).
function L.flat(scene)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation({ phi = 0, theta = -90 * L.DEG, zoom = 1, focus = { 0, 0, 0 } })
end

--- A complex plane `x_range` square (the videos' ComplexPlane).
function L.plane(x_range, y_range, opts)
  opts = opts or {}
  y_range = y_range or x_range
  local w = opts.width or (x_range[2] - x_range[1])
  local h = w * (y_range[2] - y_range[1]) / (x_range[2] - x_range[1])
  local plane = m.ComplexPlane({
    x_range = { x_range[1], x_range[2], 1 }, y_range = { y_range[1], y_range[2], 1 },
    width = w, height = h, faded_line_ratio = opts.faded_line_ratio or 1,
    background_line_style = { stroke_color = opts.line_color or m.BLUE_D, stroke_width = opts.line_width or 1,
      stroke_opacity = opts.line_opacity or 1 },
    axis_config = { stroke_width = opts.axis_width or 1 },
  })
  if opts.labels ~= false then L.add_labels(plane, opts.font_size or 16) end
  return plane
end

--- Coordinate labels: integers on the real axis, `ki` on the imaginary one.
function L.add_labels(plane, font_size)
  local g = m.VGroup()
  local x0, x1 = plane.x_range[1], plane.x_range[2]
  local y0, y1 = plane.y_range[1], plane.y_range[2]
  local fs = font_size or 16
  for x = math.ceil(x0), floor(x1) do
    if x ~= 0 then g:add(m.Tex(tostring(x), { font_size = fs }):next_to(plane:n2p(x, 0), m.DOWN, 0.08)) end
  end
  for y = math.ceil(y0), floor(y1) do
    if y ~= 0 then
      local s = y == 1 and 'i' or (y == -1 and '-i' or (y .. 'i'))
      g:add(m.Tex(s, { font_size = fs }):next_to(plane:n2p(0, y), m.LEFT, 0.08))
    end
  end
  plane:add(g)
  plane.coordinate_labels = g
  return g
end

--- `plane:n2p(x, y)` as a vector with z.
function L.n2p(plane, re, im) return plane:c2p(re, im or 0) end

--- Formats a complex number like the videos' s labels.
function L.format_complex(re, im, places, hide_zero)
  places = places or 1
  local fmt = '%.' .. places .. 'f'
  local function num(x, sign)
    local s = string.format(fmt, math.abs(x))
    if sign then return (x < 0 and '-' or '+') .. s end
    return (x < 0 and '-' or '') .. s
  end
  local re0 = math.abs(re) < 0.5 * 10 ^ -places
  local im0 = math.abs(im) < 0.5 * 10 ^ -places
  if hide_zero and im0 then return num(re, true) end
  if hide_zero and re0 then return num(im, true) .. 'i' end
  return num(re, true) .. num(im, true) .. 'i'
end

--- SPlane's s dot (yellow) and `s = ...` label, following `ct`.
function L.s_dot_and_label(plane, ct, opts)
  opts = opts or {}
  local dot = m.always_redraw(function()
    local re, im = ct.get()
    return m.Dot(plane:n2p(re, im), { radius = opts.radius or 0.06, color = m.YELLOW })
  end)
  local label = m.always_redraw(function()
    local re, im = ct.get()
    local text = 's = ' .. L.format_complex(re, im, opts.places or 1, opts.hide_zero ~= false)
    local t = m.Tex(text, { font_size = opts.font_size or 30, color = m.YELLOW })
    t:next_to(plane:n2p(re, im), m.UR, 0.08)
    return t
  end)
  return dot, label
end

--- SPlane.get_exp_plane: a small plane, faint lines.
function L.exp_plane(x_range, width)
  x_range = x_range or { -2, 2 }
  local p = L.plane(x_range, x_range, { width = width or 4, labels = false, line_width = 1 })
  return p
end

--- e^{z t} for t in [t0, t1] as a curve on `plane` (`zfun()` gives z).
function L.exp_path(plane, zr, zi, t0, t1, opts)
  opts = opts or {}
  local n = opts.samples or math.max(8, floor((t1 - t0) * (opts.per_unit or 12)))
  local pts = {}
  for k = 0, n do
    local t = t0 + (t1 - t0) * k / n
    local x, y = L.cexp(zr * t, zi * t)
    pts[#pts + 1] = plane:n2p(x, y)
  end
  return m.VMobject(pts, { color = opts.color or m.TEAL, stroke_width = opts.stroke_width or 2,
    opacity = opts.opacity })
end

--- A function made of exponentials: `terms` = { { c_re, c_im, a_re, a_im }, ... }
--- is f(t) = sum c e^{a t}. Its integrand f(t) e^{-s t} at t, and its mean
--- over [n, n + 1] (exactly), for `s = sr + i si`.
function L.exp_sum(terms)
  local F = { terms = terms }
  function F.value(t, sr, si)
    local x, y = 0, 0
    for _, k in ipairs(terms) do
      local er, ei = L.cexp((k[3] - sr) * t, (k[4] - si) * t)
      local a, b = L.cmul(k[1], k[2], er, ei)
      x, y = x + a, y + b
    end
    return x, y
  end
  function F.mean(t0, t1, sr, si)
    local x, y = 0, 0
    for _, k in ipairs(terms) do
      local br, bi = k[3] - sr, k[4] - si
      local e1r, e1i = L.cexp(br * t1, bi * t1)
      local e0r, e0i = L.cexp(br * t0, bi * t0)
      local nr, ni
      if br * br + bi * bi < 1e-12 then
        nr, ni = t1 - t0, 0
      else
        nr, ni = L.cdiv(e1r - e0r, e1i - e0i, br, bi)
      end
      local a, b = L.cmul(k[1], k[2], nr, ni)
      x, y = x + a / (t1 - t0), y + b / (t1 - t0)
    end
    return x, y
  end
  --- The transform sum c / (s - a).
  function F.transform(sr, si)
    local x, y = 0, 0
    for _, k in ipairs(terms) do
      local a, b = L.cdiv(k[1], k[2], sr - k[3], si - k[4])
      x, y = x + a, y + b
    end
    return x, y
  end
  return F
end
L.ONE = L.exp_sum({ { 1, 0, 0, 0 } })
L.COS = L.exp_sum({ { 0.5, 0, 0, 1 }, { 0.5, 0, 0, -1 } })

L.STAGGERED = { m.MAROON_B, m.MAROON_C }

--- A thin arrow on `plane` from complex a to b.
function L.arrow(plane, ar, ai, br, bi, opts)
  opts = opts or {}
  return m.Arrow(plane:n2p(ar, ai), plane:n2p(br, bi), { buff = 0, color = opts.color or m.RED,
    stroke_width = opts.stroke_width or 3, tip_length = opts.tip_length or 0.12,
    max_tip_length_to_length_ratio = 0.4, opacity = opts.opacity })
end

--- The path of f(t) e^{-st} as unit pieces in alternating colours, for
--- t in [0, n_max] (get_dynamic_output_path), following `ct`.
function L.dynamic_path(plane, F, ct, opts)
  opts = opts or {}
  local n_max = opts.t_max or 40
  return m.always_redraw(function()
    local sr, si = ct.get()
    local g = m.VGroup()
    local per = opts.per_unit or 10
    for n = 0, n_max - 1 do
      local pts = {}
      for k = 0, per do
        local x, y = F.value(n + k / per, sr, si)
        pts[#pts + 1] = plane:n2p(x, y)
      end
      g:add(m.VMobject(pts, { color = L.STAGGERED[n % 2 + 1], stroke_width = opts.stroke_width or 2 }))
    end
    return g
  end)
end

--- The tip-to-tail sum of the unit-interval means (get_dynamic_vector_sum),
--- `count` = how many pieces show (a function, default all).
function L.vector_sum(plane, F, sr, si, n_max, opts)
  opts = opts or {}
  local g = m.VGroup()
  local x, y = 0, 0
  for n = 0, n_max - 1 do
    local dx, dy = F.mean(n, n + 1, sr, si)
    -- A diverging sum leaves the plane: stop drawing it there.
    if L.cabs(x + dx, y + dy) > (opts.limit or 12) then break end
    local len = L.cabs(dx, dy) * plane.x_axis:get_unit_size()
    if len > 0.02 then
      g:add(L.arrow(plane, x, y, x + dx, y + dy, { color = L.STAGGERED[n % 2 + 1], stroke_width = opts.stroke_width or 2,
        tip_length = math.min(0.1, 0.4 * len), opacity = opts.opacity }))
    else
      g:add(m.Line(plane:n2p(x, y), plane:n2p(x + dx, y + dy), { color = L.STAGGERED[n % 2 + 1], stroke_width = 1 }))
    end
    x, y = x + dx, y + dy
  end
  return g, x, y
end

function L.dynamic_vector_sum(plane, F, ct, opts)
  opts = opts or {}
  return m.always_redraw(function()
    local sr, si = ct.get()
    local n = opts.t_max or 40
    if opts.count then n = math.max(0, math.min(n, floor(opts.count()))) end
    local g = L.vector_sum(plane, F, sr, si, n, opts)
    return g
  end)
end

--- `always_redraw(f)`, its builds fixed in frame when `fixed`.
function L.redraw(f, fixed)
  return m.always_redraw(function()
    local g = f()
    if fixed and g then g:fix_in_frame() end
    return g
  end)
end

--- The graphs' height for |F| (plane units), softly capped at `cap` as
--- m.get_complex_graph does.
function L.height(abs_value, unit, cap, z_scale)
  local h = abs_value * unit * (z_scale or 1)
  if h ~= h or h > 1e9 then h = 1e9 end
  if not cap then return h end
  local r = h / cap
  return h / (1 + r ^ 4) ^ 0.25
end

--- get_exp_graph_icon: a tiny boxed graph of Re[e^{st}] (real parts scaled
--- down so growth and decay read at that size).
function L.exp_icon(sr, si, opts)
  opts = opts or {}
  local w, h = opts.width or 1, opts.height or 1
  local y_max = opts.y_max or 4
  local scalar = sr > 0 and (opts.pos_real_scalar or 0.1) or (opts.neg_real_scalar or 0.2)
  local nr = sr * scalar
  local x0, y0 = -w / 2, 0
  local pts = {}
  for k = 0, 70 do
    local t = 7 * k / 70
    local y = L.cexp(nr * t, si * t)
    y = math.max(-y_max, math.min(y_max, y))
    pts[#pts + 1] = m.vec(x0 + w * t / 7, y0 + (h / 2) * y / y_max, 0)
  end
  local rect = m.Rectangle({ width = w + 0.2, height = h + 0.2, stroke_color = m.WHITE, stroke_width = 1,
    fill_color = m.BLACK, fill_opacity = 1 })
  local axes = m.VGroup(m.Line(m.vec(x0, 0, 0), m.vec(x0 + w, 0, 0), { stroke_width = 1 }),
    m.Line(m.vec(x0, -h / 2, 0), m.vec(x0, h / 2, 0), { stroke_width = 1 }))
  local graph = m.VMobject(pts, { color = m.YELLOW, stroke_width = 2 })
  local g = m.VGroup(rect, axes, graph)
  g.rect, g.graph = rect, graph
  return g
end

--- A row of separate Tex terms (so each can be boxed or moved), left to right.
function L.row(texs, opts)
  opts = opts or {}
  local g = m.VGroup()
  for _, t in ipairs(texs) do g:add(L.tex(t, { font_size = opts.font_size or 48, display = opts.display })) end
  g:arrange(m.RIGHT, opts.buff or 0.12)
  return g
end

--- manimgl's `rect.animate.surround(mob)`: `rect` moves onto a box around `mob`.
function L.surround(rect, mob, opts)
  opts = opts or {}
  local target = m.SurroundingRectangle(mob, { buff = opts.buff or m.SMALL_BUFF, color = opts.color or rect:get_color(),
    stroke_width = opts.stroke_width or rect.stroke_width or 2 })
  if rect.fixed_in_frame then target:fix_in_frame() end
  return m.Transform(rect, target, { path_arc = opts.path_arc, run_time = opts.run_time })
end

--- The area under `f` from x0 to x1 on `axes` (64 samples), filled.
function L.area(axes, f, x0, x1, opts)
  opts = opts or {}
  local pts = { axes:c2p(x0, 0) }
  for i = 0, 64 do
    local x = x0 + (x1 - x0) * i / 64
    pts[#pts + 1] = axes:c2p(x, f(x))
  end
  pts[#pts + 1] = axes:c2p(x1, 0)
  pts[#pts + 1] = { fill_color = opts.color or m.BLUE, fill_opacity = opts.opacity or 0.5, stroke_width = 0 }
  local a = m.Polygon(unpack(pts))
  a:set_stroke(nil, 0)
  a:set_fill(opts.color or m.BLUE, opts.opacity or 0.5)
  return a
end

--- integration.py's slosh_rate_func: water sloshing down to level.
function L.slosh(cycles)
  cycles = cycles or 3
  return function(t)
    return math.min(m.smooth(math.min(1, 2 * cycles * t)), 1) + 0.7 * math.sin(cycles * L.TAU * t) * (t - 1) ^ 2
  end
end

--- A plane-like adapter: `n2p(x, y)` at `origin()` (a function, so it can
--- follow a tracker) with `unit` per unit, for redraws over moving planes.
function L.frame_plane(origin, unit)
  local P = { x_axis = { get_unit_size = function() return unit end } }
  function P:n2p(x, y)
    local o = origin()
    return m.vec(o[1] + unit * x, o[2] + unit * (y or 0), o[3] or 0)
  end
  P.c2p = P.n2p
  return P
end

--- A ring of short arcs coloured by hue (the videos' hue circle).
function L.hue_circle(center, radius, width)
  local g = m.VGroup()
  local n = 48
  for k = 0, n - 1 do
    local a0, a1 = L.TAU * k / n, L.TAU * (k + 1) / n
    local pts = {}
    for j = 0, 3 do
      local a = a0 + (a1 - a0) * j / 3
      pts[#pts + 1] = m.vec(center[1] + radius * math.cos(a), center[2] + radius * math.sin(a), 0)
    end
    local c = m.hsl_to_rgb(k / n, 0.5, 0.5)
    g:add(m.VMobject(pts, { color = m.interpolate_color(c, c, 0), stroke_width = width or 5 }))
  end
  return g
end

--- A titled card standing in for footage the port can't draw.
function L.card(title, caption)
  return m.ImageMobject(title, { caption = caption })
end

--- DesiredMachine's box: a grey body with a funnel in and out (pointing
--- down), centred.
function L.machine()
  local square = m.Rectangle({ width = 1.5, height = 2, fill_color = m.GREY_D, fill_opacity = 1, stroke_color = m.WHITE,
    stroke_width = 2 })
  local tri_in = m.Polygon(m.vec(-0.25, 0.5, 0), m.vec(0.25, 0, 0), m.vec(-0.25, -0.5, 0),
    { fill_color = m.GREY_D, fill_opacity = 1, stroke_color = m.WHITE, stroke_width = 2 })
  tri_in:move_to(square:get_left())
  local tri_out = tri_in:copy():move_to(square:get_right())
  local g = m.VGroup(tri_in, tri_out, square)
  g:rotate(-math.pi / 2)
  g:center()
  return g
end

return L
