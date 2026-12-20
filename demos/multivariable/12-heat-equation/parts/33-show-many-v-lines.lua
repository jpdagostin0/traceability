-- ShowManyVLines (_2019/diffyq/part2/heat_equation.py): a vertical line at
-- every point of the rod, infinitely many values changing together as
-- time runs.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Lines every 0.05 rather than 0.025 (half as many to rebuild per frame).
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.continuous'

return function(scene)
  C.start(scene, 'Infinitely many values', 830)
  local st = T.new(scene)
  st.arrows = false
  T.add_graph(st)
  local h = st.h
  local count = m.ValueTracker(0)
  local x_step = 0.05
  local v_lines = m.always_redraw(function()
    local g = m.VGroup()
    local n = math.floor(count:get_value() / x_step)
    for k = 0, math.min(n, math.floor(10 / x_step) - 1) do
      g:add(m.Line(h:P(k * x_step, 0), st.G(k * x_step), { stroke_width = 0.5 }))
    end
    return g
  end)
  local pointer = m.always_redraw(function()
    local p = h:P(math.min(count:get_value(), 10), 0)
    local tip = m.Polygon(p, p + m.vec(-0.1, -0.18, 0), p + m.vec(0.1, -0.18, 0),
      { color = m.WHITE, fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
    local label = m.Tex(string.format('x=%.2f', math.min(count:get_value(), 10)), { font_size = 34 })
    label:next_to(p + m.DOWN * 0.18, m.DOWN, m.SMALL_BUFF)
    return m.VGroup(tip, label)
  end)
  scene:add(v_lines, pointer)
  scene:play(m.ChangeValue(count, 10, { run_time = 5, rate_func = m.linear }))
  scene:wait(1)
  scene:play(m.FadeOut(pointer))
  T.show_time_changes(st, 20)
end
