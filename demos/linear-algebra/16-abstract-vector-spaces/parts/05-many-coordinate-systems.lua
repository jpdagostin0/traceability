-- ManyCoordinateSystems: one vector, many coordinate systems: its coordinates change with the basis.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local V_COORDS = { 2, 1 }

local function fmt(x) return string.format('%.2f', x) end

local function animate_coordinates(scene, title, v)
  local i_end, j_end = scene.i_hat:get_end(), scene.j_hat:get_end()
  local a, b, c, d = i_end[1], j_end[1], i_end[2], j_end[2]
  local det = a * d - b * c
  local coords = { (d * V_COORDS[1] - b * V_COORDS[2]) / det, (-c * V_COORDS[1] + a * V_COORDS[2]) / det }
  local array = m.Matrix({ fmt(coords[1]), fmt(coords[2]) })
  array:get_entries()[1]:set_color(m.X_COLOR)
  array:get_entries()[2]:set_color(m.Y_COLOR)
  array:add_background_rectangle()
  array:next_to(title, m.DOWN)
  array:set_z_index(100)

  local i_saved, j_saved = scene.i_hat:copy(), scene.j_hat:copy()
  local i_target = scene.i_hat:copy():scale(coords[1], { about_point = m.ORIGIN })
  local j_target = scene.j_hat:copy():scale(coords[2], { about_point = m.ORIGIN })
  local coord1 = m.Tex(fmt(coords[1]), { color = m.X_COLOR }):move_to(array:get_entries()[1])
  local coord2 = m.Tex(fmt(coords[2]), { color = m.Y_COLOR }):move_to(array:get_entries()[2])
  coord1:add_background_rectangle()
  coord2:add_background_rectangle()
  local function perp(vec) return m.vec(vec[2], -vec[1], 0) end
  local c1_target = coord1:copy():next_to(i_target:get_end() / 2, perp(i_end))
  local c2_target = coord2:copy():next_to(j_target:get_end() / 2, perp(j_end))

  scene:play(m.Write(array, { run_time = 1 }))
  scene:wait()
  scene:play(m.Transform(scene.i_hat, i_target), m.Transform(coord1, c1_target))
  scene:play(m.Transform(scene.j_hat, j_target), m.Transform(coord2, c2_target))
  scene:play(m.VGroup(scene.j_hat, coord2):animate():shift(scene.i_hat:get_end()))
  scene:wait(2)
  scene:play(m.Transform(scene.i_hat, i_saved), m.Transform(scene.j_hat, j_saved),
    m.FadeOut(array), m.FadeOut(coord1), m.FadeOut(coord2))
end

return function(scene)
  scene:section('Many coordinate systems', { source = 65 })
  scene:setup_linear_transformation({
    include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 1 },
  })
  local title = m.TexText('Many possible coordinate systems')
  title:add_background_rectangle()
  title:to_edge(m.UP)
  scene:add_foreground_mobject(title)
  local v = m.Vector(V_COORDS)
  scene:play(m.Create(v))
  scene:add_foreground_mobject(v)

  local t_matrices = { { { 0.5, 0.5 }, { -0.5, 0.5 } }, { { 1, -1 }, { -3, -1 } }, { { -1, 2 }, { -0.5, -1 } } }
  local movers = { scene.plane, scene.i_hat, scene.j_hat }
  local saved = {}
  for k, mob in ipairs(movers) do saved[k] = mob:copy() end
  for _, t_matrix in ipairs(t_matrices) do
    animate_coordinates(scene, title, v)
    scene:play(m.FadeOut(scene.plane), m.FadeOut(scene.i_hat), m.FadeOut(scene.j_hat))
    for k, mob in ipairs(movers) do mob:become(saved[k]) end
    scene:apply_transposed_matrix(t_matrix, { run_time = 0 })
    scene:play(m.FadeIn(scene.plane), m.FadeIn(scene.i_hat), m.FadeIn(scene.j_hat))
  end
  animate_coordinates(scene, title, v)
end
