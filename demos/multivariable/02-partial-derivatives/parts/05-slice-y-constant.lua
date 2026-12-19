-- SliceYConstant (built from the captions; no manim source): treating y
-- as a constant is slicing the graph with the plane y = 1; the plane slides
-- through other y values, and the red curve is every point with y = 1.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('What it means for the graph', { source = 98 })
  -- The work shrinks to its result in the corner.
  local result = G.hud('{\\partial f \\over \\partial x}(-1, 1) = -2', { display = true, font_size = 34 })
  G.card_place(result)
  result:add_background_rectangle()
  scene:play(m.FadeOut(G.px_work), m.ReplacementTransform(m.VGroup(G.question, G.px_result), result),
    { run_time = 1.5 })
  G.px_card = result
  scene:move_camera(G.camera({ theta = -70 * G.DEG, run_time = 3 }))

  scene:section('A plane of constant y', { source = 107 })
  local y_axis_line = m.Line(G.p(0, -G.R - 0.5), G.p(0, G.R + 0.5), { color = G.Y_COLOR, stroke_width = 6 })
  scene:play(m.ShowCreation(y_axis_line), { run_time = 1.5 })
  scene:play(m.FadeOut(y_axis_line))
  G.y_plane = G.plane(true, G.Y0)
  G.y_plane_label = m.Tex('y = 1', { font_size = 40, color = G.Y_COLOR }):move_to(G.p(G.R - 0.1, G.Y0, 5.2))
  scene:play(m.FadeIn(G.y_plane), m.Write(G.y_plane_label), G.surf:animate():set_opacity(0.55), { run_time = 2 })
  scene:wait(3)

  -- Slide it back and forth through other y values.
  scene:section('Sliding the plane', { source = 122 })
  local c = m.ValueTracker(G.Y0)
  local moving = m.always_redraw(function() return G.plane(true, c:get_value()) end)
  local moving_label = m.always_redraw(function()
    return m.Tex(string.format('y = %.1f', c:get_value()), { font_size = 40, color = G.Y_COLOR })
      :move_to(G.p(G.R - 0.1, c:get_value(), 5.2))
  end)
  scene:remove(G.y_plane, G.y_plane_label)
  scene:add(moving, moving_label)
  scene:play(m.ChangeValue(c, -1.3, { run_time = 3 }))
  scene:play(m.ChangeValue(c, 1.5, { run_time = 3 }))
  scene:play(m.ChangeValue(c, G.Y0, { run_time = 2 }))
  scene:remove(moving, moving_label)
  scene:add(G.y_plane, G.y_plane_label)

  -- Slice the graph there: the red curve.
  scene:section('The curve where y = 1', { source = 135 })
  G.y_curve = G.slice(true, G.Y0)
  scene:play(m.ShowCreation(G.y_curve, { run_time = 2.5 }))
  scene:wait(4)
  scene:play(m.Indicate(G.y_curve, { color = m.YELLOW, run_time = 2 }))
  scene:play(m.Indicate(G.y_plane_label, { run_time = 1.5 }))
end
