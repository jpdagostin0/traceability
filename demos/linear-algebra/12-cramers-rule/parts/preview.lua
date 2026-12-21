-- A still of TransformingAreasYCoord, the preview the video plays in the
-- teacher's screen during WhyLearnIt: the plane moved by A = [[2, -1],
-- [0, 1]], the output (4, 2) of the input (3, 2), the parallelogram on
-- A i-hat and the output with signed area det(A) y, and y = Area / det(A)
-- as a ratio of determinants. Built at full-frame size (14.22 by 8).
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local P = {}

-- The segment of the line through `p` along `d` inside the centred box
-- `w` by `h` (the frame by default), or nil.
local function clipped(p, d, w, h)
  local lo, hi = -math.huge, math.huge
  for k, half in ipairs({ (w or m.FRAME_WIDTH) / 2, (h or m.FRAME_HEIGHT) / 2 }) do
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

function P.still()
  local function f(x, y) return m.vec(2 * x - y, y, 0) end
  local grid = m.VGroup()
  for k = -16, 16 do
    for _, fam in ipairs({ { f(k, 0), f(0, 1) }, { f(0, k), f(1, 0) } }) do
      local a, b = clipped(fam[1], fam[2])
      if a then
        grid:add(m.Line(a, b, { color = k == 0 and m.WHITE or m.BLUE_D, stroke_width = k == 0 and 2 or 1.5 }))
      end
    end
  end
  local para = m.Polygon(f(0, 0), f(1, 0), f(4, 2), f(3, 2),
    { color = m.YELLOW, stroke_width = 2, fill_color = m.YELLOW, fill_opacity = 0.3 })
  local i_hat = m.Vector(f(1, 0), { color = m.GREEN })
  local j_hat = m.Vector(f(0, 1), { color = m.RED })
  local output = m.Vector(f(3, 2), { color = m.MAROON_B })
  local out_label = m.Matrix({ { 4 }, { 2 } }):scale(0.7)
  out_label:get_entries():set_color(m.MAROON_B)
  out_label:add_background_rectangle()
  out_label:next_to(output:get_end(), m.UP, m.SMALL_BUFF)

  local system = m.Tex('\\begin{bmatrix} \\textcolor{#83C167}{2} & \\textcolor{#FC6255}{-1} \\\\ '
    .. '\\textcolor{#83C167}{0} & \\textcolor{#FC6255}{1} \\end{bmatrix}'
    .. '\\begin{bmatrix} x \\\\ y \\end{bmatrix} = \\begin{bmatrix} 4 \\\\ 2 \\end{bmatrix}')
  system:to_corner(m.UL, 0.2)
  system:add_background_rectangle()
  local area = m.Tex('\\textcolor{#FFFF00}{\\text{Area}} = \\det(A)\\,\\textcolor{#FC6255}{y}')
  area:move_to(m.vec(1.6, 2, 0))
  area:add_background_rectangle()
  local arrow = m.Arrow(area:get_bottom(), para:get_center(), { color = m.WHITE, buff = 0.1 })
  local ratio = m.Tex('\\textcolor{#FC6255}{y} = \\frac{\\textcolor{#FFFF00}{\\text{Area}}}{\\det(A)} = '
    .. '\\frac{\\det\\left(\\begin{bmatrix} \\textcolor{#83C167}{2} & \\textcolor{#EC92AB}{4} \\\\ '
    .. '\\textcolor{#83C167}{0} & \\textcolor{#EC92AB}{2} \\end{bmatrix}\\right)}'
    .. '{\\det\\left(\\begin{bmatrix} \\textcolor{#83C167}{2} & \\textcolor{#FC6255}{-1} \\\\ '
    .. '\\textcolor{#83C167}{0} & \\textcolor{#FC6255}{1} \\end{bmatrix}\\right)}')
  ratio:to_corner(m.DL, 0.2)
  ratio:add_background_rectangle()
  return m.VGroup(m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0 }), grid, para,
    i_hat, j_hat, output, out_label, system, arrow, area, ratio)
end

--- The grid lines x = k and y = k moved by `f`, clipped to the centred box
--- `w` by `h`: BLUE_D lines, WHITE axes.
function P.grid(f, w, h)
  local grid = m.VGroup()
  for k = -16, 16 do
    for _, fam in ipairs({ { f(k, 0), f(0, 1) - f(0, 0) }, { f(0, k), f(1, 0) - f(0, 0) } }) do
      local a, b = clipped(fam[1], fam[2], w, h)
      if a then
        grid:add(m.Line(a, b, { color = k == 0 and m.WHITE or m.BLUE_D, stroke_width = k == 0 and 2 or 1.5 }))
      end
    end
  end
  return grid
end

-- Thumbnails of the prerequisite chapters (eola 5, 7 and 6), built for a
-- 4-unit-high screen: a picture of the chapter under its title words.
local function card(title_lines, picture)
  local words = m.VGroup()
  for _, s in ipairs(title_lines) do words:add(m.TexText(s, { font_size = 64 })) end
  words:arrange(m.DOWN, 0.1)
  words:to_edge(m.UP, 0.15)
  words:set_y(2 - 0.15 - words:get_height() / 2)
  words:set_x(0)
  words:add_background_rectangle()
  return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), picture, words)
end

function P.determinant_thumbnail()
  local function f(x, y) return m.vec(x + y, y * 0.8, 0) * 0.8 end
  local grid = P.grid(f, 7.11, 4)
  local square = m.Polygon(f(0, 0), f(1, 0), f(1, 1), f(0, 1),
    { color = m.YELLOW, stroke_width = 2, fill_color = m.YELLOW, fill_opacity = 0.6 })
  local i_hat = m.Vector(f(1, 0), { color = m.GREEN, stroke_width = 4 })
  local j_hat = m.Vector(f(0, 1), { color = m.RED, stroke_width = 4 })
  return card({ 'Determinant' }, m.VGroup(grid, square, i_hat, j_hat))
end

function P.dot_product_thumbnail()
  local grid = P.grid(function(x, y) return m.vec(x, y, 0) * 0.7 end, 7.11, 4)
  grid:set_stroke({ opacity = 0.4 })
  local dir = m.vec(4, 1, 0) / math.sqrt(17)
  local line = m.Line(dir * -3.4, dir * 3.4, { color = m.WHITE, stroke_width = 2 })
  local v = m.Vector(dir * 2.4, { color = m.YELLOW, stroke_width = 4 })
  local w = m.Vector(m.vec(1.4, -1.2, 0), { color = m.MAROON_B, stroke_width = 4 })
  return card({ 'Dot products', 'Duality' }, m.VGroup(grid, line, v, w))
end

function P.inverse_thumbnail()
  local grid = P.grid(function(x, y) return m.vec(x + 0.6 * y, 0.5 * x + y, 0) * 0.8 end, 7.11, 4)
  local i_hat = m.Vector(m.vec(0.8, 0.4, 0), { color = m.GREEN, stroke_width = 4 })
  local j_hat = m.Vector(m.vec(0.48, 0.8, 0), { color = m.RED, stroke_width = 4 })
  return card({ 'Inverse matrices', 'Rank', 'Null space' }, m.VGroup(grid, i_hat, j_hat))
end

return P
