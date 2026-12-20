-- JacobianDeterminantAnimation (and its subclass SmallJacobianDeterminant):
-- the plane under f(x, y) = (x + sin y, y + sin x), with a zoomed camera
-- (zoom factor 20, frame yellow) following the point, fine grid lines
-- around it and the unit square shrunk to one cell of that grid.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local lts = require 'parts.lts'

local Z = {}

--- The scene up to the transformation: returns the state for `play`.
function Z.setup(scene, point)
  local st = lts.setup(scene, { show_coordinates = true, show_basis_vectors = false,
    x_radius = 10, y_radius = 7 })
  local frame = scene.zoomed_camera.frame
  scene:activate_zooming()
  frame:set_color(m.YELLOW)
  frame:move_to(point)
  local dense_lines = lts.get_dense_lines(point, frame:get_height())

  local square = lts.add_unit_square(st)
  -- The spacing of the dense lines; 2015 manim scaled about the origin, so
  -- the square keeps its lower left corner on the point.
  local tiny_unit = 2 * 0.4 * frame:get_height() / 4
  square:scale(tiny_unit, { about_point = m.ORIGIN })
  square:shift(point)
  st.square, st.point, st.dense_lines = square, point, dense_lines

  scene:play(m.ShowCreation(dense_lines))
  scene:add_transformable_mobject(dense_lines)
  -- apply_nonlinear_transformation's subdivision, done once so the rewind
  -- restores the same points: the dense lines finely enough to stay smooth
  -- 20 times magnified.
  st.plane:prepare_for_nonlinear_transform(160)
  square:prepare_for_nonlinear_transform(60)
  dense_lines:prepare_for_nonlinear_transform(400)
  lts.save(st, frame)
  return st
end

--- apply_nonlinear_transformation(example_function) with the frame moving
--- to the point's image over the same 3 seconds.
function Z.play(st)
  local frame = st.scene.zoomed_camera.frame
  st.scene:apply_function(lts.example_function, {
    added_anims = { frame:animate({ run_time = 3 }):move_to(lts.example_function(st.point)) },
  })
end

--- Back to the untransformed plane (the video plays the animation again).
function Z.rewind(st)
  lts.restore(st, { run_time = 2 }, st.scene.zoomed_camera.frame)
end

--- Leaves zooming before the blackboard comes back.
function Z.finish(st)
  st.scene:deactivate_zooming()
end

return Z
