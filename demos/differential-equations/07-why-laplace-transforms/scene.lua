-- Why Laplace transforms are so useful
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful" (the
-- Laplace series, chapter 3; scenes in _2025/laplace/derivatives.py,
-- derivative_supplements.py, shm.py and exponentials.py, helpers from
-- integration.py, of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

-- The 2025 code is manimgl's: its font sizes are 3/4 of the older videos'.
m.config.font_size_for_unit_height = 144

local scene = m.ThreeDScene({ title = 'Why Laplace transforms are so useful', fit = 'contain' })
scene:describe('A port of the video: a spring driven by a back-and-forth wind and its graph, a recap of the ' ..
  's-plane and the transform\'s key properties, the derivative rule, the driven oscillator equation solved ' ..
  'step by step, its transform as a surface with four poles over the s-plane, partial fractions, and three ' ..
  'explanations of why derivatives become multiplication by s.')

for _, part in ipairs({
  '00-spring-in-the-wind', '01-title-card', '02-quick-recap', '03-recap-s-plane', '04-move-around-poles',
  '05-key-properties', '06-move-around-poles-dynamics', '07-translate-equation-and-invert',
  '08-key-property-three', '09-derivative-formula', '10-damped-spring-equation',
  '11-forced-oscillator-equation', '12-light-in-glass', '13-preview-strategy', '14-walk-through-equation-solution',
  '15-show-solution-poles', '16-push-a-swing', '17-spring-graph-components',
  '18-what-is-the-answer', '19-partial-fraction-decomposition', '20-ode-to-algebra', '21-three-explanations',
  '22-derivative-formula-exponential', '23-complain-about-specificity', '24-explanation-one-general',
  '25-integrate-by-parts', '26-intuition-evaporating', '27-integrate-by-parts-why', '28-invert-arrow',
  '29-contour-integral-reference', '30-from-property-to-laplace-transform',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 22:45 (the end screen is not ported).
scene:sync(1365)

scene:install()
