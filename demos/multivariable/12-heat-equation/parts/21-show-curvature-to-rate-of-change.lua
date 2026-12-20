-- ShowCurvatureToRateOfChangeIntuition (_2019/diffyq/part2/heat_equation.py):
-- where the graph curves, it changes: short pieces of the graph marked
-- "curve", then arrows growing from them, and time runs.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

return function(scene)
  C.start(scene, 'Curvature and rate of change', 429)
  local xs = { 0.7, 3.8, 4.6, 5.4, 6.2, 9.3 }
  local h = H.new({
    kind = 'sines', alpha = 0.1, arrow_xs = xs, arrow_scale_factor = 0.2, max_magnitude = 1.0,
    freq_amplitude_pairs = { { 1, 0.7 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 } },
  })
  h:setup_clock(false)
  scene:add(h.axes_group, h:live_graph(), h.clock, h.time_label, h:live_rod(0, 10))

  local curves, curve_words = m.VGroup(), m.VGroup()
  local arrows = h:arrows(0)
  for _, x in ipairs(xs) do
    local curve = h:graph(0, { x_min = x - 0.2, x_max = x + 0.2, samples = 8, chunk = 8, stroke_width = 5 })
    curve:set_color(m.WHITE)
    curves:add(curve)
    local up = h:d2T(x, 0) > 0
    curve_words:add(m.TexText('curve', { font_size = 30 }):next_to(curve, up and m.DOWN or m.UP, m.SMALL_BUFF))
  end
  scene:play(m.Create(curves), m.LaggedStartMap(m.FadeIn, curve_words), m.FadeOut(h.y_label))
  scene:wait()
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(curves, curve_words)))
  scene:remove(arrows)
  scene:add(h:live_arrows())
  h:run_clock(scene, 9)
end
