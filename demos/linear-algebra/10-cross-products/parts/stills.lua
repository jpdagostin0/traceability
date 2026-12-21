-- Stills of the chapters the video plays in its framed screens (LastVideo,
-- PrereqDeterminant, NextVideo): each is built at full-frame size (14.22 by
-- 8 units) and m.Screen fits it inside the screen.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

local function frame()
  return m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0 })
end

local function plane()
  local p = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -4, 4, 1 } })
  p:fade()
  return p
end

--- Chapter 9's projection picture: v = (4, 1), w = (2, -1) projected onto
--- the line through v.
function S.dot_products()
  local v, w = m.vec(4, 1, 0), m.vec(2, -1, 0)
  local line = m.Line(v * -2, v * 2, { color = m.WHITE, stroke_width = 2 })
  local v_vec = m.Vector(v, { color = C.V_COLOR })
  local w_vec = m.Vector(w, { color = C.W_COLOR })
  local proj = v * (m.dot(w, v) / m.dot(v, v))
  local drop = m.DashedLine(w, proj, { color = m.GREY })
  local shadow = m.Vector(proj, { color = C.W_COLOR, stroke_width = 6 })
  local v_label = m.Tex(C.vect_tex('v'), { color = C.V_COLOR }):next_to(v, m.RIGHT, m.SMALL_BUFF)
  local w_label = m.Tex(C.vect_tex('w'), { color = C.W_COLOR }):next_to(w, m.DOWN, m.SMALL_BUFF)
  local dot = m.Tex('\\begin{bmatrix} \\textcolor{#FFFF00}{4} \\\\ \\textcolor{#FFFF00}{1} \\end{bmatrix} \\cdot '
    .. '\\begin{bmatrix} \\textcolor{#EC92AB}{2} \\\\ \\textcolor{#EC92AB}{-1} \\end{bmatrix}')
  dot:to_corner(m.UL)
  dot:add_background_rectangle()
  return m.VGroup(frame(), plane(), line, drop, shadow, w_vec, v_vec, v_label, w_label, dot)
end

-- The segment of the line through `p` along `d` inside the frame (or nil).
local function clipped(p, d)
  local lo, hi = -math.huge, math.huge
  for k, half in ipairs({ m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2 }) do
    if math.abs(d[k]) < 1e-9 then
      if math.abs(p[k]) > half then return nil end
    else
      local a, b = (-half - p[k]) / d[k], (half - p[k]) / d[k]
      lo, hi = math.max(lo, math.min(a, b)), math.min(hi, math.max(a, b))
    end
  end
  if lo >= hi then return nil end
  return p + d * lo, p + d * hi
end

--- Chapter 6's determinant picture: the grid moved by [[3, 2], [0, 2]]
--- (drawn inside the frame), the unit square become a parallelogram of
--- area 6, shifted as the video's clip.
function S.determinant()
  local t = { { 3, 2 }, { 0, 2 } }
  local shift = m.vec(0, -0.6, 0)
  local function f(x, y) return m.vec(t[1][1] * x + t[1][2] * y, t[2][1] * x + t[2][2] * y, 0) + shift end
  local grid = m.VGroup()
  for k = -12, 12 do
    for _, fam in ipairs({ { f(k, 0), f(k, 1) - f(k, 0) }, { f(0, k), f(1, k) - f(0, k) } }) do
      local a, b = clipped(fam[1], fam[2])
      if a then
        local axis = k == 0
        grid:add(m.Line(a, b, { color = axis and m.WHITE or m.BLUE_D, stroke_width = axis and 2 or 2 }))
      end
    end
  end
  local i_hat = m.Vector(f(1, 0) - shift, { start = shift, color = m.X_COLOR })
  local j_hat = m.Vector(f(0, 1) - shift, { start = shift, color = m.Y_COLOR })
  local square = m.Polygon(f(0, 0), f(1, 0), f(1, 1), f(0, 1),
    { color = m.YELLOW, stroke_width = 2, fill_color = m.YELLOW, fill_opacity = 0.5 })
  local area = m.Tex('6 \\cdot A'):move_to(square)
  local matrix = m.Matrix(t):set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle()
  matrix:move_to(m.vec(-3.5, 1.6, 0))
  local title = m.TexText('The ', '``determinant\'\'', ' of a transformation')
  title:set_color_by_tex('determinant', m.YELLOW)
  title:add_background_rectangle()
  title:to_edge(m.UP, m.SMALL_BUFF)
  return m.VGroup(frame(), grid, square, i_hat, j_hat, area, matrix, title)
end

--- The next chapter's picture: space with u, w, their parallelogram and the
--- cross product, the words "Vector: p = v x w" in the corner.
function S.cross_products()
  local o = m.vec(1.8, -1.2, 0)
  local function axis(a, b)
    return m.Arrow(o + m.tovec(a), o + m.tovec(b), { buff = 0, color = m.YELLOW, stroke_width = 2,
      tip_length = 0.3 })
  end
  local axes = m.VGroup(axis({ -2.6, -0.8 }, { 2.4, 0.9 }), axis({ -1.4, 1.4 }, { 2.2, -1.2 }),
    axis({ 0, -2.6 }, { 0, 3.5 }))
  local u, w = m.vec(1.8, 0.35, 0), m.vec(-0.5, 1.5, 0)
  local parallelogram = m.Polygon(o, o + u, o + u + w, o + w)
  parallelogram:set_stroke(m.BLUE_E, 1):set_fill(m.BLUE_C, 0.5)
  local u_vec = m.Vector(u, { start = o, color = C.U_COLOR })
  local w_vec = m.Vector(w, { start = o, color = C.W_COLOR })
  local cross = m.Vector(m.vec(1.9, 1.6, 0), { start = o, color = C.P_COLOR })
  local words = m.Tex('\\text{Vector: }\\; \\textcolor{#FC6255}{' .. C.vect_tex('p') .. '} = '
    .. '\\textcolor{#FFFF00}{' .. C.vect_tex('v') .. '} \\times \\textcolor{#EC92AB}{' .. C.vect_tex('w') .. '}')
  words:to_corner(m.UL, m.SMALL_BUFF)
  return m.VGroup(frame(), axes, parallelogram, u_vec, w_vec, cross, words)
end

return S
