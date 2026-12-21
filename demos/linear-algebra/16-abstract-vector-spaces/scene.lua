-- Abstract vector spaces
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces" (Essence of Linear
-- Algebra, chapter 16; scenes in _2016/eola/chapter11.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

-- This video's TeX is ~1.16x manimgl's default size (measured on titles,
-- formulas and bubble text against the video).
m.config.font_size_for_unit_height = 124

local scene = m.Scene({ title = 'Abstract vector spaces', fit = 'contain' })
scene:describe('A port of the video: vectors as arrows or lists of numbers, functions that add and scale '
  .. 'like vectors, the derivative as a linear operator and as a matrix on polynomials, and the axioms '
  .. 'that define a vector space.')

for _, part in ipairs({
  '00-opening-quote',
  '01-revisit-original-question',
  '02-what-is-a-2d-vector',
  '03-higher-dimensional-vectors-numerically',
  '04-ask-about-4d-physics-student',
  '05-many-coordinate-systems',
  '06-determinant-and-eigenvector-dont-care',
  '07-what-is-space',
  '08-other-vectorish-things',
  '09-many-functions',
  '10-add-two-functions',
  '11-add-vectors-coordinate-by-coordinate',
  '12-scale-function',
  '13-scale-vector-by-coordinates',
  '14-from-vectors-to-functions',
  '15-transformations-and-operators',
  '16-what-does-linear-mean',
  '17-formal-definition-of-linear',
  '18-example-transformation',
  '19-columns-to-basis-vectors',
  '20-calc-students-know-that-deriv-is-linear',
  '21-derivative-is-linear',
  '22-propose-derivative-as-matrix',
  '23-introduce-polynomial-space',
  '24-polynomials-have-arbitrarily-large-degree',
  '25-polynomial-coordinates',
  '26-general-polynomial-coordinates',
  '27-derivative-as-matrix',
  '28-matrix-vector-multiplication-and-derivative',
  '29-compare-terms-in-linear-algebra-to-function',
  '30-back-to-the-question',
  '31-show-vector-spaces',
  '32-tools-of-linear-algebra',
  '33-you-as-a-mathematician',
  '34-mathematician-speaking-to-all',
  '35-list-axioms',
  '36-axioms-are-interface',
  '37-vector-space-of-pi-creatures',
  '38-mathematician-doesnt-have-to-think-about-that',
  '39-textbooks-are-abstract',
  '40-last-ask-what-are-vectors',
  '41-what-is-three',
  '42-i-still-recommend-concrete',
  '43-abstraction-is-the-price',
  '44-thats-a-wrap',
  '45-good-luck',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 16:00 with "best of luck with your future learning".
scene:sync(960)

scene:install()
