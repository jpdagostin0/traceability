-- A two-dimensional input: f(1, 2) = 1^2 + 2^2 = 5 pairs with its input as
-- the triplet (1, 2, 5), plotted in space by going 1 along x, 2 along y and
-- 5 up. Built from the captions (no scene code for this Khan Academy
-- video), in the manim style of parts/graph.lua.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

return function(scene, ctx)
  scene:section('Three-dimensional space', { source = 146 })
  scene:play(m.FadeOut(ctx.two_d), ctx.formula:animate():set_opacity(1), { run_time = 1.5 })
  scene:move_camera({ phi = G.VIEW.phi, theta = G.VIEW.theta, zoom = G.VIEW.zoom, focus = G.VIEW.focus,
    run_time = 1, added_anims = { m.FadeIn(ctx.axes), m.FadeIn(ctx.labels) } })
  scene:begin_ambient_camera_rotation(0.04)
  scene:wait(3)
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ theta = G.VIEW.theta, run_time = 1 })

  scene:section('A pair of inputs', { source = 163 })
  local eval = hud(m.Tex('f(', '1', ',', '2', ')', '=', '1', '^{2}', '+', '2', '^{2}', { font_size = 44 }))
  eval:next_to(ctx.formula, m.DOWN, m.LARGE_BUFF)
  eval:to_edge(m.LEFT)
  for _, k in ipairs({ 2, 7 }) do eval[k]:set_color(m.GREEN) end
  for _, k in ipairs({ 4, 10 }) do eval[k]:set_color(m.RED) end
  scene:play(m.Write(m.VGroup(eval[1], eval[2], eval[3], eval[4], eval[5])))
  scene:wait(2)
  scene:play(m.Write(m.VGroup(eval[6], eval[7], eval[8], eval[9], eval[10], eval[11]), { run_time = 1.5 }))
  local five = hud(m.Tex('=', '5', { font_size = 44 }))
  five:next_to(eval, m.DOWN, m.MED_SMALL_BUFF)
  five:align_to(eval, m.LEFT):shift(m.RIGHT * 1.4)
  five[2]:set_color(m.YELLOW)
  scene:wait(2)
  scene:play(m.Write(five))

  scene:section('The triplet (1, 2, 5)', { source = 182 })
  local triplet = hud(m.Tex('(', '1', ',', '2', ',', '5', ')', { font_size = 52 }))
  triplet:next_to(five, m.DOWN, m.LARGE_BUFF)
  triplet:align_to(eval, m.LEFT)
  triplet[2]:set_color(m.GREEN)
  triplet[4]:set_color(m.RED)
  triplet[6]:set_color(m.YELLOW)
  scene:wait(3)
  scene:play(m.FadeIn(m.VGroup(triplet[1], triplet[3], triplet[5], triplet[7])),
    m.TransformFromCopy(eval[2], triplet[2]))
  scene:play(m.TransformFromCopy(eval[4], triplet[4]))
  scene:play(m.TransformFromCopy(five[2], triplet[6]))

  scene:section('Plotting (1, 2, 5)', { source = 197 })
  local axes = ctx.axes
  local lines, dot = G.plotted_point(axes, 1, 2, 5, { stroke_width = 4 })
  scene:wait(2)
  scene:play(m.Create(lines[1]), m.Indicate(triplet[2]), m.Indicate(axes.x_axis, { color = m.GREEN }))
  scene:wait(4)
  scene:play(m.Create(lines[2]), m.Indicate(triplet[4]))
  scene:wait(4)
  scene:play(m.Create(lines[3], { run_time = 1.5 }), m.Indicate(triplet[6]))
  local label = m.Tex('(1, 2, 5)', { font_size = 36, color = m.YELLOW })
  label:move_to(axes:c2p(1, 2, 5.9))
  scene:play(m.GrowFromCenter(dot), m.TransformFromCopy(triplet, label))
  scene:wait(1)

  ctx.point = { lines = lines, dot = dot, label = label }
  ctx.eval = m.VGroup(eval, five, triplet)
end
