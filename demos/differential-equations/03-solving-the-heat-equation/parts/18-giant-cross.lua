-- GiantCross (_2019/diffyq/part3/staging.py): "This wouldn't happen!" and a
-- red cross over the decaying sine surface of SineWaveScaledByExp, which
-- the video shows under it.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local S = require 'parts.14-sine-wave-scaled-by-exp'

return function(scene)
  H.begin(scene, 'This would not happen', 416, { three_d = true })
  scene:set_camera_orientation(S.camera())
  for _, mob in ipairs(H.ctx.sin_exp_end.mobjects) do scene:add(mob) end
  local rect = m.FullScreenRectangle()
  local cross = m.Cross(rect, { stroke_color = m.RED, stroke_width = 25 })
  local words = m.TexText("This wouldn't\\\\happen!", { color = m.RED })
  words:scale(2)
  words:to_edge(m.UP)
  words:add_background_rectangle()
  cross:fix_in_frame()
  words:fix_in_frame()
  scene:play(m.FadeInFromDown(words), m.Create(cross))
  scene:wait()
end
