-- WriteHeatEquation again, as the video shows it here: "The Heat Equation"
-- with both sides boxed over ShowEvolvingTempGraphWithArrows (the rod's
-- graph relaxing, arrows for the rates of change, a clock), an edit of the
-- two scenes (_2019/diffyq/part2/wordy_scenes.py, heat_equation.py).
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

return function(scene)
  C.start(scene, 'The heat equation, read', 412)
  local h = H.new({ kind = 'sines', alpha = 0.1 })
  h:setup_clock(false)
  local title = m.TexText('The Heat Equation')
  title:to_edge(m.UP)
  local equation = C.d1_equation()
  equation:next_to(title, m.DOWN)
  local rects = m.VGroup(
    m.SurroundingRectangle(equation[1], { color = m.YELLOW, stroke_width = 2 }),
    m.SurroundingRectangle(equation[4], { color = m.YELLOW, stroke_width = 2 }))
  local heading = m.VGroup(title, equation, rects)
  heading:add_background_rectangle({ opacity = 1, buff = 0.1 })
  heading:set_z_index(50)
  scene:add(h.axes_group, h:live_graph(), h.clock, h.time_label, h:live_rod(0, 10), h:live_arrows(), heading)
  h:run_clock(scene, 16)
end
