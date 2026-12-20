-- WignerZoom: zooming into the artwork of Wigner's speech.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The artwork (a jpg) is a titled placeholder card filling the frame.
local m = require 'manim'
local C = require 'parts.common'

local WIGNER = 'Eugene Wigner (artwork)'

--- The full-frame card for the artwork, shared with WignerReverseZoom.
local function artwork()
  return m.ImageMobject(WIGNER, { height = m.FRAME_HEIGHT, aspect = m.FRAME_WIDTH / m.FRAME_HEIGHT,
    caption = 'wigner-speech transition' })
end

return function(scene)
  C.start(scene, 'Wigner\'s anecdote', 0)
  scene:add(artwork())
  -- frame.animate.scale(0.4419, about_edge=UL)
  local ul = m.vec(-m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2, 0)
  scene:move_camera({ zoom = 1 / 0.4419, focus = ul * (1 - 0.4419), run_time = 4 })
  scene:wait()
end
