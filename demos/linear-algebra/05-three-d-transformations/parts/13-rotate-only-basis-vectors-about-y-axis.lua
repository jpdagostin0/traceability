-- RotateOnlyBasisVectorsAboutYAxis: the same quarter turn followed through
-- the basis vectors: i-hat goes to (0, 0, -1), j-hat stays at (0, 1, 0),
-- k-hat goes to (1, 0, 0). (An empty class in footnote.py: the 2016 3D
-- footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

--- Turns `mob` a quarter about the y axis, as ROTATE_Y does.
local function rotate(mob, opts)
  opts = opts or {}
  return m.Rotate(mob, math.pi / 2, { axis = m.UP, about_point = m.ORIGIN, run_time = opts.run_time or 2 })
end

return function(scene, ctx)
  scene:section('Following the basis vectors', { source = 144 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 0.9 })
  local axes = S.axes()
  local basis = S.basis()
  local labels = S.basis_labels()
  scene:add(axes, basis, labels)
  scene:wait()
  -- Offsets keep each label off its vector: j-hat points away from the
  -- camera, so its label sits to the left of the tip, not on it.
  local OFFSETS = { m.vec(0, 0, -0.35), m.vec(-0.95, 0, 0.3), m.vec(0.25, 0, -0.6) }
  local function landing(k, coords)
    local where = m.Tex(string.format('(%d, %d, %d)', coords[1], coords[2], coords[3]),
      { color = ({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR })[k], font_size = 36 })
    local p = m.vec(coords[1], coords[2], coords[3])
    where:move_to(p * 1.25 + OFFSETS[k])
    return where
  end
  -- i-hat to (0, 0, -1) on the z axis.
  scene:play(rotate(basis[1]), m.FadeOut(labels[1]))
  local i_where = landing(1, S.column(S.ROTATE_Y, 1))
  scene:play(m.FadeIn(i_where))
  scene:wait(2)
  -- j-hat lies on the axis of rotation: it stays.
  scene:play(m.Indicate(basis[2]))
  local j_where = landing(2, S.column(S.ROTATE_Y, 2))
  scene:play(m.FadeOut(labels[2]), m.FadeIn(j_where))
  scene:wait(2)
  -- k-hat over to the x axis at (1, 0, 0).
  scene:play(rotate(basis[3]), m.FadeOut(labels[3]))
  local k_where = landing(3, S.column(S.ROTATE_Y, 3))
  scene:play(m.FadeIn(k_where))
  scene:begin_ambient_camera_rotation(0.05)
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
  ctx.landings = m.VGroup(i_where, j_where, k_where)
end
