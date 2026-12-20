-- LastChapterWrapper (_2019/diffyq/part3/wordy_scenes.py): "Last chapter"
-- over a screen. The screen plays last chapter's evolving temperature graph
-- (ShowEvolvingTempGraphWithArrows from _2019/diffyq/part2) while the
-- narration recaps it.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'

return function(scene)
  H.begin(scene, 'Last chapter', 0)
  local full_rect = m.FullScreenFadeRectangle({ fill_color = m.GREY_D, fill_opacity = 1 })
  local rect = m.ScreenRectangle({ height = 6 })
  rect:set_stroke(m.WHITE, 2)
  rect:set_fill(m.BLACK, 1)
  local title = m.TexText('Last chapter')
  title:scale(2)
  title:to_edge(m.UP)
  rect:next_to(title, m.DOWN)

  -- Last chapter's scene, shrunk into the screen.
  local sim = E.new(scene, {})
  sim:setup_axes()
  sim:prepare()
  sim:setup_clock()
  sim.arrow_xs = {}
  for i = 1, 20 do sim.arrow_xs[i] = 10 * i / 21 end
  local center = rect:get_center()
  local s = rect:get_height() / m.FRAME_HEIGHT * 0.95
  local static = m.VGroup(sim.axes, sim.clock)
  static:scale(s, { about_point = m.ORIGIN }):shift(center)
  local inside = m.always_redraw(function()
    local t = sim.time:get_value()
    local g = m.VGroup(sim:graph_at(t), sim:rod_at(t), sim:arrows_at(t))
    return g:scale(s, { about_point = m.ORIGIN }):shift(center)
  end)
  -- The graph and rod are built in the unshrunk frame: put the axes back
  -- there for them.
  local axes_copy = sim.axes:copy():shift(-center):scale(1 / s, { about_point = m.ORIGIN })
  sim.axes = axes_copy

  scene:add(full_rect)
  scene:play(m.FadeIn(rect), m.Write(title, { run_time = 2 }), m.FadeIn(static), m.FadeIn(inside))
  scene:wait()
  sim.clock = nil
  scene:play(m.ChangeValue(sim.time, 24, { rate_func = m.linear }),
    m.ClockPassesTime(static[2], { run_time = 24, hours_passed = 24 }), { run_time = 24 })
end
