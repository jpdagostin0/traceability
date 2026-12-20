-- Change of basis
--
-- Adapted from 3Blue1Brown's "Change of basis" (Essence of Linear Algebra,
-- chapter 13; scenes in _2016/eola/chapter9.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- parts/jennifer.lua holds the base classes (LinearCombinationScene,
-- JenniferScene) and the pi creature staging.
local m = require 'manim'

local scene = m.Scene({ title = 'Change of basis', fit = 'contain' })

for _, part in ipairs({
  '00-opening-quote', '01-remind-of-coordinates', '02-name-coordinate-system',
  '03-what-about-other-basis', '04-introduce-jennifer', '05-speaking-different-languages',
  '06-show-grid', '07-grid-is-a-construct', '08-space-has-no-grid', '09-jennys-grid',
  '10-show-origin-of-grid', '11-ask-about-translation', '12-translate-from-jenny',
  '13-watch-chapter3', '14-talk-through-change-of-basis-matrix', '15-change-of-basis-example',
  '16-feels-backwards', '17-ask-about-other-way-around', '18-recall-inverse',
  '19-work-out-inverse-computation', '20-so-thats-translation', '21-summarize-translation-process',
  '22-vectors-are-not-the-only-ones', '23-prerequisites', '24-rotation-example',
  '25-jenny-watches-rotation', '26-aks-about-translating-columns', '27-how-to-translate-a-matrix',
  '28-jenny-watches-rotation-with-matrix-and-vector', '29-mathematical-empathy', '30-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 12:31 ("... a really important example of this.").
scene:sync(752)

scene:install()
