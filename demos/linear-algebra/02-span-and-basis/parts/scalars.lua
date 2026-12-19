-- CoordinatesAsScalars as a helper: its construct and methods, for the
-- class and for CoordinatesAsScalarsExample2, which reruns it with
-- vector_coords = (-5, 2).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local S = {}

--- `scene:section` at a video time when `sources` gives one.
local function beat(scene, name, sources, key)
  if sources and sources[key] then scene:section(name, { source = sources[key] }) end
end

--- A column of `coords`, the entries `entry_scale` larger and coloured.
local function column(coords, entry_scale)
  local array = m.Matrix({ { coords[1] }, { coords[2] } })
  local entries = array:get_mob_matrix()
  entries[1][1]:set_color(m.X_COLOR)
  entries[2][1]:set_color(m.Y_COLOR)
  return array
end

function S.general_idea_of_scalars(scene, coords, array, vector, sources)
  local starting = {}
  for i, mob in ipairs(scene.mobjects) do starting[i] = mob end

  local title = m.TexText('Think of each coordinate as a scalar')
  title:to_edge(m.UP)

  local entries = array:get_mob_matrix()
  local x, y = entries[1][1], entries[2][1]
  local new_x = x:copy():scale(2):set_color(m.X_COLOR)
  new_x:move_to(m.LEFT * 3 + m.UP * 2)
  local new_y = y:copy():scale(2):set_color(m.Y_COLOR)
  new_y:move_to(m.RIGHT * 3 + m.UP * 2)

  local basis = scene:get_basis_vectors()
  local i_hat, j_hat = basis[1], basis[2]
  local new_i_hat = m.Vector(i_hat:get_end() * coords[1], { color = m.X_COLOR })
  local new_j_hat = m.Vector(j_hat:get_end() * coords[2], { color = m.Y_COLOR })
  m.VGroup(i_hat, new_i_hat):shift(m.LEFT * 3)
  m.VGroup(j_hat, new_j_hat):shift(m.RIGHT * 3)

  local new_array = column(coords)
  new_array:scale(0.5)
  -- manim: the corner facing the origin sits at 1.1 times the tip.
  local e = vector:get_end()
  local corner = new_array:get_corner(m.vec(e[1] > 0 and -1 or 1, e[2] > 0 and -1 or 1, 0))
  new_array:shift(e * 1.1 - corner)

  scene:remove(unpack(starting))
  scene:play(m.Transform(x, new_x), m.Transform(y, new_y), m.Write(title))
  scene:play(m.FadeIn(i_hat), m.FadeIn(j_hat))
  scene:wait()
  scene:play(m.Transform(i_hat, new_i_hat), m.Transform(j_hat, new_j_hat), { run_time = 3 })
  scene:wait()
  for k = #starting, 1, -1 do
    if starting[k] == array then table.remove(starting, k) end
  end

  local new_entries = new_array:get_mob_matrix()
  scene:play(
    m.Transform(x, new_entries[1][1]),
    m.Transform(y, new_entries[2][1]),
    m.FadeOut(i_hat), m.FadeOut(j_hat),
    m.Write(new_array:get_brackets()),
    m.FadeIn(m.VGroup(unpack(starting))),
    m.FadeOut(title)
  )
  scene:remove(x, y)
  scene:add(new_array)
  return new_array
end

function S.scale_basis_vectors(scene, coords, new_array, sources)
  local basis = scene:get_basis_vectors()
  local i_hat, j_hat = basis[1], basis[2]
  scene:add_vector(i_hat)
  local i_hat_label = scene:label_vector(i_hat, '\\hat{\\imath}', { color = m.X_COLOR, label_scale_factor = 1 })
  scene:add_vector(j_hat)
  local j_hat_label = scene:label_vector(j_hat, '\\hat{\\jmath}', { color = m.Y_COLOR, label_scale_factor = 1 })
  scene:wait()

  beat(scene, 'Scaling i-hat and j-hat', sources, 'scale')
  local entries = new_array:get_mob_matrix()
  local x, y = entries[1][1], entries[2][1]
  for _, entry in ipairs({
    { x, i_hat, i_hat_label, coords[1], false },
    { y, j_hat, j_hat_label, coords[2], true },
  }) do
    local coord, v, label, factor, shift_right = entry[1], entry[2], entry[3], entry[4], entry[5]
    local faded_v = v:copy():fade(0.7)
    local scaled_v = m.Vector(v:get_end() * factor, { color = v:get_color() })
    local scaled_label = m.VGroup(coord:copy(), label:copy())
    scaled_label:arrange(m.RIGHT, 0.1)
    scaled_label:move_to(label, m.DR)
    scaled_label:shift((scaled_v:get_end() - v:get_end()) / 2)
    local coord_copy = coord:copy()
    scene:play(
      m.Transform(v:copy(), faded_v),
      m.Transform(v, scaled_v),
      m.Transform(m.VGroup(coord_copy, label), scaled_label)
    )
    scene:wait()
    if shift_right then
      scene:play(m.VGroup(v, coord_copy, label):animate():shift(m.RIGHT * coords[1]))
    end
  end
  scene:wait()
end

function S.show_symbolic_sum(scene, coords, new_array)
  local new_mob = m.Tex(string.format('(%d)\\hat{\\imath}', coords[1]), '+',
    string.format('(%d)\\hat{\\jmath}', coords[2]))
  new_mob:move_to(new_array)
  new_mob:shift_onto_screen()
  new_mob[1]:set_color(m.X_COLOR)
  new_mob[3]:set_color(m.Y_COLOR)
  scene:play(m.Transform(new_array, new_mob))
  scene:wait()
end

--- CoordinatesAsScalars.construct for `coords`; `sources` places sections
--- at the video times of its steps (`idea`, `basis`, `scale`, `sum`).
function S.construct(scene, coords, sources)
  scene:lock_in_faded_grid()
  local vector = scene:add_vector(coords)
  local array = scene:vector_to_coords(vector)
  scene:add(array)
  scene:wait()
  beat(scene, 'Each coordinate is a scalar', sources, 'idea')
  local new_array = S.general_idea_of_scalars(scene, coords, array, vector, sources)
  beat(scene, 'i-hat and j-hat', sources, 'basis')
  S.scale_basis_vectors(scene, coords, new_array, sources)
  beat(scene, 'A sum of scaled vectors', sources, 'sum')
  S.show_symbolic_sum(scene, coords, new_array)
end

return S
