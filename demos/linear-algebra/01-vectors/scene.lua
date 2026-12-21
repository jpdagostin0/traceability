-- Vectors
--
-- Adapted from 3Blue1Brown's "Vectors" (Essence of Linear Algebra,
-- chapter 1; scenes in _2016/eola/chapter1.py of github.com/3b1b/videos,
-- by Grant Sanderson). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'
-- Arrows were YELLOW_C by default in the manim of the video.
m.config.arrow_color = m.YELLOW_C

local scene = m.VectorScene({ title = 'Vectors' })

for _, part in ipairs({
  '00-opening-quote', '01-different-conceptions', '02-helps-to-have-one-thought',
  '03-how-i-want-you-to-think-about-vectors', '04-lists-of-numbers-add-on',
  '05-coordinate-system-walkthrough', '06-labeled-three-d-vector', '07-write-z', '08-write-3d-vector',
  '09-vector-addition', '10-adding-numbers-on-number-line', '11-vector-addition-numerically',
  '12-multiplication-by-a-number-intro', '13-show-scalar-multiplication', '14-scaling-numerically',
  '15-following-videos', '16-it-doesnt-matter-which', '17-data-analyst', '18-manipulate-space',
  '19-coding-mathy-animation', '20-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 9:52 ("See you then!").
scene:sync(592)

scene:install()
