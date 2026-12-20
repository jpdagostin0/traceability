-- BringTwoRodsTogether and its subclasses (ShowEvolvingTempGraphWithArrows,
-- TalkThrough1DHeatGraph, DiscreteSetup, ...): the temperature axes, the
-- graph coloured by temperature (manim's "VerticalTempGradient" image), rods
-- coloured by the graph, the arrows of the rate of change and the clock.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (_2019/diffyq/part2/heat_equation.py,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- manim steps the graph forward numerically in an updater; a scrubbable
-- timeline needs the temperature at any time, so the profiles are the exact
-- solutions instead: the two rods' step as its cosine series (insulated
-- ends), and temp_func's decaying sine waves as manim's own formula.
local m = require 'manim'
local C = require 'parts.common'

local H = {}
H.__index = H

local PI, exp, sin, cos = math.pi, math.exp, math.sin, math.cos

H.CONFIG = {
  x_min = -1, x_max = 11, y_min = -10, y_max = 100, y_unit = 0.06,
  graph_x_min = 0, graph_x_max = 10, midpoint = 5, max_temp = 90, min_temp = 10,
  alpha = 1.0, kind = 'step', samples = 120, stroke_width = 3,
  arrow_scale_factor = 0.5, max_magnitude = 1.5,
  freq_amplitude_pairs = {
    { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 }, { 21, 0.1 }, { 41, 0.05 },
  },
}

--- A new heat setup; `opts` overrides CONFIG. `opts.three_d` puts the
--- temperature axis on z and time along y (TalkThrough1DHeatGraph's turn).
function H.new(opts)
  local h = setmetatable({}, H)
  for k, v in pairs(H.CONFIG) do h[k] = v end
  for k, v in pairs(opts or {}) do h[k] = v end
  if not h.arrow_xs then
    h.arrow_xs = {}
    for k = 1, 20 do h.arrow_xs[k] = 10 * k / 21 end
  end
  h.time = m.ValueTracker(0)
  h:setup_axes()
  return h
end

function H:setup_axes()
  local axes = m.Axes({
    x_range = { self.x_min, self.x_max, 1 }, y_range = { self.y_min, self.y_max, 10 },
    x_length = self.x_max - self.x_min, y_length = (self.y_max - self.y_min) * self.y_unit,
  })
  axes:center():to_edge(m.UP)
  if self.shift then axes:shift(self.shift) end
  local o = axes:c2p(0, 0)
  self.ox, self.oy = o[1], o[2]
  local numbers = m.VGroup()
  for _, y in ipairs({ 20, 40, 60, 80 }) do
    numbers:add(m.Tex(tostring(y), { font_size = 28 }):next_to(axes:c2p(0, y), m.LEFT, m.MED_SMALL_BUFF))
  end
  local y_label = m.TexText('Temperature', { font_size = 36 })
  y_label:next_to(axes:c2p(0, self.y_max), m.RIGHT, m.SMALL_BUFF)
  y_label:to_edge(m.UP, 0.2)
  self.axes, self.y_numbers, self.y_label = axes, numbers, y_label
  self.axes_group = m.VGroup(axes, numbers, y_label)
  return axes
end

--- The point of temperature `T` at `x` (three_d: placed at time `t` along y).
function H:P(x, T, t)
  if self.three_d then return m.vec(self.ox + x, (t or 0) * (self.t_unit or 1), self.oy + T * self.y_unit) end
  return m.vec(self.ox + x, self.oy + T * self.y_unit, 0)
end

--- Turns a mobject built in the flat (x, temperature) plane into the
--- three_d placement (manim's orient_mobject_for_3d).
function H.orient(mob)
  return mob:rotate(math.pi / 2, { axis = m.RIGHT, about_point = m.ORIGIN })
end

-- Temperatures -------------------------------------------------------------

--- The decay rate of the sine wave of frequency `f`: temp_func's own
--- alpha f^2 (`decay = 'formula'`, TalkThrough1DHeatGraph's surface), or the
--- heat equation's alpha (2 pi f / 10)^2, which manim's numerically stepped
--- graphs follow (the default).
function H:rate(f)
  if self.decay == 'formula' then return self.alpha * f * f end
  local w = 2 * PI * f / 10
  return self.alpha * w * w
end

function H:T(x, t)
  t = t or 0
  if self.kind == 'step' then
    local hi, lo, L = self.max_temp, self.min_temp, self.graph_x_max
    if t <= 1e-6 then
      if x < self.midpoint - 1e-9 then return hi elseif x > self.midpoint + 1e-9 then return lo end
      return (hi + lo) / 2
    end
    local s = (hi + lo) / 2
    for k = 1, 99, 2 do
      local w = k * PI / L
      local decay = exp(-self.alpha * w * w * t)
      if decay < 1e-6 then break end
      s = s + 2 * (hi - lo) / (k * PI) * sin(k * PI / 2) * cos(w * x) * decay
    end
    return s
  end
  local nx, s = 2 * PI * x / 10, 0
  for _, fa in ipairs(self.freq_amplitude_pairs) do
    s = s + fa[2] * sin(fa[1] * nx) * exp(-self:rate(fa[1]) * t)
  end
  return 50 + 20 * s
end

--- d^2 T / dx^2 at (x, t).
function H:d2T(x, t)
  t = t or 0
  if self.kind == 'step' then
    local L, hi, lo, s = self.graph_x_max, self.max_temp, self.min_temp, 0
    for k = 1, 99, 2 do
      local w = k * PI / L
      local decay = exp(-self.alpha * w * w * math.max(t, 0.02))
      if decay < 1e-6 then break end
      s = s - w * w * 2 * (hi - lo) / (k * PI) * sin(k * PI / 2) * cos(w * x) * decay
    end
    return s
  end
  local k0, nx, s = 2 * PI / 10, 2 * PI * x / 10, 0
  for _, fa in ipairs(self.freq_amplitude_pairs) do
    local w = fa[1] * k0
    s = s - w * w * fa[2] * sin(fa[1] * nx) * exp(-self:rate(fa[1]) * t)
  end
  return 20 * s
end

--- BringTwoRodsTogether.y_to_color.
function H:y_to_color(T)
  local a = (T - self.min_temp) / (self.max_temp - self.min_temp)
  return C.temperature_to_color(-0.8 + 1.6 * a)
end

-- Mobjects -----------------------------------------------------------------

--- The graph at time `t`: short pieces coloured by their temperature.
function H:graph(t, opts)
  opts = opts or {}
  local x0, x1 = opts.x_min or self.graph_x_min, opts.x_max or self.graph_x_max
  local n = opts.samples or self.samples
  local f = opts.f or function(x) return self:T(x, t) end
  local pts, temps = {}, {}
  for i = 0, n do
    local x = x0 + (x1 - x0) * i / n
    temps[i] = f(x)
    pts[i] = self:P(x, temps[i], opts.place_t or 0)
  end
  local g = m.VGroup()
  local chunk = opts.chunk or 4
  for i = 0, n - 1, chunk do
    local seg = {}
    for j = i, math.min(n, i + chunk) do seg[#seg + 1] = pts[j] end
    local mid = temps[math.min(n, i + math.floor(chunk / 2))]
    g:add(m.VMobject(seg, { color = self:y_to_color(mid), stroke_width = opts.stroke_width or self.stroke_width }))
  end
  return g
end

--- A graph following `self.time` (manim's graph with update_graph).
function H:live_graph(opts)
  return m.always_redraw(function() return self:graph(self.time:get_value(), opts) end)
end

--- A rod from x0 to x1 coloured by the temperature at time `t`.
function H:rod(x0, x1, t, opts)
  opts = opts or {}
  local half = (opts.height or 0.2) / 2
  local f = opts.f or function(x) return self:T(x, t) end
  local surf = m.Surface(function(u, v)
    local p = self:P(u, 0, opts.place_t or 0)
    if self.three_d then return { p[1], p[2], p[3] + v } end
    return { p[1], p[2] + v, p[3] }
  end, { u_range = { x0, x1 }, v_range = { -half, half }, resolution = { opts.resolution or 40, 1 },
    opacity = opts.opacity or 1 })
  surf:set_color_by_function(function(p) return self:y_to_color(f(p[1] - self.ox)) end)
  return surf
end

function H:live_rod(x0, x1, opts)
  return m.always_redraw(function() return self:rod(x0, x1, self.time:get_value(), opts) end)
end

--- ShowEvolvingTempGraphWithArrows.add_arrows at time `t`.
function H:arrows(t, xs)
  local g = m.VGroup()
  for _, x in ipairs(xs or self.arrow_xs) do
    local mag = self.arrow_scale_factor * self.y_unit * self:d2T(x, t)
    mag = math.max(-self.max_magnitude, math.min(self.max_magnitude, mag))
    local T = self:T(x, t)
    local p = self:P(x, T, 0)
    if math.abs(mag) > 0.03 then
      local up = self.three_d and m.OUT or m.UP
      g:add(m.Arrow(p, p + up * mag, { buff = 0, color = self:y_to_color(T), stroke_width = 4,
        tip_length = math.min(0.25, 0.4 * math.abs(mag)) }))
    else
      g:add(m.VectorizedPoint(p))
    end
  end
  return g
end

function H:live_arrows(xs)
  return m.always_redraw(function() return self:arrows(self.time:get_value(), xs) end)
end

--- setup_clock: a clock in the upper right and the time below it.
function H:setup_clock(with_words, fixed)
  local clock = m.Clock({ radius = 0.5 })
  clock:to_corner(m.UR):shift(m.LEFT * m.MED_LARGE_BUFF)
  if fixed then clock:fix_in_frame() end
  local center = clock:get_center()
  self.clock = clock
  self.time_label = m.always_redraw(function()
    local d = m.DecimalNumber(self.time:get_value(), { num_decimal_places = 2, font_size = 36 })
    local g = with_words and m.VGroup(m.TexText('Time:', { font_size = 36 }), d):arrange(m.RIGHT, 0.15) or d
    g:next_to(center + m.DOWN * 0.5, m.DOWN, m.MED_SMALL_BUFF)
    if fixed then g:fix_in_frame() end
    return g
  end)
  return clock, self.time_label
end

--- run_clock: `time` seconds pass on the clock and in the temperatures.
function H:run_clock(scene, time, added)
  local anims = {
    m.ClockPassesTime(self.clock, { run_time = time, hours_passed = time }),
    m.ChangeValue(self.time, self.time:get_value() + time, { run_time = time, rate_func = m.linear }),
  }
  for _, a in ipairs(added or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
end

return H
