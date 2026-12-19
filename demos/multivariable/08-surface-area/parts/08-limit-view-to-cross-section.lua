-- LimitViewToCrossSection: back to the cut sphere with R and d, then the
-- camera turns to look straight at the cross-section.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.07-justify-length-stretch'

local DEG = m.DEGREES

return function(scene)
  scene:section('A cross-section', { source = 352 })
  scene:clear()
  -- The class replays JustifyLengthStretch up to label_d (no d swaps).
  scene:force_skipping()
  local st = J.setup(scene, 0, false)
  scene:stop_ambient_camera_rotation()
  scene:revert_to_original_skipping_status()
  scene:wait()
  scene:move_camera({ phi = 90 * DEG, theta = -90 * DEG })
  scene:play(m.FadeOut(st.ghost_sphere), m.FadeOut(st.ghost_cylinder))
  scene:wait()
end
