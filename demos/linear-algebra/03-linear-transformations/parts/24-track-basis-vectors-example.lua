-- TrackBasisVectorsExample: v = -1 i-hat + 2 j-hat, transformed by the map
-- taking i-hat to (1, -2) and j-hat to (3, 0), lands on the same combination
-- of the transformed basis vectors: (5, 2).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'

local TRANSPOSED_MATRIX = { { 1, -2 }, { 3, 0 } }
local V_COORDS = { -1, 2 }
local V_COORD_STRINGS = { '-1', '2' }

local function show_linear_combination(scene, lt, clean_up)
  local i_hat_copy, j_hat_copy = lt.i_hat:copy(), lt.j_hat:copy()
  scene:play(m.ApplyFunction(function(c) return E.scale_from_origin(c, V_COORDS[1]):fade(0.3) end, i_hat_copy))
  scene:play(m.ApplyFunction(function(c) return E.scale_from_origin(c, V_COORDS[2]):fade(0.3) end, j_hat_copy))
  scene:play(j_hat_copy:animate():shift(i_hat_copy:get_end()))
  scene:wait(2)
  if clean_up then scene:play(m.FadeOut(i_hat_copy), m.FadeOut(j_hat_copy)) end
  return i_hat_copy, j_hat_copy
end

local function colored_tex(parts, colors)
  local tex = m.Tex(unpack(parts))
  for k, color in pairs(colors) do tex[k]:set_color(color) end
  return tex
end

return function(scene)
  scene:section('v = -1 i-hat + 2 j-hat', { source = 237 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })

  -- label_bases
  for _, t in ipairs({ { lt.i_hat, '\\hat{\\imath}', m.X_COLOR }, { lt.j_hat, '\\hat{\\jmath}', m.Y_COLOR } }) do
    lt:add_transformable_label(t[1], t[2], { new_label = '\\text{Transformed } ' .. t[2], color = t[3],
      direction = 'right' })
  end

  -- introduce_vector
  local v = lt:add_vector(V_COORDS)
  local coords = m.Matrix(V_COORDS)
  coords:scale(m.VECTOR_LABEL_SCALE_FACTOR)
  coords:next_to(v:get_end(), m.LEFT)
  scene:play(m.Write(coords, { run_time = 1 }))
  local v_def = colored_tex({ '\\vec{\\textbf{v}}', ' = ' .. V_COORD_STRINGS[1], '\\hat{\\imath}',
    '+' .. V_COORD_STRINGS[2], '\\hat{\\jmath}' }, { [1] = m.YELLOW, [3] = m.X_COLOR, [5] = m.Y_COLOR })
  v_def:add_background_rectangle()
  v_def:to_corner(m.UL)
  local entries = coords:get_mob_matrix()
  local pre_def = m.VGroup(m.VectorizedPoint(coords:get_center()), m.VGroup(entries[1][1]:copy(), entries[2][1]:copy()))
  scene:play(m.Transform(pre_def, v_def, { run_time = 2 }))
  scene:remove(pre_def)
  lt:add_foreground_mobject(v_def)
  scene:wait()
  -- The video keeps the scaled copies and the coordinates up into the
  -- next section and clears them just before the transformation, about
  -- five seconds in.
  local i_copy, j_copy = show_linear_combination(scene, lt, false)
  scene:wait()

  scene:section('Play a transformation', { source = 245 })
  scene:wait(4)
  scene:play(m.FadeOut(i_copy), m.FadeOut(j_copy), m.FadeOut(coords))
  lt:apply_transposed_matrix(TRANSPOSED_MATRIX)
  scene:section('The same combination', { source = 259 })
  show_linear_combination(scene, lt, false)

  -- write_linear_map_rule
  local rule = colored_tex({ '\\text{Transformed } \\vec{\\textbf{v}}', ' = ' .. V_COORD_STRINGS[1],
    '(\\text{Transformed }\\hat{\\imath})', '+' .. V_COORD_STRINGS[2], '(\\text{Transformed } \\hat{\\jmath})' },
    { [1] = m.YELLOW, [3] = m.X_COLOR, [5] = m.Y_COLOR })
  rule:scale(0.85)
  if rule:get_width() > m.FRAME_WIDTH - 1 then rule:set_width(m.FRAME_WIDTH - 1) end
  rule:next_to(v_def, m.DOWN, 0.2)
  rule:to_edge(m.LEFT)
  rule:add_background_rectangle()
  scene:play(m.Write(rule, { run_time = 2 }))
  scene:wait()

  -- show_basis_vector_coords
  scene:section('Read off where i-hat and j-hat land', { source = 281 })
  local i_coords = m.Matrix({ TRANSPOSED_MATRIX[1][1], TRANSPOSED_MATRIX[1][2] })
  local j_coords = m.Matrix({ TRANSPOSED_MATRIX[2][1], TRANSPOSED_MATRIX[2][2] })
  i_coords:set_color(m.X_COLOR)
  j_coords:set_color(m.Y_COLOR)
  for _, c in ipairs({ i_coords, j_coords }) do
    c:add_background_rectangle()
    c:scale(0.7)
  end
  i_coords:next_to(lt.i_hat:get_end(), m.RIGHT)
  j_coords:next_to(lt.j_hat:get_end(), m.RIGHT)

  -- The column vectors as Matrix mobjects: a TeX bmatrix inside a Tex part
  -- does not typeset.
  local i_column = m.Matrix(TRANSPOSED_MATRIX[1]):set_color(m.X_COLOR)
  local j_column = m.Matrix(TRANSPOSED_MATRIX[2]):set_color(m.Y_COLOR)
  local calculation = m.VGroup(m.Tex(' = ' .. V_COORD_STRINGS[1]), i_column, m.Tex('+' .. V_COORD_STRINGS[2]), j_column)
  calculation:arrange(m.RIGHT, 0.1)
  calculation:scale(0.8)
  calculation:next_to(rule, m.DOWN)
  calculation:to_edge(m.LEFT)
  calculation:add_background_rectangle()

  local result = m.VGroup(m.Tex('='),
    m.MobjectMatrix({ { m.Tex('-1(1) + 2(3)') }, { m.Tex('-1(-2) + 2(0)') } }),
    m.Tex('='), m.Matrix({ 5, 2 }))
  result:arrange(m.RIGHT, 0.1)
  result:scale(0.8)
  result:add_background_rectangle()
  result:next_to(calculation, m.DOWN)
  result:to_edge(m.LEFT)

  scene:play(m.Write(i_coords, { run_time = 1 }))
  scene:wait()
  scene:play(m.Write(j_coords, { run_time = 1 }))
  scene:wait()
  scene:section('Deduce where v lands', { source = 295 })
  scene:play(m.Write(calculation))
  scene:wait()
  scene:section('(5, 2)', { source = 307 })
  scene:play(m.Write(result))
  scene:wait()
end
