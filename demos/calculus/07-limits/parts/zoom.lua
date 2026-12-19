-- 2017 ZoomedScene settings on the shared scene's zoomed camera: the
-- display's shape and corner (`zoomed_canvas_frame_shape`,
-- `zoomed_canvas_corner`, `zoomed_canvas_corner_buff`) and the frame
-- (`little_rectangle`) as many times smaller as `zoom_factor` says (the
-- 2017 meaning: display size over frame size, 6 by default).
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local Z = {}

--- Shapes and places the display, sizes the frame and shows both; returns
--- the frame (manim's `little_rectangle`), centred on `opts.at` (ORIGIN).
function Z.activate(scene, opts)
  opts = opts or {}
  local shape = opts.shape or { 3, 3 }
  local zoom_factor = opts.zoom_factor or 6
  local display = scene.zoomed_display
  display:stretch_to_fit_width(shape[1])
  display:stretch_to_fit_height(shape[2])
  display:to_corner(opts.corner or m.UR, opts.corner_buff or m.DEFAULT_MOBJECT_TO_EDGE_BUFF)
  local frame = scene.zoomed_camera.frame
  frame:stretch_to_fit_width(shape[1] / zoom_factor)
  frame:stretch_to_fit_height(shape[2] / zoom_factor)
  frame:move_to(opts.at or m.ORIGIN)
  scene:activate_zooming()
  return frame
end

return Z
