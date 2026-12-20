-- TwoDBodyWithManyTemperaturesGraph again, then TwoGraphTypeTitles
-- (_2019/diffyq/part2/wordy_scenes.py): the plate's surface is a different
-- graph from the rod's; "Represent time with an axis" on the right, then
-- "Represent time with actual time" on the left.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.03-two-d-body-graph'

return function(scene)
  S.run(scene, 'Not the same graph', 270, 6)

  C.start(scene, 'Two ways to show time', 276)
  local left = m.TexText('Represent time\\\\with actual time', { font_size = 60 })
  left:shift(m.LEFT * 14.22 / 4)
  local right = m.TexText('Represent time\\\\with an axis', { font_size = 60 })
  right:shift(m.RIGHT * 14.22 / 4)
  for _, title in ipairs({ left, right }) do title:to_edge(m.UP) end
  scene:play(m.FadeInFromDown(right))
  scene:wait()
  scene:play(m.FadeInFromDown(left))
  scene:wait()
end
