-- LastVideoWrapper: a frame for chapter 8, integrals; then (an addition of
-- this port, while the narration compares endpoints) the end of
-- GeneralAntiderivative again, its tangent lines sweeping between a and b.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local general_antiderivative = require 'parts.15-general-antiderivative'

return function(scene)
  scene:section('Last video', { source = 657 })
  scene:clear()
  local title = m.TexText('Chapter 8: Integrals'):to_edge(m.UP)
  local rect = m.Rectangle({ height = 9, width = 16, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_Y_RADIUS)
  rect:next_to(title, m.DOWN)
  scene:play(m.Write(title), m.Create(rect))
  scene:wait(3)

  scene:section('Comparing endpoints', { source = 661 })
  scene:clear()
  general_antiderivative.play(scene, { skip = true })
end
