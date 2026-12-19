-- Implicit differentiation, what's going on here?
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (Essence of Calculus, chapter 6; scenes in _2017/eoc/chapter6.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.ZoomedScene({ title = 'Implicit differentiation' })

for _, part in ipairs({
  '00-opening-quote', '01-this-was-confusing', '02-slope-of-circle-example',
  '03-name-implicit-differentiation', '04-related-rates-example',
}) do
  require('parts.' .. part)(scene)
end

scene:sync(434.4)

scene:install()
