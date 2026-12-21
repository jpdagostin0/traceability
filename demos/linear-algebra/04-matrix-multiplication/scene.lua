-- Matrix multiplication as composition
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (Essence of Linear Algebra, chapter 4; scenes in _2016/eola/chapter4.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- Parts that later parts build on return a table with `run`.
local m = require 'manim'

-- 2016 manim's TeX is ~1.18x manimgl's size in this video (measured: the
-- "Associativity:" title and f(g(x)) are 1.18-1.21x wider than at 144).
m.config.font_size_for_unit_height = 122

local scene = m.Scene({ title = 'Matrix multiplication as composition' })

for _, name in ipairs({
  '00-opening-quote', '01-recap-time', '02-example-transformation',
  '03-determined-by-two-basis-vectors', '04-follow-linear-combination',
  '05-matrix-vector-multiplication', '06-recap-over', '07-two-successive-transformations',
  '08-rotation-then-shear', '09-introduce-idea-of-composition',
  '10-pump-vector-through-rotation-then-shear', '11-explain-why-its-matrix-multiplication',
  '12-more-complicated-example-visually', '13-more-complicated-example-numerically',
  '14-general-multiplication', '15-rote-matrix-multiplication', '16-never-forget',
  '17-ask-about-commutativity', '18-show-shear', '19-show-rotation',
  '20-first-shear-then-rotation', '21-rotation-then-shear-again',
  '22-notice-the-lack-of-computations', '23-ask-associativity-question',
  '24-three-successive-transformations', '25-three-successive-transformations-alt-parens',
  '26-three-successive-transformations-a-bc', '27-explanation-trumps-proof', '28-go-play',
  '29-next-video',
}) do
  local part = require('parts.' .. name)
  if type(part) == 'table' then part.run(scene) else part(scene) end
end

-- The narration ends at 9:52.
scene:sync(593)

scene:install()
