-- WhatComesAfterWrapper: "Beyond the first year", then "Next video".
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('Beyond the first year', { source = 834 })
  scene:clear()
  local title = W.play(scene, 'Beyond the first year')
  local new_title = m.TexText('Next video', { color = m.BLUE })
  new_title:move_to(title)
  scene:play(m.FadeInFromDown(new_title), title:animate():shift(m.UP):fade(1))
  scene:wait(3)
end
