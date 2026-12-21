-- A quick trick for computing eigenvalues
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (Essence of Linear Algebra, chapter 15; scenes in _2021/quick_eigen.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment its
-- scene starts in the video (`source`), so the narration (the video's
-- captions) stays with the pictures. Scenes the video cuts away from and
-- comes back to (OutlineThreeFacts, PauliMatricesWithCharacteristicPolynomial)
-- are split into several parts that stash and restore the screen. The
-- chapter is one ThreeDScene: the 2D scenes look straight down, the spin
-- shots orbit in 3D.
local m = require 'manim'
-- Made with 2020+ manim: TeacherStudentsScene's frame is GREY_E.
m.config.teacher_students_background = m.GREY_E
-- ... and its students are BLUE_D, BLUE_E, BLUE_C from the left (manimgl).
-- manimgl's Text (Pango) comes out ~1.3x the size of our m.Text at the same
-- font_size (measured on the video: "Find the eigenvalues of", "Quick review").
local text = m.Text
function m.Text(str, opts)
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.font_size = (o.font_size or 48) * 1.3
  return text(str, o)
end
local teacher_students = m.TeacherStudents
function m.TeacherStudents(scene, opts)
  opts = opts or {}
  opts.student_colors = opts.student_colors or { m.BLUE_D, m.BLUE_E, m.BLUE_C }
  return teacher_students(scene, opts)
end

local scene = m.ThreeDScene({ title = 'A quick trick for computing eigenvalues', fit = 'contain' })
scene:describe('The eigenvalues of a 2 by 2 matrix read straight off it: their mean m is the mean of the '
  .. 'diagonal entries, their product p is the determinant, and two numbers with mean m and product p are '
  .. 'm plus or minus the square root of m squared minus p.')

local ctx = {}
for _, part in ipairs({
  '00-assumptions', '01-previous-video-wrapper', '02-examples-start',
  '03-goal-of-rediscovery', '04-visualize-eigenvector', '05-eigenvalue-equation-rearranging',
  '06-det-equation-line-of-reasoning', '07-typical-computation', '08-outline-three-facts',
  '09-means-match', '10-outline-three-facts-det', '11-show-squishing-and-stretching',
  '12-outline-three-facts-example', '13-mean-product-example', '14-outline-three-facts-formula',
  '15-ask-if-thats-better', '16-outstanding-channel', '17-jingle-animation',
  '18-example1', '19-same-example-wrapper', '20-example2',
  '21-example3', '22-pauli-matrices', '23-three-spin-examples',
  '24-spin-measurements', '25-heres-the-thing', '26-pauli-char-poly',
  '27-not-all-hope-is-lost', '28-pauli-combinations', '29-general-direction',
  '30-pauli-eigen-computations', '31-two-values-evenly-space-around-zero', '32-pauli-char-poly-horrified',
  '33-mp-is-solving-char-poly', '34-quadratic-polynomials', '35-simpler-quadratic-formula',
  '36-skip-the-middle-step', '37-general-char-poly', '38-jingle-reprise',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 12:41 with the jingle; the A Cappella Science plug after it is dropped.
scene:sync(761)

-- Lines, text and flat shapes: flat shading keeps their colours.
function pipeline.conf(t)
  t.view.shading = 'flat'
end

scene:install()
