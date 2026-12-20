-- SpectrumOfStartingStates (phase_space.py) and WritePhaseFlow
-- (wordy_scenes.py): a small square of starting states near the
-- upright position flowing apart along the field: phase flow.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

return function(scene)
  scene:section('A spectrum of initial states', { source = 1178 })
  C.reset(scene)
  local plane = P.plane({ x_max = 15 })
  local field = m.VectorField(P.field_func(plane, P.BIG), { max_magnitude = 3, opacity = 0.5 })
  scene:add(plane, field)
  local n, d = 14, 0.5
  local starts = {}
  for i = 0, n - 1 do
    for j = 0, n - 1 do
      starts[#starts + 1] = { math.pi - d + 2 * d * i / (n - 1), -d + 2 * d * j / (n - 1) }
    end
  end
  table.sort(starts, function(a, b) return (-a[1] + a[2]) < (-b[1] + b[2]) end)
  local dots = m.VGroup()
  for _, s in ipairs(starts) do dots:add(m.Dot(plane:c2p(s[1], s[2]), { radius = 0.025 })) end
  dots:set_color_by_gradient(m.PINK, m.BLUE, m.YELLOW)
  local words = m.TexText('Spectrum of \\\\ initial conditions'):next_to(dots, m.UP)
  words:add_background_rectangle({ opacity = 0.6 })
  scene:play(m.FadeIn(dots, { lag_ratio = 0.01, run_time = 2 }), m.FadeInFromDown(words))
  scene:wait()
  local func = P.fast_field_func(P.BIG)
  local T = 15
  local paths = {}
  for i, s in ipairs(starts) do paths[i] = m.flow_trajectory(func, plane:c2p(s[1], s[2]), T, T * 10, { escape = 1e9 }) end
  local colors = {}
  for i, dot in ipairs(dots.submobjects) do colors[i] = dot.fill_color end
  scene:remove(dots)
  local t0 = scene.time
  local flow = m.always_redraw(function()
    local t = math.max(0, math.min(T, C.now(scene) - t0))
    local g = m.VGroup()
    local k = t * 10
    local i0 = math.floor(k)
    local f = k - i0
    for i, path in ipairs(paths) do
      local pts = {}
      local last = math.min(i0, #path / 3 - 1)
      for j = 0, last do pts[#pts + 1] = m.vec(path[3 * j + 1], path[3 * j + 2], 0) end
      local head = pts[#pts]
      if i0 < #path / 3 - 1 then
        head = head + (m.vec(path[3 * i0 + 4], path[3 * i0 + 5], 0) - head) * f
        pts[#pts + 1] = head
      end
      if #pts >= 2 then g:add(m.VMobject(pts, { color = colors[i], stroke_width = 1 })) end
      g:add(m.Dot(head, { radius = 0.025, color = colors[i] }))
    end
    return g
  end)
  scene:add(flow, words)
  scene:wait(T + 1)

  -- WritePhaseFlow
  scene:section('Phase flow', { source = 1195 })
  local phase_flow = m.TexText('Phase flow'):scale(2):shift(m.FRAME_WIDTH * m.LEFT / 4):to_edge(m.UP)
  phase_flow:add_background_rectangle()
  scene:play(m.FadeOut(words), m.Write(phase_flow))
  scene:wait(10)
end
