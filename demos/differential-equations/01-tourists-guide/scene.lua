-- Differential equations, a tourist's guide
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide |
-- DE1" (scenes in _2019/diffyq/part1/ of github.com/3b1b/videos: pendulum.py,
-- phase_space.py, staging.py, wordy_scenes.py, pi_scenes.py).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = "Differential equations, a tourist's guide", fit = 'contain' })

for _, part in ipairs({
  '00-strogatz-quote', '01-tour-of-differential-equations', '02-when-change-is-easier',
  '03-ode-vs-pde-in-frames', '04-show-gravity-acceleration', '05-simple-projectile-equation',
  '06-universal-gravity', '07-define-ode', '08-introduce-pendulum', '09-analyze-pendulum-force',
  '10-simple-dampened-pendulum', '11-really-hard-to-solve', '12-reason-for-solution',
  '13-set-aside-seeking-solution', '14-visualize-states', '15-introduce-vector-field',
  '16-breaking-second-order', '17-show-pendulum-phase-flow', '18-show-high-velocity-case',
  '19-tweak-mu', '20-from-ode-to-vector-field', '21-three-bodies', '22-write-phase-space',
  '23-gleick-quote', '24-spectrum-of-starting-states', '25-ask-about-stability', '26-love-example',
  '27-love-phase-space', '28-compare-physics-to-love', '29-take-many-tiny-steps',
  '30-write-ode-solving-code', '31-it-gets-worse', '32-revisit-quote',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 26:55; the Patreon thanks and end screen are not ported.
scene:sync(1615)

scene:install()
