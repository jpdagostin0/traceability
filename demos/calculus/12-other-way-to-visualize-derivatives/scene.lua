-- The other way to visualize derivatives
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (Essence of Calculus, chapter 12; scenes in _2018/alt_calc.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The transformation scenes share parts/numberline.lua
-- (NumberlineTransformationScene) and the scene's zoomed camera.
local m = require 'manim'

-- NumberlineTransformationScene's zoomed camera: the frame a tenth of the
-- display, which sits in the upper right; strokes keep their width in it.
local scene = m.ZoomedScene({ title = 'The other way to visualize derivatives',
  zoom_factor = 0.1, zoomed_display_height = 2.5, zoomed_display_width = 3,
  zoomed_display_corner_buff = m.MED_SMALL_BUFF,
  zoomed_camera_config = { magnify_strokes = false, default_frame_stroke_width = 2 } })

for _, part in ipairs({
  '00-write-opening-words', '01-starting-calc-101', '02-graphical-intuitions',
  '03-domain-coloring-wrapper', '04-example-multivariable-function', '05-changing-vector-field',
  '06-more-topics', '07-transformational-view-wrapper', '08-set-the-stage',
  '09-standard-derivative-visual', '10-eoc-wrapper', '11-introduce-transformation-view',
  '12-example-please', '13-talk-through-x-squared-example', '14-zoom-in-on-x-squared-near-one',
  '15-zoom-in-on-x-squared-near-three', '16-zoom-in-on-x-squared-near-one-fourth',
  '17-zoom-in-on-x-squared-near-zero', '18-zoom-in-on-x-squared-100x-zero',
  '19-zoom-in-on-x-squared-1000x-zero', '20-zoom-in-on-x-squared-10000x-zero',
  '21-zoom-in-more-and-more-to-zero', '22-x-squared-for-negative-input', '23-feels-a-little-cramped',
  '24-x-squared-for-negative-input-zoomed', '25-how-does-this-solve-problems',
  '26-introduce-continued-fraction-puzzle', '27-graph-one-plus-one-over-x',
  '28-think-about-with-repeated-application', '29-repeated-application-with-negative-seed',
  '30-repeated-application-with-phi-bro', '31-show-repeated-application',
  '32-numerical-play-on-number-line-from-one', '33-numerical-play-on-number-line-from-minus-phi',
  '34-repeated-application-graphically', '35-repeated-application-graphically-from-neg-phi',
  '36-lets-switch-to-the-transformational-view', '37-analyze-function-with-transformations',
  '38-stability-and-instability', '39-static-algebraic-object', '40-not-better-than-graphs',
  '41-what-comes-after-wrapper',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 14:05; the sponsor message, the topics after
-- single-variable calculus and the end screen are not ported.
scene:sync(845)

scene:install()
