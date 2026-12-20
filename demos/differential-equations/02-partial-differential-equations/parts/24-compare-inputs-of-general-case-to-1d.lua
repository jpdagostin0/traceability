-- CompareInputsOfGeneralCaseTo1D (_2019/diffyq/part2/wordy_scenes.py):
-- T(x, y, z, t) loses y and z to become T(x, t).
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'More inputs', 463)
  local three = C.tex({ 'T(', '{x}', ',', '{y}', ',', '{z}', ',', '{t}', ')' }, { font_size = 96, buff = 0.06 })
  three:to_edge(m.UP)
  local one = C.tex({ 'T(', '{x}', ',', '{t}', ')' }, { font_size = 96, buff = 0.06 })
  one:to_edge(m.UP)
  scene:play(m.FadeInFromDown(three))
  scene:play(m.LaggedStart(C.flash_around(three[2]), C.flash_around(three[4]), C.flash_around(three[6]),
    { lag_ratio = 0.3 }))
  scene:wait()
  scene:play(m.ReplacementTransform(m.VGroup(three[1], three[2]), m.VGroup(one[1], one[2])),
    m.ReplacementTransform(m.VGroup(three[7], three[8], three[9]), m.VGroup(one[3], one[4], one[5])),
    m.FadeOut(m.VGroup(three[3], three[4], three[5], three[6]), { scale = 0 }))
end
