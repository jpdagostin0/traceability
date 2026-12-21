-- LocatePoint (built from the captions; no manim source): seen from above,
-- the input (-1, 1) in the xy-plane, then the point of the graph over it.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('Where (-1, 1) is', { source = 38 })
  -- From above the x axis runs right and the y axis up the screen.
  scene:move_camera({
    phi = 0, theta = -90 * G.DEG, zoom = 0.8, focus = { -0.4, 0.3, 0 }, run_time = 2.5,
    added_anims = { G.surf:animate():set_opacity(0.25), G.mesh:animate():set_opacity(0.05) },
  })
  local o, a, b = G.p(0, 0), G.p(G.X0, 0), G.p(G.X0, G.Y0)
  local step_x = m.Arrow(o, a, { buff = 0, color = G.X_COLOR, stroke_width = 5, tip_length = 0.2 })
  local step_y = m.Arrow(a, b, { buff = 0, color = G.Y_COLOR, stroke_width = 5, tip_length = 0.2 })
  G.base = m.Dot(b, { color = m.YELLOW, radius = 0.08 })
  local coords = m.Tex('(-1, 1)', { font_size = 36, color = m.YELLOW }):move_to(b + m.vec(-0.55, 0.35, 0))
  scene:play(m.GrowArrow(step_x))
  scene:play(m.GrowArrow(step_y))
  scene:play(m.GrowFromCenter(G.base), m.Write(coords))
  scene:wait()

  G.drop = m.DashedLine(b, G.P, { color = m.YELLOW, stroke_width = 2 })
  G.dot = m.Dot(G.P, { color = m.YELLOW, radius = 0.09 })
  scene:move_camera(G.camera_right(1.6, {
    run_time = 3,
    added_anims = { G.surf:animate():set_opacity(0.9), G.mesh:animate():set_opacity(G.MESH_OPACITY),
      m.FadeOut(step_x), m.FadeOut(step_y), m.FadeOut(coords) },
  }))
  scene:play(m.Create(G.drop), m.GrowFromCenter(G.dot))
end
