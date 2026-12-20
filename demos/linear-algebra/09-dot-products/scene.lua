-- Dot products and duality
--
-- Adapted from 3Blue1Brown's "Dot products and duality" (Essence of Linear
-- Algebra, chapter 9; scenes in _2016/eola/chapter7.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Dot products and duality', fit = 'contain' })
scene:describe('A port of the video: the dot product as pairing up coordinates and as projection, '
  .. 'linear maps from the plane to the number line and their 1 by 2 matrices, projection onto a tilted '
  .. 'number line, and the duality between such maps and vectors.')

for _, part in ipairs({
  '00-opening-quote', '01-traditional-ordering', '02-this-series-ordering',
  '03-one-must-view-through-transformations', '04-show-numerical-dot-product',
  '05-two-d-dot-product-example', '06-four-d-dot-product-example', '07-geometric-interpretation',
  '08-geometric-interpretation-negative', '09-show-qualitative-dot-product-values',
  '10-ask-about-symmetry', '11-geometric-interpretation-swap-vectors', '12-symmetric-v-and-w',
  '13-lurking-question', '14-introduce-2d-to-1d-linear-transformations',
  '15-symbolic-2-to-1d-transform', '16-recommend-chapter-3', '17-okay-to-ignore-formal-properties',
  '18-formal-vs-visual', '19-two-d-to-1d-transform-with-dots', '20-non-linear-fails-dot-test',
  '21-always-follow-i-hat-j-hat', '22-show-matrix', '23-follow-vector-via-coordinates-concrete',
  '24-two-d-one-d-matrix-multiplication', '25-association-between-matrices-and-vectors',
  '26-what-about-the-geometric-view', '27-some-kind-of-connection', '28-an-example-will-clarify',
  '29-imagine-you-dont-know-this', '30-project-onto-unit-vector-numberline',
  '31-project-line-of-dots', '32-projection-function-symbol', '33-show-single-projection',
  '34-ask-about-projection-matrix', '35-project-basis-vectors',
  '36-general-two-d-one-d-matrix-multiplication', '37-project-single-vector-on-u-hat',
  '38-u-hat-is-transform-in-disguise', '39-ask-about-non-unit-vectors', '40-scale-up-u-hat',
  '41-notice-what-happened-here', '42-abstract-numeric-association',
  '43-two-d-one-d-transformation-separate-space', '44-isnt-this-beautiful',
  '45-remember-graph-duality', '46-loose-duality-description', '47-dual-of-a-vector',
  '48-dual-of-a-transform', '49-understanding-projection',
  '50-show-qualitative-dot-product-values-copy', '51-translate-to-the-world-of-transformations',
  '52-numerical-association-silliness', '53-you-must-know-personality',
  '54-what-the-vector-wants-to-be', '55-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 13:51 with "the cross product."
scene:sync(832)

scene:install()
