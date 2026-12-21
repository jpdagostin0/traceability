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
-- Arrows were YELLOW_C by default in the manim of the video.
m.config.arrow_color = m.YELLOW_C

local scene = m.Scene({ title = 'Taylor series' })

for _, part in ipairs({
  '00-opening-quote', '01-example-approximations', '02-pendulum', '03-example-approximation-with-cos',
  '04-construct-quadratic-approximation', '05-reflect-on-quadratic-approximation',
  '06-reflection-on-quadratic-supplement', '07-similarity-of-change-behavior', '08-more-terms',
  '09-cubic-and-quartic-approximations', '10-pendulum-with-better-approx', '11-notice-a-few-things',
  '12-factorial-terms', '13-higher-terms-dont-mess-up-lower-terms', '14-each-term-controls-one-derivative',
  '15-approximate-near-new-point', '16-on-a-philosophical-level', '17-translation-of-information',
  '18-this-is-a-standard-formula', '19-translation-of-information-terms', '20-exp-polynomial',
  '21-show-second-term', '22-second-term-intuition', '23-each-term-has-meaning', '24-ask-about-infinite-sum',
  '25-convergence-example', '26-exp-convergence-example', '27-exp-graph-convergence',
  '28-second-exp-graph-convergence', '29-bounded-radius-of-convergence', '30-radius-of-convergence-for-ln-x',
  '31-more-to-be-said',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 21:43; the Patreon thanks and end screen are not ported.
scene:sync(1303)

scene:install()
