-- ListsOfNumbersAddOn: the four vectors on screen as lists of numbers,
-- written over the end of HowIWantYouToThinkAboutVectors, which then fades
-- out all but the x-axis.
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
  arrays:add_background_rectangle({ buff = 0.2 })
  scene:play(m.Write(arrays))
  scene:wait(2)

  -- HowIWantYouToThinkAboutVectors' last step.
  local plane = scene.plane
  local x_axis = plane.x_axis:copy()
  local x_label = scene.axis_labels[1]:copy()
  local everything = m.VGroup(unpack(scene.mobjects))
  scene:add(x_axis, x_label)
  scene:play(m.FadeOut(everything))
end
