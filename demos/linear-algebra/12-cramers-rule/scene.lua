-- Cramer's rule, explained geometrically
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (Essence of Linear Algebra, chapter 12; scenes in _2018/cramer.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The 3D shots (empty ExternallyAnimatedScene classes in the source,
-- rendered apart) are drawn by parts/space.lua.
local m = require 'manim'

local scene = m.Scene({ title = "Cramer's rule", fit = 'contain' })
scene:describe('A port of the video: a linear system as a matrix sending an unknown input to a known '
  .. 'output; dot products are not preserved, but the parallelogram spanned by a basis vector and the '
  .. 'input has signed area equal to a coordinate and every area scales by the determinant, so each '
  .. 'coordinate is a ratio of two determinants.')

-- State handed from a part to a later one that continues its manim scene.
local ctx = {}

for _, part in ipairs({
  '00-cramer-opening-quote', '01-leave-it-to-computers', '02-show-computer', '03-leave-it-to-computers-rule',
  '04-prerequisite-knowledge', '05-not-the-most-computationally-efficient', '06-gauss-title', '07-why-learn-it',
  '08-setup-simple-system-of-equations', '09-think-of-puzzle-as-linear-combination', '10-show-zero-determinant-case',
  '11-non-zero-determinant-case', '12-wrong-but-helpful', '13-look-at-dot-products', '14-not-at-all-true',
  '15-show-dot-product-changing', '16-show-dot-product-changing-away-from-zero', '17-orthonormal-words',
  '18-show-some-orthonormal-transformations', '19-solving-a-system-with-orthonormal-matrix',
  '20-transition-to-parallelogram-idea', '21-transforming-areas-y-coord', '22-transforming-areas-x-coord',
  '23-three-d-dot-vector-with-k-hat', '24-input-parallelepiped-angled-view',
  '25-input-parallelepiped-top-view-to-side-view', '26-three-d-coordinates-as-volumes',
  '27-transforming-areas-y-transform', '28-transforming-areas-x-transform', '29-write-cramers-rule',
  '30-cramers-x-evaluation', '31-cramers-y-evaluation', '32-introduce-3d-system', '33-transform-parallelepiped',
  '34-are-you-pausing-and-pondering', '35-think-it-through-yourself',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 11:48 ("...walk you through the same reasoning again.").
scene:sync(708)

scene:install()
