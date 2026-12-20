-- SlopeToHeatFlow (_2019/diffyq/part3/temperature_graphs.py): tangent lines
-- at three points with their slopes; heat flows along the rod there at a
-- rate proportional to minus the slope, shown as arrows drifting through
-- the rod.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'
local IG = require 'parts.investment-growth'

local atan, abs, floor = math.atan, math.abs, math.floor

return function(scene)
  H.begin(scene, 'Slope and heat flow', 522)
  local sim = E.new(scene, {
    axes_config = { x_min = 0, x_max = 10, include_x_tip = false },
    freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 } },
  })
  sim:add_axes()
  sim:add_graph()
  sim:add_rod()
  local axes = sim.axes
  local xs = { 1.75, 5.25, 7.8 }

  -- show_slope_labels
  local lines, words, slopes = m.VGroup(), m.VGroup(), {}
  for i, x in ipairs(xs) do
    local h = 0.001
    local p = axes:c2p(x, sim:T(x, 0))
    local q = axes:c2p(x + h, sim:T(x + h, 0))
    local d = m.normalize(q - p)
    local line = m.Line(p - d, p + d, { stroke_opacity = 0.75 })
    lines:add(line)
    local slope = (q[2] - p[2]) / (q[1] - p[1])
    slopes[i] = slope
    -- One Tex (a multi-part one would measure too wide for set_width).
    local word = m.Tex(string.format('\\text{Slope} = \\textcolor{%s}{%.2f}', slope > 0 and '#83C167' or '#FC6255',
      slope))
    word:set_width(line:get_length())
    word:next_to(m.ORIGIN, m.UP, m.SMALL_BUFF)
    word:rotate(atan(d[2] / d[1]), { about_point = m.ORIGIN })
    word:shift(p)
    words:add(word)
  end
  scene:play(m.LaggedStartMap(m.Create, lines), m.LaggedStartMap(m.Write, words), { lag_ratio = 0.5, run_time = 1 })
  scene:wait()

  -- show_heat_flow: arrows sliding along the rod in the direction of
  -- -slope, ten per point, each crossing in 3 / |flow| seconds.
  local T0 = scene:duration()
  local rnd = IG.random(1)
  local flows = {}
  for i, x in ipairs(xs) do
    local rate = -slopes[i]
    local arrows = {}
    for k = 1, 10 do arrows[k] = { offset = 5 * (k - 1) / 9, v = 0.4 * rnd() + 0.1 } end
    flows[i] = { x = x, rate = rate, arrows = arrows }
  end
  local flow_mobs = m.always_redraw(function()
    local t = m.frame_time(T0) - T0
    local g = m.VGroup()
    for _, f in ipairs(flows) do
      local point = axes:c2p(f.x, 0)
      local sign = f.rate > 0 and 1 or -1
      local run_time = 3 / abs(f.rate)
      for _, a in ipairs(f.arrows) do
        local c = point + m.vec(0, a.v, 0)
        local lp, rp = c + m.vec(-0.5, 0, 0), c + m.vec(0.5, 0, 0)
        local alpha = ((t + a.offset) / run_time) % 1
        local pos = lp + (rp - lp) * alpha
        local color = m.interpolate_color(sim:y_to_color(sim:T(f.x - 0.5, 0)), sim:y_to_color(sim:T(f.x + 0.5, 0)), alpha)
        g:add(m.Vector(m.RIGHT * 0.5 * sign, { color = color, stroke_opacity = m.there_and_back(alpha) })
          :move_to(pos):set_opacity(m.there_and_back(alpha)))
      end
    end
    return g
  end)
  local v_lines, flow_words = m.VGroup(), m.VGroup()
  for i, x in ipairs(xs) do
    local point = axes:c2p(x, 0)
    v_lines:add(m.Line(lines[i]:get_center(), point, { stroke_width = 1 }))
    flow_words:add(m.TexText('Heat flow'):next_to(point, m.DOWN):scale(0.8))
  end
  scene:add(flow_mobs)
  scene:wait()
  scene:play(m.LaggedStart(m.FadeTransform(words[1]:copy(), flow_words[1]),
    m.FadeTransform(words[2]:copy(), flow_words[2]), m.FadeTransform(words[3]:copy(), flow_words[3])),
    m.LaggedStartMap(m.Create, v_lines), { lag_ratio = 0.4, run_time = 2 })
  scene:wait(16)
end
