-- ZoomedScene as the 2017 manim had it: a `big_rectangle` (the zoomed
-- canvas, `zoomed_canvas_frame_shape` = { height, width } in a corner) that
-- shows magnified, `zoom_factor` times, what the `little_rectangle` marks.
-- Strokes keep their width on screen in the canvas, as that camera drew them.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local Z = {}

--- A zoomed camera on `scene` (an m.ZoomedScene) with the old options:
--- `zoom_factor` (6), `zoomed_canvas_frame_shape` ({ 3, 3 }),
--- `zoomed_canvas_corner` (UR), `zoomed_canvas_corner_buff`.
function Z.new(scene, opts)
  opts = opts or {}
  local shape = opts.zoomed_canvas_frame_shape or { 3, 3 }
  local factor = opts.zoom_factor or 6
  local camera, display = scene:add_zoomed_camera({
    zoom_factor = 1 / factor,
    zoomed_display_height = shape[1], zoomed_display_width = shape[2],
    zoomed_display_corner = opts.zoomed_canvas_corner or m.UR,
    zoomed_display_corner_buff = opts.zoomed_canvas_corner_buff or m.DEFAULT_MOBJECT_TO_EDGE_BUFF,
    zoomed_camera_config = { magnify_strokes = false },
  })
  return {
    scene = scene, camera = camera, zoom_factor = factor,
    little_rectangle = camera.frame, big_rectangle = display,
  }
end

--- Shows the canvas and the little rectangle from now on.
function Z.activate(z)
  z.scene:activate_zooming({ camera = z.camera })
end

return Z
