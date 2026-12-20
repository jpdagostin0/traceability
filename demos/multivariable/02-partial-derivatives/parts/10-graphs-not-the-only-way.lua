-- GraphsNotTheOnlyWay (built from the captions; no manim source): rise over
-- run of a nudge is one reading of the ratio; graphs are handy for two
-- inputs and one output, but they are not the only way to think about it.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('One way to read the ratio', { source = 387 })
  local ratio = G.hud('{\\partial f \\over \\partial y}', { display = true, font_size = 48 })
  -- Under the result card, clear of the graph.
  ratio:next_to(G.py_card, m.DOWN, m.MED_LARGE_BUFF):align_to(G.py_card, m.LEFT)
  ratio:add_background_rectangle()
  scene:play(m.FadeIn(ratio, { shift = m.UP * 0.3 }))
  scene:wait(2)
  scene:move_camera(G.camera({
    run_time = 4,
    added_anims = { G.surf:animate():set_opacity(0.82), G.mesh:animate():set_opacity(0.5),
      m.FadeOut(G.y_nudge), m.FadeOut(G.x_plane) },
  }))

  scene:section('Graphs are useful, not the only way', { source = 397 })
  scene:begin_ambient_camera_rotation(0.12)
  scene:wait(6)
  local x_curve = G.slice(true, G.Y0)
  local x_tangent = G.tangent(true, G.fx(G.X0, G.Y0))
  scene:play(m.ShowCreation(x_curve), m.ShowCreation(x_tangent), { run_time = 2 })
  -- Held longer than the video, whose speech here outruns the voice.
  scene:wait(6)
  scene:stop_ambient_camera_rotation()

  scene:section('See you next video', { source = 409 })
  scene:play(m.Indicate(G.dot, { scale_factor = 1.8, run_time = 1.5 }))
end
