-- SimpleDefine2dCrossProduct: v and w span a parallelogram; v cross w is its
-- area, positive when v is on the right of w and negative otherwise, so
-- swapping v and w flips the sign.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.simple-define'

return function(scene)
  scene:section('Two vectors in the plane', { source = 38 })
  scene:clear()
  S.construct(scene, { v_coords = { 3, 2 }, w_coords = { 2, -1 } }, { 45, 61, 70, 88 })
end
