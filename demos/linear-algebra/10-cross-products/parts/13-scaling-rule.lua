-- ScalingRule: scaling v by 3 scales the parallelogram's area by 3, so
-- (3v) cross w = 3 (v cross w).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local V_TEX, W_TEX = C.vect_tex('v', 'w')

local function colored(tex_mob)
  tex_mob:set_color_by_tex(V_TEX, C.V_COLOR)
  tex_mob:set_color_by_tex(W_TEX, C.W_COLOR)
  return tex_mob
end

return function(scene)
  scene:section('Scaling v scales the area', { source = 277 })
  scene:clear()
  C.flat(scene)
  scene:setup_linear_transformation({ show_basis_vectors = false, include_foreground_plane = false })
  scene:lock_in_faded_grid()
  local square = scene:get_unit_square()
  local v_coords, w_coords = { 2, -1 }, { 1, 1 }

  local v = m.Vector(v_coords, { color = C.V_COLOR })
  local w = m.Vector(w_coords, { color = C.W_COLOR })
  local v_label = scene:get_vector_label(v, 'v', { direction = 'right', color = C.V_COLOR })
  local w_label = scene:get_vector_label(w, 'w', { direction = 'left', color = C.W_COLOR })
  local new_v = v:copy():scale(3, { about_point = m.ORIGIN })
  local new_v_label = scene:get_vector_label(new_v, '3\\vec{\\textbf{v}}', { direction = 'right', color = C.V_COLOR })
  local v_group, w_group = m.VGroup(v, v_label), m.VGroup(w, w_label)
  local new_v_group = m.VGroup(new_v, new_v_label)

  square:apply_function(scene:get_transposed_matrix_transformation({ v_coords, w_coords }))
  local new_squares = m.VGroup()
  for k = 0, 2 do new_squares:add(square:copy():shift(v:get_end() * k)) end

  -- Separate terms, so the v can be swapped for (3v) in place.
  local v_tex_mob = m.Tex(V_TEX):set_color(C.V_COLOR)
  local cross_product = m.VGroup(v_tex_mob, m.Tex('\\times'), m.Tex(W_TEX):set_color(C.W_COLOR))
  cross_product:arrange(m.RIGHT, 0.15)
  local rhs = colored(m.Tex('=3(', V_TEX, '\\times', W_TEX, ')'))
  local three_v = colored(m.Tex('(3', V_TEX, ')'))
  local equation = m.VGroup(cross_product, rhs)
  equation:arrange(m.RIGHT)
  equation:to_edge(m.UP)
  three_v:move_to(v_tex_mob, m.RIGHT)
  local cross_rect = m.BackgroundRectangle(cross_product)
  rhs:add_background_rectangle()

  scene:add(cross_rect, cross_product)
  scene:play(m.Create(v_group))
  scene:play(m.Create(w_group))
  scene:play(m.Create(square))
  scene:add(v_group, w_group)
  scene:wait()
  scene:play(m.Transform(v_group, new_v_group), m.Transform(v_tex_mob, three_v),
    m.Transform(cross_rect, m.BackgroundRectangle(m.VGroup(three_v, cross_product))))
  scene:wait()
  scene:play(m.Transform(square, new_squares, { path_arc = -math.pi / 6 }))
  scene:add(v_group, w_group)
  scene:wait()
  scene:play(m.Write(rhs))
  scene:wait()
end
