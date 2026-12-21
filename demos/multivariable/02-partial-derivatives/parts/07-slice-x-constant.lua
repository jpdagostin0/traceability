-- SliceXConstant (built from the captions; no manim source): back to the
-- whole graph, now sliced by the plane x = -1; the red curve of points
-- with x = -1 and its blue tangent line at the point.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('Now the partial derivative in y', { source = 210 })
  scene:play(m.FadeOut(G.x_nudge), m.FadeOut(G.x_tangent), m.FadeOut(G.y_curve),
    { run_time = 1.5 })
  -- Turned so the slice x = -1 faces the camera more.
  scene:move_camera(G.camera({
    theta = -30 * G.DEG, run_time = 3,
    added_anims = { G.surf:animate():set_opacity(0.22), G.mesh:animate():set_opacity(G.MESH_OPACITY),
      m.FadeOut(G.y_plane), m.FadeOut(G.y_plane_label) },
  }))

  scene:section('A plane of constant x', { source = 226 })
  local x_axis_line = m.Line(G.p(-G.R - 0.5, 0), G.p(G.R + 0.5, 0), { color = G.X_COLOR, stroke_width = 6 })
  scene:play(m.ShowCreation(x_axis_line), { run_time = 1.5 })
  scene:play(m.FadeOut(x_axis_line))
  G.x_plane = G.plane(false, G.X0)
  G.x_plane_label = m.Tex('x = -1', { font_size = 40, color = G.Y_WORK })
  G.x_plane_label:fix_in_frame()
  G.x_plane_label:move_to({ 2.6, 2.9, 0 })
  scene:play(m.FadeIn(G.x_plane), m.Write(G.x_plane_label), { run_time = 2 })
  scene:wait(3)

  scene:section('The curve where x = -1', { source = 240 })
  G.x_curve = G.slice(false, G.X0)
  scene:play(m.ShowCreation(G.x_curve, { run_time = 2.5 }))
  -- Turn to face the plane x = -1, as the video does: y runs to the right.
  scene:move_camera(G.face_x({ run_time = 4 }))
  scene:wait(1)
  scene:play(m.Indicate(G.x_curve, { color = m.YELLOW, run_time = 2 }))

  scene:section('Its slope at the point', { source = 255 })
  G.y_tangent = G.tangent(false, G.fy(G.X0, G.Y0))
  scene:play(m.ShowCreation(G.y_tangent, { run_time = 2 }))
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
end
