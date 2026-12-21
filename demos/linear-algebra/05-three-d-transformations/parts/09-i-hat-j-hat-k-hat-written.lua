-- IHatJHatKHatWritten: i-hat, j-hat and k-hat written large in their
-- colours, one at a time. The video composites each beside its basis vector
-- over the 3D footage, so they are written there.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('i-hat, j-hat, k-hat', { source = 98 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 1.1 })
  scene:add(S.axes(), S.basis())
  local tips = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  for k, char in ipairs({ '\\imath', '\\jmath', 'k' }) do
    local sym = m.Tex('{\\hat{' .. char .. '}}')
    sym:scale(1.6)
    sym:set_color(({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR })[k])
    local t = tips[k]
    sym:move_to(m.vec(t[1], t[2], t[3]) * 1.6 + m.vec(0, 0, -0.35))
    scene:play(m.Write(sym))
    -- The video holds each letter while the narration names its axis.
    scene:wait(2)
    scene:remove(sym)
  end
end
