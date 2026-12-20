-- The physics of Euler's formula
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (scenes in _2025/laplace/exponentials.py, shm.py and
-- prequel_equations.py, and the 2019 e^t dynamics scenes of
-- _2019/diffyq/part5/staging.py, of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class (or a few short overlay classes) under parts/. Each part starts a
-- timeline section at the moment its scene starts in the video (`source`),
-- so the scene keeps the video's pace and the narration (the video's
-- captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = "The physics of Euler's formula", fit = 'contain' })
scene:describe("A port of 3Blue1Brown's prelude to the Laplace transform: e^{st} read as motion whose "
  .. 'velocity is s times its position, the s-plane, and a mass on a spring solved by guessing e^{st}.')

for _, part in ipairs({
  '00-introduce-trilogy', '01-discuss-trilogy', '02-introduce-eulers-formula',
  '03-defining-property-of-exp', '04-introduce-physical-model', '05-imaginary-constant',
  '06-multiplication-by-i', '07-imaginary-circle', '08-taylor-series', '09-s-plane',
  '10-odes-to-exp', '11-basic-spring', '12-spring-equation', '13-damping-force-demo',
  '14-solution-graph', '15-rearrange', '16-set-of-initial-conditions', '17-reference-guessing-exp',
  '18-from-guess-to-laplace', '19-solve-for-s', '20-but-springs-are-real', '21-pure-math-equation',
  '22-rotating-exponentials', '23-linearity-definition', '24-family-of-complex-solutions',
  '25-complain', '26-guess-sine', '27-family-of-real-solutions', '28-lets-generalize',
  '29-damped-spring-s-plane',
}) do
  require('parts.' .. part)(scene)
end

scene:install()
