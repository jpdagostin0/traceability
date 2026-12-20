-- HeatEquationIntroTitle (_2019/diffyq/part2/wordy_scenes.py): the title
-- and the general heat equation, T in red.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The heat equation', 8)
  local title = m.TexText('The Heat Equation', { font_size = 60 })
  title:to_edge(m.UP)
  local equation = C.general_equation({ extra = { ['{T}'] = m.RED }, font_size = 60 })
  equation:next_to(title, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.FadeIn(title, { shift = m.DOWN }), m.FadeIn(equation, { shift = m.UP }))
  scene:wait()
end
