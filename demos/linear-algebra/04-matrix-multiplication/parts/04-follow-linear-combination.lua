-- FollowLinearCombination: v = x i-hat + y j-hat before and after the
-- transformation, and the coordinates where i-hat and j-hat land.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local vect_coords = { -1, 2 }

local function show_scaled_vectors(lt, vect_array, i_label, j_label)
  local entries = vect_array:get_mob_matrix()
  local x, y = entries[1][1], entries[2][1]
  local scaled_i_label = m.VGroup(x:copy(), i_label:copy())
  local scaled_j_label = m.VGroup(y:copy(), j_label:copy())
  local scaled_i = lt.i_hat:copy():scale(vect_coords[1], { about_point = m.ORIGIN })
  local scaled_j = lt.j_hat:copy():scale(vect_coords[2], { about_point = m.ORIGIN })
  for _, mob in ipairs({ scaled_i, scaled_j }) do mob:fade(0.3) end
  local i_target = scaled_i_label:copy():arrange(m.RIGHT, 0.1)
  i_target:next_to(scaled_i:get_center(), m.DOWN)
  local j_target = scaled_j_label:copy():arrange(m.RIGHT, 0.1)
  j_target:next_to(scaled_j:get_center(), m.LEFT)

  local moving_i = lt.i_hat:copy()
  lt:play(m.Transform(moving_i, scaled_i), m.Transform(scaled_i_label, i_target))
  local moving_j = lt.j_hat:copy()
  lt:play(m.Transform(moving_j, scaled_j), m.Transform(scaled_j_label, j_target))
  local shift = scaled_i:get_end()
  lt:play(moving_j:animate():shift(shift), scaled_j_label:animate():shift(shift))
  lt:wait()
  lt:play(m.FadeOut(moving_i), m.FadeOut(moving_j), m.FadeOut(scaled_i_label), m.FadeOut(scaled_j_label))
end

local function record_basis_coordinates(lt, vect_array, vect)
  local scene = lt.scene
  local i_label = m.vector_coordinate_label(lt.i_hat, { color = m.X_COLOR })
  local j_label = m.vector_coordinate_label(lt.j_hat, { color = m.Y_COLOR })
  for _, mob in ipairs({ i_label, j_label }) do
    mob:scale(0.8)
    lt:play(m.Write(mob))
  end
  lt:wait()
  local entries = vect_array:get_mob_matrix()
  local x, y = entries[1][1], entries[2][1]
  local plus = m.Tex('+')
  local pre_formula = m.VGroup(x:copy(), i_label:copy(), plus, y:copy(), j_label:copy())
  local post_formula = pre_formula:copy()
  plus:fade(1)
  post_formula:arrange(m.RIGHT, 0.1)
  post_formula:next_to(vect, m.DOWN)
  local background = m.BackgroundRectangle(post_formula)
  local anims = {}
  for _, mob in ipairs(C.others(scene, { vect })) do
    anims[#anims + 1] = m.ApplyMethod(mob, function(c) c:fade() end)
  end
  anims[#anims + 1] = m.Create(background, { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) })
  anims[#anims + 1] = m.Transform(pre_formula, post_formula, { run_time = 2 })
  anims[#anims + 1] = m.ApplyMethod(vect, function(c) c:set_stroke(nil, 7) end)
  scene:play(unpack(anims))
  scene:add(vect)
  scene:wait()
end

return function(scene)
  scene:section('A linear combination', { source = 51 })
  local lt = C.lt(scene)
  local i_label = lt:add_transformable_label(lt.i_hat, '\\hat{\\imath}',
    { new_label = '\\hat{\\imath}', animate = false, direction = 'right', color = m.X_COLOR })
  local j_label = lt:add_transformable_label(lt.j_hat, '\\hat{\\jmath}',
    { new_label = '\\hat{\\jmath}', animate = false, direction = 'right', color = m.Y_COLOR })
  local vect = lt:add_vector(vect_coords)
  local vect_array = m.Matrix({ 'x', 'y' }, { add_background_rectangles_to_entries = true })
  local v_equals = m.Tex('\\vec{\\textbf{v}}', '=')
  v_equals[1]:set_color(m.YELLOW)
  v_equals:next_to(vect_array, m.LEFT)
  vect_array:add(v_equals)
  vect_array:to_edge(m.UP, 0.2)
  local background_rect = m.BackgroundRectangle(vect_array)
  vect_array:get_entries():set_color(m.YELLOW)
  scene:play(m.Create(background_rect), m.Write(vect_array))
  lt:add_foreground_mobject(background_rect, vect_array)

  show_scaled_vectors(lt, vect_array, i_label, j_label)
  scene:section('After the transformation', { source = 63 })
  lt:apply_transposed_matrix({ { 2, 2 }, { -2, 1 } })
  show_scaled_vectors(lt, vect_array, i_label, j_label)
  scene:section('Record where they land', { source = 78 })
  record_basis_coordinates(lt, vect_array, vect)
end
