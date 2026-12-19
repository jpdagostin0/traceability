-- IHatJHatKHatWritten: i-hat, j-hat and k-hat written large in their
-- colours, one at a time.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('i-hat, j-hat, k-hat', { source = 98 })
  scene:clear()
  S.flat_camera(scene)
  for k, char in ipairs({ '\\imath', '\\jmath', 'k' }) do
    local sym = m.Tex('{\\hat{' .. char .. '}}')
    sym:scale(3)
    sym:set_color(({ S.X_COLOR, S.Y_COLOR, S.Z_COLOR })[k])
    scene:play(m.Write(sym))
    -- The video holds each letter while the narration names its axis.
    scene:wait(2)
    scene:clear()
  end
end
