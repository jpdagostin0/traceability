-- DefineTrueDerivative and SecantLineToTangentLine's helpers: the
-- difference quotient (s(t + dt) - s(t)) / dt as parts, its "dt -> 0"
-- brace, the boxed derivative definition, and the secant group (secant
-- line through t and t + dt, run dt, rise ds, two dots).
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local S = {}

--- The fraction (s(t + <dt>) - s(t)) / <dt>, parts `s(t+`, dt, `)-s(t)`,
--- bar, dt, the dts in yellow (DefineTrueDerivative.get_fraction).
function S.get_fraction(dt_string)
  local frac = m.Tex('{s(t+', dt_string, ')-s(t)', '\\over', dt_string .. '}')
  frac[2]:set_color(G.TIME_COLOR)
  frac[5]:set_color(G.TIME_COLOR)
  return frac
end

--- ds/dt(t) = in blue and yellow.
function S.lhs(arg)
  local lhs = m.Tex('{ds', '\\over', 'dt}', '(' .. (arg or 't') .. ')', '=')
  lhs[1]:set_color(G.DISTANCE_COLOR)
  lhs[3]:set_color(G.TIME_COLOR)
  return lhs
end

--- A brace under the fraction reading dt -> 0.
function S.get_brace_and_text(deriv_frac)
  local brace = m.Brace(deriv_frac, m.DOWN)
  local dt_to_zero = m.Tex('dt', '\\to 0')
  dt_to_zero[1]:set_color(G.TIME_COLOR)
  dt_to_zero:next_to(brace, m.DOWN)
  return brace, dt_to_zero
end

--- The boxed "Derivative" definition, scaled 0.7, its upper left at
--- `target_upper_left` (SecantLineToTangentLine.add_derivative_definition).
function S.derivative_definition(target_upper_left)
  local deriv_frac = S.get_fraction('dt')
  local lhs = S.lhs()
  lhs:next_to(deriv_frac, m.LEFT)
  local brace, text = S.get_brace_and_text(deriv_frac)
  local deriv_def = m.VGroup(lhs, deriv_frac, brace, text)
  local deriv_word = m.TexText('Derivative')
  deriv_word:next_to(deriv_def, m.UP, m.MED_LARGE_BUFF)
  deriv_def:add(deriv_word)
  local rect = m.Rectangle({ color = m.WHITE })
  rect:replace(deriv_def, nil, true)
  rect:scale(1.2)
  deriv_def:add(rect)
  deriv_def:scale(0.7)
  deriv_def:move_to(target_upper_left, m.UL)
  return deriv_def
end

--- The secant group at `curr_time` and `curr_time + dt` on `graph`: the
--- secant (green, `secant_line_length` long), the rise ds and run dt with
--- labels shrunk to fit them, and two dots (get_ds_dt_group).
function S.get_ds_dt_group(axes, graph, curr_time, dt, secant_line_length)
  local p1, p2 = axes:i2gp(curr_time, graph), axes:i2gp(curr_time + dt, graph)
  local dots = { m.Dot(p1):scale(0.5), m.Dot(p2):scale(0.5) }
  local dir = p2 - p1
  local len = math.sqrt(dir[1] ^ 2 + dir[2] ^ 2)
  local mid = (p1 + p2) / 2
  local half = dir * (secant_line_length / 2 / math.max(len, 1e-9))
  local secant_line = m.Line(mid - half, mid + half, { color = G.VELOCITY_COLOR })
  local interim = m.vec(p2[1], p1[2], 0)
  local dt_line = m.Line(p1, interim, { color = G.TIME_COLOR })
  local ds_line = m.Line(interim, p2, { color = G.DISTANCE_COLOR })
  local dt_tex = m.Tex('dt'):set_color(G.TIME_COLOR)
  local w = dt_line:get_width()
  if dt_tex:get_width() > w then dt_tex:scale(math.max(w, 1e-4) / dt_tex:get_width(), { about_point = dt_tex:get_top() }) end
  dt_tex:next_to(dt_line, m.DOWN, m.SMALL_BUFF)
  local ds_tex = m.Tex('ds'):set_color(G.DISTANCE_COLOR)
  local h = ds_line:get_height()
  if ds_tex:get_height() > h then ds_tex:scale(math.max(h, 1e-4) / ds_tex:get_height(), { about_point = ds_tex:get_left() }) end
  ds_tex:next_to(ds_line, m.RIGHT, m.SMALL_BUFF)
  return m.VGroup(secant_line, ds_line, dt_line, ds_tex, dt_tex, dots[1], dots[2])
end

--- Plays the secant group in: run and dot, rise and dot, then the secant.
function S.animate_ds_dt_group(scene, group)
  scene:play(m.Create(group[3]), m.Write(group[5]), m.Create(group[6]))
  scene:play(m.Create(group[2]), m.Write(group[4]), m.Create(group[7]))
  scene:play(m.Create(group[1]))
end

return S
