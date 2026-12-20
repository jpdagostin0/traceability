-- Divergence and curl
--
-- Adapted from 3Blue1Brown's "Divergence and curl: The language of Maxwell's
-- equations, fluid flow, and more" (scenes in _2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- Stream lines flash along the fields from the scene clock
-- (m.AnimatedStreamLines), as the original's AnimatedStreamLines do.
local m = require 'manim'

local scene = m.Scene({ title = 'Divergence and curl', fit = 'contain' })
local ctx = {}

for _, part in ipairs({
  '00-introduction', '01-introduce-vector-field', '02-quick-note-on-drawing-these',
  '03-shortening-long-vectors', '04-time-dependent-vector-field', '05-changing-electric-field',
  '06-three-d-vector-field', '07-gravity-fluid-flow', '08-fluid-flow-as-hill-gradient',
  '09-illustration-use-venn-diagram', '10-define-divergence', '11-divergence-at-slow-fast-point',
  '12-define-divergence-sinks', '13-divergence-as-new-function', '14-pure-cylinder-flow',
  '15-pure-airfoil-flow', '16-introduce-curl', '17-shear-curl', '18-from-ka-wrapper',
  '19-show-curl-at-various-points',
}) do
  require('parts.' .. part)(scene, ctx)
end

scene:sync(360)

scene:install()
