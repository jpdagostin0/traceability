-- Nonsquare matrices as transformations between dimensions
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (Essence of Linear Algebra, chapter 8; scenes in
-- _2016/eola/footnote2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The 3D shots the video rendered outside footnote2.py (OutputIn3d, the
-- side-by-side views, ThreeDToTwoDInput) are redrawn from the narration, so
-- the whole chapter is one ThreeDScene whose 2D scenes look straight down.
local m = require 'manim'

-- 2016 manim's TeX is ~1.18x manimgl's size in these videos (measured on
-- titles against the video frames).
m.config.font_size_for_unit_height = 122

local scene = m.ThreeDScene({ title = 'Nonsquare matrices', fit = 'contain' })
scene:describe('A 3 by 2 matrix lifts the flat plane onto a tilted plane in space, a 2 by 3 matrix presses '
  .. 'space onto the plane, and a 1 by 2 matrix sends the plane onto a number line with dots staying evenly spaced.')

for _, part in ipairs({
  '00-opening-quote', '01-another-footnote', '02-square-matrices', '03-columns-represent-basis-vectors',
  '04-symbolic-2-to-3d', '05-output-in-3d', '06-side-by-side-2d-to-3d', '07-describe-columns',
  '08-output-example', '09-count-rows-and-columns', '10-column-space-definition', '11-column-space-in-3d',
  '12-matrix-in-the-wild', '13-three-d-to-two-d', '14-symbolic-2-to-1d', '15-two-d-to-1d',
  '16-two-d-to-1d-with-dots', '17-one-by-two-matrix', '18-next-video', '19-dot-product-preview',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 4:21 with "Have fun."
scene:sync(261)

-- Lines and arrows only: flat shading keeps their colours (lit tubes look dull).
function pipeline.conf(t)
  t.view.shading = 'flat'
end

scene:install()
