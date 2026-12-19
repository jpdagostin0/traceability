-- Derivative formulas through geometry
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry" (Essence
-- of Calculus, chapter 3; scenes in _2017/eoc/chapter3.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

-- A ZoomedScene: two parts look through zoomed cameras.
local scene = m.ZoomedScene({ title = 'Derivative formulas through geometry' })

for _, part in ipairs({
  '00-opening-quote', '01-pose-abstract-derivative', '02-contrast-abstract-and-concrete',
  '03-list-of-rules', '04-derivative-of-x-squared-as-graph', '05-nudge-side-length-of-square',
  '06-nudge-side-length-of-cube', '07-graph-of-x-cubed', '08-pattern-for-power-rule',
  '09-power-rule-algebra', '10-one-over-x', '11-square-root-of-x', '12-mention-sine',
  '13-name-unit-circle', '14-introduce-unit-circle-with-sine', '15-derivative-intuition-from-sine-graph',
  '16-look-to-functions-meaning', '17-derivative-from-zooming-in-on-sine', '18-try-with-cos',
  '19-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 17:14; the Patreon thanks and promotion are not ported.
scene:sync(1034)

scene:install()
