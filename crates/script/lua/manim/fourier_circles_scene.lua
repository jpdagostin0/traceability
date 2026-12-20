-- FourierCirclesScene (3b1b's _2019/diffyq/part2/fourier_series.py): chains
-- of vectors rotating at whole-number frequencies, added tip to tail, with
-- their circles and the path the last tip draws.
--
-- manim drives everything from a `vector_clock` ValueTracker whose updater
-- adds `slow_factor * dt` every frame. A timeline scene can be drawn at any
-- time, so the clock here is a function of the scene time: `m.VectorClock`
-- keeps keys (value, rate, optional ramp) set at the scene time when they
-- are made, and runs through every play and wait like manim's updater.
-- The vectors, circles and drawn path are redrawn mobjects (one per vector,
-- so each can be styled, faded and transformed on its own) reading the
-- clock and the vectors' coefficients at the drawing time.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, sqrt, atan2, floor, max, min, abs, TAU = math.sin, math.cos, math.sqrt, math.atan2, math.floor,
  math.max, math.min, math.abs, 2 * math.pi
local vec, tovec, rgb, new_mobject = I.vec, I.tovec, I.rgb, I.new_mobject

--- The drawing time while drawing, else the scene's current time.
local function now(scene)
  if I.drawing and I.drawing.time then return I.drawing.time end
  return scene.time
end

-- A no-op animation that runs `on_begin(scene, run_time)` when its play
-- starts (the play has set its run time by then).
local function marker(on_begin, opts)
  opts = opts or {}
  local a = setmetatable({}, { __index = M.Animation })
  a.run_time = opts.run_time or 1
  a.rate_func = opts.rate_func or I.smooth
  a.lag_ratio = 0
  a.opts = opts
  a._begin = function(self, scene) on_begin(scene, self.run_time, self.rate_func) end
  return a
end

---------------------------------------------------------------------------
-- Keyed values: a value over the scene time, set or ramped at scene times.

local Keyed = {}
Keyed.__index = Keyed

local function keyed(scene, value, lerp)
  return setmetatable({ scene = scene, lerp = lerp, keys = { { t0 = -math.huge, v0 = value } } }, Keyed)
end

local function key_at(keys, t)
  local lo, hi = 1, #keys
  while lo < hi do
    local mid = floor((lo + hi + 1) / 2)
    if keys[mid].t0 <= t then lo = mid else hi = mid - 1 end
  end
  return keys[lo]
end

function Keyed:at(t)
  t = t or now(self.scene)
  local k = key_at(self.keys, t)
  if k.t1 and t < k.t1 then
    return self.lerp(k.v0, k.v1, k.rate_func((t - k.t0) / (k.t1 - k.t0))), k
  end
  return k.v_end or k.v1 or k.v0, k
end

function Keyed:push(key)
  local keys = self.keys
  if keys[#keys].t0 >= key.t0 then
    -- Keys set at the same time replace each other (later ones win).
    while #keys > 1 and keys[#keys].t0 >= key.t0 do table.remove(keys) end
  end
  keys[#keys + 1] = key
end

--- Sets the value from the scene's current time on.
function Keyed:set(v)
  self:push({ t0 = self.scene.time, v0 = v })
end

--- Ramps to `v` over [t0, t0 + run_time] with `rate_func`.
function Keyed:ramp(v, t0, run_time, rate_func)
  local from = self:at(t0)
  if run_time <= 0 or self.scene.skipping then return self:push({ t0 = t0, v0 = v }) end
  local rf = rate_func or I.smooth
  -- A rate function ending elsewhere than 1 (there_and_back) ends there.
  local v_end = math.abs(rf(1) - 1) > 1e-9 and self.lerp(from, v, rf(1)) or nil
  self:push({ t0 = t0, v0 = from, v1 = v, t1 = t0 + run_time, rate_func = rf, v_end = v_end })
end

I.Keyed = keyed

---------------------------------------------------------------------------
-- The vector clock.

local Clock = {}
Clock.__index = Clock

--- A clock running at `rate` (units per scene second) through every play and
--- wait of `scene`, like manim's `vector_clock` with its incrementing updater.
function M.VectorClock(scene, opts)
  opts = opts or {}
  local c = setmetatable({ scene = scene, rate = opts.rate or 1, running = true }, Clock)
  c.keys = { { t0 = -math.huge, v0 = opts.value or 0, rate = 0, base = 0 } }
  c:_key(c.keys[1].v0)
  return c
end

-- Starts a key at the scene's time holding value `v` and the current rate.
function Clock:_key(v, ramp)
  local t = self.scene.time
  local keys = self.keys
  while #keys > 1 and keys[#keys].t0 >= t do table.remove(keys) end
  local k = { t0 = t, v0 = v, rate = self.running and self.rate or 0 }
  if ramp then
    k.v1, k.t1, k.rate_func = ramp.v1, t + ramp.run_time, ramp.rate_func or I.smooth
  end
  keys[#keys + 1] = k
end

--- The clock's value at the drawing time (or the scene's current time).
function Clock:get_value(t)
  t = t or now(self.scene)
  local k = key_at(self.keys, t)
  if k.t1 then
    if t < k.t1 then return k.v0 + (k.v1 - k.v0) * k.rate_func((t - k.t0) / (k.t1 - k.t0)) end
    return k.v1 + k.rate * (t - k.t1)
  end
  if k.rate == 0 then return k.v0 end
  return k.v0 + k.rate * (t - k.t0)
end

function Clock:set_value(v)
  self:_key(v)
  return self
end

function Clock:increment_value(d) return self:set_value(self:get_value(self.scene.time) + d) end

--- Stops the clock (manim's `suspend_updating`, or popping its updater).
function Clock:suspend_updating()
  local v = self:get_value(self.scene.time)
  self.running = false
  return self:_key(v)
end

function Clock:resume_updating()
  local v = self:get_value(self.scene.time)
  self.running = true
  return self:_key(v)
end

--- Units per scene second (manim's `slow_factor`).
function Clock:set_rate(rate)
  local v = self:get_value(self.scene.time)
  self.rate = rate
  return self:_key(v)
end

function Clock:get_rate() return self.rate end

--- An animation moving the clock to `v` over its play (smooth by default;
--- manim's `self.play(vector_clock.set_value, v)`), after which it runs on
--- at its rate if it is running.
function Clock:animate_to(v, opts)
  local clock = self
  return marker(function(scene, run_time, rate_func)
    local from = clock:get_value(scene.time)
    if scene.skipping or run_time <= 0 then return clock:_key(v) end
    clock:_key(from, { v1 = v, run_time = run_time, rate_func = rate_func })
  end, opts)
end

---------------------------------------------------------------------------
-- Complex numbers are `{ re, im }` pairs.

local function cabs(c) return sqrt(c[1] * c[1] + c[2] * c[2]) end
local function lerp_coefs(a, b, t)
  local out = {}
  for i = 1, max(#a, #b) do
    local p, q = a[i] or { 0, 0 }, b[i] or { 0, 0 }
    out[i] = { p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t }
  end
  return out
end
local function to_complex(c)
  if type(c) == 'number' then return { c, 0 } end
  return { c[1] or c.re or 0, c[2] or c.im or 0 }
end

--- `{ r cos(angle), r sin(angle) }`: `r e^{i angle}`.
function M.complex_polar(r, angle) return { r * cos(angle), r * sin(angle) } end

---------------------------------------------------------------------------
-- The scene helper.

local FC = {}
FC.__index = FC

local DEFAULTS = {
  n_vectors = 10,
  big_radius = 2,
  colors = { M.BLUE_D, M.BLUE_C, M.BLUE_E, M.GREY_BROWN },
  vector_config = { buff = 0, max_tip_length_to_length_ratio = 0.35, fill_opacity = 0.75, stroke_width = 6,
    tip_length = 0.35 },
  circle_config = { stroke_width = 1, stroke_opacity = 0.75 },
  base_frequency = 1,
  slow_factor = 0.25,
  center_point = M.ORIGIN,
  parametric_function_step_size = 0.01,
  drawn_path_color = M.YELLOW,
  drawn_path_stroke_width = 2,
  max_circle_stroke_width = 1,
}

--- FourierCirclesScene's CONFIG and methods on `scene`: `opts` overrides
--- the defaults (n_vectors 10, slow_factor 0.25, center_point, colors,
--- vector_config, circle_config, drawn_path_color/stroke_width). Its
--- `vector_clock` (an `m.VectorClock`) starts at 0 running at slow_factor.
function M.FourierCirclesScene(scene, opts)
  opts = opts or {}
  local fc = setmetatable({ scene = scene }, FC)
  for k, v in pairs(DEFAULTS) do fc[k] = v end
  for k, v in pairs(opts) do fc[k] = v end
  local vc = {}
  for k, v in pairs(DEFAULTS.vector_config) do vc[k] = v end
  for k, v in pairs(opts.vector_config or {}) do vc[k] = v end
  fc.vector_config = vc
  fc.center_point = tovec(fc.center_point)
  fc.vector_clock = M.VectorClock(scene, { rate = fc.slow_factor })
  return fc
end

function FC:get_slow_factor() return self.vector_clock:get_rate() end
function FC:get_vector_time() return self.vector_clock:get_value() end

--- 0, 1, -1, 2, -2, ... (`n_vectors` of them), manim's order.
function FC:get_freqs(n)
  n = n or self.n_vectors
  -- Python's range(n // 2, -n // 2, -1), stably sorted by size.
  local out = {}
  local hi, lo = floor(n / 2), -floor((n + 1) / 2)
  for f = hi, lo + 1, -1 do out[#out + 1] = f end
  table.sort(out, function(a, b)
    if abs(a) ~= abs(b) then return abs(a) < abs(b) end
    return a > b
  end)
  return out
end

function FC:get_coefficients()
  local out = {}
  for i = 1, self.n_vectors do out[i] = { 0, 0 } end
  return out
end

--- Points spaced evenly by arc length along a closed path: `path` is a
--- VMobject or a list of points / flat xyz list.
local function path_points(path)
  local p = path
  if I.is_mobject(path) then
    p = {}
    for _, leaf in ipairs(path:family_leaves()) do
      for i = 1, #leaf.points do p[#p + 1] = leaf.points[i] end
    end
  elseif type(path[1]) == 'table' then
    p = I.flat(path)
  end
  return p
end

--- manim's `get_coefficients_of_path`: c_n = sum f(t) e^{-2 pi i n t} dt
--- over `n_samples` points spread evenly by arc length along the closed
--- `path` (relative to `center_point`), for each frequency.
function FC:get_coefficients_of_path(path, opts)
  opts = opts or {}
  local freqs = opts.freqs or self:get_freqs()
  local n = opts.n_samples or 2000
  local p = path_points(path)
  local xs, ys = M.sample_closed_path(p, n)
  local cx, cy = self.center_point[1], self.center_point[2]
  local out = {}
  for i, f in ipairs(freqs) do
    local sr, si = 0, 0
    for k = 0, n - 1 do
      local a = -TAU * f * k / n
      local c, s = cos(a), sin(a)
      local x, y = xs[k] - cx, ys[k] - cy
      sr = sr + x * c - y * s
      si = si + x * s + y * c
    end
    out[i] = { sr / n, si / n }
  end
  return out
end

--- `n` points (x and y arrays, 0-based) spread evenly by arc length along
--- the closed path through the flat xyz list `p`.
function M.sample_closed_path(p, n)
  local count = #p / 3
  local len = { [1] = 0 }
  for i = 2, count + 1 do
    local a, b = i - 1, (i - 1) % count + 1
    local dx, dy = p[3 * b - 2] - p[3 * a - 2], p[3 * b - 1] - p[3 * a - 1]
    len[i] = len[i - 1] + sqrt(dx * dx + dy * dy)
  end
  local total = len[count + 1]
  local xs, ys = {}, {}
  local seg = 2
  for k = 0, n - 1 do
    local d = total * k / n
    while seg < count + 1 and len[seg] < d do seg = seg + 1 end
    local a, b = seg - 1, (seg - 1) % count + 1
    local span = len[seg] - len[seg - 1]
    local u = span > 0 and (d - len[seg - 1]) / span or 0
    xs[k] = p[3 * a - 2] + u * (p[3 * b - 2] - p[3 * a - 2])
    ys[k] = p[3 * a - 1] + u * (p[3 * b - 1] - p[3 * a - 1])
  end
  return xs, ys
end

---------------------------------------------------------------------------
-- Rotating vectors.

local Vectors = {}

-- The chain's points (flat x, y lists, 0..n) at time `t`, cached per time.
local function chain_at(vs, t)
  local cache = vs._cache
  local clock = vs.fc.vector_clock:get_value(t)
  local coefs, key = vs.coefs:at(t)
  local center = vs.center_keyed:at(t)
  if cache and cache.t == t and cache.clock == clock and cache.key == key and cache.center == center then
    return cache
  end
  local freqs = vs.freqs
  local function build(cs)
    local xs, ys = { [0] = center[1] }, { [0] = center[2] }
    local x, y = center[1], center[2]
    for i, f in ipairs(freqs) do
      local c = cs[i] or { 0, 0 }
      local a = TAU * f * clock
      local ca, sa = cos(a), sin(a)
      x, y = x + c[1] * ca - c[2] * sa, y + c[1] * sa + c[2] * ca
      xs[i], ys[i] = x, y
    end
    return xs, ys
  end
  local xs, ys
  if key.morph and key.t1 and t < key.t1 then
    -- manim's transition_to_alt_path: each vector moves in a straight line
    -- from where it was to where the new chain puts it.
    local u = key.rate_func((t - key.t0) / (key.t1 - key.t0))
    local ax, ay = build(key.v0)
    local bx, by = build(key.v1)
    xs, ys = {}, {}
    for i = 0, #freqs do xs[i], ys[i] = ax[i] + (bx[i] - ax[i]) * u, ay[i] + (by[i] - ay[i]) * u end
  else
    xs, ys = build(coefs)
  end
  cache = { t = t, xs = xs, ys = ys, coefs = coefs, clock = clock, key = key, center = center }
  vs._cache = cache
  return cache
end

local function style_of(leaf, s)
  s = s or leaf
  return s.stroke_color or leaf.stroke_color, s.stroke_width or leaf.stroke_width,
    (s.stroke_opacity or 1)
end

local function arrow_leaf(a, b, vc, color, width, opacity)
  local len = sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
  if len < (vc.min_length or 1e-9) or opacity <= 0 then return nil end
  local tip = vc.tip_length or 0.35
  local ratio = vc.max_tip_length_to_length_ratio or 0.35
  -- manim thins short vectors (max_stroke_width_to_length_ratio 5).
  local w = min(width, (vc.max_stroke_width_to_length_ratio or 5) * len)
  return new_mobject('arrow', {
    points = { a[1], a[2], 0, b[1], b[2], 0 }, stroke_color = color, fill_color = color, stroke_width = w,
    stroke_opacity = opacity, fill_opacity = 1, tip_length = tip, max_tip_ratio = ratio,
  })
end

local function circle_leaf(cx, cy, r, color, width, opacity, min_r)
  if r < (min_r or 1e-4) or opacity <= 0 or width <= 0 then return nil end
  local n = max(12, min(96, floor(r * 64)))
  local pts = {}
  for k = 0, n - 1 do
    local a = TAU * k / n
    pts[3 * k + 1], pts[3 * k + 2], pts[3 * k + 3] = cx + r * cos(a), cy + r * sin(a), 0
  end
  return new_mobject('path', {
    points = pts, closed = true, stroke_color = color, stroke_width = width, stroke_opacity = opacity,
    fill_color = color, fill_opacity = 0,
  })
end

local function built_group(leaf)
  local g = new_mobject('group')
  if leaf then g.submobjects[1] = leaf end
  return g
end

--- manim's `get_rotating_vectors`: a VGroup with one redrawn arrow per
--- frequency, chained tip to tail from `center` (the scene's center_point;
--- a point or a function of nothing). `opts.freqs`, `opts.coefficients`
--- (complex `{ re, im }` or real numbers) default to `get_freqs()` /
--- `get_coefficients()`. `vector_config.min_length` skips shorter vectors
--- and circles (too small to see). Each vector is a mobject of its own: set its
--- stroke (`set_stroke`, `set_opacity`, Transform, FadeOut) like any other.
--- The group has `freqs`, `get_coefficients()`, `set_coefficients(list)`,
--- `morph_to(list, opts)` (an animation), `set_center(p)`, `get_end()`
--- (the last tip), `get_ends()`.
function FC:get_rotating_vectors(opts)
  opts = opts or {}
  local freqs = opts.freqs or self:get_freqs()
  local coefs = {}
  for i, c in ipairs(opts.coefficients or self:get_coefficients()) do coefs[i] = to_complex(c) end
  local group = M.VGroup()
  group.fc = self
  group.freqs = freqs
  group.coefs = keyed(self.scene, coefs, lerp_coefs)
  group.center_keyed = keyed(self.scene, tovec(opts.center or self.center_point), function(a, b, u)
    return vec(a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, 0)
  end)
  local vc = opts.vector_config or self.vector_config
  group.vector_config = vc
  local color = rgb(vc.color or M.WHITE)
  for i, f in ipairs(freqs) do
    local v
    v = new_mobject('dynamic', {
      stroke_color = color, stroke_width = vc.stroke_width or 6, stroke_opacity = 1, styled = true,
    })
    v.builder = function(s)
      local ch = chain_at(group, now(self.scene))
      local c, w, o = style_of(v, s)
      return built_group(arrow_leaf({ ch.xs[i - 1], ch.ys[i - 1] }, { ch.xs[i], ch.ys[i] }, vc, c, w, o))
    end
    v.freq, v.index, v.vectors = f, i, group
    group:add(v)
  end
  for k, fn in pairs(Vectors) do group[k] = fn end
  return group
end

function Vectors:get_coefficients(t) return (self.coefs:at(t or now(self.fc.scene))) end
--- Jumps to new coefficients from the scene's current time.
function Vectors:set_coefficients(list)
  local cs = {}
  for i, c in ipairs(list) do cs[i] = to_complex(c) end
  self.coefs:set(cs)
  return self
end
--- An animation interpolating the coefficients (manim's UpdateFromAlphaFunc
--- setting `vect.coefficient`), or with `opts.morph` moving each vector in a
--- straight line to its place in the new chain (transition_to_alt_path).
function Vectors:animate_coefficients(list, opts)
  opts = opts or {}
  local cs = {}
  for i, c in ipairs(list) do cs[i] = to_complex(c) end
  local vs = self
  return marker(function(scene, run_time, rate_func)
    local from = vs.coefs:at(scene.time)
    if scene.skipping or run_time <= 0 then return vs.coefs:push({ t0 = scene.time, v0 = cs }) end
    local v_end = math.abs(rate_func(1) - 1) > 1e-9 and lerp_coefs(from, cs, rate_func(1)) or nil
    vs.coefs:push({ t0 = scene.time, v0 = from, v1 = cs, t1 = scene.time + run_time, rate_func = rate_func,
      morph = opts.morph, v_end = v_end })
  end, opts)
end
function Vectors:morph_to(list, opts)
  opts = opts or {}
  opts.morph = true
  return self:animate_coefficients(list, opts)
end
function Vectors:set_center(p)
  self.center_keyed:set(tovec(p))
  return self
end
function Vectors:get_center_point() return self.center_keyed:at(now(self.fc.scene)) end
--- The chain's tips at the drawing time (vecs; index 0 is the start).
function Vectors:get_ends()
  local ch = chain_at(self, now(self.fc.scene))
  local out = {}
  for i = 0, #self.freqs do out[i] = vec(ch.xs[i], ch.ys[i], 0) end
  return out
end
function Vectors:get_end()
  local ch = chain_at(self, now(self.fc.scene))
  local n = #self.freqs
  return vec(ch.xs[n], ch.ys[n], 0)
end
--- Vector `i`'s start and end now.
function Vectors:get_start_and_end(i)
  local ch = chain_at(self, now(self.fc.scene))
  return vec(ch.xs[i - 1], ch.ys[i - 1], 0), vec(ch.xs[i], ch.ys[i], 0)
end

--- A redrawn copy of vector `i` starting at `center` (a point or a function
--- of nothing), scaled by `opts.scale` (manim's top-row copies).
function Vectors:get_vector_copy(i, center, opts)
  opts = opts or {}
  local group, fc = self, self.fc
  local scale = opts.scale or 1
  local vc = opts.vector_config or self.vector_config
  local v = new_mobject('dynamic', {
    stroke_color = rgb(opts.color or vc.color or M.WHITE), stroke_width = opts.stroke_width or vc.stroke_width or 6,
    stroke_opacity = 1, styled = true,
  })
  v.builder = function(s)
    local ch = chain_at(group, now(fc.scene))
    local c0 = type(center) == 'function' and tovec(center()) or tovec(center)
    local dx, dy = (ch.xs[i] - ch.xs[i - 1]) * scale, (ch.ys[i] - ch.ys[i - 1]) * scale
    local col, w, o = style_of(v, s)
    return built_group(arrow_leaf(c0, { c0[1] + dx, c0[2] + dy }, vc, col, w, o))
  end
  v.freq, v.index = self.freqs[i], i
  return v
end

--- manim's `get_circles`: one redrawn circle per vector, centred on its
--- start, radius its length, colours cycling through `colors`.
function FC:get_circles(vectors, opts)
  opts = opts or {}
  local group = M.VGroup()
  local cc = self.circle_config
  for i, v in ipairs(vectors.submobjects) do
    group:add(self:get_circle(vectors, i, {
      color = opts.color or self.colors[(i - 1) % #self.colors + 1],
      stroke_width = opts.stroke_width or cc.stroke_width, stroke_opacity = opts.stroke_opacity or cc.stroke_opacity,
    }))
  end
  return group
end

--- The circle of vector `i`; `opts.center`/`opts.scale` place a copy
--- elsewhere (top-row copies).
function FC:get_circle(vectors, i, opts)
  opts = opts or {}
  local fc = self
  local c = new_mobject('dynamic', {
    stroke_color = rgb(opts.color or M.BLUE), stroke_width = opts.stroke_width or 1,
    stroke_opacity = opts.stroke_opacity or 0.75, styled = true,
  })
  local scale, center = opts.scale or 1, opts.center
  c.builder = function(s)
    local ch = chain_at(vectors, now(fc.scene))
    local x0, y0 = ch.xs[i - 1], ch.ys[i - 1]
    local r = sqrt((ch.xs[i] - x0) ^ 2 + (ch.ys[i] - y0) ^ 2) * scale
    if center then
      local p = type(center) == 'function' and tovec(center()) or tovec(center)
      x0, y0 = p[1], p[2]
    end
    local col, w, o = style_of(c, s)
    return built_group(circle_leaf(x0, y0, r, col, w, o, vectors.vector_config.min_length))
  end
  c.index = i
  return c
end

--- The decreasing stroke widths of FourierOfPiSymbol (max(mcsw / k, mcsw):
--- every circle at `max_circle_stroke_width`, as the original computes).
function FC:set_decreasing_stroke_widths(circles)
  for _, c in ipairs(circles.submobjects) do c.stroke_width = self.max_circle_stroke_width end
  I.touch(circles)
  return circles
end

-- The sum path's points (flat xyz) for coefficients `cs`, t in [0, 1].
local function sum_path(vectors, cs, center, samples)
  local pts = {}
  local freqs = vectors.freqs
  for k = 0, samples do
    local t = k / samples
    local x, y = center[1], center[2]
    for i, f in ipairs(freqs) do
      local c = cs[i]
      if c and (c[1] ~= 0 or c[2] ~= 0) then
        local a = TAU * f * t
        local ca, sa = cos(a), sin(a)
        x, y = x + c[1] * ca - c[2] * sa, y + c[1] * sa + c[2] * ca
      end
    end
    pts[3 * k + 1], pts[3 * k + 2], pts[3 * k + 3] = x, y, 0
  end
  return pts
end

--- manim's `get_vector_sum_path`: the static curve the vectors' sum traces
--- for t in [0, 1] with their coefficients now.
function FC:get_vector_sum_path(vectors, opts)
  opts = opts or {}
  local samples = opts.samples or floor(1 / self.parametric_function_step_size + 0.5)
  local pts = sum_path(vectors, vectors.coefs:at(self.scene.time), vectors.center_keyed:at(self.scene.time), samples)
  return I.vmobject(pts, { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width or 2 })
end

--- manim's `get_drawn_path` with its path fader: the sum path, faded just
--- ahead of the last tip (`fade_rate` 0.2) so the newest stretch is
--- brightest, following the coefficients and clock at the drawing time.
function FC:get_drawn_path(vectors, opts)
  opts = opts or {}
  local fc = self
  local samples = opts.samples or floor(1 / self.parametric_function_step_size + 0.5)
  local fade_rate = opts.fade_rate or 0.2
  local pieces = opts.pieces or 48
  local cache = {}
  local p = new_mobject('dynamic', {
    stroke_color = rgb(opts.color or self.drawn_path_color),
    stroke_width = opts.stroke_width or self.drawn_path_stroke_width, stroke_opacity = 1, styled = true,
  })
  p.builder = function(s)
    local t = now(fc.scene)
    local cs, key = vectors.coefs:at(t)
    -- While the vectors morph (transition_to_alt_path) the path stays.
    if key.morph and key.t1 and t < key.t1 then cs = key.v0 end
    local center = vectors.center_keyed:at(t)
    local pts
    if cache.cs == cs and cache.center == center then
      pts = cache.pts
    else
      pts = sum_path(vectors, cs, center, samples)
      local ramping = key.t1 and t < key.t1 and not key.morph
      if not ramping then cache = { cs = cs, pts = pts, center = center } end
    end
    local alpha = (fc.vector_clock:get_value(t) - (opts.lag or 0)) % 1
    local col, w, o = style_of(p, s)
    local g = new_mobject('group')
    local n = samples
    local per = max(1, floor(n / pieces))
    for k0 = 0, n - 1, per do
      local k1 = min(n, k0 + per)
      local mid = (k0 + k1) / 2 / n
      local f = ((mid - alpha) % 1) ^ fade_rate
      if f > 0.02 then
        local seg = {}
        for k = k0, k1 do
          seg[#seg + 1], seg[#seg + 2], seg[#seg + 3] = pts[3 * k + 1], pts[3 * k + 2], 0
        end
        g.submobjects[#g.submobjects + 1] = new_mobject('path', {
          points = seg, stroke_color = col, stroke_width = w * f, stroke_opacity = o * f, fill_opacity = 0,
          fill_color = col,
        })
      end
    end
    if opts.to_tip ~= false then
      -- manim's get_path_end: the last stretch reaches the moving tip.
      local tip = chain_at(vectors, t)
      local nn = #vectors.freqs
      local k = floor(alpha * n)
      g.submobjects[#g.submobjects + 1] = new_mobject('path', {
        points = { pts[3 * k + 1], pts[3 * k + 2], 0, tip.xs[nn], tip.ys[nn], 0 }, stroke_color = col,
        stroke_width = w, stroke_opacity = o, fill_opacity = 0, fill_color = col,
      })
    end
    return g
  end
  return p
end

--- Waits one full turn of the base frequency (manim's `run_one_cycle`).
function FC:run_one_cycle()
  self.scene:wait(1 / self:get_slow_factor())
  return self
end
