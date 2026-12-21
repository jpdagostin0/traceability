-- ListsOfNumbersAddOn: the four vectors on screen as lists of numbers,
-- written over the end of HowIWantYouToThinkAboutVectors.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Lists of numbers', { source = 156 })
  local arrays = m.VGroup()
  for _, coords in ipairs({ { '-2', '3' }, { '1', '2' }, { '2', '-1' }, { '4', '0' } }) do
    arrays:add(m.Matrix(coords))
  end
  arrays:arrange(m.RIGHT, 0.4)
  arrays:scale(2)
  -- The video shows this add-on scene at half size in the lower left
  -- quarter of the frame, over a black backing.
  local quarter = m.Rectangle({ width = m.FRAME_WIDTH / 2, height = m.FRAME_HEIGHT / 2, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  quarter:move_to(m.vec(-m.FRAME_WIDTH / 4, -m.FRAME_HEIGHT / 4, 0))
  arrays:scale(0.5):move_to(quarter)
  scene:add(quarter)
  scene:play(m.Write(arrays))
  scene:wait(2)
  arrays:add(quarter)

  -- The video holds this picture into the next scene's start (see
  -- 05-coordinate-system-walkthrough), so HowIWantYouToThinkAboutVectors'
  -- last FadeOut happens there.
  scene:wait()
end
