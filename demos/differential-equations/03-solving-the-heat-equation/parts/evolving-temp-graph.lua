-- BringTwoRodsTogether and ShowEvolvingTempGraphWithArrows
-- (_2019/diffyq/part2/heat_equation.py): a temperature graph over a rod,
-- the rod coloured by temperature, a clock, a time label and arrows showing
-- the second derivative. manim steps the graph with finite differences each
-- frame; here the graph is the exact solution with insulated ends (a cosine
-- series of the initial function), read off a time tracker, so any moment
-- of the timeline can be drawn directly.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

local PI, TAU = math.pi, 2 * math.pi
local cos, sin, exp, abs, max, min, floor = math.cos, math.sin, math.exp, math.abs, math.max, math.min, math.floor

local E = {}
E.__index = E

-- BringTwoRodsTogether.CONFIG merged with ShowEvolvingTempGraphWithArrows'.
E.CONFIG = {
  step_size = 0.05,
  axes_config = {
    x_min = -1, x_max = 11, y_min = -10, y_max = 100,
    x_unit = 1, x_tick = 1, include_x_tip = true,
    y_unit = 0.06, y_tick = 10,
  },
  y_labels = { 20, 40, 60, 80 },
  graph_x_min = 0, graph_x_max = 10,
  midpoint = 5, max_temp = 90, min_temp = 10,
  wait_time = 30,
  default_n_rod_pieces = 20,
  alpha = 0.1,
  arrow_scale_factor = 0.5,
  max_magnitude = 1.5,
  freq_amplitude_pairs = {
    { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 }, { 21, 0.1 }, { 41, 0.05 },
  },
  rod_opacity = 1,
  n_modes = 60,
}

local function merge(base, over)
  local r = {}
  for k, v in pairs(base) do r[k] = v end
  for k, v in pairs(over or {}) do
    if type(v) == 'table' and type(r[k]) == 'table' and getmetatable(v) == nil and v[1] == nil then
      r[k] = merge(r[k], v)
    else
      r[k] = v
    end
  end
  return r
end
E.merge = merge

--- A new scene state with `config` over the defaults. `config.initial_function`
--- (x -> temperature) overrides the default sum of sines.
function E.new(scene, config)
  local self = setmetatable({ scene = scene }, E)
  self.cfg = merge(E.CONFIG, config)
  self.time = m.ValueTracker(0)
  return self
end

-- ShowEvolvingTempGraphWithArrows.temp_func.
function E:temp_func(x, t)
  local s = 0
  local new_x = TAU * x / 10
  for _, fa in ipairs(self.cfg.freq_amplitude_pairs) do
    local freq, amp = fa[1], fa[2]
    s = s + amp * sin(freq * new_x) * exp(-(self.cfg.alpha * freq * freq) * t)
  end
  return 50 + 20 * s
end

function E:initial_function(x)
  if self.cfg.initial_function then return self.cfg.initial_function(self, x) end
  return self:temp_func(x, 0)
end

-- setup_axes: axes centred and pushed to the top, with "Temperature" and
-- numbers on the y axis.
function E:setup_axes()
  local a = self.cfg.axes_config
  local axes = m.Axes({
    x_range = { a.x_min, a.x_max, a.x_tick }, y_range = { a.y_min, a.y_max, a.y_tick },
    x_length = (a.x_max - a.x_min) * a.x_unit, y_length = (a.y_max - a.y_min) * a.y_unit,
    axis_config = { include_tip = true, stroke_width = a.stroke_width },
    x_axis_config = { include_tip = a.include_x_tip },
  })
  axes:center():to_edge(m.UP)
  if self.cfg.y_axis_label ~= false then
    local label = m.TexText(self.cfg.temp_text or 'Temperature')
    -- Clear of the axis tip (manim's get_y_axis_label keeps MED_SMALL_BUFF
    -- from the axis top; our tip is wider), then up to the frame's edge.
    label:next_to(axes.y_axis:get_corner(m.UR), m.RIGHT, m.MED_SMALL_BUFF)
    label:to_edge(m.UP)
    axes.y_axis.label = label
    axes.y_axis:add(label)
  end
  if #self.cfg.y_labels > 0 then
    local nums = m.VGroup()
    for _, y in ipairs(self.cfg.y_labels) do
      nums:add(m.Tex(m.format_number(y), { font_size = 30 }):next_to(axes:c2p(0, y), m.LEFT, 0.2))
    end
    axes.y_axis:add(nums)
    axes.y_axis.numbers = nums
  end
  self.axes = axes
  return axes
