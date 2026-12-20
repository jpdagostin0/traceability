-- ProjectBasisVectors: zoomed in, projecting i-hat onto u-hat's line mirrors
-- projecting u-hat onto the x-axis, so i-hat lands on u_x; likewise j-hat
-- lands on u_y.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unit-numberline'

local function show_symmetry(scene, s, vect, coord, coord_landing_spot)
  local starting = C.snapshot(scene)
  local u_hat = s.u_hat
  local line = m.DashedLine(m.LEFT * C.FRAME_X_RADIUS, m.RIGHT * C.FRAME_X_RADIUS)
  local words = m.TexText('Line of symmetry')
  words:next_to(m.ORIGIN, m.UL)
  words:shift(m.LEFT)
  words:add_background_rectangle()
  local angle = (vect:get_angle() + u_hat:get_angle()) / 2
  m.VGroup(line, words):rotate(angle, { about_point = m.ORIGIN })

  scene:play(m.ShowCreation(line))
  if vect:get_end()[1] > 0.1 then scene:play(m.Write(words, { run_time = 1 })) end

  local items = {}
  for _, pair in ipairs({ { vect, u_hat }, { u_hat, vect } }) do
    local v = pair[1]
    local it = { v = v }
    it.proj = C.get_vect_mob_projection(v, pair[2])
    it.proj_line = m.DashedLine(v:get_end(), it.proj:get_end(), { color = v:get_color() })
    it.proj_line:fade()
    it.tick = m.Line(0.1 * m.DOWN, 0.1 * m.UP, { color = m.WHITE })
    it.tick:rotate(it.proj:get_angle())
    it.tick:shift(it.proj:get_end())
    it.q_mark = m.TexText('?')
    it.q_mark:next_to(it.tick, it.proj:get_end() - v:get_end())
    items[#items + 1] = it
    scene:play(m.ShowCreation(it.proj_line))
    scene:play(m.TransformFromCopy(v, it.proj))
    scene:wait()
  end
  for _, it in ipairs(items) do
    scene:play(m.ShowCreation(it.tick), m.Write(it.q_mark))
    scene:wait()
  end
  local coord_copy
  for _, it in ipairs({ items[2], items[1] }) do
    coord_copy = coord:copy():move_to(it.q_mark)
    scene:play(m.Transform(it.q_mark, coord_copy))
    scene:wait()
  end
  local final_coord = coord_copy:copy()
  scene:add(final_coord)
  scene:play(final_coord:animate():move_to(coord_landing_spot))
  local added = {}
  for _, mob in ipairs(C.added_since(scene, starting)) do
    if mob ~= final_coord then added[#added + 1] = mob end
  end
  C.fade_all(scene, added)
end

return function(scene)
  scene:section('Zoom in: where do i-hat and j-hat land?', { source = 525 })
  local s = U.setup(scene, { animate_setup = false, zoom_factor = 3, tilt_angle = math.pi / 5 })
  local z = s.zoom_factor
  local i_hat = m.Vector(m.RIGHT * z, { color = m.X_COLOR, stroke_width = 6 })
  local j_hat = m.Vector(m.UP * z, { color = m.Y_COLOR, stroke_width = 6 })
  local basis_vectors = m.VGroup(i_hat, j_hat)
  local dots = U.get_dots(basis_vectors)
  local proj_dots = U.get_proj_dots(s, dots)
  local proj_lines = U.get_proj_lines(dots, proj_dots)
  local proj_basis = { C.get_vect_mob_projection(i_hat, s.u_hat), C.get_vect_mob_projection(j_hat, s.u_hat) }

  local question = m.TexText('Where do', C.hat('i'), 'and', C.hat('j'), 'land?', { arg_separator = ' ' })
  question[2]:set_color(m.X_COLOR)
  question[4]:set_color(m.Y_COLOR)
  question:add_background_rectangle()
  local matrix = m.Matrix({ { 'u_x', 'u_y' } })
  m.VGroup(question, matrix):arrange(m.DOWN):to_corner(m.UL, m.MED_SMALL_BUFF / 2)
  local matrix_rect = m.BackgroundRectangle(matrix)

  local i_label = m.Tex('\\hat{\\imath}')
  local j_label = m.Tex('\\hat{\\jmath}')
  local u_label = m.Tex('\\hat{\\textbf{u}}')
  for _, t in ipairs({ { i_label, i_hat, m.DR }, { j_label, j_hat, m.UL }, { u_label, s.u_hat, m.UP } }) do
    t[1]:set_color(t[2]:get_color())
    t[1]:scale(1.2)
    t[1]:next_to(t[2]:get_end(), t[3], m.MED_SMALL_BUFF / 2)
  end

  scene:play(m.Write(u_label, { run_time = 1 }))
  scene:play(m.ShowCreation(i_hat), m.ShowCreation(j_hat))
  scene:play(m.Write(i_label), m.Write(j_label), { run_time = 1 })
  scene:play(m.ShowCreation(proj_lines))
  scene:play(m.Write(question), m.FadeIn(matrix_rect), m.Write(matrix:get_brackets()), { run_time = 2 })
  local to_remove = { proj_lines }
  for i, vect in ipairs({ i_hat, j_hat }) do
    local mover = vect:copy()
    scene:play(m.Transform(mover, proj_basis[i]))
    to_remove[#to_remove + 1] = mover
  end
  scene:wait()
  C.fade_all(scene, to_remove)

  scene:section('Symmetry: i-hat lands on u_x', { source = 538 })
  local u_x = m.Tex('u_x'):set_color(s.u_hat:get_color())
  local u_y = m.Tex('u_y'):set_color(s.u_hat:get_color())
  local entries = matrix:get_entries()
  scene:remove(j_hat, j_label)
  show_symmetry(scene, s, i_hat, u_x, entries[1])
  scene:section('The same for j-hat', { source = 579 })
  scene:add(j_hat, j_label)
  scene:remove(i_hat, i_label)
  show_symmetry(scene, s, j_hat, u_y, entries[2])
end
