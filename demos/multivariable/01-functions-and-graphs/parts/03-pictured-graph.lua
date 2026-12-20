-- The function pictured: f(x, y) = x^2 + y^2 moves into the corner and its
-- graph returns. Built from the captions (no scene code for this Khan
-- Academy video), in the manim style of parts/graph.lua.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene, ctx)
  scene:section('f(x, y) = x squared plus y squared', { source = 17 })
  local screen = ctx.function_screen
  local formula = G.hud(m.Tex('f(x, y)', '=', 'x^2 + y^2'))
  formula:to_corner(m.UL)
  ctx.formula = formula

  scene:remove(screen.decimal)
  scene:play(
    m.FadeOut(screen.output_brace), m.FadeOut(screen.output_brace_text),
    m.ReplacementTransform(screen.func, m.VGroup(formula[1], formula[2])),
    { run_time = 1.5 }
  )
  scene:play(m.Write(formula[3]))
  scene:play(m.FadeIn(ctx.axes), m.FadeIn(ctx.labels), m.FadeIn(ctx.graph), { run_time = 1.5 })
  scene:begin_ambient_camera_rotation(0.05)
  scene:wait(1.5)
  scene:stop_ambient_camera_rotation()
end
