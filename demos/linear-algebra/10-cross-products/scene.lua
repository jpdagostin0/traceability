-- Cross products
--
-- Adapted from 3Blue1Brown's "Cross products" (Essence of Linear Algebra,
-- chapter 10; scenes in _2016/eola/chapter8.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The 3D shots the video rendered outside chapter8.py (the parallelogram
-- and its cross product vector, the two perpendicular candidates, the
-- example with v = 2 k-hat and w = 2 j-hat) are redrawn from the narration,
-- so the chapter is one ThreeDScene whose 2D scenes look straight down.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Cross products', fit = 'contain' })
scene:describe('A port of the video: two vectors span a parallelogram whose signed area is the 2D cross product, '
  .. 'a determinant; in space the cross product is a vector perpendicular to both, as long as that area, '
  .. 'pointing by the right hand rule, computed with a 3 by 3 determinant trick.')

for _, part in ipairs({
  '00-opening-quote',
  '01-last-video',
  '02-do-the-same-for-cross',
  '03-list-steps',
  '04-simple-define-2d-cross-product',
  '05-cross-basis-vectors',
  '06-visual-example',
  '07-how-do-you-compute',
  '08-prereq-determinant',
  '09-define-2d-cross-product',
  '10-two-d-cross-product-example',
  '11-play-around',
  '12-bigger-when-perpendicular',
  '13-scaling-rule',
  '14-technically-not-the-cross-product',
  '15-contrast-dot-and-cross',
  '16-three-d-show-parallelogram',
  '17-write-area-of-parallelogram',
  '18-write-cross-product-properties',
  '19-three-d-two-possible-perpendicular-vectors',
  '20-cross-product-right-hand-rule',
  '21-three-d-cross-product-example',
  '22-show-cross-product-formula',
  '23-this-gets-weird',
  '24-determinant-trick',
  '25-there-is-a-reason',
  '26-remember-duality',
  '27-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 8:43 with the video ("a really elegant piece of
-- math").
scene:sync(523)

-- Lines and arrows only: flat shading keeps their colours (lit tubes look dull).
function pipeline.conf(t)
  t.view.shading = 'flat'
end

scene:install()
