-- AnalyzeFunctionWithTransformations: 1 + 1/x as a transformation; arrows
-- whose pattern is 1/x's circle shifted by 1, dots gathering at phi under
-- repeated application, and zoomed views: near phi the map contracts
-- (|f'| < 1), near -1/phi it stretches (|f'| > 1).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local A = require 'parts.analyze'

return function(scene)
  scene:section('One plus one over x as a transformation', { source = 620 })
  local s = A.setup(scene)
  A.add_function_title(s)
  A.repeatedly_apply_function(s)
  scene:section('The two fixed points', { source = 674 })
  A.show_phi_and_phi_bro(s)
  A.zoom_in_on_phi(s)
  scene:section("Near phi's little brother: repelled", { source = 714 })
  A.zoom_in_on_phi_bro(s)
  -- Three seconds longer than the video, for its fast narration.
  scene:sync(746)
  local _ = m
end
