-- LastVideo: the screen of the last video, dot products and duality.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.stills'

return function(scene)
  scene:section('Last video: dot products and duality', { source = 9 })
  scene:clear()
  C.flat(scene)
  C.title_and_screen(scene, 'Last video: Dot products and duality', { card = 'Dot products and duality',
    content = S.dot_products })
end
