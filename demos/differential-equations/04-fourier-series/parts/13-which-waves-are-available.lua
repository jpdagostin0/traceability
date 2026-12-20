-- WhichWavesAreAvailable (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Five little axes with cos(k (pi / L) x), k = 1..5: the waves the
-- boundary condition allows, flat at both ends.
local m = require 'manim'

local P = {}

--- `setup_little_axes` and `show_cosine_waves` with `trig` (math.cos) and
--- its TeX name, and the words beside them.
function P.run(scene, opts)
  opts = opts or {}
  local trig, trig_tex = opts.trig or math.cos, opts.trig_tex or '\\cos'
  local bc_words = opts.bc_words or 'Restricted by\\\\boundary conditions'
  scene:section(opts.section or 'Which waves are available', { source = opts.source or 324 })
  scene:clear()
  local n_axes = 5
  local axes_group = m.VGroup()
  for _ = 1, n_axes do
    axes_group:add(m.Axes({ x_range = { 0, 2 * math.pi, math.pi / 2 }, y_range = { -1.5, 1.5, 0.5 },
      x_length = 2 * math.pi, y_length = 3, axis_config = { include_tip = false, stroke_width = 2 } }))
  end
  axes_group:arrange(m.DOWN, 1)
  axes_group:set_height(m.FRAME_HEIGHT - 1.25)
  axes_group:to_edge(m.RIGHT)
  axes_group:to_edge(m.UP, m.MED_SMALL_BUFF)
  local dots = m.Tex('\\vdots'):next_to(axes_group, m.DOWN)
  dots:shift_onto_screen()
  scene:add(axes_group, dots)

  local colors = { m.BLUE, m.GREEN, m.RED, m.YELLOW, m.PINK }
  local graphs, h_lines, func_labels = m.VGroup(), m.VGroup(), m.VGroup()
  for k = 1, n_axes do
    local axes = axes_group[k]
    local L = 2 * math.pi
    local graph = axes:plot(function(x) return trig(x * k * math.pi / L) end, { samples = 120 })
    graph:set_stroke(colors[k], 2)
    graphs:add(graph)
    local hex = m.interpolate_color(colors[k], colors[k], 0)
    local label = m.Tex(trig_tex .. '\\left({\\textcolor{' .. hex .. '}{' .. k .. '}}(\\pi / L)x\\right)')
    label:scale(0.7)
    label:next_to(axes, m.LEFT)
    func_labels:add(label)
    local h1 = m.DashedLine(m.LEFT * 0.25, m.RIGHT * 0.25, { stroke_width = 2 })
    h1:move_to(graph:get_start())
    local h2 = h1:copy():move_to(graph:get_end())
    h_lines:add(h1, h2)
  end
  local words = m.TexText(bc_words)
  words:next_to(axes_group, m.LEFT)
  words:to_edge(m.UP)
  scene:play(m.FadeIn(words), m.LaggedStartMap(m.Create, graphs))
  scene:play(m.Write(h_lines))
  scene:play(m.FadeOut(h_lines))
  scene:wait()
  local words_target = words:copy():next_to(func_labels, m.LEFT):to_edge(m.UP)
  scene:play(m.Transform(words, words_target), m.LaggedStartMap(m.FadeIn, func_labels))
  scene:wait()
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
