-- Surface area of a sphere
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (scenes in _2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Surface area of a sphere', fit = 'contain' })

for _, part in ipairs({
  '00-ask-about-shadow-relation', '01-try-fitting-circles-directly', '02-preview-two-methods',
  '03-map-sphere-onto-cylinder', '04-unfold-circles', '05-but-why', '06-show-projection',
  '07-justify-length-stretch', '08-limit-view-to-cross-section', '09-justify-height-squish',
  '10-same-effect-as-rotating', '11-rotate-all-pieces', '12-thinking-critically', '13-sequence-of-spheres',
  '14-what-is-surface-area', '15-role-of-calculus', '16-unwrapped-circle-logic', '17-ask-about-direct-connection',
  '18-exercises-give-learning', '19-second-proof', '20-convex-shadows',
}) do
  local run = require('parts.' .. part)
  if type(run) == 'table' then run = run.run end
  run(scene)
end

-- The narration ends at 15:41; the Patreon thanks and end screen are not ported.
scene:sync(941)

scene:install()
