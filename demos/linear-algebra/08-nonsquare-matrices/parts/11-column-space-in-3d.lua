-- The column space in space: a plane through the origin, as many
-- dimensions as the input, so the matrix is full rank. The video shows the
-- 3D output again here (not in footnote2.py); this part redraws it.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A plane through the origin: full rank', { source = 127 })
  scene:clear()
  C.space(scene, { theta = -40 * m.DEGREES, zoom = 0.85, focus = { 0, 0, -0.5 } })
  local axes = C.axes(5)
  local grid = C.grid(2)
  local basis = C.basis(false)
  grid:apply_matrix(C.M32_3D)
  basis:apply_matrix(C.M32_3D)
  local sheet = m.Surface(function(u, v)
    return C.apply(C.M32, { u, v })
  end, { u_range = { -2.5, 2.5 }, v_range = { -2.5, 2.5 }, resolution = { 4, 4 }, color = m.TEAL, opacity = 0.35 })
  local title = C.hud_title('Column space: a 2D plane', { color = m.TEAL }):to_corner(m.UL, 0.3)
  local rank = C.hud_title('2D input, 2D column space: full rank', { font_size = 32 })
  rank:next_to(title, m.DOWN, 0.2):align_to(title, m.LEFT)

  scene:add(axes, grid, basis)
  scene:begin_ambient_camera_rotation(0.06)
  scene:play(m.FadeIn(sheet), m.FadeIn(title))
  scene:wait(3)
  scene:play(m.FadeIn(rank))
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
