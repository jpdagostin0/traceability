-- How (and why) to raise e to the power of a matrix
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (scenes in _2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'
-- Made with 2020+ manim: TeacherStudentsScene's frame is GREY_E.
m.config.teacher_students_background = m.GREY_E
-- manimgl's Text (Pango) comes out ~1.3x the size of our m.Text at the same
-- font_size (measured on the video: "Real number", "Later...").
local text = m.Text
function m.Text(str, opts)
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.font_size = (o.font_size or 48) * 1.3
  return text(str, o)
end

local scene = m.Scene({ title = 'How (and why) to raise e to the power of a matrix', fit = 'contain' })
scene:describe('A port of the video: the Taylor series that defines e to a matrix, its partial sums, ' ..
  'Romeo and Juliet as a point circling in a state plane, rotation matrices, and vector fields whose ' ..
  'flow is the matrix exponential.')

for _, part in ipairs({
  '00-zoom-in-on-problem', '01-lead-to-physics-and-qm', '02-plan-for-this-video', '03-introduce-the-computation',
  '04-why-torture-matrices', '05-definition-first-vs-last',
  '06-romeo-and-juliet', '07-discuss-system', '08-how-example-leads-to-matrix-exponents', '09-romeo-juliet-vector-space',
  '10-show-90-degree-rotation', '11-linear-algebra-wrapper', '12-basis-vectors-pull-out-columns',
  '13-columns-to-basis-vectors', '14-show-90-degree-rotation-column-by-column', '15-geometric-reasoning',
  '16-read-columns-of-rotation-matrix', '17-more-general-system', '18-from-2d-to-1d',
  '19-schroedingers-equation-intro', '20-one-dimensional-case', '21-graph-of-exponential',
  '22-compound-interest-population-and-epidemic', '23-simple-derivative-of-exp', '24-many-solutions',
  '25-solutions-to-matrix-equation', '26-exp-rot-matrix-computation', '27-two-views-and-rotating-by-pi',
  '28-complex-equation', '29-rotations-in-other-settings', '30-schrodinger-sum', '31-basic-vector-field-idea',
  '32-circular-phase-flow', '33-more-shakespearian-romeo-juliet', '34-hyperbolic-phase-flow', '35-derivative-of-exp-mt',
  '36-trace-property-and-computation',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 26:43; the thanks and end screen are not ported.
scene:sync(1603)

scene:install()
