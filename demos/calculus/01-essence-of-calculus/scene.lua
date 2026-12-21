-- The essence of calculus
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (Essence of
-- Calculus, chapter 1; scenes in _2017/eoc/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'The essence of calculus' })

for _, part in ipairs({
  '00-opening-quote', '01-introduction', '01b-preview-frame', '02-introduce-circle', '03-approximate-one-ring',
  '04-graph-rectangles', '05-think-like-a-mathematician', '06-recap-circle-solution',
  '07-example-integral-problems', '08-mathematician-pondering', '09-area-under-parabola',
  '10-who-cares-about-area', '11-play-with-this-idea', '12-playing-towards-dadx',
  '13-alternate-area-under-curve', '14-next-video-wrapper', '15-problem-solving-tool',
  '16-fundamental-theorem', '17-next-videos',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 16:12; the Patreon thanks and end screen are not ported.
scene:sync(972)

scene:install()
