-- Taylor series
--
-- Adapted from 3Blue1Brown's "Taylor series" (Essence of Calculus,
-- chapter 11; scenes in _2017/eoc/chapter10.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Taylor series' })

for _, part in ipairs({
  '00-opening-quote', '01-example-approximations', '02-pendulum', '03-example-approximation-with-cos',
  '04-construct-quadratic-approximation', '05-reflect-on-quadratic-approximation',
  '06-reflection-on-quadratic-supplement', '07-similarity-of-change-behavior', '08-more-terms',
  '09-cubic-and-quartic-approximations', '10-pendulum-with-better-approx', '11-notice-a-few-things',
  '12-factorial-terms', '13-higher-terms-dont-mess-up-lower-terms', '14-each-term-controls-one-derivative',
  '15-approximate-near-new-point', '16-on-a-philosophical-level', '17-translation-of-information',
  '18-this-is-a-standard-formula', '19-translation-of-information-terms', '20-exp-polynomial',
}) do
  require('parts.' .. part)(scene)
end

scene:sync(866)

scene:install()
