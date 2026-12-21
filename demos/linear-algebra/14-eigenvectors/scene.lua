-- Eigenvectors and eigenvalues
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (Essence of
-- Linear Algebra, chapter 14; scenes in _2016/eola/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

-- This video's TeX is ~1.16x manimgl's default size (measured on its
-- formulas against the video).
m.config.font_size_for_unit_height = 124

local scene = m.Scene({ title = 'Eigenvectors and eigenvalues', fit = 'contain' })
scene:describe('A port of the video: most vectors are knocked off their span by a transformation, '
  .. 'eigenvectors stay on it and are only scaled by their eigenvalue; a 3D rotation axis is one; '
  .. 'det(A minus lambda I) = 0 finds the eigenvalues; rotations and shears have few eigenvectors; '
  .. 'and an eigenbasis makes the matrix diagonal.')

for _, part in ipairs({
  '00-opening-quote',
  '01-students-find-this-confusing',
  '02-show-comments',
  '03-eigen-things-arent-all-that-bad',
  '04-many-prerequisites',
  '05-introduce-example-transformation',
  '06-vector-knocked-off-span',
  '07-vector-remains-on-span',
  '08-i-hat-as-eigenvector',
  '09-all-x-axis-vectors-are-eigenvectors',
  '10-sneakier-eigenvector',
  '11-full-sneaky-eigenspace',
  '12-name-eigenvectors-and-eigenvalues',
  '13-can-eigenvalues-be-negative',
  '14-eigenvalue-negative-one-half',
  '15-three-d-rotation-title',
  '16-three-d-show-rotation',
  '17-three-d-show-rotation-with-eigenvector',
  '18-eigenvector-to-axis-of-rotation',
  '19-contrast-matrix-understanding-with-eigenvalue',
  '20-eigenvalue-one',
  '21-common-pattern',
  '22-deduce-transformation-from-matrix',
  '23-words-on-computation',
  '24-symbolic-eigenvectors',
  '25-tweak-lambda',
  '26-non-zero-solutions-visually',
  '27-show-eigenvector-after-computing',
  '28-line-of-reasoning',
  '29-if-you-didnt-know-determinants',
  '30-revisit-example-transformation',
  '31-there-might-not-be-eigenvectors',
  '32-rotate-90-degrees',
  '33-rotate-90-degrees-with-vector',
  '34-solve-rotation-eigenvalues',
  '35-shear-example',
  '36-eigenvalue-can-have-multiple-eigenvectors',
  '37-scaling-example',
  '38-introduce-eigenbasis',
  '39-basis-vectors-are-eigenvectors',
  '40-define-diagonal-matrix',
  '41-repeated-multiplication-in-action',
  '42-repeated-multiplication-of-matrices',
  '43-repeated-multiplication-of-non-diagonal-matrices',
  '44-what-are-the-odds-of-that',
  '45-change-to-eigen-basis',
  '46-last-video',
  '47-change-to-eigen-basis-continued',
  '48-cannot-do-with-all-transformations',
  '49-puzzle',
  '50-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 16:46 with the video ("See you then!").
scene:sync(1007)

scene:install()
