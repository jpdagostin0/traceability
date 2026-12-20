-- WignerReverseZoom: the classmate's reply, zooming back out.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The artwork is a titled placeholder card.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Pushing the joke too far', 50)
  scene:add(m.ImageMobject('Eugene Wigner (artwork)', { height = m.FRAME_HEIGHT,
    aspect = m.FRAME_WIDTH / m.FRAME_HEIGHT, caption = 'wigner-speech transition' }))
  local ul = m.vec(-m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2, 0)
  local s = 0.4419
  local focus = ul * (1 - s)
  scene:set_camera_orientation({ zoom = 1 / s, focus = focus })
  local words = m.TexText('Now you\'re pushing', '\\\\', 'the joke too far...', { font_size = 20 })
  -- next_to(frame.get_corner(UR), DL) in the zoomed frame, then 0.7 left.
  local corner = focus + m.vec(s * m.FRAME_WIDTH / 2, s * m.FRAME_HEIGHT / 2, 0)
  words:next_to(corner, m.DL, 0.2):shift(0.7 * m.LEFT)
  words:add_background_rectangle({ opacity = 0.8 })
  scene:play(m.FadeIn(words, { lag_ratio = 0.1, run_time = 2 }))
  scene:move_camera({ zoom = 1, focus = m.ORIGIN, run_time = 7 })
  scene:wait()
end
