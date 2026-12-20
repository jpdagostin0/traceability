-- InvertArrow (derivative_supplements.py): explanation three needs the
-- inverse transform: the L arrow turns around into L^{-1}.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The inverse transform', 1292)
  local arrow = m.Vector(m.RIGHT * 1.5, { stroke_width = 4 }):center()
  local label = m.Tex('\\mathcal{L}', { font_size = 48 }):next_to(arrow, m.UP, 0.1)
  -- manim's buff 0 counts the tip; ours measures the shaft only.
  local inv_label = m.Tex('\\mathcal{L}^{-1}'):next_to(arrow, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.GrowArrow(arrow), m.FadeIn(label, { shift = m.RIGHT * 0.5 }))
  scene:wait()
  scene:play(m.Rotate(arrow, math.pi), m.ReplacementTransform(label, inv_label))
  scene:wait()
end
