-- The determinant
--
-- Adapted from 3Blue1Brown's "The determinant" (Essence of Linear Algebra,
-- chapter 6; scenes in _2016/eola/chapter5.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

-- 2016 manim's TeX is ~1.18x manimgl's size in these videos (measured on
-- titles against the video frames).
m.config.font_size_for_unit_height = 122

local scene = m.Scene({ title = 'The determinant', fit = 'contain' })
scene:describe('A port of the video: linear transformations stretch and squish the unit square, '
  .. 'its area factor is the determinant, negative when space flips over, a volume factor in 3D, '
  .. 'and the formula ad minus bc.')

for _, part in ipairs({
  '00-opening-quote',
  '01-moving-forward',
  '02-stretching-transformation',
  '03-squishing-transformation',
  '04-ask-about-stretching',
  '05-ask-about-stretching-specifically',
  '06-diagonal-example-with-square',
  '07-shear-example-with-square',
  '08-this-square-tells-everything',
  '09-what-happens-to-one-square',
  '10-break-blob-into-grid-squares',
  '11-name-determinant',
  '12-second-determinant-example',
  '13-determinant-is-three',
  '14-determinant-is-one-half',
  '15-determinant-is-zero',
  '16-second-determinant-is-zero',
  '17-next-few-videos',
  '18-understanding-before-application',
  '19-beauty-now-uses-later',
  '20-what-ive-said-so-far',
  '21-negative-determinant',
  '22-negative-determinant-transformation',
  '23-flip-space-over',
  '24-negative-determinant-transformation-2',
  '25-i-hat-j-hat-orientation',
  '26-write-negative-determinant',
  '27-why-negative-scaling',
  '28-slowly-rotate-i-hat',
  '29-what-about-three-dimensions',
  '30-transforming-3d-cube',
  '31-name-parallelepiped',
  '32-determinant-is-volume-of-parallelepiped',
  '33-degenerate-3d-transformation',
  '34-write-zero-determinant',
  '35-ask-about-negative-3d-determinant',
  '36-right-hand-rule',
  '37-orientation-reversing-3d-transformation',
  '38-left-hand-rule',
  '39-ask-how-to-compute',
  '40-two-d-determinant-formula',
  '41-two-d-determinant-formula-intuition',
  '42-full-formula-explanation',
  '43-three-d-det-formula',
  '44-quiz-time',
  '45-product-property',
  '46-next-video',
}) do
  local p = require('parts.' .. part)
  if type(p) == 'table' then p.run(scene) else p(scene) end
end

-- The narration ends at 9:52 with the video; the end screen is not ported.
scene:sync(592)

scene:install()
