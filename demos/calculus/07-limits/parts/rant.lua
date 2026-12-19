-- RantOpenAndClose: "<Rant on infinitesimals>" opens here, over a blank
-- screen; part 10 closes it. The DiscussLowercaseDs picture comes back
-- afterwards as it was.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.resume'

local R = {}

local function words(start)
  return m.TexText(start, 'Rant on infinitesimals', '$>$', { arg_separator = '' })
end

--- Plays the opening tag, then puts back what was on screen.
function R.open(scene)
  scene:section('Rant on infinitesimals', { source = 188 })
  local saved = S.stash(scene)
  scene:clear()
  local opening = words('$<$')
  scene:play(m.FadeIn(opening))
  scene:wait(2)
  S.resume(scene, saved)
end

--- The closing: the opening tag turns into the closing one.
function R.close(scene)
  scene:section('End of the rant', { source = 279 })
  scene:clear()
  local opening, closing = words('$<$'), words('$<$/')
  scene:play(m.FadeIn(opening))
  scene:wait(2)
  scene:play(m.Transform(opening, closing))
  scene:wait(2)
end

return R
