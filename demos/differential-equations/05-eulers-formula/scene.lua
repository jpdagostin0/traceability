-- The physics of Euler's formula
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (scenes in _2025/laplace/exponentials.py, shm.py and
-- prequel_equations.py, and the 2019 e^t dynamics scenes of
-- _2019/diffyq/part5/staging.py, of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class (or a few short overlay classes) under parts/. Each part starts a
-- timeline section at the moment its scene starts in the video (`source`),
-- so the scene keeps the video's pace and the narration (the video's
-- captions) stays with the pictures.
local m = require 'manim'
-- Made with 2020+ manim: TeacherStudentsScene's frame is GREY_E.
m.config.teacher_students_background = m.GREY_E

local scene = m.Scene({ title = "The physics of Euler's formula", fit = 'contain' })
scene:describe("A port of 3Blue1Brown's prelude to the Laplace transform: e^{st} read as motion whose "
  .. 'velocity is s times its position, the s-plane, and a mass on a spring solved by guessing e^{st}.')

-- Sections whose captions run faster than the narration voice allows play
-- longer than their stretch of the video: before the section starting at
-- video time `source`, the scene catches up with the video and then waits
-- this many seconds more.
local STRETCH = { [136] = 2.5, [259] = 2.5, [335] = 2.5, [475] = 3, [666] = 3.5, [698] = 2, [725] = 1.2, [981] = 3 }
local section = scene.section
function scene:section(name, opts)
  local extra = opts and opts.source and STRETCH[opts.source]
  if extra and not self.skipping then
    self:sync(opts.source)
    self:wait(extra)
  end
  return section(self, name, opts)
end

for _, part in ipairs({
  '00-introduce-trilogy', '01-discuss-trilogy', '02-introduce-eulers-formula',
  '03-defining-property-of-exp', '04-introduce-physical-model', '05-imaginary-constant',
  '06-multiplication-by-i', '07-imaginary-circle', '08-taylor-series', '09-s-plane',
  '10-odes-to-exp', '11-basic-spring', '12-spring-equation', '13-damping-force-demo',
  '14-solution-graph', '15-rearrange', '16-set-of-initial-conditions', '17-reference-guessing-exp',
  '18-from-guess-to-laplace', '19-solve-for-s', '20-but-springs-are-real', '21-pure-math-equation',
  '22-rotating-exponentials', '23-linearity-definition', '24-family-of-complex-solutions',
  '25-complain', '26-guess-sine', '27-family-of-real-solutions', '28-lets-generalize',
  '29-damped-spring-s-plane', '30-general-linear-equation', '31-spring-in-the-wind',
  '32-forced-solution-form', '33-define-s-plane', '34-atoms-of-calculus',
  '35-breaking-down-functions', '36-laplace-tool', '37-breaking-down-cosine', '38-preview',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 27:27; the Patreon note and end screen are not ported.
scene:sync(1647)

scene:install()
