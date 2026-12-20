-- Scaling the outputs: one half of x^2 + y^2 halves every height, so the
-- graph slumps down to half of what it was (the height 5 becomes 2.5);
-- one twelfth flattens it close to the xy-plane. Built from the captions
-- (no scene code for this Khan Academy video), in the manim style of
-- parts/graph.lua; red follows the video's marker.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

return function(scene, ctx)
  local axes, h = ctx.axes, ctx.height

  scene:section('Changing the function', { source = 284 })
  scene:play(m.FadeOut(h.plane), m.FadeOut(h.input_dot), m.FadeOut(h.input_label), m.FadeOut(h.line),
    m.FadeOut(h.labels), m.FadeOut(ctx.eval), m.FadeOut(h.output_dot), { run_time = 1.5 })
  scene:move_camera({ phi = G.VIEW.phi, theta = G.VIEW.theta, run_time = 1 })
  scene:wait(4)

  scene:section('One half of x squared plus y squared', { source = 297 })
  local half_tex = hud(m.Tex('f(x, y)', '=', '\\frac{1}{2}', '(x^2 + y^2)', { font_size = 48, display = true }))
  half_tex:set_color(m.RED)
  half_tex:next_to(ctx.formula, m.DOWN, m.LARGE_BUFF)
  half_tex:align_to(ctx.formula, m.LEFT)
  scene:play(m.TransformFromCopy(ctx.formula[1], half_tex[1]), m.TransformFromCopy(ctx.formula[2], half_tex[2]))
  scene:play(m.Write(half_tex[3]), m.TransformFromCopy(ctx.formula[3], half_tex[4]), { run_time = 1.5 })
  local question = hud(m.Text('shape of the graph?', { font_size = 34, color = m.RED }))
  question:next_to(half_tex, m.DOWN, m.MED_LARGE_BUFF):align_to(half_tex, m.LEFT)
  scene:wait(3)
  scene:play(m.FadeIn(question, { shift = m.UP * 0.3 }))
  scene:wait(2)

  scene:section('Every height cut in half', { source = 313 })
  local half = G.graph(axes, 0.5, m.RED_D, m.RED_B)
  local slumping = ctx.graph:copy()
  local dot = ctx.point.dot
  scene:play(m.FadeOut(question), ctx.graph:animate():set_opacity(0.15))
  scene:play(m.Transform(slumping, half, { run_time = 4 }),
    dot:animate({ run_time = 4 }):move_to(axes:c2p(1, 2, 2.5)))
  local heights = m.Tex('5', '\\rightarrow', '2.5', { font_size = 40, color = m.YELLOW })
  heights:move_to(axes:c2p(1, 2, 3.6))
  scene:play(m.Write(heights))
  scene:wait(3)

  scene:section('One twelfth', { source = 331 })
  local twelfth_tex = hud(m.Tex('f(x, y)', '=', '\\frac{1}{12}', '(x^2 + y^2)', { font_size = 48, display = true }))
  twelfth_tex:set_color(m.RED)
  twelfth_tex:move_to(half_tex, m.LEFT)
  scene:play(m.FadeOut(heights))
  scene:wait(3)
  scene:play(m.Transform(half_tex, twelfth_tex))
  scene:wait(2)
  local flat = G.graph(axes, 1 / 12, m.RED_D, m.RED_B)
  scene:play(m.Transform(slumping, flat, { run_time = 4 }),
    dot:animate({ run_time = 4 }):move_to(axes:c2p(1, 2, 5 / 12)))
  local small = hud(m.Text('close to the $xy$-plane: small outputs', { font_size = 32, color = m.RED }))
  small:to_corner(m.DL)
  scene:play(m.Write(small))
  scene:move_camera({ phi = 82 * m.DEGREES, run_time = 3 })
  scene:wait(2)

  ctx.scaled = m.VGroup(slumping, dot, half_tex, small)
end
