-- CombineSeveralSolutions (_2019/diffyq/part4/three_d_graphs.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Five decaying cosine solutions, each scaled, add up to a new solution;
-- as time passes the higher frequencies die first and the sum smooths out.
local m = require 'manim'
local T = require 'parts.temperature'

local P = {}

--- `add_all_axes`: five small axes along the top, a larger one below.
function P.add_all_axes(scene, n)
  local top = {}
  for i = 1, n do
    top[i] = T.axes({ width = 2.1, y_max = 15, z_min = -1.25, z_max = 1.25, z_unit = 0.5, temp_text = 'Temp',
      label_size = 16 })
    top[i]:move_to(m.vec(-5.6 + (i - 1) * 2.75, 2.3, 0))
    scene:add(top[i].group)
  end
  scene:add(m.Tex('\\dots'):move_to(m.vec(6.6, 2.1, 0)))
  local low = T.axes({ width = 4.6, y_max = 15, z_min = -3, z_max = 3, z_unit = 0.45, temp_text = 'Temp' })
  low:move_to(m.vec(0, -2.3, 0))
  scene:add(low.group)
  return top, low
end

--- `get_decimals`: "x 0.81" under each top graph, following its tracker.
function P.get_decimals(top, trackers)
  local decimals = m.VGroup()
  for i, ax in ipairs(top) do
    local at = ax:c2p(ax.x_max / 2, 0, ax.z_min) + m.DOWN * 0.3
    decimals:add(m.always_redraw(function()
      local d = m.DecimalNumber(trackers[i]:get_value(), { color = m.YELLOW, font_size = 26 })
      return m.VGroup(m.Tex('\\times', { font_size = 26 }), d):arrange(m.RIGHT, 0.08):move_to(at)
    end))
  end
  return decimals
end

function P.run(scene)
  scene:section('An infinite family of solutions', { source = 214 })
  scene:clear()
  local n = 5
  local top, low = P.add_all_axes(scene, n)

  -- setup_all_graphs
  local trackers, freqs = {}, {}
  for i = 1, n do trackers[i], freqs[i] = m.ValueTracker(1), i end
  local top_funcs, top_graphs = {}, {}
  for i = 1, n do
    top_funcs[i] = T.graph_func(top[i], { i }, { trackers[i] })
    top_graphs[i] = T.graph(top[i], top_funcs[i], { resolution = { 10, 10 } })
  end
  local low_func = T.graph_func(low, freqs, trackers)

  -- show_infinite_family
  local fades = {}
  for i = 1, n do fades[i] = m.FadeIn(top_graphs[i]) end
  fades[#fades + 1] = { lag_ratio = 0.2 }
  scene:play(m.LaggedStart(unpack(fades)))
  scene:wait()
  scene:play(m.FadeIn(P.get_decimals(top, trackers)))
  local targets = { 0.81, -0.53, 0.41, 0.62, -0.95 }
  local changes = {}
  for i = 1, n do changes[i] = m.ChangeValue(trackers[i], targets[i]) end
  changes[#changes + 1] = { lag_ratio = 0.05 }
  scene:play(m.LaggedStart(unpack(changes)), { run_time = 3 })
  scene:wait()

  -- show_sum
  scene:section('Their sum is a solution too', { source = 225 })
  local low_graph = T.graph(low, low_func)
  local copies = {}
  for i = 1, n do
    local c = top[i]:time_slice(top_funcs[i], 0)
    local a = m.Transform(c, low:time_slice(low_func, 0))
    a._finish = function(self, s) s:remove(self.mobject) end
    copies[i] = a
  end
  copies[#copies + 1] = { lag_ratio = 0.1 }
  scene:play(m.LaggedStart(unpack(copies)), m.FadeIn(low_graph, { rate_func = m.squish_rate_func(m.smooth, 0.7, 1) }),
    { run_time = 3 })
  scene:wait()

  -- show_time_passing: every slice moves back in time with a plane.
  scene:section('Higher frequencies decay faster', { source = 233 })
  local time = m.ValueTracker(0)
  local all = {}
  for i = 1, n do all[#all + 1] = { top[i], top_funcs[i], top_graphs[i], { 10, 10 } } end
  all[#all + 1] = { low, low_func, low_graph, { 16, 16 } }
  local anims = {}
  for _, g in ipairs(all) do
    local ax, f, old = g[1], g[2], g[3]
    scene:remove(old)
    scene:add(T.graph(ax, f, { t_tracker = time, resolution = g[4] }))
    anims[#anims + 1] = m.FadeIn(m.always_redraw(function() return ax:const_time_plane(time:get_value()) end))
  end
  anims[#anims + 1] = m.ChangeValue(time, 1, { rate_func = m.linear })
  scene:play(unpack(anims))
  scene:play(m.ChangeValue(time, 15, { rate_func = m.linear }), { run_time = 14 })
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
