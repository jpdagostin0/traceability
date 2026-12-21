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

-- A ZoomedScene only for the insets of parts/maxwell.lua (`X.inset`).
local scene = m.ZoomedScene({ title = 'Divergence and curl', fit = 'contain' })
local ctx = {}

for _, part in ipairs({
  '00-introduction', '01-introduce-vector-field', '02-quick-note-on-drawing-these',
  '03-shortening-long-vectors', '04-time-dependent-vector-field', '05-changing-electric-field',
  '06-three-d-vector-field', '07-gravity-fluid-flow', '08-fluid-flow-as-hill-gradient',
  '09-illustration-use-venn-diagram', '10-define-divergence', '11-divergence-at-slow-fast-point',
  '12-define-divergence-sinks', '13-divergence-as-new-function', '14-pure-cylinder-flow',
  '15-pure-airfoil-flow', '16-introduce-curl', '17-shear-curl', '18-from-ka-wrapper',
  '19-show-curl-at-various-points', '20-maxwells-equations', '21-illustrate-gauss-law',
  '22-maxwells-equations-magnetic', '23-illustrate-gauss-magnetic', '24-maxwells-equations-curl',
  '25-illustrate-em-curl-equations', '26-relevant-in-non-spatial-circumstances',
  '27-show-two-populations', '28-phase-space-of-population-model',
  '29-tools-beyond-div-and-curl-for-odes', '30-ask-about-computation',
  '31-quick-words-on-notation', '32-nabla-notation', '33-div-curl-dot-cross',
  '34-divergence-tiny-nudges-view', '35-show-dot-product', '36-divergence-tiny-nudges-view-dot',
  '37-show-cross-product', '38-divergence-tiny-nudges-view-curl',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 13:28; the sponsorship talk and Patreon thanks after
-- it are not ported.
scene:sync(808)

scene:install()
