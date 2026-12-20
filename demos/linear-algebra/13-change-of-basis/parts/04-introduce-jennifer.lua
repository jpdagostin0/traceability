-- IntroduceJennifer: Jennifer's basis b1, b2; the vector (3, 2) is (5/3, 1/3)
-- to her, her (-1, 2) is not ours, and her b1, b2 are (1, 0), (0, 1) to her.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

local V_COORDS = { 3, 2 }

local function introduce_jenny(scene, S)
  local jenny = S.jenny
  local name = m.TexText('Jennifer')
  name:next_to(jenny, m.UP)
  name:shift_onto_screen()
  scene:add(jenny)
  scene:play(m.ApplyMethod(jenny, function(c) c:change_mode('wave_1') end), m.Write(name))
  scene:play(m.ApplyMethod(jenny, function(c) c:change_mode('happy'):look(m.UR) end), m.FadeOut(name))
  scene:wait()
end

local function add_basis_vectors(scene, S)
  local words = m.TexText('Alternate basis vectors')
  words:shift(m.UP * 2.5)
  scene:play(m.Write(words, { run_time = 2 }))
  for _, vect in ipairs({ S.b1, S.b2 }) do
    scene:play(m.ShowCreation(vect), m.Write(vect.label))
    scene:wait()
  end
  scene:play(m.FadeOut(words))
end

local function mode(pi, name)
  return m.ApplyMethod(pi, function(c) c:change_mode(name) end)
end

--- hacked_show_linear_combination: her (-1, 2) built from b1, b2, then
--- the same numbers read in our grid (where we would put them).
local function hacked_show_linear_combination(scene, S, numerical_coords, basis_vectors, coord_mobs)
  for i, basis in ipairs(basis_vectors) do
    local coord, scalar = coord_mobs[i], numerical_coords[i]
    basis:save_state()
    basis.label:save_state()
    basis.target = basis:copy():scale(scalar, { about_point = m.ORIGIN })
    basis.label.target = basis.label:copy()
    coord.target = coord:copy()
    local new_label = m.VGroup(coord.target, basis.label.target)
    new_label:arrange(m.RIGHT, m.MED_SMALL_BUFF, { aligned_edge = m.DOWN })
    new_label:move_to(basis.label, basis:get_center() - basis.label:get_center())
    new_label:shift(basis.target:get_center() - basis:get_center())
    coord.target:next_to(basis.label.target, m.LEFT)
    coord.target:set_opacity(1)
    coord.target:set_color(basis:get_color())
    scene:play(m.MoveToTarget(coord), m.MoveToTarget(basis), m.MoveToTarget(basis.label))
    scene:wait()
  end
  local b1, b2 = basis_vectors[1], basis_vectors[2]
  local shift = b1:get_end()
  scene:play(coord_mobs[2]:animate():shift(shift), b2:animate():shift(shift), b2.label:animate():shift(shift))
  local sum_vect = m.Vector(b2:get_end(), { color = J.V_COLOR })
  scene:play(m.ShowCreation(sum_vect))
  scene:wait(2)

  S.jenny_plane:save_state()
  S.jenny.bubble:save_state()
  S.jenny.coords.target = S.jenny.coords:copy()
  J.add_content(S.you.bubble, S.jenny.coords.target)

  local x, y = numerical_coords[1], numerical_coords[2]
  b1.target = S.i_hat:copy():scale(x, { about_point = m.ORIGIN })
  b2.target = S.j_hat:copy():scale(y, { about_point = m.ORIGIN })
  b2.target:shift(b1.target:get_end())
  local new_label1 = m.VGroup(coord_mobs[1], b1.label)
  local new_label2 = m.VGroup(coord_mobs[2], b2.label)
  new_label1.target = new_label1:copy():next_to(b1.target, m.DOWN)
  new_label2.target = new_label2:copy():next_to(b2.target, m.LEFT)
  local i_sym = m.Tex('\\hat{\\imath}'):add_background_rectangle()
  local j_sym = m.Tex('\\hat{\\jmath}'):add_background_rectangle()
  i_sym:set_color(m.X_COLOR):move_to(new_label1.target[2], m.LEFT)
  j_sym:set_color(m.Y_COLOR):move_to(new_label2.target[2], m.LEFT)
  new_label1.target[2]:become(i_sym)
  new_label2.target[2]:become(j_sym)
  sum_vect.target = m.Vector(numerical_coords, { color = J.V_COLOR })
  scene:play(m.Transform(S.jenny_plane, S.plane), m.Transform(S.jenny.bubble, S.you.bubble),
    mode(S.you, 'speaking'), mode(S.jenny, 'erm'),
    m.MoveToTarget(S.jenny.coords), m.MoveToTarget(b1), m.MoveToTarget(b2),
    m.MoveToTarget(new_label1), m.MoveToTarget(new_label2), m.MoveToTarget(sum_vect))
  scene:play(m.Blink(S.you))
  scene:wait()

  scene:play(m.FadeOut(S.jenny.bubble), m.FadeOut(S.jenny.coords), m.FadeOut(coord_mobs[1]),
    m.FadeOut(coord_mobs[2]), m.FadeOut(sum_vect), mode(S.jenny, 'plain'), mode(S.you, 'plain'),
    m.Restore(b1), m.Restore(b2), m.Restore(b1.label), m.Restore(b2.label))
  S.jenny.bubble:restore()
end

