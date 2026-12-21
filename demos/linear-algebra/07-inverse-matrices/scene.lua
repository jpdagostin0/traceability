-- Inverse matrices, column space and null space
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (Essence of Linear Algebra, chapter 7; scenes in _2016/eola/chapter6.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The video's 3D shots (empty ThreeD* classes in the source, rendered
-- apart) are drawn by parts/space.lua.
local m = require 'manim'

-- 2016 manim's TeX is ~1.18x manimgl's size in these videos (measured on
-- titles against the video frames).
m.config.font_size_for_unit_height = 122

local scene = m.Scene({ title = 'Inverse matrices, column space and null space', fit = 'contain' })

for _, part in ipairs({
  '00-opening-quote', '01-list-terms', '02-no-computations', '03-punt-to-software',
  '04-usefulness-of-matrices', '05-circuit-diagram', '06-stock-prices', '07-machine-learning-network',
  '08-system-of-equations-intro', '09-complicated-system', '10-system-of-equations',
  '11-mention-transformation', '12-look-for-x', '13-think-about-whats-happening',
  '14-two-equations-two-unknowns', '15-labeled-examples', '16-start-with-nonzero-det',
  '17-play-in-reverse', '18-declare-new-transformation', '19-describe-inverse',
  '20-multiply-to-identity', '21-symbolic-inversion', '22-play-in-reverse-with-solution',
  '23-one-unique-solution', '24-three-d-transform-x-to-v', '25-det-ne-zero-rule',
  '26-three-d-transform-and-reverse', '27-three-d-apply-reverse-to-v', '28-inverses-dont-always-exist',
  '29-invert-non-invertable', '30-one-input-multiple-outputs', '31-three-d-squishes',
  '32-solutions-can-still-exist', '33-show-v-in-and-out-of-column-space', '34-not-all-squishes-are-equal',
  '35-three-d-line-versus-plane', '36-prepare-for-rank', '37-rank-one-and-two', '38-define-rank',
  '39-ranks-two-and-three', '40-define-column-space', '41-columns-represent-basis-vectors',
  '42-two-d-columns-dont-span', '43-name-column-space', '44-name-full-rank',
  '45-origin-is-always-in-column-space', '46-full-rank-case', '47-name-null-space',
  '48-three-d-null-spaces', '49-null-space-and-kernel', '50-null-space-solve-for-v-equals-zero',
  '51-much-left-to-learn', '52-not-to-learn-it-all-now', '53-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 11:59 ("See you then!").
scene:sync(720)

scene:install()
