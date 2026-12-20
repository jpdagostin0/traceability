-- ScaleUpUHat: u-hat scaled by 3; its matrix takes i-hat and j-hat to three
-- times where they landed, so it projects and then scales by 3.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unit-numberline'

local S = {}

local function coords_matrix(a, b)
  local mat = m.Matrix({ a, b })
  mat:get_entries():set_color(m.YELLOW)
  mat:add_background_rectangle()
  return mat
end

function S.scale_u_hat(scene, s)
  local u_hat = s.u_hat
  u_hat.coords = coords_matrix('u_x', 'u_y')
  local new_u = m.Vector(u_hat:get_end() * s.scalar, { color = u_hat:get_color() })
  new_u.coords = coords_matrix(s.scalar .. 'u_x', s.scalar .. 'u_y')
  for _, v in ipairs({ u_hat, new_u }) do v.coords:next_to(v:get_end(), m.UL) end
  scene:play(m.Write(u_hat.coords))
  scene:play(m.Transform(u_hat, new_u), m.Transform(u_hat.coords, new_u.coords))
  scene:wait()
end

function S.show_matrix(scene, s)
  local matrix = m.Matrix({ { s.scalar .. 'u_x', s.scalar .. 'u_y' } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle()
  local brace = m.Brace(matrix)
  local words = m.TexText('Associated \\\\', 'transformation', { arg_separator = ' ' })
  words[2]:set_color(m.BLUE)
  words:add_background_rectangle()
  words:next_to(brace, m.DOWN, m.SMALL_BUFF)
  m.VGroup(matrix, brace, words):to_corner(m.UL)
  scene:play(m.Transform(s.u_hat.coords, matrix))
  scene:play(m.GrowFromCenter(brace), m.Write(words, { run_time = 2 }))
  scene:wait()
  s.matrix_words = words
end

function S.transform_basis_vectors(scene, s)
  local start_state = C.snapshot(scene)
  local bases = scene:get_basis_vectors()
  for i, char in ipairs({ 'x', 'y' }) do
    local b = bases[i]
    b.proj = C.get_vect_mob_projection(b, s.u_hat)
    b.proj_line = m.DashedLine(b:get_end(), b.proj:get_end(), { dash_length = 0.05 })
    b.proj.label = m.Tex('u_' .. char)
    b.proj.label:set_color(b:get_color())
    b.scaled_proj = m.Vector(b.proj:get_end() * s.scalar, { color = b:get_color() })
    b.scaled_proj:fade()
    b.scaled_proj.label = m.Tex(s.scalar .. 'u_' .. char)
    b.scaled_proj.label:set_color(b:get_color())
    for _, t in ipairs({ { b.proj, m.UP }, { b.scaled_proj, m.UL } }) do
      t[1].label:add_background_rectangle()
      t[1].label:next_to(t[1]:get_end(), t[2])
    end
  end
  scene:play(m.ShowCreation(bases[1]), m.ShowCreation(bases[2]))
  for i = 1, 2 do
    local b = bases[i]
    local mover = b:copy()
    scene:play(m.ShowCreation(b.proj_line))
    scene:play(m.Transform(mover, b.proj))
    scene:play(m.Write(b.proj.label))
    scene:wait()
    scene:play(m.Transform(mover, b.scaled_proj), m.Transform(b.proj.label, b.scaled_proj.label))
    scene:wait()
  end
  C.fade_all(scene, C.added_since(scene, start_state))
end

function S.transform_some_vector(scene, s)
  local words = m.TexText('Project \\\\', 'then scale', { arg_separator = ' ' })
  local project, then_scale = words[1], words[2]
  words:add_background_rectangle()
  words:move_to(s.matrix_words, m.UP)
  local v = m.Vector({ 3, -1 }, { color = m.MAROON_B })
  local proj = C.get_vect_mob_projection(v, s.u_hat)
  local proj_line = m.DashedLine(v:get_end(), proj:get_end(), { color = v:get_color() })
  local mover = v:copy()
  local scaled = m.Vector(proj:get_end() * s.scalar, { color = v:get_color() })
  scaled:fade()
  scene:play(m.ShowCreation(v))
  scene:play(m.Transform(s.matrix_words, words))
  scene:play(m.ShowCreation(proj_line))
  scene:play(m.Transform(mover, proj), project:animate():set_color(m.YELLOW))
  scene:wait()
  scene:play(m.Transform(mover, scaled), then_scale:animate():set_color(m.YELLOW))
  scene:wait()
end

--- The scene set up as ScaleUpUHat (tilt pi/6, scalar 3, no animated setup).
function S.setup(scene)
  local s = U.setup(scene, { animate_setup = false, tilt_angle = math.pi / 6 })
  s.scalar = 3
  return s
end

return S
