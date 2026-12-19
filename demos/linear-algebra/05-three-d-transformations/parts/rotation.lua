-- ThreeDRotation and ThreeDRotationBrokenUp share this: a box with i-hat,
-- j-hat and k-hat attached, turned in space. (Empty classes in footnote.py:
-- the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

local R = {}

--- Sets up the axes and a box (`body`) carrying the basis vectors.
function R.setup(scene)
  scene:clear()
  S.three_d_camera(scene, { zoom = 1.6 })
  local axes = S.axes()
  local box = m.Prism({ dimensions = { 1.6, 1, 0.6 }, fill_color = m.BLUE_E, fill_opacity = 0.35,
    stroke_color = m.WHITE, stroke_width = 1 })
  local basis = S.basis()
  local body = m.VGroup(box, basis)
  scene:add(axes, body)
  return body
end

--- A turn of `body` by `angle` about `axis`, through the origin.
function R.rotate(body, angle, axis, run_time)
  return m.Rotate(body, angle, { axis = axis, about_point = m.ORIGIN, run_time = run_time or 3 })
end

return R
