-- Multiple integrals and change of variables
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (scenes in _2023/gauss_int/integral.py, supplements.py
-- and herschel.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The video mixes flat scenes with 3D ones, so it is one ThreeDScene whose
-- flat parts look straight down (parts/common.lua).
local m = require 'manim'
-- Made with 2020+ manim: TeacherStudentsScene's frame is GREY_E.
m.config.teacher_students_background = m.GREY_E

local scene = m.ThreeDScene({ title = 'Multiple integrals and change of variables', fit = 'contain' })

for _, part in ipairs({
  '00-wigner-zoom', '01-paper-title', '02-story-words', '03-wigner-reverse-zoom',
  '04-closing-story-words', '05-classic-proof-frame', '06-other-videos',
  '07-satisfy-this-disbelief', '08-circles-to-population', '09-last-video-frame',
  '10-build-up-gaussian', '11-three-step-plan', '12-many-bulging-functions',
  '13-integral-title-card', '14-bell-curve-area', '15-anti-derivative', '16-usual-function-types',
  '17-cylinder-slices', '18-cylinder-integral', '19-volume-equals-pi', '20-our-kind', '21-directly-useful',
  '22-cartesian-slices', '23-cartesian-slice-overlay', '24-compare-three-integrals',
  '25-feels-like-a-trick',
}) do
  require('parts.' .. part)(scene)
end
-- The video comes back to two earlier scenes: what do circles have to do
-- with population statistics, and the plan's first step is not the last.
require('parts.08-circles-to-population')(scene, 743)
require('parts.11-three-step-plan')(scene, 752)

for _, part in ipairs({
  '26-herschel-maxwell-title', '27-herschel-description', '28-gaussian-question', '29-two-d-gaussian',
  '30-two-properties', '31-talk-about-sign-of-constant-3d', '32-maxwells-equations',
  '33-statistical-mechanics-in-3d', '34-defining-property', '35-implication-pip',
  '36-react-to-defining-property', '37-next-video', '38-n-dimensional-ball-grid', '39-final-exercise',
}) do
  require('parts.' .. part)(scene)
end

scene:sync(1455)

scene:install()
