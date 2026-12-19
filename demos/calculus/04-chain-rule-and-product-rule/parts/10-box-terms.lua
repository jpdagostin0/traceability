-- The video returns to IntroduceProductAsArea's last frame (the box with
-- g(x) and h(x)) to show what each term of the mnemonic is: left d right
-- is the bottom strip, right d left the strip on the side. Not a Scene
-- class of its own: the box is replayed to its end and the strips lit.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.product'

return function(scene)
  scene:section('What each term represents', { source = 480 })
  scene:clear()
  local s = P.new(scene)
  scene:force_skipping()
  P.introduce_box(s)
  P.define_f_of_x(s)
  P.nudge_x(s)
  P.write_df(s)
  P.expand_derivative(s)
  P.write_derivative_abstractly(s)
  scene:revert_to_original_skipping_status()
  scene:wait()
  local final = s.final_deriv
  for _, pair in ipairs({ { s.df_boxes[1], m.VGroup(final[4], final[5]) }, { s.df_boxes[3], m.VGroup(final[7], final[8]) } }) do
    scene:play(m.Indicate(pair[1], { run_time = 2 }), m.Indicate(pair[2], { run_time = 2 }))
    scene:wait(2)
  end
  scene:wait(2)
end
