-- What does area have to do with slope?
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (Essence of Calculus, chapter 9; scenes in _2017/eoc/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'What does area have to do with slope?' })

for _, part in ipairs({
  '00-opening-quote', '01-average-of-continuous-variable', '02-this-video', '03-average-of-sine-start',
  '04-length-of-day-graph', '05-ask-about-average-of-continuous-variables', '06-average-of-finite-set',
  '07-try-to-add-infinitely-many-points', '08-finite-sample', '09-finite-sample-with-more-sample-points',
  '10-feels-related-to-an-integral', '11-integral-of-sine', '12-lets-solve-this', '13-antiderivative',
  '14-general-average', '15-general-antiderivative', '16-last-video-wrapper', '17-a-second-integral-sensation',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 12:09; the Patreon thanks and end screen are not ported.
scene:sync(729)

scene:install()
