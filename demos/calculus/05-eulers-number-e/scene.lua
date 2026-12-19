-- What's so special about Euler's number e?
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (Essence of Calculus, chapter 5; scenes in _2017/eoc/chapter5.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = "What's so special about Euler's number e?" })

for _, part in ipairs({
  '00-opening-quote', '01-last-video', '02-doubling-population', '03-fake-diagram',
  '04-analyze-exponent-ratio', '05-graph-of-two-to-t', '06-exponent-ratio-with-three', '07-exponent-ratio-with-eight',
  '08-compare-two-constant-to-eight-constant', '09-ask-about-constant-one', '10-why-pi', '11-exponent-ratio-with-e',
  '12-graph-of-exp', '13-apply-chain-rule', '14-chapter4-wrapper', '15-chain-rule-intuition',
  '16-why-natural-log-of-2-shows-up', '17-natural-log', '18-compare-ways-to-write-exponentials', '19-too-many-symbols',
  '20-many-exponential-forms', '21-proportional-growth', '22-temperature-over-time', '23-invested-money',
  '24-temperature-with-solution',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 13:14; the Patreon thanks and end screen are not ported.
scene:sync(794)

scene:install()
