-- Vector fields and flow
--
-- Adapted from 3Blue1Brown's vector field scenes for Khan Academy ("Vector
-- fields, introduction"; _2015/ka_playgrounds/fluid_flow.py) and from
-- "Divergence and curl" (_2018/div_curl.py), github.com/3b1b/videos.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per scene under parts/.
-- Most of the Khan Academy video is a blackboard with no manim source; those
-- parts are built from its captions in the same style (their headers say
-- so). Each part starts a timeline section at the moment it starts in the
-- video (`source`), so the narration (the video's captions) stays with the
-- pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Vector fields and flow', fit = 'contain' })
local ctx = {}

for _, part in ipairs({
  '00-introduce-vector-field', '01-define-function', '02-input-space', '03-evaluate-at-point',
  '04-vector-field-example', '05-shortening-long-vectors', '06-vector-field-flow',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 5:06, the end of the video.
scene:sync(306)

scene:install()
