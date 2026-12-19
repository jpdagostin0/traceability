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
  '12-graph-limit-expression',
  '13-limit-counter-example',
  '14-preface-to-epsilon-delta',
  '15-epsilon-delta-example',
  '16-epsilon-delta-counter-example',
  '17-theory-heavy',
  '18-lhopital-example',
  '19-derivative-limit-reciprocity',
  '20-lhopital-zoom',
  '21-general-lhopital',
  '22-cannot-use-lhopital',
  '23-next-video',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The narration ends at 17:33; the Patreon and store outro is not ported.
scene:sync(1053)

scene:install()