local function show_v_from_both_perspectives(scene, S)
  local v = m.Vector(V_COORDS, { color = J.V_COLOR })
  local jenny, you = S.jenny, S.you

  you.coords = m.Matrix({ 3, 2 })
  jenny.coords = m.Matrix({ '(5/3)', '(1/3)' })
  for _, pi in ipairs({ you, jenny }) do
    pi.bubble = J.small_bubble(pi, { fill_opacity = 0.7 })
    J.add_content(pi.bubble, pi.coords)
  end
  jenny.coords:scale(0.7)

  local new_coords = { -1, 2 }
  local new_coords_mob = m.Matrix(new_coords)
  new_coords_mob:set_height(jenny.coords:get_height())
  new_coords_mob:move_to(jenny.coords)
  new_coords_mob:set_z_index(jenny.coords.z_index or 56)
  for _, coords in ipairs({ you.coords, jenny.coords, new_coords_mob }) do coords:add_background_to_entries() end

  scene:play(m.ShowCreation(v))
  scene:wait()
  scene:play(m.FadeIn(S.plane), m.FadeIn(S.i_hat), m.FadeIn(S.j_hat), m.FadeIn(S.i_hat.label),
    m.FadeIn(S.j_hat.label), m.FadeIn(you), m.FadeOut(S.basis_vectors))
  scene:play(m.ShowCreation(you.bubble), m.Write(you.coords))
  scene:play(mode(you, 'speaking'))
  J.show_linear_combination(S, V_COORDS, { S.i_hat, S.j_hat }, you.coords:get_entries():copy().submobjects)
  scene:section('Her coordinates: (5/3, 1/3)', { source = 121 })
  scene:play(m.FadeOut(S.plane), m.FadeOut(S.i_hat), m.FadeOut(S.j_hat), m.FadeOut(S.i_hat.label),
    m.FadeOut(S.j_hat.label), m.FadeOut(you.bubble), m.FadeOut(you.coords),
    m.FadeIn(S.jenny_plane), m.FadeIn(S.basis_vectors))
  scene:play(m.ShowCreation(jenny.bubble), m.Write(jenny.coords), mode(jenny, 'speaking'))
  scene:play(mode(you, 'erm'))
  local inv = { { 1 / 3, 1 / 3 }, { -1 / 3, 2 / 3 } }
  J.show_linear_combination(S, { inv[1][1] * 3 + inv[1][2] * 2, inv[2][1] * 3 + inv[2][2] * 2 },
    { S.b1, S.b2 }, jenny.coords:get_entries():copy().submobjects)
  scene:section('Her first coordinate scales b1', { source = 145 })
  scene:play(m.FadeOut(v), mode(jenny, 'plain'))
  scene:play(m.Transform(jenny.coords, new_coords_mob), m.Blink(jenny))
  hacked_show_linear_combination(scene, S, new_coords, { S.b1, S.b2 },
    jenny.coords:get_entries():copy().submobjects)
end

local function how_we_label_her_basis(scene, S)
  local you, jenny = S.you, S.jenny
  local b1_coords = m.Matrix(J.B1)
  local b2_coords = m.Matrix(J.B2)
  for _, coords in ipairs({ b1_coords, b2_coords }) do
    coords:add_background_rectangle()
    coords:scale(0.7)
    J.add_content(you.bubble, coords)
    coords.mover = coords:copy()
  end

  scene:play(mode(jenny, 'erm'))
  scene:play(m.ShowCreation(you.bubble), m.Write(b1_coords), mode(you, 'speaking'))
  scene:play(m.ApplyMethod(b1_coords.mover, function(c)
    c:next_to(S.b1:get_end(), m.RIGHT)
    c:set_color(m.X_COLOR)
  end))
  scene:play(m.Blink(you))
  scene:wait()
  scene:play(m.Transform(b1_coords, b2_coords))
  scene:play(m.ApplyMethod(b2_coords.mover, function(c)
    c:next_to(S.b2:get_end(), m.LEFT)
    c:set_color(m.Y_COLOR)
  end))
  scene:play(m.Blink(jenny))
  for _, t in ipairs({ { b1_coords, { 1, 0 }, m.X_COLOR }, { b2_coords, { 0, 1 }, m.Y_COLOR } }) do
    local mover = t[1].mover
    local array_mob = m.Matrix(t[2])
    array_mob:set_color(t[3])
    array_mob:set_height(mover:get_height())
    array_mob:move_to(mover)
    array_mob:add_background_rectangle()
    mover.target = array_mob
  end
  scene:section('In her system: (1, 0) and (0, 1)', { source = 179 })
  scene:play(m.Restore(S.jenny_plane), m.FadeOut(you.bubble), m.FadeOut(b1_coords),
    mode(jenny, 'speaking'), mode(you, 'confused'))
  scene:play(m.MoveToTarget(b1_coords.mover))
  scene:play(m.MoveToTarget(b2_coords.mover))
  scene:play(m.Blink(jenny))
end

return function(scene)
  scene:section('Jennifer', { source = 95 })
  local S = J.jennifer_scene(scene)
  S.plane:fade()
  S.jenny_plane:fade()
  introduce_jenny(scene, S)
  scene:section('Her basis vectors b1 and b2', { source = 104 })
  add_basis_vectors(scene, S)
  scene:section('(3, 2) from both perspectives', { source = 111 })
  show_v_from_both_perspectives(scene, S)
  scene:section('How we describe her basis', { source = 164 })
  how_we_label_her_basis(scene, S)
end
