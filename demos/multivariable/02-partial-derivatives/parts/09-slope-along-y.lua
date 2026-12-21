-- SlopeAlongY (built from the captions; no manim source): the slope of the
-- x = -1 slice is a bit more than one, as computed; and the same rise over
-- run for a tiny step in y. The video stays on this view of the graph
-- (its words about vector-valued outputs and a hundred inputs have no
-- picture), with both computations left on the board.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('A slope a bit more than one', { source = 325 })
  scene:play(m.Indicate(G.py_result, { run_time = 1.5 }))
  -- Look along the x axis: y runs to the right.
  scene:move_camera(G.face_x({
    phi = 84 * G.DEG, theta = -6 * G.DEG, run_time = 3,
    added_anims = { G.surf:animate():set_opacity(0.4), G.mesh:animate():set_opacity(0.05) },
  }))
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
  -- The video speaks faster than the voice here: hold a little longer.
  scene:wait(4)

  scene:section('The slope of a slice', { source = 332 })
  scene:play(m.Indicate(G.x_curve, { color = m.YELLOW, run_time = 2 }))

  scene:section('When there is no graph', { source = 343 })
  scene:wait(2)

  -- The general idea, back on the graph: a tiny step in y.
  scene:section('A tiny step in y', { source = 360 })
  scene:play(m.Indicate(G.dot, { scale_factor = 1.8, run_time = 1.5 }))
  scene:wait(4)
  local h = m.ValueTracker(0.9)
  local nudge = G.nudge(false, 0.9)
  scene:play(m.ShowCreation(nudge[1]), m.Write(nudge[4]))
  scene:wait(3)
  scene:play(m.ShowCreation(nudge[2]), m.Write(nudge[5]))
  scene:play(m.ShowCreation(nudge[3]))
  scene:wait(1)
  local live = m.always_redraw(function() return G.nudge(false, h:get_value()) end)
  scene:remove(nudge)
  scene:add(live)
  scene:play(m.ChangeValue(h, 0.25, { run_time = 4 }))
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
  G.y_nudge = live
end
