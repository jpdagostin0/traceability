-- DescribeTransformation: "linear transformation" parsed, transformation
-- meaning function, from numbers to numbers and then vectors to vectors.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
--- A copy of `mob` shrunk to a point at `point` (manim's VectorizedPoint
--- target, keeping the family so the transform can come back out of it).
local function point_copy(mob, point)
  return mob:copy():scale(0.01):move_to(point)
end

return function(scene)
  scene:section('Linear transformation', { source = 43 })
  scene:clear()

  -- add_title
  local linear = m.TexText('Linear')
  local transformation = m.TexText('transformation')
  local title = m.VGroup(linear, transformation):arrange(m.RIGHT, 0.2)
  title:to_edge(m.UP)
  local brace = m.Brace(transformation, m.DOWN)
  local func = m.TexText('function', { color = m.YELLOW })
  func:next_to(brace, m.DOWN)
  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(func), linear:animate():fade())

  -- show_function
  local f_of_x = m.Tex('f(x)')
  local L_of_v = m.Tex('L(\\vec{\\textbf{v}})')
  local nums = { 5, 2, -3 }
  local inputs, outputs = {}, {}
  for i, n in ipairs(nums) do
    inputs[i] = m.Tex(tostring(n))
    outputs[i] = m.Tex(tostring(n * n))
  end
  local num_inputs, num_outputs = m.VGroup(unpack(inputs)), m.VGroup(unpack(outputs))
  for _, mob in ipairs({ num_inputs, num_outputs }) do mob:arrange(m.DOWN, 1) end
  num_inputs:next_to(f_of_x, m.LEFT, 1)
  num_outputs:next_to(f_of_x, m.RIGHT, 1)
  local f_point = f_of_x:get_center()

  local input_vect = m.Matrix({ 5, 7 })
  input_vect:next_to(L_of_v, m.LEFT, 1)
  local output_vect = m.Matrix({ 2, -3 })
  output_vect:next_to(L_of_v, m.RIGHT, 1)
  local vector_input_words = m.TexText('Vector input', { color = m.MAROON_C })
  vector_input_words:next_to(input_vect, m.DOWN)
  local vector_output_words = m.TexText('Vector output', { color = m.BLUE })
  vector_output_words:next_to(output_vect, m.DOWN)

  scene:section('A function of numbers', { source = 47 })
  scene:play(m.Write(f_of_x, { run_time = 1 }))
  scene:play(m.Write(num_inputs, { run_time = 2 }))
  scene:wait()
  scene:play(m.Transform(num_inputs, point_copy(num_inputs, f_point), { lag_ratio = 0.5 }))
  scene:play(m.Transform(num_inputs, num_outputs, { lag_ratio = 0.5 }))
  scene:wait()

  scene:section('Vectors in, vectors out', { source = 53 })
  scene:play(m.FadeOut(num_inputs), m.Transform(f_of_x, L_of_v))
  scene:play(m.Write(input_vect), m.Write(vector_input_words))
  scene:wait()
  scene:play(m.Transform(input_vect, point_copy(input_vect, f_point), { lag_ratio = 0.5 }))
  scene:play(m.Transform(input_vect, output_vect, { lag_ratio = 0.5 }))
  scene:play(m.Write(vector_output_words))
  scene:wait()
end
