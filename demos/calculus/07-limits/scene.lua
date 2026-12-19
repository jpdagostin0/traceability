-- Limits, L'Hopital's rule and epsilon-delta
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (Essence of Calculus, chapter 7; scenes in
-- _2017/eoc/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/ (a class the video cuts into, such as
-- DiscussLowercaseDs around the rant, is split where the cut falls). Each
-- part starts a timeline section at the moment its scene starts in the
-- video (`source`), so the scene keeps the video's pace and the narration
-- (the video's captions) stays with the pictures. Parts share `ctx`, where
-- a scene that the video resumes keeps its state.
local m = require 'manim'

-- The zoomed displays (DiscussLowercaseDs, EpsilonDeltaExample, the
-- L'Hopital scenes) are 2017 ZoomedScenes: strokes keep their width.
local scene = m.ZoomedScene({ title = "Limits, L'Hopital's rule and epsilon-delta",
  zoomed_camera_config = { magnify_strokes = false } })
local ctx = {}

for _, part in ipairs({
  '00-opening-quote',
  '01-this-video',
  '02-limit-just-means-approach',
  '03-goals-listed',
  '04-refresh-on-derivative-definition',
  '05-discuss-lowercase-ds',
  '06-rant-open',
  '07-h-is-finite',
  '08-other-views-of-dx',
  '09-approaching-again',
  '10-rant-close',
  '11-goals',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- Ported so far up to 5:00 of the video.
scene:sync(300)

scene:install()
