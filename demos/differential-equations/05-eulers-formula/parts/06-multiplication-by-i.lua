-- MultiplicationByI: multiplying a + bi by i turns each
-- component a quarter turn (b i times i is -b), so the whole vector turns 90
-- degrees.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Multiplying by i', { source = 259 })
  C.fresh(scene)
  local plane = m.ComplexPlane({ x_range = { -7, 7 }, y_range = { -4, 4 },
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  plane:add_coordinate_labels(nil, nil, { font_size = 24 })
  scene:add(plane)
  local a, b = C.c(m.YELLOW, 'a'), C.c(m.PINK, 'b')
  local z = plane:n2p(3, 2)
  local vect = m.Arrow(plane:n2p(0, 0), z, { buff = 0, color = m.WHITE, stroke_width = 5 })
  local vect_label = C.backed(m.Tex(a .. ' + ' .. b .. 'i')):next_to(z, m.UR, m.SMALL_BUFF)
  local lines = m.VGroup(m.Line(plane:n2p(0, 0), plane:n2p(3, 0), { color = m.YELLOW }),
    m.Line(plane:n2p(3, 0), z, { color = m.PINK }))
  local line_labels = m.VGroup(
    C.backed(m.Tex(a, { font_size = 36 })):next_to(lines[1], m.UP, m.SMALL_BUFF),
    C.backed(m.Tex(b .. 'i', { font_size = 36 })):next_to(lines[2], m.RIGHT, m.SMALL_BUFF))
  scene:add(vect, vect_label)
  scene:wait(2)
  for i = 1, 2 do
    scene:play(m.Create(lines[i]), m.FadeIn(line_labels[i], { shift = (lines[i]:get_end() - lines[i]:get_start()) * 0.25 }))
  end
  scene:wait()

  -- Multiply components by i
  local new_lines = lines:copy()
  new_lines:rotate(C.PI / 2, { about_point = plane:n2p(0, 0) })
  new_lines[2]:move_to(plane:n2p(0, 0), m.RIGHT)
  local new_a = C.backed(m.Tex(a .. 'i', { font_size = 36 })):next_to(new_lines[1], m.RIGHT, m.SMALL_BUFF)
  local new_b = C.backed(m.Tex(b .. 'i \\cdot i', { font_size = 36 })):next_to(new_lines[2], m.UP, m.SMALL_BUFF)
  local neg_b = C.backed(m.Tex('= -' .. b, { font_size = 36 }))
  local mult_i = C.backed(m.Tex('\\times i', { font_size = 90 })):to_corner(m.UR, m.MED_LARGE_BUFF):shift(m.UP * 0.2)
  scene:play(m.Write(mult_i))
  scene:wait()
  scene:play(m.TransformFromCopy(lines[1], new_lines[1], { path_arc = C.PI / 2 }),
    m.TransformFromCopy(line_labels[1], new_a, { path_arc = C.PI / 2 }))
  scene:wait()
  scene:play(m.TransformFromCopy(lines[2], new_lines[2], { path_arc = C.PI / 2 }),
    m.TransformFromCopy(line_labels[2], new_b, { path_arc = C.PI / 2 }))
  scene:wait()
  neg_b:next_to(new_b, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(m.VGroup(new_b, new_lines[2]), { color = m.PINK }), { run_time = 2 }),
    m.FadeIn(neg_b, { shift = m.RIGHT * m.SMALL_BUFF }))
  scene:wait()
  local up = new_lines[1]:get_end() - new_lines[1]:get_start()
  scene:play(m.VGroup(new_lines[2], new_b, neg_b):animate():shift(up))

  -- New vector
  local vect_copy = vect:copy()
  scene:play(m.Rotate(vect_copy, C.PI / 2, { about_point = plane:n2p(0, 0), run_time = 2 }))
  local angle = math.atan2(2, 3)
  local o = plane:n2p(0, 0)
  local elbow = m.VMobject({ o + m.vec(C.polar(0.25, angle)), o + m.vec(C.polar(0.25, angle)) + m.vec(C.polar(0.25, angle + C.PI / 2)),
    o + m.vec(C.polar(0.25, angle + C.PI / 2)) }, { color = m.WHITE, stroke_width = 2 })
  scene:play(m.Create(elbow))
  scene:wait(14)
end
