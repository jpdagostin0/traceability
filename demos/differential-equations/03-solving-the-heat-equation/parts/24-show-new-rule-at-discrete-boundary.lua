-- ShowNewRuleAtDiscreteBoundary and its finer versions
-- (_2019/diffyq/part3/discrete_case.py: DiscreteEvolutionPoint25,
-- DiscreteEvolutionPoint1, FlatEdgesForDiscreteEvolution,
-- FlatEdgesForDiscreteEvolutionTinySteps): the rod as finitely many points;
-- an end point has one neighbour and tends towards it; as the points get
-- denser the ends go flat as soon as the clock starts.
--
-- manim moves the dots with an updater each frame; here the same update
-- rule is integrated once per part (small Euler steps) and the dots read
-- the stored states.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'

local exp, floor, min, max = math.exp, math.floor, math.min, math.max

local CONFIG = {
  axes_config = { x_min = 0, x_max = 11, include_x_tip = false, stroke_width = 1 },
  freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 } },
  alpha = 0.25,
}

--- A discrete rod with points every `step` from 0 to 10, evolving with
--- manim's rule for `duration` seconds.
local function discrete(scene, step, alpha, duration, opts)
  opts = opts or {}
  local sim = E.new(scene, E.merge(CONFIG, { alpha = alpha }))
  sim:setup_axes()
  local axes = sim.axes
  local xs = {}
  local n = floor(10 / step + 0.5)
  for i = 0, n do xs[#xs + 1] = i * step end
  -- update_dots: interior points move by alpha * (mean of neighbours -
  -- self) / dx, end points by alpha * (neighbour - self) / dx (screen dx).
  local dx = step * sim.cfg.axes_config.x_unit
  local T = {}
  for i, x in ipairs(xs) do T[i] = sim:temp_func(x, 0) end
  local fps = 30
  local sub = max(1, math.ceil(alpha / dx / fps * 4))
  local dt = 1 / (fps * sub)
  local frames = { T }
  for _ = 1, math.ceil(duration * fps) do
    for _ = 1, sub do
      local new = {}
      local N = #T
      for i = 1, N do
        local d
        if i == 1 then d = (T[2] - T[1]) / dx
        elseif i == N then d = (T[N - 1] - T[N]) / dx
        else d = 0.5 * (T[i + 1] - 2 * T[i] + T[i - 1]) / dx end
        new[i] = T[i] + alpha * d * dt
      end
      T = new
    end
    frames[#frames + 1] = T
  end
  local clock_time = m.ValueTracker(0)
  local function temps()
    local t = clock_time:get_value() * fps
    local k = min(#frames - 1, floor(t))
    local a, b, f = frames[k + 1], frames[min(#frames, k + 2)], t - k
    local out = {}
    for i = 1, #a do out[i] = a[i] + (b[i] - a[i]) * f end
    return out
  end
  local dot_radius = min(0.08, 0.4 * step)
  local piece_w = (1 - exp(-(0.8 / step) ^ 2)) * step * sim.cfg.axes_config.x_unit
  -- Dashed lines cost a polyline per dash: past a few dozen points they
  -- are drawn solid and faint (they merge into a sheet anyway).
  local v_class = opts.v_line_class or (step >= 0.25 and m.DashedLine or m.Line)
  if step < 0.25 and not opts.v_line_opacity then opts.v_line_opacity = 0.6 end
  local picture = m.always_redraw(function()
    local Ts = temps()
    local g = m.VGroup()
    if step < 0.05 then
      -- Hundreds of points: the lines as one zigzag path (they merge into
      -- a sheet anyway), the dots and rod pieces as coloured runs.
      local zig, run, piece = {}, {}, {}
      local per = 10
      for i, x in ipairs(xs) do
        local base, top = axes:c2p(x, 0), axes:c2p(x, Ts[i])
        if i % 2 == 1 then zig[#zig + 1] = base; zig[#zig + 1] = top
        else zig[#zig + 1] = top; zig[#zig + 1] = base end
        run[#run + 1] = top
        piece[#piece + 1] = base
        if #run > per or i == #xs then
          local color = sim:y_to_color(Ts[i - floor(#run / 2)])
          g:add(m.VMobject(run, { color = color, stroke_width = 4 }))
          g:add(m.VMobject(piece, { color = color, stroke_width = 5 }))
          run, piece = { top }, { base }
        end
      end
      g:add_to_back(m.VMobject(zig, { color = m.WHITE, stroke_width = 1, stroke_opacity = opts.v_line_opacity or 0.5 }))
    else
      local lines, pieces, dots = m.VGroup(), m.VGroup(), m.VGroup()
      for i, x in ipairs(xs) do
        local p = axes:c2p(x, Ts[i])
        local color = sim:y_to_color(Ts[i])
        lines:add(v_class(axes:c2p(x, 0), p - m.vec(0, dot_radius, 0), { stroke_width = opts.v_line_width or 2,
          stroke_opacity = opts.v_line_opacity }))
        pieces:add(m.Line(axes:c2p(x, 0) - m.vec(piece_w / 2, 0, 0), axes:c2p(x, 0) + m.vec(piece_w / 2, 0, 0),
          { color = color, stroke_width = 5 }))
        dots:add(m.Dot(p, { radius = dot_radius, color = color }))
      end
      g:add(lines, pieces, dots)
    end
    if opts.flat_lines then
      for _, i in ipairs({ 1, #xs }) do
        local p = axes:c2p(xs[i], Ts[i])
        g:add(m.Line(p - m.vec(0.75, 0, 0), p + m.vec(0.75, 0, 0), { color = m.WHITE, stroke_width = 5,
          stroke_opacity = 0.5 }))
      end
    end
    return g
  end)
  sim.picture, sim.clock_time, sim.xs, sim.temps = picture, clock_time, xs, temps
  return sim
end

--- add_clock (shifted left) and let_evolve for `time` seconds.
local function evolve(scene, sim, time)
  sim:setup_clock()
  local g = m.VGroup(sim.clock)
  g:shift(m.LEFT * 2)
  local anchor = sim.clock:get_bottom() + m.DOWN * 0.4
  local ct = sim.clock_time
  local label = m.always_redraw(function()
    return H.live_number(ct:get_value(), { num_decimal_places = 2, font_size = 40 }):move_to(anchor)
  end)
  scene:add(sim.clock, label)
  scene:play(m.ChangeValue(ct, time, { rate_func = m.linear }),
    m.ClockPassesTime(sim.clock, { run_time = time, hours_passed = time }), { run_time = time })
end

return function(scene)
  H.begin(scene, 'The discrete version', 489)
  local sim = discrete(scene, 1, 0.25, 6)
  scene:add(sim.axes, sim.picture)
  -- show_boundary_point_influenced_by_neighbor
  local axes = sim.axes
  local Ts = sim.temps()
  local ld, ld_in = axes:c2p(0, Ts[1]), axes:c2p(1, Ts[2])
  local rd, rd_in = axes:c2p(10, Ts[#Ts]), axes:c2p(9, Ts[#Ts - 1])
  local l_arrow = m.Vector(m.LEFT * 0.75, { color = m.YELLOW })
  l_arrow:move_to(ld - m.vec(0.1, 0, 0), m.RIGHT)
  local r_arrow = m.Vector(m.RIGHT * 0.75, { color = m.YELLOW })
  r_arrow:move_to(rd + m.vec(0.1, 0, 0), m.LEFT)
  local q_marks = m.VGroup(m.Tex('?', { color = m.YELLOW }):scale(1.5):next_to(l_arrow, m.LEFT),
    m.Tex('?', { color = m.YELLOW }):scale(1.5):next_to(r_arrow, m.RIGHT))
  local function blocking(i)
    local lo, hi = axes:c2p(i - 0.5, 0), axes:c2p(10 - i + 0.5, 100)
    local r = m.Rectangle({ width = hi[1] - lo[1], height = hi[2] - lo[2] + 0.4, fill_color = m.BLACK,
      fill_opacity = 0.9, stroke_width = 0 })
    r:move_to((lo + hi) * 0.5 + m.vec(0, -0.2, 0))
    return r
  end
  local block1, block2 = blocking(1), blocking(2)
  scene:play(m.FadeIn(block1))
  scene:play(m.LaggedStartMap(m.Create, m.VGroup(l_arrow, r_arrow)),
    m.FadeIn(q_marks[1], { shift = m.RIGHT }), m.FadeIn(q_marks[2], { shift = m.LEFT }), { run_time = 1.5 })
  scene:wait()
  local new_arrows = m.VGroup(m.Arrow(ld, (ld + ld_in) * 0.5, { buff = 0, color = m.YELLOW }),
    m.Arrow(rd, (rd + rd_in) * 0.5, { buff = 0, color = m.YELLOW }))
  local braces = m.VGroup()
  for _, pair in ipairs({ { 0, 1 }, { 9, 10 } }) do
    local seg = m.Line(axes:c2p(pair[1], 0), axes:c2p(pair[2], 0))
    local brace = m.Brace(seg, m.DOWN)
    brace:shift(m.DOWN * 0.15)
    braces:add(m.VGroup(brace, m.Tex('\\Delta x'):next_to(brace, m.DOWN, 0.1)))
  end
  scene:play(m.ReplacementTransform(m.VGroup(l_arrow, r_arrow), new_arrows), m.FadeOut(q_marks),
    m.ReplacementTransform(block1, block2))
  scene:wait()
  scene:play(m.FadeIn(braces, { shift = m.UP }))
  scene:wait()
  scene:play(m.FadeOut(new_arrows), m.FadeOut(block2), m.FadeOut(braces))
  evolve(scene, sim, 2.5)

  -- DiscreteEvolutionPoint25 and DiscreteEvolutionPoint1.
  H.begin(scene, 'Finer and finer', 500)
  sim = discrete(scene, 0.25, 0.5, 2)
  scene:add(sim.axes, sim.picture)
  evolve(scene, sim, 2)
  H.begin(scene, 'Finer still', 502)
  sim = discrete(scene, 0.1, 0.5, 3, { v_line_width = 1 })
  scene:add(sim.axes, sim.picture)
  evolve(scene, sim, 3)

  -- FlatEdgesForDiscreteEvolution and the TinySteps version.
  H.begin(scene, 'Flat at the ends', 505)
  sim = discrete(scene, 0.1, 0.5, 4, { v_line_width = 1, flat_lines = true })
  scene:add(sim.axes, sim.picture)
  evolve(scene, sim, 4)
  H.begin(scene, 'Tiny steps', 509)
  sim = discrete(scene, 0.025, 0.5, 4, { v_line_class = m.Line, v_line_opacity = 0.5, v_line_width = 1,
    flat_lines = true })
  scene:add(sim.axes, sim.picture)
  evolve(scene, sim, 4)
end
