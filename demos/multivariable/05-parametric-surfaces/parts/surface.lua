-- Shared pieces of the parametric-surfaces port: the function
--   F(t, s) = (3 cos t + cos t cos s, 3 sin t + sin t cos s, sin s),
-- its column-vector TeX, the 3D axes and the camera views.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local sin, cos = math.sin, math.cos
local S = {}

-- The video's colours: t runs the blue circle, s the red one, values are
-- written in green.
-- The video's colours: formula and inputs white, values written in green,
-- the circle with s held constant dark red, the one with t held light blue.
S.T_COLOR, S.S_COLOR, S.VALUE_COLOR = m.RED_E, m.BLUE_A, m.GREEN
local HEX = { t = '#FFFFFF', s = '#FFFFFF', v = '#83C167' }

local function colored(hex, x) return '\\textcolor{' .. hex .. '}{' .. x .. '}' end
--- `t` (or a value standing for it) in the t colour.
function S.t(x) return colored(HEX.t, x or 't') end
--- `s` (or a value standing for it) in the s colour.
function S.s(x) return colored(HEX.s, x or 's') end
--- A worked-out value in green.
function S.v(x) return colored(HEX.v, x) end

--- The function itself.
function S.F(t, s)
  local w = 3 + cos(s)
  return { w * cos(t), w * sin(t), sin(s) }
end

--- The three components with `t` and `s` replaced by TeX `T` and `Sx`.
function S.entries(T, Sx)
  return {
    '3\\cos ' .. T .. ' + \\cos ' .. T .. '\\,\\cos ' .. Sx,
    '3\\sin ' .. T .. ' + \\sin ' .. T .. '\\,\\cos ' .. Sx,
    '\\sin ' .. Sx,
  }
end

--- `lhs =` and a column vector of TeX `entries`, fixed in frame, centred at
--- `at` and scaled by `scale`. `.lhs`, `.matrix`, `.rows[i]`.
function S.column(lhs, entries, opts)
  opts = opts or {}
  local mat = m.Matrix(entries, { element_alignment_corner = m.DOWN, v_buff = 0.85 })
  local eq = m.Tex(lhs, '=')
  local group = m.VGroup(eq, mat):arrange(m.RIGHT, 0.25)
  group.lhs, group.matrix = eq, mat
  group.rows = {}
  for i, row in ipairs(mat:get_mob_matrix()) do group.rows[i] = row[1] end
  if opts.scale then group:scale(opts.scale) end
  group:move_to(opts.at or m.ORIGIN)
  group:fix_in_frame()
  return group
end

--- The formula as the video writes it first: F(t, s) = (...).
function S.formula(opts)
  return S.column('f(' .. S.t() .. ', ' .. S.s() .. ')', S.entries(S.t(), S.s()), opts)
end

-- The formula's scale once the 3D graph is on screen (in the top-left
-- corner, with worked columns under it and notes in the top-right corner).
S.TOP_SCALE = 0.9

--- Puts fixed-in-frame `col` under the corner formula, left-aligned.
function S.under(col, formula)
  col:next_to(formula, m.DOWN, 0.3)
  col:align_to(formula, m.LEFT)
  return col
end

--- x, y and z axes with their letters.
function S.axes()
  local axes = m.ThreeDAxes({
    x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 }, z_range = { -2.5, 2.5, 1 },
    axis_config = { color = m.YELLOW },
  })
  local labels = m.VGroup(
    m.Tex('x', { font_size = 40, color = m.YELLOW }):move_to({ 5.5, 0, 0 }),
    m.Tex('y', { font_size = 40, color = m.YELLOW }):move_to({ 0, 5.5, 0 }),
    m.Tex('z', { font_size = 40, color = m.YELLOW }):move_to({ 0.45, 0, 2.6 })
  )
  return axes, labels
end

-- The 3D view of the graph, below the formula.
-- The video splits the screen: its grapher's 3D view in the left third, a
-- vertical rule, and the formula and the written work on the right.
S.PANEL_X = -3.3 -- where the 3D origin sits on screen
S.DIVIDER_X = -1.55
S.FORMULA_AT = { 1.75, 3.4, 0 }
S.GRAPH_VIEW = { phi = 72 * m.DEGREES, theta = -62 * m.DEGREES, zoom = 0.42, focus = { 0, 0, 0 } }
-- The 2D (top-down) view.
S.FLAT_VIEW = { phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } }

--- A copy of view `v` with `run_time` and extra fields.
--- `v` with `extra` on top; graph views keep the 3D origin in the left
--- panel (the focus shifted right along the screen's x).
function S.view(v, extra)
  local c = {}
  for k, x in pairs(v) do c[k] = x end
  for k, x in pairs(extra or {}) do c[k] = x end
  if c.phi ~= 0 then
    local right = m.vec(-math.sin(c.theta), math.cos(c.theta), 0)
    c.focus = m.vec(c.focus[1], c.focus[2], c.focus[3]) - right * (S.PANEL_X / c.zoom)
  end
  return c
end

--- The vertical rule between the 3D panel and the board.
function S.divider()
  local line = m.Line({ S.DIVIDER_X, -6, 0 }, { S.DIVIDER_X, 6, 0 }, { color = m.WHITE, stroke_width = 2 })
  line:fix_in_frame()
  return line
end

--- The torus as the video's grapher draws it: a blue checkerboard.
function S.checker_torus(res)
  return m.FacetedSurface(function(t, s) return S.F(t, s) end, {
    u_range = { 0, 2 * math.pi }, v_range = { 0, 2 * math.pi }, resolution = res or { 40, 20 },
    checkerboard_colors = { m.BLUE_C, m.BLUE_E }, stroke_width = 0,
  })
end

--- The curve of F with s held at `s0` (t from 0 to 2 pi), or t at `t0`.
function S.t_curve(s0, opts)
  return m.ParametricCurve(function(t) return S.F(t, s0) end,
    { t_range = { 0, 2 * math.pi }, samples = 96, color = (opts or {}).color or S.T_COLOR,
      stroke_width = (opts or {}).stroke_width or 5 })
end
function S.s_curve(t0, opts)
  return m.ParametricCurve(function(s) return S.F(t0, s) end,
    { t_range = { 0, 2 * math.pi }, samples = 64, color = (opts or {}).color or S.S_COLOR,
      stroke_width = (opts or {}).stroke_width or 5 })
end

--- A short HUD line of TeX (fixed in frame).
function S.note(...)
  local args = { ... }
  local opts = { font_size = 45 }
  local tex = m.Tex(unpack(args)):scale(opts.font_size / 48)
  tex:fix_in_frame()
  return tex
end

return S
