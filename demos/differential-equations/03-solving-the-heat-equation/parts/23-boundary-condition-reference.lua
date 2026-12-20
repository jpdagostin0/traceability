-- BoundaryConditionReference (_2019/diffyq/part3/temperature_graphs.py): the
-- rod of last chapter's evolving graph, its two end points marked by big
-- dots and arrows: "Different rules at the boundary".
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'

return function(scene)
  H.begin(scene, 'No neighbour on one side', 474)
  local sim = E.new(scene, {})
  sim:setup_axes()
  sim:prepare()
  local rod = sim:rod_at(10, 0, 10)
  local dots = m.VGroup(m.Dot(rod:get_right(), { radius = 0.2 }), m.Dot(rod:get_left(), { radius = 0.2 }))
  local arrows = m.VGroup()
  for _, d in ipairs(dots.submobjects) do
    arrows:add(m.Vector(m.DOWN * 2, { color = m.YELLOW, stroke_width = 10 }):next_to(d, m.UP))
  end
  local words = m.TexText('Different rules\\\\', 'at the boundary')
  words:scale(1.5)
  words:to_edge(m.UP)
  scene:add(rod)
  scene:play(m.FadeInFromDown(words))
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows), m.LaggedStartMap(m.GrowFromCenter, dots),
    { lag_ratio = 0.3, run_time = 1 })
  scene:wait()
end
