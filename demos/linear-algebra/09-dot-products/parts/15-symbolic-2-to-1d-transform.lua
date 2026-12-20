-- Symbolic2To1DTransform: a function with a 2D input and a 1D output.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('2D input, 1D output', { source = 272 })
  scene:clear()
  local func = C.row({ 'L(', C.vec('v'), ')' })
  local input_array = m.Matrix({ 2, 7 })
  input_array:set_color(m.YELLOW)
  local in_arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.YELLOW })
  func[2]:set_color(m.YELLOW)
  local output_array = m.Matrix({ '1.8' })
  output_array:set_color(m.PINK)
  local out_arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.PINK })
  m.VGroup(input_array, in_arrow, func, out_arrow, output_array):arrange(m.RIGHT, m.SMALL_BUFF)

  local input_brace = m.Brace(input_array, m.DOWN)
  local input_words = m.TexText('2d input'):next_to(input_brace, m.DOWN, m.SMALL_BUFF)
  local output_brace = m.Brace(output_array, m.UP)
  local output_words = m.TexText('1d output'):next_to(output_brace, m.UP, m.SMALL_BUFF)
  input_words:set_color(m.YELLOW)
  output_words:set_color(m.PINK)

  local special_words = m.TexText('Linear', 'functions are quite special', { arg_separator = ' ' })
  special_words:set_color_by_tex('Linear', m.BLUE)
  special_words:to_edge(m.UP)

  scene:add(func, input_array)
  scene:play(m.GrowFromCenter(input_brace), m.Write(input_words))
  local mover = input_array:copy()
  scene:play(m.Transform(mover, m.Dot():move_to(func)), m.ShowCreation(in_arrow),
    { rate_func = m.rush_into, run_time = 0.5 })
  scene:play(m.Transform(mover, output_array), m.ShowCreation(out_arrow),
    { rate_func = m.rush_from, run_time = 0.5 })
  scene:play(m.GrowFromCenter(output_brace), m.Write(output_words))
  scene:wait()
  scene:play(m.Write(special_words))
  scene:wait()
end
