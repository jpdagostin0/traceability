-- Transformations and the Jacobian
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy (scenes in _2015/ka_playgrounds/jacobian_animations.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order: the video shows the manim animation in
-- the left half of the screen and Khan Academy's blackboard in the right
-- half, side by side the whole time; the parts follow it. The animations
-- port ExampleDeterminantAnimation and JacobianDeterminantAnimation (with
-- SmallJacobianDeterminant), cut and replayed where the video cuts them;
-- the board's handwriting has no source and is rebuilt from the video
-- (parts/board.lua). Each part starts timeline sections at the moments they
-- start in the video (`source`), so the narration (the video's captions)
-- stays with the pictures. transform_article.py, also listed in meta.json,
-- holds the earlier "transformations" article's scenes; this video uses none
-- of them.
local m = require 'manim'
local B = require 'parts.board'

-- JacobianDeterminantAnimation's ZoomedScene: a 3 x 3 display in the upper
-- right corner, zoom factor 20 (ExampleMultivariableFunctionWithMuchZoom),
-- strokes as wide as outside it (2015's zoomed camera drew in its own pixels).
local scene = m.ZoomedScene({
  title = 'Transformations and the Jacobian',
  -- The camera below frames the split screen; the whole frame stays in
  -- sight on any canvas.
  fit = 'contain',
  zoom_factor = 1 / 20,
  zoomed_display_corner_buff = 0.25,
  zoomed_camera_config = { magnify_strokes = false },
})
-- The animation's window in the left half (parts/board.lua).
scene:set_camera_orientation({ zoom = B.ZOOM, focus = B.FOCUS })

-- Section start times of the chapter's timeline (narration and chapter
-- anchors depend on them): every section waits for its time, and B.till
-- places moments inside a section by video time.
local starts = {
  0.00, 19.00, 31.00, 38.00, 46.00, 54.00, 75.00, 89.00, 108.00, 123.00, 145.00, 157.00, 162.00,
  170.00, 179.00, 195.00, 204.00, 220.00, 241.00, 255.00, 258.00, 271.00, 284.00, 296.00, 302.00,
  311.00, 316.80, 324.20, 337.04, 339.04, 341.56, 347.56, 358.56, 368.56, 377.56, 388.56, 398.56,
  414.56, 428.56, 439.56, 441.36, 454.36, 464.36, 476.36, 489.36, 493.36, 500.36, 506.36, 516.36,
  532.52,
}
local section, k = scene.section, 0
function scene:section(name, opts)
  k = k + 1
  local t = starts[k]
  if t and t > self.time + 1e-6 then self:wait(t - self.time) end
  section(self, name, opts)
  self.video_drift = self.time - ((opts and opts.source) or self.time)
end
--- Waits until video time `v` (shifted like the current section).
function B.till(sc, v)
  local t = v + (sc.video_drift or 0)
  if t > sc.time + 1e-6 then sc:wait(t - sc.time) end
end

B.masks(scene)

for _, part in ipairs({
  '00-determinant-review', '01-example-determinant-animation', '02-multivariable-function',
  '03-jacobian-determinant-animation', '04-jacobian-matrix', '05-determinant-function',
  '06-small-determinant', '07-small-jacobian-determinant', '08-local-area-factor',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 8:52 with the video.
scene:sync(533)

scene:install()
