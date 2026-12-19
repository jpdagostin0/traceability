-- The paradox of the derivative
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative" (Essence of
-- Calculus, chapter 2; scenes in _2017/eoc/chapter2.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.ZoomedScene({ title = 'The paradox of the derivative' })

for _, part in ipairs({
  '00-opening-quote', '01-introduction', '02-fathers-of-calculus', '03-introduce-car',
  '04-graph-car-trajectory', '05-show-speedometer', '06-velocity-in-a-moment',
  '07-snapshot-of-a-car', '08-compare-two-times', '09-velocity-at-points-vs-pairs',
  '10-first-real-world', '11-compare-two-very-similar-times', '12-sidestep-paradox',
  '13-name-ds-and-dt', '14-ds-over-dt-graphically', '15-define-true-derivative',
  '16-secant-line-to-tangent-line', '17-use-of-d-implies-approaching',
  '18-lead-into-a-specific-example', '19-t-cubed-example', '20-you-wouldnt-do-this-every-time',
  '21-contrast-concrete-dt-with-limit', '22-time-for-an-actual-paradox',
  '23-paradox-at-t-equals-0', '24-tiny-movement', '25-next-videos',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 16:49; the Patreon thanks and promotion are not ported.
scene:sync(1009)

scene:install()
