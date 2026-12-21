-- A function with two inputs and three outputs:
-- f(t, s) = (3 cos t + cos t cos s, 3 sin t + sin t cos s, sin s).
--
-- The video is Grant Sanderson's Khan Academy lesson, drawn on a board
-- beside a 3D grapher; 3b1b/videos has no Scene class for it, so this part
-- is built from the video and its captions in manim style. The video
-- splits its screen: the grapher's yellow 3D axes in the left third, a
-- vertical rule, the formula top right; this part sets up that layout.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

return function(scene)
  scene:section('A two-input, three-output function', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(S.view(S.GRAPH_VIEW))
  local axes, labels = S.axes()
  local formula = S.formula({ at = S.FORMULA_AT, scale = S.TOP_SCALE })
  scene:add(axes, labels, S.divider())
  scene:play(m.Write(formula, { run_time = 2 }))

  scene:section('Two coordinates in', { source = 2 })
  scene:play(m.Indicate(formula.lhs, { color = m.YELLOW }))
  scene:wait(2)

  scene:section('A vector out', { source = 6 })
  scene:play(m.Indicate(formula.matrix, { color = m.YELLOW, scale_factor = 1.05 }))
  scene:wait(3)

  scene:section('Cosines and sines', { source = 12 })
  for i = 1, 3 do
    scene:play(m.Indicate(formula.rows[i], { color = m.YELLOW, run_time = 1.2 }))
  end
  scene:wait(1)
  scene:wait(1)
  scene:wait(1)

  scene.state = { formula = formula, axes = axes, labels = labels }
end
