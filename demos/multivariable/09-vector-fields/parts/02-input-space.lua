-- InputSpace: a graph would need four dimensions, so the picture lives in
-- the input plane only; the x and y axes.
--
-- Built from the captions of the Khan Academy video "Vector fields,
-- introduction" (blackboard, no 3b1b/videos scene); the axes are
-- FluidFlow.add_axes from _2015/ka_playgrounds/fluid_flow.py.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local F = require 'parts.fluid_flow'

return function(scene, ctx)
  scene:section('Four dimensions', { source = 52 })
  local formula = ctx.formula
  scene:play(m.FadeOut(ctx.words), formula:animate():scale(0.7):to_corner(m.UL, 0.3))
  local count = m.Tex('\\underbrace{(x, y)}_{2}', '\\rightarrow', '\\underbrace{(\\cdot, \\cdot)}_{2}')
  count:shift(m.UP * 0.5)
  local four = m.TexText('Graph: 2 + 2 = 4 dimensions')
  four:next_to(count, m.DOWN, m.LARGE_BUFF)
  scene:play(m.Write(count), { run_time = 2 })
  scene:wait(3)
  scene:play(m.FadeIn(four))
  local cross = m.VGroup(m.Line(four:get_corner(m.UL), four:get_corner(m.DR), { color = m.RED, stroke_width = 6 }),
    m.Line(four:get_corner(m.DL), four:get_corner(m.UR), { color = m.RED, stroke_width = 6 }))
  scene:wait(2)
  scene:play(m.Create(cross))
  scene:wait(2)

  scene:section('Only the input space', { source = 65 })
  scene:play(m.FadeOut(count), m.FadeOut(four), m.FadeOut(cross))
  formula:add_background_rectangle({ opacity = 0.9 })
  scene:add_foreground_mobjects(formula)
  local flow = F.new(scene)
  F.add_axes(flow, true)
  local labels = flow.axes:get_axis_labels('x', 'y')
  scene:wait(3)
  scene:play(m.Write(labels[1]))
  scene:wait(2)
  scene:play(m.Write(labels[2]))
  ctx.axes, ctx.labels = flow.axes, labels
end
