-- Transformations and the Jacobian
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy (scenes in _2015/ka_playgrounds/jacobian_animations.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per manim Scene class under
-- parts/ plus the blackboard stretches between them, which have no source
-- and are rebuilt from the captions (parts 00, 02, 04-06, 08). Each part
-- starts a timeline section at the moment it starts in the video
-- (`source`), so the narration (the video's captions) stays with the
-- pictures. transform_article.py, also listed in meta.json, holds the
-- earlier "transformations" article's scenes; this video uses none of them.
local m = require 'manim'

-- JacobianDeterminantAnimation's ZoomedScene: a 3 x 3 display in the upper
-- right corner, zoom factor 20 (ExampleMultivariableFunctionWithMuchZoom),
-- strokes as wide as outside it (2015's zoomed camera drew in its own pixels).
local scene = m.ZoomedScene({
  title = 'Transformations and the Jacobian',
  zoom_factor = 1 / 20,
  zoomed_camera_config = { magnify_strokes = false },
})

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
