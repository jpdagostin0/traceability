-- EvaluateAtOnePoint: f(1, 2) = (-10, -8), drawn from the origin (far off
-- the screen) and then moved to start at the input point (1, 2).
--
-- Built from the captions of the Khan Academy video "Vector fields,
-- introduction" (blackboard, no 3b1b/videos scene). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function column(a, b)
  return m.Matrix({ { a }, { b } }, { v_buff = 0.8, h_buff = 2 })
end

return function(scene, ctx)
  scene:section('The input point (1, 2)', { source = 80 })
  local axes = ctx.axes
  local p = axes:c2p(1, 2)
  local dot = m.Dot(p, { color = m.YELLOW })
  local guides = m.VGroup(
    m.DashedLine(axes:c2p(1, 0), p, { color = m.GREY_B }),
    m.DashedLine(axes:c2p(0, 2), p, { color = m.GREY_B }))
  local point_label = m.Tex('(1, 2)', { font_size = 36 })
  point_label:next_to(dot, m.UR, m.SMALL_BUFF)
  point_label:add_background_rectangle()
  scene:play(m.Create(guides), m.FadeIn(dot))
  scene:play(m.Write(point_label))
  scene:wait(3)

  scene:section('Evaluate f(1, 2)', { source = 88 })
  local lhs = m.Tex('\\vec{\\textbf{f}}(1, 2)', '=')
  lhs[1]:set_color(m.YELLOW)
  local steps = {
    column('2^3 - 9 \\cdot 2', '1^3 - 9 \\cdot 1'),
    column('8 - 18', '1 - 9'),
    column('-10', '-8'),
  }
  lhs:scale(0.8)
  lhs:move_to(m.vec(1.9, 2.9, 0))
  for _, s in ipairs(steps) do
    s:scale(0.8)
    s:next_to(lhs, m.RIGHT, m.MED_SMALL_BUFF)
  end
  local backing = m.BackgroundRectangle(m.VGroup(lhs, steps[1]), { opacity = 0.9, buff = 0.2 })
  scene:play(m.FadeIn(backing), m.Write(lhs))
  scene:wait(4)
  scene:play(m.Write(steps[1]), { run_time = 3 })
  scene:wait(8)

  scene:section('Simplify', { source = 120 })
  local current = steps[1]
  for k = 2, 3 do
    scene:play(m.ReplacementTransform(current, steps[k]), { run_time = 1.5 })
    current = steps[k]
    scene:wait(5)
  end

  scene:section('Drawn from the origin', { source = 137 })
  local from_origin = m.Arrow(axes:c2p(0, 0), axes:c2p(-10, -8), { buff = 0, color = m.YELLOW, stroke_width = 5 })
  local ticks = m.VGroup()
  for k = 1, 7 do
    ticks:add(m.Dot(axes:c2p(-k, 0), { radius = 0.06, color = m.RED }))
  end
  for k = 1, 4 do
    ticks:add(m.Dot(axes:c2p(0, -k), { radius = 0.06, color = m.GREEN }))
  end
  scene:play(m.LaggedStartMap(m.FadeIn, ticks, { run_time = 4, lag_ratio = 0.5 }))
  scene:play(m.GrowArrow(from_origin), { run_time = 2 })
  scene:wait(6)

  scene:section('Start it at the point', { source = 162 })
  scene:play(m.FadeOut(ticks))
  local attached = m.Arrow(p, axes:c2p(1 - 10, 2 - 8), { buff = 0, color = m.YELLOW, stroke_width = 5 })
  scene:play(m.Transform(from_origin, attached), { run_time = 3 })
  scene:wait(10)
  ctx.dot, ctx.guides, ctx.point_label = dot, guides, point_label
  ctx.big_vector, ctx.evaluation = from_origin, m.VGroup(backing, lhs, current)
end
