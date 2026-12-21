-- The 3D shots of the video (ThreeDShowParallelogramAndCrossProductVector,
-- ThreeDTwoPossiblePerpendicularVectors and ThreeDCrossProductExample are
-- empty classes in chapter8.py: the video shows footage rendered
-- elsewhere). Redrawn here from the narration in the chapter's
-- ThreeDScene: yellow axes and vectors seen from above and in
-- front, the camera turning slowly, with the 2D overlay scenes
-- (WriteAreaOfParallelogram, WriteCrossProductProperties,
-- LabelingExampleVectors) fixed in the frame over the top.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local T = {}

--- The camera for the 3D shots: the origin sits low in the frame so the
--- overlays at the top stay clear of the vectors.
function T.camera(scene, opts)
  local o = { phi = 70 * m.DEGREES, theta = -55 * m.DEGREES, zoom = 1.35, focus = { 0, 0, 1.6 } }
  for k, v in pairs(opts or {}) do o[k] = v end
  scene:set_camera_orientation(o)
end

--- Clears the scene and sets up space: axes and the floor grid.
function T.space(scene, opts)
  scene:clear()
  scene:stop_ambient_camera_rotation()
  T.camera(scene, opts)
  local axes = C.axes(4)
  local floor = C.floor(4)
  -- The video's renders show the axes alone, no floor grid.
  scene:add(axes)
  return axes, floor
end

--- A vector in space with a label past its tip (TeX, billboarded).
function T.vector(coords, color, tex, opts)
  opts = opts or {}
  local vect = m.Vector(coords, { color = color, tip_length = 0.25, stroke_width = 5 })
  local tip = m.tovec(coords)
  local n = m.norm(tip)
  local at = tip + (n > 0 and tip / n or m.OUT) * (opts.label_buff or 0.45)
  local label = m.Tex(tex, { color = color, font_size = opts.font_size or 40 }):move_to(at)
  vect.label = label
  return vect, label
end

--- The cross product of two coordinate lists.
function T.cross(a, b)
  return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end

return T
