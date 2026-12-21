-- EvaluateAtOnePoint: the input point (1, 2) in red, f(1, 2) = (-10, -8)
-- worked out in red in the lower right of the board, the vector drawn from
-- the origin, then erased and drawn again starting at (1, 2).
--
-- Built from the Khan Academy video "Vector fields, introduction" (Grant
-- Sanderson; blackboard, no 3b1b/videos scene). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, ctx)
  scene:section('The input point (1, 2)', { source = 80 })
  local p = B.c2p(1, 2)
  local dot = m.Dot(p, { color = B.RED, radius = 0.05 })
  local point_label = m.Tex('(1, 2)', { color = B.RED, font_size = 40 })
  point_label:next_to(dot, m.RIGHT, 0.12)
  point_label:shift(m.UP * 0.1)
  B.at(scene, 81)
  scene:play(m.FadeIn(dot), { run_time = 0.5 })
  B.write(scene, 3, point_label)

  scene:section('Evaluate f(1, 2)', { source = 88 })
  local lhs = m.Tex('f(1, 2) =', { color = B.RED })
  lhs:set_width(1.74)
  lhs:move_to({ 3.86, -1.18, 0 })
  local column = B.column({ '2^3 - 9 \\cdot 2', '1^3 - 9 \\cdot 1' }, B.RED, 0.75)
  column:set_height(1.62)
  column:move_to({ 4.9, -1.46, 0 }, m.LEFT)
  local result = m.VGroup(m.Tex('=', { color = B.RED }), B.column({ '-10', '-8' }, B.RED, 0.75))
  result:arrange(m.RIGHT, 0.15)
  result:set_height(1.18)
  result:move_to({ 5.1, -2.98, 0 })
  local brackets, entries = column:get_brackets(), column:get_entries()
  B.at(scene, 94)
  B.write(scene, 3, lhs)
  B.at(scene, 98)
  B.write(scene, 1, brackets[1])
  B.at(scene, 100)
  B.write(scene, 7, entries[1])
  B.at(scene, 110)
  B.write(scene, 7, entries[2])

  scene:section('Simplify', { source = 120 })
  B.at(scene, 122)
  B.write(scene, 1, brackets[2])
  B.at(scene, 127)
  B.write(scene, 1, result[1])
  B.at(scene, 130)
  B.write(scene, 6, result[2])

  scene:section('Drawn from the origin', { source = 137 })
  local marks = m.VGroup()
  for _, xy in ipairs({ { -10, 0 }, { 0, -8 } }) do
    local q = B.c2p(xy[1], xy[2])
    local d = xy[1] ~= 0 and m.UP or m.RIGHT
    marks:add(m.Line(q - d * 0.12, q + d * 0.12, { color = B.YELLOW, stroke_width = 4 }))
  end
  local from_origin = m.Arrow(B.c2p(0, 0), B.c2p(-10, -8), { buff = 0, color = B.YELLOW, stroke_width = 4 })
  B.at(scene, 145)
  scene:play(m.ShowCreation(marks[1]), { run_time = 0.5 })
  B.at(scene, 150)
  scene:play(m.ShowCreation(marks[2]), { run_time = 0.5 })
  B.at(scene, 155)
  scene:play(m.GrowArrow(from_origin), { run_time = 3.5 })

  scene:section('Start it at the point', { source = 162 })
  local attached = m.Arrow(p, B.c2p(1 - 10, 2 - 8), { buff = 0, color = B.YELLOW, stroke_width = 4 })
  B.at(scene, 166)
  scene:play(m.FadeOut(from_origin), m.FadeOut(marks), { run_time = 0.5 })
  B.at(scene, 167)
  scene:play(m.GrowArrow(attached), { run_time = 6 })
  ctx.dot, ctx.point_label = dot, point_label
  ctx.big_vector, ctx.evaluation = attached, m.VGroup(lhs, column, result)
end
