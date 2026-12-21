-- Three-dimensional linear transformations
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (Essence of Linear Algebra, chapter 5; scenes in _2016/eola/footnote.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment its
-- scene starts in the video (`source`), so the scene keeps the video's pace
-- and the narration (the video's captions) stays with the pictures. The
-- video's 3D shots are empty classes in footnote.py (2016 footage from
-- another tool); their parts rebuild them from the captions with
-- parts/space.lua. The 2D scenes look straight down on the xy plane of the
-- same 3D scene.
local m = require 'manim'

-- 2016 manim's TeX is ~1.18x manimgl's size in these videos (measured on
-- titles against the video frames).
m.config.font_size_for_unit_height = 122

local scene = m.ThreeDScene({ title = 'Three-dimensional linear transformations', fit = 'contain' })
scene:describe('A port of the 3Blue1Brown video: a grid filling space is moved by a 3 by 3 matrix, '
  .. 'whose columns record where i-hat, j-hat and k-hat land; a quarter turn about the y axis, '
  .. 'scaling and adding the basis vectors before and after, matrix-vector and matrix products, '
  .. 'and a rotation broken into two easier ones.')

local ctx = {}
for _, part in ipairs({
  '00-opening-quote', '01-quick-footnote', '02-two-dimensional-recap', '03-peak-outside-flatland',
  '04-symbolic-three-d-transform', '05-three-d-linear-transform-example', '06-single-vector-to-output',
  '07-input-word-output-word', '08-transform-only-basis-vectors', '09-i-hat-j-hat-k-hat-written',
  '10-transform-only-basis-vectors-applied', '11-put-together-3x3-matrix', '12-rotate-space-about-y-axis',
  '13-rotate-only-basis-vectors-about-y-axis', '14-put-together-rotation-matrix',
  '15-scale-and-add-before-transformation', '16-scale-and-add-after-transformation',
  '17-show-matrix-vector-multiplication', '18-show-matrix-multiplication', '19-apply-two-successive-transforms',
  '20-computer-graphics-and-robotics', '21-three-d-rotation', '22-three-d-rotation-broken-up',
  '23-multiply-numerically', '24-next-video',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 4:35; the end screen is not ported.
scene:sync(277)

-- Grid lines and arrows read best unlit, like the 2016 footage's flat colours.
function pipeline.conf(t)
  t.view.shading = 'flat'
end

scene:install()
