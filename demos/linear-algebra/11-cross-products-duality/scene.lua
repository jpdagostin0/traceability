-- Cross products in the light of linear transformations
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (Essence of Linear Algebra, chapter 11; scenes in
-- _2016/eola/chapter8p2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The 3D renders (empty classes in the source) are drawn by parts/space.lua.
local m = require 'manim'

local scene = m.Scene({ title = 'Cross products and duality', fit = 'contain' })
scene:describe('A port of the video: the cross product formula computes the dual vector of the '
  .. 'linear function taking (x, y, z) to the determinant of [(x, y, z) v w], and geometrically that '
  .. 'function is the signed volume of a parallelepiped, so the dual vector is perpendicular to v and '
  .. 'w with length equal to the area of their parallelogram.')

for _, part in ipairs({
  '00-opening-quote',
  '01-determinant-trick-copy',
  '02-cross-product-symbols',
  '03-three-d-show-parallelogram-and-cross-product-vector',
  '04-brute-force-verification',
  '05-but-we-can-do-better',
  '06-prerequisites',
  '07-duality-review',
  '08-dot-product-to-transform-symbol',
  '09-mathematical-wild',
  '10-three-step-plan',
  '11-two-d-cross-product-reminder',
  '12-define-dual-transform',
  '13-three-d-triple-cross-product',
  '14-define-dual-transform-function',
  '15-three-d-moving-variable-vector',
  '16-why-are-we-doing-this',
  '17-define-dual-transform-dual',
  '18-now-for-the-cool-part',
  '19-three-d-moving-variable-vector-signed-volume',
  '20-three-d-dot-product-projection',
  '21-dot-product-words',
  '22-three-d-project-to-perpendicular',
  '23-geometric-volume-words',
  '24-three-d-dot-product-with-cross',
  '25-three-d-moving-variable-vector-with-cross-showing',
  '26-sum-up',
  '27-cross-vector-emphasis-words',
  '28-next-video',
  '29-change-of-basis-preview',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 12:54 with the video; the end screen is not ported.
scene:sync(782)

scene:install()
