-- IntroduceIdeaOfComposition: the "composition" of a rotation and a shear,
-- recorded by where i-hat and j-hat land, then applied in one motion.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function show_composition(lt)
  local words = m.TexText('“Composition”', 'of a', 'rotation', 'and a', 'shear', { arg_separator = ' ' })
  words[1]:set_color_by_gradient(m.YELLOW, m.PINK)
  words[3]:set_color(m.YELLOW)
  words[5]:set_color(m.PINK)
  words:add_background_rectangle()
  words:to_edge(m.UP)
  lt:apply_transposed_matrix(C.ROTATION, { run_time = 2 })
  lt:apply_transposed_matrix(C.SHEAR, { run_time = 2 })
  lt:section('The composition', { source = 145 })
  lt:play(m.ApplyMethod(lt.plane, function(c) c:fade() end), m.Write(words))
  lt:add_foreground_mobject(words)
  lt:wait()
  return words
end

local function track_basis_vectors(lt, last_words)
  local scene = lt
  local words = m.TexText('Record where', '$\\hat{\\imath}$', 'and', '$\\hat{\\jmath}$', 'land:', { arg_separator = ' ' })
  words[2]:set_color(m.X_COLOR)
  words[4]:set_color(m.Y_COLOR)
  words:add_background_rectangle()
  words:next_to(last_words, m.DOWN)

  local i_coords = m.vector_coordinate_label(lt.i_hat, { color = m.X_COLOR })
  local j_coords = m.vector_coordinate_label(lt.j_hat, { color = m.Y_COLOR })
  local matrix = m.Matrix({ { 1, -1 }, { 1, 0 } })
  matrix:next_to(words, m.RIGHT, nil, m.UP)
  local columns = matrix:get_columns()
  local matrix_background = m.BackgroundRectangle(matrix)

  scene:play(m.Write(words))
  lt:add_foreground_mobject(words)
  scene:wait()
  scene:section('Where i-hat lands', { source = 156 })
  scene:play(m.Write(i_coords, { run_time = 2 }))
  lt:add_foreground_mobject(i_coords)
  scene:wait()
  local i_entries = i_coords:get_entries():copy()
  local i_brackets = i_coords:get_brackets():copy()
  local back = i_coords.rect:copy()
  lt:add_foreground_mobject(back, i_brackets, i_entries)
  scene:play(m.Transform(back, matrix_background), m.Transform(i_brackets, matrix:get_brackets()),
    i_entries:animate():move_to(columns[1]))
  scene:wait()
  scene:section('Where j-hat lands', { source = 164 })
  scene:play(m.Write(j_coords, { run_time = 2 }))
  lt:add_foreground_mobject(j_coords)
  scene:wait()
  local j_entries = j_coords:get_entries():copy()
  lt:add_foreground_mobject(j_entries)
  scene:play(j_entries:animate():move_to(columns[2]))
  scene:wait()
  return m.VGroup(back, i_brackets, i_entries, j_entries)
end

local function show_overall_effect(lt, matrix)
  local scene = lt
  local fades = C.fade_outs(C.others(scene, { matrix, matrix[1], matrix[2], matrix[3], matrix[4] }))
  scene:play(unpack(fades))
  scene:add(matrix)
  local new_matrix = matrix:copy()
  new_matrix:center():to_edge(m.UP)
  scene:play(m.Transform(matrix, new_matrix))
  scene:wait()
  scene:section('One single action', { source = 172 })
  scene:setup_linear_transformation({ foreground_plane_kwargs = C.TALL })
  lt:add_foreground_mobject(matrix)
  local ins = {}
  for _, mob in ipairs(C.others(scene, { matrix })) do ins[#ins + 1] = m.FadeIn(mob) end
  scene:play(unpack(ins))
  -- manim's ApplyPointwiseFunction: straight paths, no arc.
  lt:apply_matrix({ { 1, -1 }, { 1, 0 } }, { run_time = 3, path_arc = 0 })
  scene:wait()
end

return function(scene)
  scene:section('Composition', { source = 135 })
  local lt = C.lt(scene, { foreground_plane_kwargs = C.TALL })
  local words = show_composition(lt)
  local matrix = track_basis_vectors(lt, words)
  show_overall_effect(lt, matrix)
end
