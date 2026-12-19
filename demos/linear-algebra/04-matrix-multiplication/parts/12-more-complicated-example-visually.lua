-- MoreComplicatedExampleVisually: M1 with columns (1, 1) and (-2, 0), M2
-- with columns (0, 1) and (2, 0), each shown, then both in a row.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = {}

P.t_matrix1 = { { 1, 1 }, { -2, 0 } }
P.t_matrix2 = { { 0, 1 }, { 2, 0 } }

local function transpose(t) return { { t[1][1], t[2][1] }, { t[1][2], t[2][2] } } end

--- m1_mob, m2_mob (each a backing + matrix, with a braced `label`) and the
--- "?" composition, as in the original's get_matrices.
function P.get_matrices()
  local m1 = m.Matrix(transpose(P.t_matrix1))
  local m2 = m.Matrix(transpose(P.t_matrix2))
  local comp = m.Matrix({ { '?', '?' }, { '?', '?' } })
  m1:set_color(m.YELLOW)
  m2:set_color(m.PINK)
  comp:get_entries():set_color_by_gradient(m.YELLOW, m.PINK)
  local equals = m.Tex('=')
  equals:next_to(comp, m.LEFT)
  comp:add(equals)
  local m1_mob = m.VGroup(m.BackgroundRectangle(m1), m1)
  local m2_mob = m.VGroup(m.BackgroundRectangle(m2), m2)
  local comp_mob = m.VGroup(m.BackgroundRectangle(comp), comp)
  m1_mob.matrix, m2_mob.matrix, comp_mob.matrix, comp_mob.equals = m1, m2, comp, equals
  m.VGroup(m2_mob, m1_mob, comp_mob):arrange(m.RIGHT, 0.1):to_corner(m.UL):shift(m.DOWN)
  for i, mob in ipairs({ m1_mob, m2_mob }) do
    local brace = m.Brace(mob, m.UP)
    local text = m.Tex('M_' .. i)
    text:next_to(brace, m.UP)
    brace:add_background_rectangle()
    text:add_background_rectangle()
    brace:add(text)
    mob.label = brace
  end
  return m1_mob, m2_mob, comp_mob
end

local function inverse_t(t)
  local a, b, c, d = t[1][1], t[1][2], t[2][1], t[2][2]
  local det = a * d - b * c
  return { { d / det, -b / det }, { -c / det, a / det } }
end

function P.run(scene)
  scene:section('Another example', { source = 269 })
  local lt = C.lt(scene)
  local m1_mob, m2_mob, comp = P.get_matrices()

  scene:play(m.Write(m1_mob))
  lt:add_foreground_mobject(m1_mob)
  scene:wait()
  lt:apply_transposed_matrix(P.t_matrix1)
  scene:wait()
  scene:play(m.Write(m1_mob.label))
  lt:add_foreground_mobject(m1_mob.label)
  scene:wait()
  lt:apply_transposed_matrix(inverse_t(P.t_matrix1), { run_time = 0 })
  scene:wait()

  scene:section('M2', { source = 280 })
  scene:play(m.Write(m2_mob))
  lt:add_foreground_mobject(m2_mob)
  scene:wait()
  lt:apply_transposed_matrix(P.t_matrix2)
  scene:wait()
  scene:play(m.Write(m2_mob.label))
  lt:add_foreground_mobject(m2_mob.label)
  scene:wait()
  lt:apply_transposed_matrix(inverse_t(P.t_matrix2), { run_time = 0 })
  scene:wait()

  scene:section('M1 then M2', { source = 289 })
  for _, t in ipairs({ P.t_matrix1, P.t_matrix2 }) do lt:apply_transposed_matrix(t, { run_time = 1 }) end
  scene:play(m.Write(comp))
  lt:add_foreground_mobject(comp)
  scene:wait()
  scene:play(m.FadeOut(lt.background_plane), m.FadeOut(lt.plane), m.FadeOut(lt.i_hat), m.FadeOut(lt.j_hat))
  scene:wait()
end

return P
