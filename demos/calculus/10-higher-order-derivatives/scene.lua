-- Higher order derivatives
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (Essence of
-- Calculus, chapter 10; scenes in _2017/eoc/footnote.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Higher order derivatives' })

for _, part in ipairs({
  '00-introduce', '01-second-derivative-graphically', '02-introduce-notation', '03-how-to-read-notation',
  '04-footnote', '05-second-derivative-as-acceleration', '06-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 5:17; the end screen is not ported.
scene:sync(318)

scene:install()
