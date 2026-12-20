-- TranslateFromJenny: her (-1, 2) is -1 b1 + 2 b2; in our coordinates
-- -1 (2, 1) + 2 (-1, 1) = (-4, 1), a matrix-vector product.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

local COORDS = { -1, 2 }

local function mode(pi, name)
  return m.ApplyMethod(pi, function(c) c:change_mode(name) end)
end

local function add_players(scene, S)
  S.jenny_plane:fade()
  S.plane:fade()
  scene:add(S.jenny_plane, S.jenny, S.you, S.basis_vectors)
  S.jenny.coords = m.Matrix(COORDS)
  S.you.coords = m.Matrix({ '?', '?' })
  S.you.coords:get_entries():set_color_by_gradient(m.X_COLOR, m.Y_COLOR)
  for _, pi in ipairs({ S.jenny, S.you }) do
    pi.bubble = J.small_bubble(pi)
    pi.coords:scale(0.8)
    pi.coords:add_background_to_entries()
    J.add_content(pi.bubble, pi.coords)
  end
end

local function ask_question(scene, S)
  scene:play(mode(S.jenny, 'pondering'), m.ShowCreation(S.jenny.bubble), m.Write(S.jenny.coords))
  local coord_mobs = S.jenny.coords:get_entries():copy().submobjects
  S.basis_vectors_copy = S.basis_vectors:copy()
  S.basis_vectors_copy:fade(0.3)
  scene:add(S.basis_vectors_copy, S.basis_vectors)
  scene:section('-1 times b1 plus 2 times b2', { source = 269 })
  J.show_linear_combination(S, COORDS, { S.b1, S.b2 }, coord_mobs,
    { revert_to_original = false, show_sum_vect = true })
  scene:wait()
  scene:play(m.Transform(S.jenny_plane, S.plane))
  scene:play(mode(S.you, 'confused'), m.ShowCreation(S.you.bubble), m.Write(S.you.coords))
  scene:wait()
end

local function establish_coordinates(scene, S)
  local b1, b2 = S.basis_vectors_copy[1], S.basis_vectors_copy[2]
  local b1_coords = m.Matrix(J.B1):set_color(m.X_COLOR)
  local b2_coords = m.Matrix(J.B2):set_color(m.Y_COLOR)
  for _, coords in ipairs({ b1_coords, b2_coords }) do
    coords:scale(0.7)
    coords:add_background_rectangle()
  end
  b1_coords:next_to(b1:get_end(), m.RIGHT)
  b2_coords:next_to(b2:get_end(), m.UP)
  for _, coords in ipairs({ b1_coords, b2_coords }) do scene:play(m.Write(coords)) end
  S.b1_coords_mob, S.b2_coords_mob = b1_coords, b2_coords
end

local function perform_arithmetic(scene, S)
  local entries = S.jenny.coords:get_entries():copy()
  local jenny_x, jenny_y = entries[1], entries[2]
  local equals, plus, equals2 = m.Tex('='), m.Tex('+'), m.Tex('=')
  local result = m.Matrix({ -4, 1 })
  result:set_height(S.you.coords:get_height())
  for _, mob in ipairs({ equals, plus, equals2, S.you.coords, S.jenny.coords, result }) do
    mob:add_background_rectangle()
  end
  local movers = { S.you.coords, equals, jenny_x, S.b1_coords_mob, plus, jenny_y, S.b2_coords_mob, equals2, result }
  local targets = {}
  for i, mover in ipairs(movers) do
    mover.target = mover:copy()
    targets[i] = mover.target
  end
  local mover_targets = m.VGroup(unpack(targets))
  mover_targets:arrange(m.RIGHT)
  mover_targets:to_edge(m.UP)
  for _, mob in ipairs({ equals, plus, equals2, result }) do
    mob:move_to(mob.target)
    mob:set_opacity(0)
  end

  local mover_sets = {
    { jenny_x, S.b1_coords_mob },
    { plus, jenny_y, S.b2_coords_mob },
    { S.you.coords, equals },
  }
  for _, set in ipairs(mover_sets) do
    local anims = {}
    for _, mob in ipairs(set) do anims[#anims + 1] = m.MoveToTarget(mob) end
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:section('(-4, 1)', { source = 297 })
  local c1, c2 = S.b1_coords_mob:copy(), S.b2_coords_mob:copy()
  local result_target = result.target
  scene:play(m.MoveToTarget(equals2), m.Transform(c1, result_target:copy()), m.Transform(c2, result_target:copy()))
  scene:remove(c1, c2, result)
  result = result_target
  scene:add(equals2, result)
  scene:wait()

  local result_copy = result:copy()
  J.add_content(S.you.bubble, result_copy)
  local mover = result:copy()
  scene:play(mode(S.you, 'hooray'), m.Transform(mover, result_copy))
  scene:play(m.Blink(S.you))
  scene:wait()

  scene:section('Matrix-vector multiplication', { source = 308 })
  local matrix = m.Matrix(J.COB)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  S.jenny.coords.target = S.jenny.coords:copy()
  S.jenny.coords.target:next_to(equals, m.LEFT)
  matrix:set_height(S.jenny.coords:get_height())
  matrix:next_to(S.jenny.coords.target, m.LEFT)
  matrix:add_background_rectangle()
  scene:play(m.FadeOut(S.jenny.bubble), m.FadeOut(S.you.coords), mode(S.jenny, 'plain'),
    m.MoveToTarget(S.jenny.coords), m.FadeIn(matrix))
  scene:wait()
end

return function(scene)
  scene:section('Her (-1, 2) in our language', { source = 258 })
  local S = J.jennifer_scene(scene)
  add_players(scene, S)
  ask_question(scene, S)
  scene:section('b1 and b2 in our coordinates', { source = 279 })
  establish_coordinates(scene, S)
  scene:section('-1 b1 + 2 b2, computed', { source = 289 })
  perform_arithmetic(scene, S)
end
