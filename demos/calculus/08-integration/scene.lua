-- Integration and the fundamental theorem of calculus
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (Essence of Calculus, chapter 8; scenes in _2017/eoc/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Integration and the fundamental theorem of calculus' })

for _, part in ipairs({
  '00-opening-quote', '01-this-video', '02-in-car-restricted-view', '03-plot-velocity',
  '04-chapter2-wrapper', '05-derivative-of-distance', '06-ask-about-antiderivative', '07-antiderivative',
  '08-constant-velocity-car', '09-constant-velocity-plot', '10-piecewise-constant-plot',
  '11-piecewise-constant-car', '12-piecewise-constant-intervals', '13-dont-know-how-to-handle-non-constant',
  '14-piecewise-constant-any-height', '15-car-journey-approximation', '16-less-wrong-car-journey-approximation',
  '17-piecewise-constant-integral', '18-tell-me-thats-not-surprising', '19-piecewise-constant-label-integral',
  '20-how-does-this-help', '21-area-under-a-curve', '22-alt-area-under-curve', '23-chapter1-wrapper',
  '24-area-is-derivative', '25-direct-interpretation-of-ds-dt', '26-area-is-derivative-nudge',
  '27-find-antiderivative', '28-graph-s-plus-c', '29-lower-bound', '30-fundamental-theorem', '31-lets-recap',
  '32-recap', '33-negative-area', '34-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 19:06; the sponsor message is not ported.
scene:sync(1146)

scene:install()
