-- TowDColumnsDontSpan: the span of the columns is the column space.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- A fixed pseudo-random sequence, so every load moves the same way.
local seed = 11
local function random()
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
end

return function(scene)
  scene:section('Span of the columns', { source = 550 })
  scene:setup_linear_transformation()
  local t_matrix = { { 2, 1 }, { -2, -1 } }
  local matrix = m.Matrix({ { 2, -2 }, { 1, -1 } })
  matrix:set_column_colors(C.X, C.Y)
  matrix:add_background_rectangle()
  local brace = m.Brace(matrix)
  local words = m.VGroup(m.TexText('Span', 'of columns', { arg_separator = ' ' }), m.Tex('\\Updownarrow'), m.TexText('“Column space”'))
  words:arrange(m.DOWN, 0.1)
  words:next_to(brace, m.DOWN)
  words[1][1]:set_color(m.PINK)
  words[3]:set_color(m.TEAL)
  words[1]:add_background_rectangle()
  words[3]:add_background_rectangle()
  m.VGroup(matrix, brace, words):to_corner(m.UL)
  scene:add_foreground_mobject(matrix)

  scene:apply_transposed_matrix(t_matrix, { path_arc = 0 })
  scene:play(m.GrowFromCenter(brace), m.Write(words, { run_time = 2 }))
  scene:add_foreground_mobject(brace, words)
  scene:wait()
  local i_hat, j_hat = scene.i_hat, scene.j_hat
  local i_end = i_hat:get_end()
  scene:play(m.ApplyMethod(j_hat, function(j) j:scale(-1):shift(i_end - j:get_start()) end))
  local i0, j0 = i_hat:copy(), j_hat:copy()
  for _ = 1, 4 do
    local it, jt = i0:copy(), j0:copy()
    local a = (0.5 + random()) * (random() < 0.5 and -1 or 1)
    local b = (0.5 + random()) * (random() < 0.5 and -1 or 1)
    it:scale(a, { about_point = m.ORIGIN })
    local d = jt:get_vector() * b
    jt:put_start_and_end_on(it:get_end(), it:get_end() + d)
    scene:play(m.Transform(i_hat, it), m.Transform(j_hat, jt), { run_time = 2 })
  end
end
