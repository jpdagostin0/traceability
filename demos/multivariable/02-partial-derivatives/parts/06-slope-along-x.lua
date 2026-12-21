-- SlopeAlongX (built from the captions; no manim source): the partial
-- derivative as the slope of the slice: a nudge in x, the change in f it
-- causes, rise over run shrinking onto the tangent line of slope -2.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('The partial derivative as a slope', { source = 154 })
  -- Look along the y axis: the slice becomes an ordinary graph of x.
  scene:move_camera({
    phi = 86 * G.DEG, theta = -90 * G.DEG, zoom = 0.75, focus = G.p(-2.1, G.Y0, 1.6), run_time = 3,
    added_anims = { G.surf:animate():set_opacity(0.25), G.mesh:animate():set_opacity(0.05),
      G.y_plane:animate():set_opacity(0.35) },
  })
  scene:wait(2)
  scene:play(m.Indicate(G.dot, { scale_factor = 1.8, run_time = 1.5 }))
  local arrow = m.Arrow(G.P + G.p(-0.9, 0, 0), G.P + G.p(0.9, 0, 0), { buff = 0.15, color = G.X_COLOR, stroke_width = 5 })
  scene:play(m.GrowArrow(arrow))
  scene:wait(2)
  scene:play(m.FadeOut(arrow))

  -- A nudge dx and the change in f.
  scene:section('A small step in x', { source = 170 })
  local h = m.ValueTracker(0.9)
  local nudge = G.nudge(true, 0.9)
  scene:play(m.ShowCreation(nudge[1]), m.Write(nudge[4]))
  scene:wait(2)
  scene:play(m.ShowCreation(nudge[2]), m.Write(nudge[5]))
  scene:wait(3)
  scene:play(m.ShowCreation(nudge[3]))

  -- As the nudge shrinks, rise over run becomes the tangent's slope.
  scene:section('Rise over run', { source = 190 })
  local live = m.always_redraw(function() return G.nudge(true, h:get_value()) end)
  scene:remove(nudge)
  scene:add(live)
  scene:play(m.ChangeValue(h, 0.25, { run_time = 5 }))
  G.x_tangent = G.tangent(true, G.fx(G.X0, G.Y0))
  scene:play(m.ShowCreation(G.x_tangent, { run_time = 1.5 }))
  scene:wait(2)

  scene:section('A slope of about -2', { source = 202 })
  scene:play(m.Indicate(G.x_tangent, { color = m.YELLOW, run_time = 1.5 }))
  -- The video circles the -2 on the board in blue.
  G.px_circle = m.Circle({ radius = 0.3, color = m.BLUE, stroke_width = 3 })
  G.px_circle:move_to(G.px_result[2]:get_center())
  G.px_circle:fix_in_frame()
  scene:play(m.Create(G.px_circle, { run_time = 1.5 }))
  G.x_nudge = live
end
