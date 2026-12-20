-- Fourier series
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?  From heat flow
-- to drawing with circles | DE4" (Differential equations, chapter 4; scenes
-- in _2019/diffyq/part4/ of github.com/3b1b/videos, with base classes from
-- part2 and part3). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({ title = 'Fourier series', fit = 'contain' })
scene:describe('Chains of vectors rotating at whole-number speeds draw shapes; Fourier\'s heat '
  .. 'problem asks for a step as a sum of cosines; an integral picks out each vector.')

for _, part in ipairs({
  '00-complex-fourier-series-example', '01-fourier-of-fourier', '02-fourier-of-fourier-zoomed-in',
  '03-fourier-of-fourier-100x-zoom', '04-fourier-series-formula', '05-relation-to-other-videos',
  '06-why-would-you-care', '07-show-linearity', '08-combine-several-solutions', '09-fourier-gains-immortality',
  '10-solve-for-waves-nothing-else', '11-cycle-through-many-linear-combinations', '12-step-function-example',
  '13-which-waves-are-available', '14-alternate-boundary-conditions', '15-ask-question-of-graph',
  '16-comment-on-fouriers-immortality', '17-hang-on-there', '18-show-infinite-sum', '19-technical-nuances',
  '20-break-down-step-function', '21-step-function-solution-formula', '22-fourier-series-of-line-illustration',
  '23-generalize-to-complex-functions', '24-clarify-input-and-output', '25-graph-for-flattened-pi',
  '26-pi-fourier-series', '27-real-valued-function-fourier-series', '28-you-said-this-was-easier',
  '29-ask-about-complex-not-vector', '30-simple-complex-exponent-example', '31-loose-with-language',
  '32-demonstrate-adding-arrows', '33-t-ranging-from-0-to-1', '34-label-rotating-vectors', '35-integral-trick',
  '36-swap-integral-and-sum', '37-footnote-on-swapping-integral-and-sum', '38-formula-out-of-context',
  '39-show-range-of-cn-formulas', '40-describe-svg', '41-numerical-integration', '42-increase-order-of-approximation',
  '43-show-step-function-in-2d-view', '44-step-function-integral', '45-general-challenge', '46-other-resources',
  '47-exponentials-more-broadly',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 24:26; the closing thanks and end screen are not ported.
scene:sync(1466)

scene:install()
