-- MathematicianSpeakingToAll: the mathematician doesn't want to think about everyone's crazy vector spaces.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section("Y'all's crazy vector spaces", { source = 740 })
  scene:clear()
  local mathy = C.Mathematician():to_corner(m.DL)
  local others = m.VGroup()
  for _, color in ipairs({ m.BLUE_D, m.GREEN_E, m.GOLD_E, m.BLUE_C }) do others:add(C.flipped_randolph(color)) end
  others:arrange(m.RIGHT)
  others:scale(0.8)
  others:to_corner(m.DR)
  mathy:look_at(others)
  local bubble = mathy:get_bubble("I don't want to think \\\\ about all y'all's crazy \\\\ vector spaces")

  scene:add(mathy, others)
  mathy:change_mode('sassy')
  scene:play(m.Create(bubble.shape), m.Write(bubble.content))
  scene:play(m.Blink(others[4]))
  scene:wait()
  -- The source then turns the bubble into a thought and flings everything
  -- out of frame; the video cuts that and holds the bubble to the next scene.
  scene:wait(5)
end
