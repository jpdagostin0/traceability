-- Visualizing the chain rule and product rule
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (Essence of Calculus, chapter 4; scenes in _2017/eoc/chapter4.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Visualizing the chain rule and product rule' })

for _, part in ipairs({
  '00-opening-quote', '01-transition-from-last-video', '02-dampened-spring', '03-transition-combinations',
  '04-pre-sum-rule-discussion', '05-sum-rule', '06-discuss-products', '07-not-graphs-for-products',
  '08-introduce-product-as-area', '09-mneumonic-example', '10-box-terms', '11-constant-multiplication',
  '12-constant-multiplication-figure', '13-shove-x-squared-in-sine', '14-three-lines-chain-rule',
  '15-generalize-chain-rule', '16-watching-video', '17-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 15:35 and NextVideo follows it; the Patreon thanks
-- are not ported.
scene:wait(1)

scene:install()
