-- Solving the heat equation
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3" (scenes in
-- _2019/diffyq/part3/temperature_graphs.py, discrete_case.py,
-- wordy_scenes.py, staging.py and pi_creature_scenes.py, with base classes
-- from _2019/diffyq/part2, github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- 2D classes look through a flat camera on the one ThreeDScene.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Solving the heat equation', fit = 'contain' })
scene:describe('A port of 3Blue1Brown\'s Solving the heat equation: the three constraints on a temperature '
  .. 'function, sine waves that decay exponentially, why insulated ends force flat boundaries, and the '
  .. 'cosine waves whose frequencies fit the rod.')

for _, part in ipairs({
  '00-last-chapter-wrapper', '01-three-constraints', '02-ocean-of-possibilities', '03-three-main-observations',
  '04-fourier-series-illustration', '05-simple-cos-exp-graph', '06-add-multiple-solutions',
  '07-break-down-a-function', '08-analyze-sine-curve', '09-sine-curve-is-unrealistic',
  '10-analyze-sine-curve-continued', '11-exponential-decay', '12-investment-growth', '13-carbon-decay-curve',
  '14-sine-wave-scaled-by-exp', '15-show-sin-exp-derivatives', '16-if-only', '17-boundary-condition-interlude',
  '18-giant-cross', '19-simulate-real-sine-curve', '20-straight-line-3d-graph', '21-derivatives-of-linear-function',
  '22-simulate-linear-graph', '23-boundary-condition-reference', '24-show-new-rule-at-discrete-boundary',
  '25-flat-edges-continuous-evolution', '26-slope-to-heat-flow', '27-closer-look-at-straight-line',
  '28-write-out-boundary-condition', '29-so-we-got-nowhere', '30-manipulate-sin-exp-surface',
  '31-show-freq-cos-exp-decay', '32-show-harmonics', '33-show-harmonic-surfaces', '34-worry-about-generality',
  '35-seek-idealized',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 13:51 (two seconds more let the last line finish);
-- the end screen is not ported.
scene:sync(834)

scene:install()
