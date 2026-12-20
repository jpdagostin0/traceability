-- ShowSpringInWindGraph (the rest): back to the spring in the wind; its
-- graph splits into a start-up stretch and a steady one, and into the sum
-- of a decaying oscillation (the unforced equation's solution) and a
-- cosine at the wind's frequency.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/shm.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.spring'

return function(scene)
  C.start(scene, 'Back to the spring', 840)
  local W = S.W
  W.frame(scene)
  local set = W.build()
  set.clock:set_value(W.T_MAX)
  scene:add(set.spring, set.wind, set.block, set.axes, set.time_label, set.trace)
  scene:play(m.ChangeValue(set.clock, W.T_MAX + 8, { rate_func = m.linear }), { run_time = 8 })
  scene:play(m.FadeOut(set.spring), m.FadeOut(set.wind))

  -- Comment on the graph
  local block = set.block
  local left_highlight = m.Rectangle({ width = 6.5, height = 2, fill_color = m.YELLOW, fill_opacity = 0.2,
    stroke_width = 0 })
  left_highlight:move_to(block:get_center()):align_to(block, m.LEFT)
  left_highlight:set_x(-16 / 2 + 0.9 + 3.25)
  local right_highlight = m.Rectangle({ width = 10, height = 2, fill_color = m.GREEN, fill_opacity = 0.2,
    stroke_width = 0 })
  right_highlight:next_to(left_highlight, m.RIGHT, 0)
  scene:play(m.FadeIn(left_highlight))
  scene:wait()
  scene:play(m.FadeIn(right_highlight))
  scene:wait()

  -- Show solution components
  scene:section('A sum of two components', { source = 863 })
  local axes = set.axes
  local function copy_axes(dy)
    local a = m.Axes({ x_range = { 0, W.T_MAX, 5 }, y_range = { -0.5, 0.5, 0.25 }, x_length = 13.2, y_length = 2,
      axis_config = { include_tip = false, stroke_width = 2, tick_size = 0.05 } })
    a:move_to(axes:get_center() + m.DOWN * dy)
    return a
  end
  local axes1, axes2 = copy_axes(2.75), copy_axes(5.5)
  local cfg = W.cfg
  -- s_root = (-mu + i sqrt(4k - mu^2)) / 2
  local sr, si = -cfg.mu / 2, math.sqrt(4 * cfg.k - cfg.mu * cfg.mu) / 2
  local amp = 0.35
  local function shm(t) return amp * math.exp(sr * t) * math.cos(si * t) end
  local function cosf(t) return -amp * math.cos(cfg.omega * t) end
  local shm_graph = axes1:plot(shm, { x_range = { 0, W.T_MAX }, samples = 400, color = m.GREEN, stroke_width = 4 })
  local cos_graph = axes2:plot(cosf, { x_range = { 0, W.T_MAX }, samples = 400, color = m.YELLOW, stroke_width = 4 })
  local equals = m.Tex('=', { font_size = 72 }):rotate(90 * m.DEGREES)
  equals:move_to({ -5, (axes:get_y() + axes1:get_y()) / 2 - 0.25, 0 })
  local plus = m.Tex('+', { font_size = 72 }):move_to({ -5, (axes1:get_y() + axes2:get_y()) / 2, 0 })
  scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 8 / 11, focus = { 0, -0.6, 0 }, run_time = 1 })
  scene:play(m.LaggedStart(m.Write(equals), m.FadeIn(axes1), m.FadeIn(shm_graph), m.Write(plus), m.FadeIn(axes2),
    m.FadeIn(cos_graph), { lag_ratio = 0.15 }))
  scene:wait()

  -- First graph label
  scene:section('What the spring does on its own', { source = 869 })
  local XC = C.X_COLORS
  local shm_eq = m.VGroup(m.Text('Solution to', { font_size = 36 }),
    C.tex('m@a + \\mu @v + k @x = 0', { font_size = 36 }))
  shm_eq:arrange(m.DOWN, 0.2)
  shm_eq:next_to(axes1:c2p(0, 0.5), m.UP, 0.1):set_x(-2.5)
  shm_eq:add_background_rectangle({ fill_opacity = 0.8 })
  local ghost = shm_graph:copy():set_stroke(nil, nil, 0.25)
  scene:remove(shm_graph)
  scene:add(ghost)
  scene:play(m.FadeIn(shm_eq, { lag_ratio = 0.1 }), m.Create(shm_graph, { run_time = 3, rate_func = m.linear }))
  scene:wait()

  -- Grow left highlight
  scene:section('The start-up wobble', { source = 894 })
  local tall = left_highlight:copy():stretch_to_fit_height(8)
  tall:move_to(left_highlight:get_top() + m.UP * 0.15, m.UP)
  scene:play(m.Transform(left_highlight, tall), shm_eq:animate():shift(m.RIGHT * 5), { run_time = 2 })
  scene:wait()

  -- Draw all graphs
  scene:section('Only the cosine remains', { source = 903 })
  local trace = axes:plot(W.x_of, { x_range = { 0, W.T_MAX }, samples = 480, color = m.BLUE, stroke_width = 3 })
  scene:remove(set.trace)
  local faded = m.VGroup(trace:copy():set_stroke(nil, nil, 0.25), cos_graph:copy():set_stroke(nil, nil, 0.25))
  scene:remove(cos_graph)
  scene:add(faded)
  scene:play(left_highlight:animate():set_fill(nil, 0.1),
    m.Create(trace, { run_time = 11, rate_func = m.linear }),
    m.Create(shm_graph:copy(), { run_time = 11, rate_func = m.linear }),
    m.Create(cos_graph, { run_time = 11, rate_func = m.linear }))
end
