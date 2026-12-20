-- GridLinesRemainParallel: [3 1; 0 2], and the rule: grid lines remain
-- parallel and evenly spaced.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local simple = require 'parts.simple-linear'

return function(scene)
  scene:section('Parallel and evenly spaced', { source = 196 })
  scene:clear()
  simple(scene, { { 3, 0 }, { 1, 2 } })
  local text = m.TexText('Grid lines remain', 'parallel', 'and', 'evenly spaced', { arg_separator = ' ' })
  text[2]:set_color(m.YELLOW)
  text[4]:set_color(m.GREEN)
  text:add_background_rectangle()
  text:shift(-text:get_bottom())
  scene:play(m.Write(text))
  scene:wait()
end
