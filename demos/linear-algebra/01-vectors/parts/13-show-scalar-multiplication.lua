-- ShowScalarMultiplication: scaling v by 2, by one third and by -1.8 on the
-- plane; stretching, squishing and flipping are "scaling", and the numbers
-- doing it are "scalars".
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function scale_vector(scene, v, factor, v_label, factor_tex)
  local starting = { unpack(scene.mobjects) }
  factor_tex = factor_tex or tostring(factor)
  local scaled_vector = scene:add_vector(v:get_end() * factor, { animate = false })
  scene:remove(scaled_vector)
  local label = m.Tex(factor_tex, C.VEC('v'), { color = m.YELLOW })
  local factor_in_label, label_remainder = label[1], label[2]
  scene:get_vector_label(scaled_vector, label)

  local factor_mob = m.Tex(factor_tex)
  if factor_mob:get_height() > 1 then factor_mob:set_height(0.9) end
  if factor_mob:get_width() > 1 then factor_mob:set_width(0.9) end
  factor_mob:shift(m.RIGHT * 1.5 + m.UP * 2.5)

  scene:play(m.Write(factor_mob, { run_time = 1 }))
  scene:wait()
  scene:play(v:copy():animate():set_color(m.GREY_D), v_label:copy():animate():set_color(m.GREY_D),
    m.Transform(factor_mob, factor_in_label), m.Transform(v:copy(), scaled_vector),
    m.Transform(v_label:copy(), label_remainder))
  scene:wait(2)
  scene:clear()
  scene:add(unpack(starting))
end

local function describe_scalars(scene, v, plane)
  local axes = m.VGroup(plane.x_axis, plane.y_axis)
  local long_v = m.Vector(v:get_end() * 2, { color = m.YELLOW })
  local long_minus_v = m.Vector(v:get_end() * -2, { color = m.YELLOW })
  local original_v = v:copy()
  local scaling_word = m.TexText('“Scaling”'):to_corner(m.UL)
  scaling_word:shift(m.RIGHT * 2)
  local scalars = m.VGroup(m.Tex('2,'), m.Tex('\\dfrac{1}{3},'), m.Tex('-1.8,'), m.Tex('\\dots'))
  scalars:arrange(m.RIGHT, 0.4)
  scalars:next_to(scaling_word, m.DOWN, nil, m.LEFT)
  local scalars_word = m.TexText('“Scalars”')
  scalars_word:next_to(scalars, m.DOWN, nil, m.LEFT)

  scene:remove(plane)
  scene:add(axes, v)
  scene:play(m.Write(scaling_word), m.Transform(v, long_v), { run_time = 1.5 })
  scene:play(m.Transform(v, long_minus_v, { run_time = 3 }))
  scene:play(m.Write(scalars))
  scene:wait()
  scene:play(m.Write(scalars_word))
  scene:play(m.Transform(v, original_v), { run_time = 3 })
  scene:wait(2)
end

return function(scene)
  scene:section('Scaling by 2', { source = 421 })
  scene:clear()
  local plane = scene:add_plane()
  local v = scene:add_vector({ 3, 1 })
  local label = scene:label_vector(v, 'v')

  scale_vector(scene, v, 2, label)
  scene:section('Scaling by one third', { source = 430 })
  scale_vector(scene, v, 1 / 3, label, '\\dfrac{1}{3}')
  scene:section('Scaling by -1.8', { source = 437 })
  scale_vector(scene, v, -1.8, label)
  scene:remove(label)
  scene:section('Scaling and scalars', { source = 447 })
  describe_scalars(scene, v, plane)
end
