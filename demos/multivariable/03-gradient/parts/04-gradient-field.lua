-- The gradient of x^2 + y^2 as a vector field: every input (x, y) gets the
-- vector (2x, 2y), twice its position vector, so the arrows point away
-- from the origin; drawn shortened, with colour giving length.
--
-- No source class: the video draws the field on the grey input plane
-- under the bowl, with the board on the left; built from it and its
-- captions with the 2017 VectorField (manim/vector_field.lua).
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  local B = C.B
  scene:section('The gradient of x^2 + y^2', { source = 96 })
  scene:play(m.Indicate(m.VGroup(B.eq, B.result), { run_time = 1.5 }))
  scene:wait(3)

  -- "Take a moment, pause if you need to, and guess."
  scene:section('What will the field look like?', { source = 103 })
  scene:wait(4)
  scene:play(m.Indicate(B.result, { run_time = 1.5 }))
  -- 1:55, "I'm going to show you in a moment": a long cue, given a second
  -- more than the video has.
  scene:section('Pause and guess', { source = 115 })
  scene:wait(7)

  -- 2:05, "Here's what we get": the field on the input plane.
  scene:section("Here's what we get", { source = 121 })
  C.field = C.plane_field(C.grad_f, 6.5)
  scene:play(m.LaggedStartMap(m.GrowArrow, C.field, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait(2)

  -- 2:10, any input point (x, y).
  scene:section('One input point', { source = 130 })
  local p = m.vec(1.5, -1, 0.05)
  local dot = m.Dot(p, { color = m.YELLOW, radius = 0.08 })
  scene:play(C.field:animate():set_opacity(0.3), m.GrowFromCenter(dot))
  scene:wait(3)

  -- 2:16, the vector that point represents, from the origin.
  scene:section('Twice the position vector', { source = 136 })
  local o = m.vec(0, 0, 0.05)
  local position = m.Arrow(o, p, { buff = 0, color = m.WHITE, stroke_width = 5, tip_length = 0.2 })
  scene:play(m.GrowArrow(position))
  scene:wait(4)
  local doubled = m.Arrow(o, o + (p - o) * 2, { buff = 0, color = m.BLUE, stroke_width = 5, tip_length = 0.2 })
  scene:play(m.TransformFromCopy(position, doubled))
  scene:wait(2)

  -- 2:25, attach the output to the original point.
  scene:section('Attached at the point', { source = 145 })
  scene:play(doubled:animate():shift(p - o))
  scene:wait(4)
  scene:play(m.Indicate(doubled, { color = m.WHITE }))
  scene:wait(3)

  -- 2:37, fields are not drawn to scale: the arrow there is shrunk.
  scene:section('Not drawn to scale', { source = 157 })
  local here
  for _, arrow in ipairs(C.field.submobjects) do
    local q = arrow.field_point
    if math.abs(q[1] - p[1]) < 1e-6 and math.abs(q[2] - p[2]) < 1e-6 then here = arrow end
  end
  local shrunk = here:copy():set_opacity(1)
  scene:play(m.FadeOut(position), m.ReplacementTransform(doubled, shrunk), { run_time = 1.5 })
  scene:wait(1)
  scene:play(C.field:animate():set_opacity(1), m.FadeOut(dot))
  scene:remove(shrunk)
  scene:wait(2)

  -- 2:47, colour indicates length: red long, blue short.
  scene:section('Colour indicates length', { source = 165 })
  local long, short = m.VGroup(), m.VGroup()
  for _, arrow in ipairs(C.field.submobjects) do
    local q = arrow.field_point
    local r = math.sqrt(q[1] * q[1] + q[2] * q[2])
    if r > 2.2 then long:add(arrow) elseif r < 0.8 then short:add(arrow) end
  end
  scene:play(m.LaggedStartMap(m.Indicate, long, { lag_ratio = 0.02, run_time = 2 }))
  scene:play(m.LaggedStartMap(m.Indicate, short, { lag_ratio = 0.05, run_time = 1.5 }))
  scene:wait(2)
end
