-- AddMultipleSolutions (_2019/diffyq/part3/temperature_graphs.py): two
-- cosine solutions (frequencies 1.5 and 2.5) and, after "+" and "=", their
-- sum: a solution too. The axes are turned to look 3D under manim's flat
-- camera (orient_three_d_mobject), as in the original.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'
local S = require 'parts.05-simple-cos-exp-graph'

return function(scene)
  H.begin(scene, 'Adding solutions', 141)
  local cfg = TG.config({ x_unit = 0.7 })
  local As, omegas, ks = { 1.5, 1.5 }, { 1.5, 2.5 }, { 0.1, 0.1 }
  local quads = { { { 1 } }, { { 2 } }, { { 1, 2 } } }
  local all_axes = m.VGroup()
  for _, q in ipairs(quads) do
    local axes = TG.get_three_d_axes(cfg, { include_labels = false })
    local terms = q[1]
    local function f(x, t)
      local s = 0
      for _, i in ipairs(terms) do s = s + S.cos_exp(x, t, As[i], omegas[i], ks[i]) end
      return s
    end
    local graph = TG.get_initial_state_graph(axes, function(x) return f(x, 0) end)
    local surface = TG.get_surface(axes, f, { fine = 2 })
    axes:add(graph)
    axes.graph, axes.surface = graph, surface
    all_axes:add(m.VGroup(axes, surface))
  end
  all_axes:scale(0.5, { about_point = m.ORIGIN })
  for _, g in ipairs(all_axes.submobjects) do TG.orient_three_d_mobject(g) end
  local g1, g2, g3 = all_axes[1], all_axes[2], all_axes[3]

  local plus = m.Tex('+'):scale(2)
  local equals = m.Tex('='):scale(2)
  local group = m.VGroup(g1, plus, g2, equals, g3)
  group:arrange(m.RIGHT, m.SMALL_BUFF)
  group:set_width(math.min(group:get_width(), m.FRAME_WIDTH - 0.5))
  group:center()
  local checks = {}
  for i, g in ipairs(all_axes.submobjects) do
    local check = m.Tex('\\checkmark', { color = m.GREEN }):scale(2)
    check:next_to(g, m.UP)
    check:shift(m.DOWN * 0.7)
    checks[i] = check
  end

  scene:add(g1[1], g2[1])
  scene:play(m.LaggedStart(m.Write(g1[2]), m.Write(g2[2]), { lag_ratio = 0.2 }),
    m.LaggedStart(m.FadeIn(checks[1], { shift = m.DOWN }), m.FadeIn(checks[2], { shift = m.DOWN }),
      { lag_ratio = 0.2 }), { run_time = 1 })
  scene:wait()
  scene:play(m.Write(plus))
  scene:play(m.TransformFromCopy(g1, g3), m.TransformFromCopy(g2, g3:copy()),
    m.FadeIn(equals, { shift = m.LEFT }))
  scene:play(m.FadeIn(checks[3], { shift = m.DOWN }))
end
