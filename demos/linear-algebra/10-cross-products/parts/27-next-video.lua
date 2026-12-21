-- NextVideo: cross products in the light of linear transformations come next.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.stills'

return function(scene)
  scene:section('Next video: cross products and transformations', { source = 492 })
  scene:clear()
  C.flat(scene)
  C.title_and_screen(scene, 'Next video: Cross products in the \\\\ light of linear transformations',
    { height = 1.2, buff = m.MED_SMALL_BUFF / 2,
      card = 'Cross products in the light \\\\ of linear transformations', content = S.cross_products })
  -- Room for the narration's closing words.
  scene:wait(17)
  scene:section('An elegant piece of math', { source = 507 })
  scene:wait(19)
end