end

function E:add_axes()
  self:setup_axes()
  self.scene:add(self.axes)
  return self.axes
end

--- Prepares the exact evolution: cosine coefficients of the initial
--- function on the graph's interval (insulated ends), and the diffusivity
--- in graph units (manim diffuses in screen units, alpha / x_unit^2 here,
--- with the graph's own y scale cancelling).
function E:prepare()
  local c = self.cfg
  local x0, x1 = c.graph_x_min, c.graph_x_max
  local L = x1 - x0
  local N = c.n_modes
  local samples = 800
  local f = {}
  for i = 0, samples do f[i] = self:initial_function(x0 + L * (i + 0.5 - 0.5) / samples) end
  local coefs = {}
  for n = 0, N do
    local s = 0
    for i = 0, samples do
      local w = (i == 0 or i == samples) and 0.5 or 1
      s = s + w * f[i] * cos(n * PI * i / samples)
    end
    coefs[n] = s / samples * (n == 0 and 1 or 2)
  end
  self.coefs = coefs
  self.L = L
  local ux = c.axes_config.x_unit
  self.alpha_eff = c.alpha / (ux * ux)
  self.prepared = true
end

--- The temperature at graph coordinate x after `t` seconds of evolution.
function E:T(x, t)
  if t <= 0 or not self.prepared then return self:initial_function(x) end
  local c = self.coefs
  local k0 = PI / self.L
  -- The decay factors depend on t only: computed once per moment.
  if self._t ~= t then
    local a = self.alpha_eff * k0 * k0 * t
    local d = {}
    for n = 1, #c do
      local v = exp(-a * n * n)
      if v < 1e-6 then break end
      d[n] = c[n] * v
    end
    self._t, self._d = t, d
  end
  local d = self._d
  local u = (x - self.cfg.graph_x_min) * k0
  local s = c[0]
  for n = 1, #d do s = s + d[n] * cos(n * u) end
  return s
end

--- d2T/dx2 in screen units (what manim's arrows show), with manim's
--- one-sided rule at the ends.
function E:second_derivative(x, t)
  local c = self.cfg
  local dx = 0.01
  local ux, uy = c.axes_config.x_unit, c.axes_config.y_unit
  local y = self:T(x, t)
  if x <= c.graph_x_min + 1e-9 then return (self:T(x + dx, t) - y) * uy / (dx * ux) end
  if x >= c.graph_x_max - 1e-9 then return (self:T(x - dx, t) - y) * uy / (dx * ux) end
  local d2 = self:T(x + dx, t) - 2 * y + self:T(x - dx, t)
  return d2 * uy / (dx * dx * ux * ux)
end

-- y_to_color: temperatures between min_temp and max_temp onto -0.8..0.8.
function E:y_to_color(y)
  if self.cfg.y_to_color then return self.cfg.y_to_color(self, y) end
  local a = (y - self.cfg.min_temp) / (self.cfg.max_temp - self.cfg.min_temp)
  return m.temperature_to_color(-0.8 + 1.6 * a)
end

--- The graph at time `t`: runs of segments coloured by height (manim's
--- VerticalTempGradient background), `opts.samples` (120).
function E:graph_at(t, opts)
  opts = opts or {}
  local c = self.cfg
  local axes = self.axes
  local n = opts.samples or 120
  local runs = opts.runs or 24
  local x0, x1 = c.graph_x_min, c.graph_x_max
  local pts = {}
  for i = 0, n do
    local x = x0 + (x1 - x0) * i / n
    local y = opts.func and opts.func(x) or self:T(x, t)
    if opts.discontinuity and abs(x - opts.discontinuity) < 1e-9 then y = nil end
    pts[i] = { x, y }
  end
  local g = m.VGroup()
  local per = n / runs
  for r = 0, runs - 1 do
    local seg = {}
    local mid
    for i = floor(r * per), floor((r + 1) * per) do
      local p = pts[i]
      if p[2] then
        seg[#seg + 1] = axes:c2p(p[1], p[2])
        mid = mid or p[2]
      end
    end
    if #seg >= 2 then
      local yc = pts[floor((r + 0.5) * per)][2] or mid
      g:add(m.VMobject(seg, { color = opts.color or self:y_to_color(yc), stroke_width = opts.stroke_width or 4,
        stroke_opacity = opts.opacity }))
    end
  end
  return g
end

--- The graph following the time tracker.
function E:get_graph(opts)
  return m.always_redraw(function() return self:graph_at(self.time:get_value(), opts) end)
end

function E:add_graph(opts)
  self:prepare()
  self.graph = self:get_graph(opts)
  self.scene:add(self.graph)
  return self.graph
end

--- The rod from `x_min` to `x_max` (graph units) under the axes, coloured
--- by the temperature at time `t` (or the tracker's time).
function E:rod_at(t, x_min, x_max, n_pieces, opts)
  opts = opts or {}
  local c = self.cfg
  local axes = self.axes
  n_pieces = n_pieces or c.default_n_rod_pieces
  x_min, x_max = x_min or c.graph_x_min, x_max or c.graph_x_max
  local rod = m.VGroup()
  local w = (axes:c2p(x_max, 0)[1] - axes:c2p(x_min, 0)[1]) / n_pieces
  local left = axes:c2p(x_min, 0)
  for k = 0, n_pieces - 1 do
    local xm = x_min + (x_max - x_min) * (k + 0.5) / n_pieces
    local color = opts.color or self:y_to_color(opts.func and opts.func(xm) or self:T(xm, t))
    local piece = m.Rectangle({ width = w, height = 0.2, stroke_width = opts.stroke_width or 1,
      stroke_color = color, fill_color = color, fill_opacity = opts.opacity or c.rod_opacity })
    piece:move_to(left + m.vec(w * (k + 0.5), 0, 0))
    rod:add(piece)
  end
  return rod
end

function E:get_rod(x_min, x_max, n_pieces, opts)
  return m.always_redraw(function() return self:rod_at(self.time:get_value(), x_min, x_max, n_pieces, opts) end)
end

function E:add_rod(opts)
  self.rod = self:get_rod(nil, nil, nil, opts)
  self.scene:add(self.rod)
  return self.rod
end

--- setup_clock: a clock in the top right and a time label under it.
function E:setup_clock()
  local clock = m.Clock({ radius = 0.5 })
  clock:to_corner(m.UR):shift(m.LEFT * 0.5)
  self.clock = clock
  local time = self.time
  local anchor = clock:get_bottom() + m.DOWN * 0.4
  self.time_label = m.always_redraw(function()
    return H.live_number(time:get_value(), { num_decimal_places = 2, font_size = 40 }):move_to(anchor)
  end)
  return clock
end

function E:add_clock()
  self:setup_clock()
  self.scene:add(self.clock, self.time_label)
end

--- add_arrows: second-derivative arrows on the graph at `arrow_xs`.
function E:arrows_at(t)
  local c = self.cfg
  local axes = self.axes
  local g = m.VGroup()
  for _, x in ipairs(self.arrow_xs or {}) do
    local mag = c.arrow_scale_factor * self:second_derivative(x, t)
    mag = max(-c.max_magnitude, min(c.max_magnitude, mag))
    local y = self:T(x, t)
    local p = axes:c2p(x, y)
    if abs(mag) > 0.02 then
      g:add(m.Vector(m.UP * mag, { color = self:y_to_color(y) }):shift(p))
    end
  end
  return g
end

function E:add_arrows()
  local c = self.cfg
  if not self.arrow_xs then
    self.arrow_xs = c.arrow_xs or {}
    if #self.arrow_xs == 0 then
      for i = 1, 20 do self.arrow_xs[i] = 10 * i / 21 end
    end
  end
  self.arrows = m.always_redraw(function() return self:arrows_at(self.time:get_value()) end)
  self.scene:add(self.arrows)
  return self.arrows
end

--- run_clock: `time` seconds pass on the clock and in the simulation.
function E:run_clock(time, opts)
  opts = opts or {}
  local t0 = self.time:get_value()
  local anims = {
    m.ChangeValue(self.time, t0 + time, { run_time = time, rate_func = m.linear }),
  }
  if self.clock then
    anims[#anims + 1] = m.ClockPassesTime(self.clock, { run_time = time, hours_passed = time })
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = time }
  self.scene:play(unpack(anims))
end

--- The standard construct: axes, graph, clock, rod, arrows, then play.
function E:construct(opts)
  opts = opts or {}
  self:add_axes()
  self:add_graph()
  self:add_clock()
  self:add_rod()
  if opts.arrows ~= false then self:add_arrows() end
  if opts.play ~= false then self:run_clock(opts.wait_time or self.cfg.wait_time) end
end

return E
