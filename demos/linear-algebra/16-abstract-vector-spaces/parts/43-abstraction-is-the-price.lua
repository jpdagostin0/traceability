-- AbstractionIsThePrice: abstractness is the price of generality.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('The price of generality', { source = 919 })
  scene:clear()
  local words = C.text('Abstractness', 'is the price\\\\ of', 'generality')
  words[1]:set_color(m.YELLOW)
  words[3]:set_color(m.BLUE)
  scene:play(m.Write(words))
  scene:wait()
end
