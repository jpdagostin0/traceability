-- RemindOfCoordinates: (3, 2) as moves right and up, then as scalars of
-- i-hat and j-hat, and the implicit assumptions those two vectors carry.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

local VECTOR_COORDS = { 3, 2 }

local function show_standard_coord_meaning(scene, x_coord, y_coord)
  local x, y = VECTOR_COORDS[1], VECTOR_COORDS[2]
  local x_line = m.Line(m.ORIGIN, m.RIGHT * x, { color = m.GREEN })
  local y_line = m.Line(m.ORIGIN, m.UP * y, { color = m.RED })
  y_line:shift(x_line:get_end())
  for _, t in ipairs({ { x_line, x_coord, m.DOWN }, { y_line, y_coord, m.LEFT } }) do
    local line, coord, direction = t[1], t[2], t[3]
    scene:play(m.ApplyMethod(coord, function(c)
      c:set_color(line:get_color())
      c:next_to(line:get_center(), direction)
    end), m.ShowCreation(line))
    scene:wait()
  end
  scene:wait()
  scene:play(m.FadeOut(x_coord), m.FadeOut(y_coord), m.FadeOut(x_line), m.FadeOut(y_line))
end

local function show_abstract_scalar_idea(scene, S, x_coord, y_coord)
  local x_shift, y_shift = m.LEFT * 4, m.RIGHT * 4
  local to_save = { x_coord, y_coord, S.i_hat, S.j_hat }
  for _, mob in ipairs(to_save) do mob:save_state() end
  local everything = m.VGroup(unpack(J.others(scene)))
  local words = m.TexText('Think of coordinates \\\\ as', 'scalars', { arg_separator = ' ' })
  words:set_color_by_tex('scalars', m.YELLOW)
  words:to_edge(m.UP)

  local x, y = VECTOR_COORDS[1], VECTOR_COORDS[2]
  local scaled_i = S.i_hat:copy():scale(x, { about_point = m.ORIGIN })
  local scaled_j = S.j_hat:copy():scale(y, { about_point = m.ORIGIN })
  m.VGroup(S.i_hat, scaled_i):shift(x_shift)
  m.VGroup(S.j_hat, scaled_j):shift(y_shift)

  scene:play(m.FadeOut(everything),
    m.ApplyMethod(x_coord, function(c) c:scale(1.5):move_to(x_shift + m.UP * 3) end),
    m.ApplyMethod(y_coord, function(c) c:scale(1.5):move_to(y_shift + m.UP * 3) end),
    m.Write(words))
  scene:play(m.FadeIn(S.i_hat), m.FadeIn(S.j_hat))
  scene:wait()
  scene:section('i-hat and j-hat scaled', { source = 37 })
  scene:play(m.Transform(S.i_hat, scaled_i))
  scene:play(m.Transform(S.j_hat, scaled_j))
  scene:wait()
  local anims = { m.FadeOut(words), m.FadeIn(everything) }
  for _, mob in ipairs(to_save) do anims[#anims + 1] = m.Restore(mob) end
  scene:play(unpack(anims))
  scene:wait()
end

local function scale_basis_vectors(scene, S, x_coord, y_coord)
  scene:play(m.Write(S.i_hat.label), m.Write(S.j_hat.label))
  J.show_linear_combination(S, VECTOR_COORDS, { S.i_hat, S.j_hat }, { x_coord, y_coord })
end

local function list_implicit_assumptions(scene, S, x_coord, y_coord)
  local everything = m.VGroup(unpack(J.others(scene)))
  local title = m.TexText('Implicit assumptions')
  local h_line = m.Line(title:get_left(), title:get_right())
  h_line:set_color(m.YELLOW)
  h_line:next_to(title, m.DOWN)
  title = m.VGroup(title, h_line)

  local ass1 = m.VGroup(m.TexText('-First coordinate'), S.i_hat:copy())
  ass1:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  local ass2 = m.VGroup(m.TexText('-Second coordinate'), S.j_hat:copy())
  ass2:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  local ass3 = m.TexText('-Unit of distance')

  local group = m.VGroup(title, ass1, ass2, ass3)
  group:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
  group:to_corner(m.UL)
  for _, words in ipairs(group.submobjects) do words:add_background_rectangle() end

  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.Write(ass1), m.ApplyMethod(x_coord, function(c) c:rotate(math.pi / 6):set_color(m.X_COLOR) end,
    { rate_func = m.wiggle }))
  scene:wait()
  scene:play(m.Write(ass2), m.ApplyMethod(y_coord, function(c) c:rotate(math.pi / 6):set_color(m.Y_COLOR) end,
    { rate_func = m.wiggle }))
  scene:wait()
  scene:play(m.Write(ass3))
  scene:wait(2)
  local keepers = m.VGroup(S.i_hat, S.j_hat, S.i_hat.label, S.j_hat.label):copy()
  scene:add(keepers, group)
  scene:play(m.FadeOut(everything))
  scene:wait()
end

return function(scene)
  scene:section('Coordinates of a vector', { source = 12 })
  local S = J.linear_combination_scene(scene)
  scene:remove(S.i_hat, S.j_hat)

  local v = scene:add_vector(VECTOR_COORDS, { color = J.V_COLOR })
  local coords = scene:write_vector_coordinates(v)
  local function entries()
    local copy = coords:get_entries():copy()
    return copy[1], copy[2]
  end
  show_standard_coord_meaning(scene, entries())
  scene:section('Coordinates as scalars', { source = 27 })
  show_abstract_scalar_idea(scene, S, entries())
  scene:section('Tip to tail', { source = 46 })
  scale_basis_vectors(scene, S, entries())
  scene:section('Implicit assumptions', { source = 55 })
  local e = coords:get_entries()
  list_implicit_assumptions(scene, S, e[1], e[2])
end
