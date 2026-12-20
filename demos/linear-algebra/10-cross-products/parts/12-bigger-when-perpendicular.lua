-- BiggerWhenPerpendicular: the more perpendicular v and w, the bigger v
-- cross w; in similar directions it is smaller.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local V_TEX, W_TEX = C.vect_tex('v', 'w')

return function(scene)
  scene:section('Bigger when perpendicular', { source = 259 })
  scene:clear()
  C.flat(scene)
  scene:setup_linear_transformation({ show_basis_vectors = false, include_foreground_plane = false })
  scene:lock_in_faded_grid()
  local square = scene:get_unit_square()

  local start_words = m.TexText('More perpendicular')
  local end_words = m.TexText('Similar direction')
  local arrow = m.TexText('$\\Rightarrow$')
  local cross_is = m.Tex(V_TEX, '\\times', W_TEX, '\\text{ is }')
  cross_is:set_color_by_tex(V_TEX, C.V_COLOR)
  cross_is:set_color_by_tex(W_TEX, C.W_COLOR)
  local bigger = m.TexText('bigger')
  local smaller = m.TexText('smaller')
  bigger:scale(1.5)
  smaller:scale(0.75)
  bigger:set_color(m.PINK)
  smaller:set_color(m.TEAL)
  local group = m.VGroup(start_words, arrow, cross_is, bigger)
  group:arrange(m.RIGHT)
  group:to_edge(m.UP)
  end_words:move_to(start_words, m.RIGHT)
  smaller:next_to(cross_is, m.RIGHT, m.MED_SMALL_BUFF / 2, m.DOWN)
  for _, mob in ipairs({ start_words, arrow, cross_is, bigger, end_words, smaller }) do
    mob:add_background_rectangle()
  end

  local v = m.Vector({ 2, 2 }, { color = C.V_COLOR })
  local w = m.Vector({ 2, -2 }, { color = C.W_COLOR })
  local v_target = v:copy():rotate(-math.pi / 5, { about_point = m.ORIGIN })
  local w_target = w:copy():rotate(math.pi / 5, { about_point = m.ORIGIN })
  local squares = {}
  for k, pair in ipairs({ { v, w }, { v_target, w_target } }) do
    local a, b = pair[1]:get_end(), pair[2]:get_end()
    squares[k] = square:copy():apply_function(
      scene:get_transposed_matrix_transformation({ { a[1], a[2] }, { b[1], b[2] } }))
  end
  local start_square, end_square = squares[1], squares[2]

  for _, vect in ipairs({ v, w }) do scene:play(m.Create(vect)) end
  scene:play(m.FadeIn(m.VGroup(start_words, arrow, cross_is)), m.Create(start_square))
  scene:add(v, w)
  scene:play(m.GrowFromCenter(bigger))
  scene:wait()
  scene:play(m.Transform(start_square, end_square), m.Transform(v, v_target), m.Transform(w, w_target))
  scene:play(m.Transform(start_words, end_words), m.Transform(bigger, smaller))
  scene:wait()
end
