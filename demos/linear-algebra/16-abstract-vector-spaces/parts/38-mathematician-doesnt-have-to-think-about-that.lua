-- MathematicianDoesntHaveToThinkAboutThat: the mathematician needn't worry about that madness, working abstractly.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Working abstractly', { source = 808 })
  scene:clear()
  local mathy = C.Mathematician():to_corner(m.DL)
  local words = C.text("I don't have to worry", '\\\\ about that madness!')
  local new_words = C.text('So long as I', '\\\\ work abstractly')
  local bubble = mathy:get_bubble(words, { kind = 'thought' })
  new_words:move_to(words)
  mathy:change_mode('hooray')
  scene:add(mathy)
  scene:play(m.Create(bubble.shape), m.Write(words))
  scene:play(m.Blink(mathy))
  scene:wait()
  mathy:change_mode('pondering')
  scene:play(m.Transform(words, new_words))
  scene:play(m.Blink(mathy))
  scene:wait()
end
