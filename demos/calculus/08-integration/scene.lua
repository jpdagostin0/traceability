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
  '08-constant-velocity-car', '09-constant-velocity-plot',
}) do
  require('parts.' .. part)(scene)
end

scene:sync(202)

scene:install()
