-- The gradient of x^2 + y^2 as a vector field: every input (x, y) gets the
-- vector (2x, 2y), twice its position vector, so the arrows point away
-- from the origin; drawn shortened, with colour giving length.
--
-- No source class: built from the captions in the manim style of the
-- video's other scenes, with the 2017 VectorField (manim/vector_field.lua).
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The gradient of x^2 + y^2', { source = 96 })
  scene:clear()
  C.flat_camera(scene)

  local lhs = m.Tex('\\nabla f(', 'x', ',', 'y', ')=')
  lhs[2]:set_color(C.X_COLOR)
  lhs[4]:set_color(C.Y_COLOR)
  local vector = m.MobjectMatrix({
    { m.Tex('2', 'x'):set_color_by_tex('x', C.X_COLOR) },
    { m.Tex('2', 'y'):set_color_by_tex('y', C.Y_COLOR) },
  })
  local gradient = m.VGroup(lhs, vector)
  gradient:arrange(m.RIGHT, m.SMALL_BUFF)
  gradient:scale(1.4)
  scene:play(m.FadeIn(gradient, { shift = m.UP * 0.5 }))
  scene:wait(3)

  -- "Take a moment, pause if you need to, and guess."
  scene:section('What will the field look like?', { source = 103 })
  local question = m.TexText('What vector field is this?', { font_size = 40, color = m.YELLOW })
  question:next_to(gradient, m.DOWN, m.LARGE_BUFF)
  scene:play(m.Write(question))
  scene:wait(8)
  local pause = m.VGroup(
    m.Rectangle({ width = 0.25, height = 0.9, color = m.WHITE, fill_opacity = 1 }),
    m.Rectangle({ width = 0.25, height = 0.9, color = m.WHITE, fill_opacity = 1 })
  )
  pause:arrange(m.RIGHT, 0.25)
  pause:next_to(gradient, m.UP, m.LARGE_BUFF)
  scene:play(m.FadeIn(pause))
  -- 1:55, "I'm going to show you in a moment": a long cue, given a second
  -- more than the video has.
  scene:section('Pause and guess', { source = 115 })
  scene:wait(7)

  -- 2:05, "Here's what we get."
  scene:section("Here's what we get", { source = 121 })
  local plane = m.NumberPlane({ x_range = { -5, 5, 1 }, y_range = { -4, 4, 1 },
    background_line_style = { stroke_color = m.BLUE_E, stroke_width = 1, stroke_opacity = 0.6 } })
  -- Flat parts share one 3D view: keep the grid and arrows just under the
  -- labels and vectors drawn later, so those are never hidden.
  plane:shift(m.vec(0, 0, -0.1))
  local field = m.VectorField(function(p) return m.vec(C.grad_f(p[1], p[2])) end, {
    x_min = -5, x_max = 5, y_min = -4, y_max = 4, max_magnitude = 10, z = -0.05,
    vector_config = { stroke_width = 3, tip_length = 0.12, max_tip_length_to_length_ratio = 0.25 },
  })
  local corner = gradient
  scene:play(
    m.FadeOut(question), m.FadeOut(pause),
    corner:animate():scale(0.55):to_corner(m.UL, 0.25),
    m.FadeIn(plane)
  )
  -- Opaque: translucent arrows (the field dimmed to 0.3) showed through a
  -- 0.85 backing.
  corner:add_background_rectangle({ fill_opacity = 1, buff = 0.12 })
  corner:fix_in_frame()
  scene:add_foreground_mobjects(corner)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait(2)

  -- 2:10, any input point (x, y).
  scene:section('One input point', { source = 130 })
  local p = m.vec(1.5, 1, 0)
  local dot = m.Dot(p, { color = m.YELLOW, radius = 0.09 })
  local label = m.Tex('(', 'x', ',', 'y', ')', { font_size = 36 })
  label[2]:set_color(C.X_COLOR)
  label[4]:set_color(C.Y_COLOR)
  label:next_to(dot, m.DR, m.SMALL_BUFF)
  label:add_background_rectangle({ fill_opacity = 1 })
  scene:play(field:animate():set_opacity(0.3), m.GrowFromCenter(dot), m.FadeIn(label))
  scene:wait(3)

  -- 2:16, the vector that point represents, from the origin.
  scene:section('Twice the position vector', { source = 136 })
  local position = m.Vector(p, { color = m.WHITE, stroke_width = 5, tip_length = 0.25 })
  scene:play(m.GrowArrow(position))
  scene:wait(4)
  local doubled = m.Vector(p * 2, { color = m.YELLOW, stroke_width = 5, tip_length = 0.25 })
  local two = m.Tex('2', '\\vec{v}', { font_size = 36, color = m.YELLOW })
  -- Above the tip: once moved to the point, right of it is off screen.
  two:next_to(p * 2, m.UL, m.SMALL_BUFF)
  two:add_background_rectangle({ fill_opacity = 0.8 })
  scene:play(m.TransformFromCopy(position, doubled), m.FadeIn(two))
  scene:wait(2)

  -- 2:25, attach the output to the original point.
  scene:section('Attached at the point', { source = 145 })
  scene:play(doubled:animate():shift(p), two:animate():shift(p))
  scene:wait(4)
  local away = m.DashedLine(m.ORIGIN, p * 3.2, { color = m.GREY_B, stroke_width = 2 })
  scene:play(m.Create(away))
  scene:wait(3)

  -- 2:37, fields are not drawn to scale: the arrow there is shrunk.
  scene:section('Not drawn to scale', { source = 157 })
  local here
  for _, arrow in ipairs(field.submobjects) do
    local q = arrow.field_point
    if math.abs(q[1] - p[1]) < 1e-6 and math.abs(q[2] - p[2]) < 1e-6 then here = arrow end
  end
  local shrunk = here:copy():set_opacity(1)
  scene:play(m.FadeOut(two), m.FadeOut(away), m.FadeOut(position), m.ReplacementTransform(doubled, shrunk), { run_time = 1.5 })
  scene:wait(1)
  scene:play(field:animate():set_opacity(1), m.FadeOut(label), m.FadeOut(dot))
  scene:remove(shrunk)
  scene:wait(2)

  -- 2:47, colour indicates length: red long, blue short.
  scene:section('Colour indicates length', { source = 165 })
  local long, short = m.VGroup(), m.VGroup()
  for _, arrow in ipairs(field.submobjects) do
    local q = arrow.field_point
    local r = math.sqrt(q[1] * q[1] + q[2] * q[2])
    if r > 4.4 then long:add(arrow) elseif r < 1.1 then short:add(arrow) end
  end
  local red_word = m.TexText('long', { font_size = 36, color = m.RED })
  local blue_word = m.TexText('short', { font_size = 36, color = m.BLUE })
  red_word:move_to({ 4.2, -3.55, 0 }):add_background_rectangle({ fill_opacity = 0.85 })
  blue_word:move_to({ 0, -0.55, 0 }):add_background_rectangle({ fill_opacity = 0.85 })
  scene:play(m.LaggedStartMap(m.Indicate, long, { lag_ratio = 0.02, run_time = 2 }), m.FadeIn(red_word))
  scene:play(m.LaggedStartMap(m.Indicate, short, { lag_ratio = 0.05, run_time = 1.5 }), m.FadeIn(blue_word))
  scene:wait(1)
  scene:play(m.FadeOut(red_word), m.FadeOut(blue_word))
end
