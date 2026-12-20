-- But what is a Laplace transform?
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (scenes in
-- _2025/laplace/main_equations.py, integration.py, exponentials.py and
-- main_supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment its
-- scene starts in the video (`source`), so the scene keeps the video's pace
-- and the narration (the video's captions) stays with the pictures. One
-- ThreeDScene holds them all: 2D parts look straight down on the xy plane.
local m = require 'manim'
-- Made with 2020+ manim: TeacherStudentsScene's frame is GREY_E.
m.config.teacher_students_background = m.GREY_E

local scene = m.ThreeDScene({ title = 'But what is a Laplace transform?', fit = 'contain' })

for _, part in ipairs({
  '00-cosine-machine',
  '01-two-levels',
  '02-driving-a-car',
  '03-driven-oscillator',
  '04-two-key-ideas',
  '05-recap-s-plane',
  '06-reference-complex-exponents',
  '07-simple-cos-graph',
  '08-break-up-cosine-tex',
  '09-breaking-down-cosine',
  '10-forced-oscillator-solution',
  '11-desired-machine',
  '12-exp-deriv',
  '13-translate-differential-equation',
  '14-define-s-plane',
  '15-introduce-transform',
  '16-translate-to-new-language',
  '17-laplace-definition',
  '18-integrate-constant',
  '19-reference-the-integral',
  '20-integrate-real-exponential',
  '21-integrate-complex-exponential',
  '22-reference-analytic-continuation',
  '23-real-extension',
  '24-complex-extension',
  '25-zeta-function',
  '26-continuation-and-pole',
  '27-transform-of-exponentials',
  '28-break-down-laplace-transform',
  '29-exponentials-to-poles',
  '30-cosine-symbolically',
  '31-laplace-transform-of-cos',
  '32-laplace-fourier-contrast',
  '33-cosine-table-form',
  '34-oh-look-at-the-time',
  '35-alternate-break-down',
  '36-levels-of-understanding',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 34:21 (2061 s); the end screen is not ported.
scene:sync(2061)

scene:describe('The Laplace transform taken apart: e to the s t over the s-plane, the integral of f(t) e^{-st} as '
  .. 'averages over unit intervals added tip to tail, and |F(s)| over the s-plane with poles above the exponents '
  .. 'hidden in f.')
scene:install()
