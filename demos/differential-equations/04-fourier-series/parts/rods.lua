-- BringTwoRodsTogether (_2019/diffyq/part2/heat_equation.py) and
-- FourierSeriesIllustraiton (part3/staging.py) as used by the step-function
-- scenes: axes for temperature on a rod of length 1, the step's graph
-- evolving under the heat equation, the rod coloured by temperature, a
-- clock, and the cosine waves and partial sums of the step's series.
--
-- The video evolves the graph with many small finite-difference steps; here
-- the temperature is the step's cosine series with each term decayed,
-- which is the exact solution (insulated ends), so any time can be drawn.
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local cos, exp, PI = math.cos, math.exp, math.pi

local R = {}

R.COLORS = { m.BLUE, m.GREEN, m.RED, m.YELLOW, m.PINK }

--- The step's nth cosine term (n odd): (4/pi)(1/n)(-1)^((n-1)/2) cos(n pi x).
function R.nth(n, x)
  local sign = ((n - 1) / 2) % 2 == 0 and 1 or -1
  return 4 / PI / n * sign * cos(PI * n * x)
end

--- The sum of the first k odd terms (k may be fractional: the next term
--- fades in), decayed to time t with diffusion `alpha`.
function R.partial(k, x, t, alpha)
  local s = 0
  local whole = math.floor(k)
  for j = 1, whole + 1 do
    local n = 2 * j - 1
    local w = j <= whole and 1 or (k - whole)
    if w > 0 then s = s + w * R.nth(n, x) * exp(-(alpha or 0) * (PI * n) ^ 2 * (t or 0)) end
  end
  return s
end

--- The step's temperature at time t (its series, up to 100 terms).
function R.temperature(x, t, alpha)
  if t <= 0 then
    if math.abs(x - 0.5) < 1e-9 then return 0 end
    return x < 0.5 and 1 or -1
  end
  -- Terms past e^{-40} of decay add nothing visible.
  local n = math.sqrt(40 / ((alpha or 1) * PI * PI * t))
  return R.partial(math.min(100, math.ceil(n / 2) + 1), x, t, alpha)
end

--- StepFunctionExample's axes: x in [0, 1] (unit 8, ticks 0.1), temperature
--- in [-1.5, 1.5] (unit 2.5), centred with the x axis through the origin.
function R.axes(opts)
  opts = opts or {}
  local axes = m.Axes({
    x_range = { 0, 1, 0.1 }, y_range = { opts.y_min or -1.5, opts.y_max or 1.5, opts.y_step or 0.5 },
    x_length = opts.x_length or 8, y_length = opts.y_length or 7.5,
    axis_config = { include_tip = false, stroke_width = 2 },
  })
  axes:shift(m.tovec(opts.center or m.ORIGIN) - axes:c2p(0.5, 0))
  return axes
end

--- Blue (-1) to red (+1).
function R.temp_color(y)
  local u = math.max(0, math.min(1, (y + 1) / 2))
  return m.interpolate_color(m.BLUE, m.RED, u)
end

--- The graph of `f(x)` on the axes coloured by temperature (the video's
--- VerticalTempGradient), in `pieces` segments; the step's jump is skipped.
function R.temp_graph(axes, f, opts)
  opts = opts or {}
  local n = opts.pieces or 64
  local g = m.VGroup()
  local prev_x, prev_y = 0, f(0)
  for k = 1, n do
    local x = k / n
    local y = f(x)
    if math.abs(y - prev_y) < 0.6 or not opts.discontinuous then
      g:add(m.Line(axes:c2p(prev_x, prev_y), axes:c2p(x, y),
        { color = opts.color or R.temp_color((y + prev_y) / 2), stroke_width = opts.stroke_width or 4 }))
    end
    prev_x, prev_y = x, y
  end
  return g
end

--- A rod on the x axis from x0 to x1 in `pieces` squares coloured by
--- `f(x)` (the graph's temperature at their middle).
function R.rod(axes, x0, x1, f, pieces)
  pieces = pieces or 20
  local g = m.VGroup()
  local a, b = axes:c2p(x0, 0), axes:c2p(x1, 0)
  local w = (b[1] - a[1]) / pieces
  for i = 1, pieces do
    local x = x0 + (x1 - x0) * (i - 0.5) / pieces
    local sq = m.Rectangle({ width = w, height = 0.2, stroke_width = 1, stroke_color = m.BLACK,
      fill_color = R.temp_color(f(x)), fill_opacity = 1 })
    sq:move_to(m.vec(a[1] + w * (i - 0.5), a[2], 0))
    g:add(sq)
  end
  return g
end

--- `setup_clock`: a clock in the upper right with "Time:" and a number under it.
function R.clock(time)
  local clock = m.Clock()
  clock:set_height(1)
  clock:to_corner(m.UR)
  clock:shift(m.LEFT * 0.4)
  local label = m.always_redraw(function()
    local g = m.VGroup(m.TexText('Time: '), m.DecimalNumber(time:get_value()))
    g:arrange(m.RIGHT, 0.15)
    g:next_to(clock, m.DOWN)
    return g
  end)
  return clock, label
end

--- FourierSeriesIllustraiton's get_sine_graphs: the step's terms for
--- n = 1, 3, 5, ... (`count` of them), coloured in turn.
function R.sine_graphs(axes, count, opts)
  opts = opts or {}
  local g = m.VGroup()
  for j = 1, count do
    local n = 2 * j - 1
    local graph = axes:plot(function(x) return R.nth(n, x) end, { x_range = { 0, 1 }, samples = 160 })
    graph:set_stroke(R.COLORS[(j - 1) % #R.COLORS + 1], opts.stroke_width or 3)
    g:add(graph)
  end
  return g
end

--- get_partial_sums: the sums of the first k of them.
function R.partial_sums(axes, count, opts)
  opts = opts or {}
  local g = m.VGroup()
  for k = 1, count do
    local graph = axes:plot(function(x) return R.partial(k, x) end, { x_range = { 0, 1 }, samples = 240 })
    graph:set_stroke(R.COLORS[(k - 1) % #R.COLORS + 1], opts.stroke_width or 3)
    g:add(graph)
  end
  return g
end

--- The step's graph (yellow, a dot at the jump's midpoint).
function R.step_graph(axes, opts)
  opts = opts or {}
  local color = opts.color or m.YELLOW
  return m.VGroup(
    m.Line(axes:c2p(0, 1), axes:c2p(0.5, 1), { color = color, stroke_width = 3 }),
    m.Line(axes:c2p(0.5, -1), axes:c2p(1, -1), { color = color, stroke_width = 3 }),
    m.Dot(axes:c2p(0.5, 0), { color = color, radius = 0.04 })
  )
end

return R
