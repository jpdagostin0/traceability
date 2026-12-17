-- Small helpers for the chapter's scene (manim port workarounds).
--
-- Part of an adaptation of 3Blue1Brown's "How (and why) to raise e to the power of a matrix".
-- CC BY-NC-SA 4.0, see demos/LICENSE.

local m = require 'manim'

local H = {}

--- A bracketed matrix whose columns have their own colours. TeX `\color`
--- does not typeset in the port, so each column is its own Tex and the
--- brackets are drawn as lines.
function H.colmatrix(columns, colors, opts)
  opts = opts or {}
  local size = opts.font_size or 36
  local cols = m.VGroup()
  for k, col in ipairs(columns) do
    local cells = {}
    for _, v in ipairs(col) do cells[#cells + 1] = tostring(v) end
    cols:add(m.Tex('\\begin{matrix}' .. table.concat(cells, ' \\\\ ') .. '\\end{matrix}',
      { font_size = size, color = colors[k] or m.WHITE }))
  end
  cols:arrange(m.RIGHT, opts.buff or 0.3)
  local lo, hi = cols:get_bounds()
  local pad, arm = 0.1, 0.1
  local y0, y1 = lo[2] - pad, hi[2] + pad
  local x0, x1 = lo[1] - 0.12, hi[1] + 0.12
  local w = opts.stroke_width or 2.5
  local left = m.VMobject({ { x0 + arm, y1 }, { x0, y1 }, { x0, y0 }, { x0 + arm, y0 } },
    { color = m.WHITE, stroke_width = w })
  local right = m.VMobject({ { x1 - arm, y1 }, { x1, y1 }, { x1, y0 }, { x1 - arm, y0 } },
    { color = m.WHITE, stroke_width = w })
  return m.VGroup(left, cols, right)
end

--- A bracketed matrix with a colour per entry: `color_of(i, j)` for row i,
--- column j (white when it returns nil).
function H.grid(rows, color_of, opts)
  opts = opts or {}
  local columns, colors = {}, {}
  for j = 1, #rows[1] do
    local col = {}
    for i = 1, #rows do col[i] = rows[i][j] end
    columns[j] = col
  end
  local size = opts.font_size or 36
  local cols = m.VGroup()
  for j, col in ipairs(columns) do
    local cells = m.VGroup()
    for i, v in ipairs(col) do
      cells:add(m.Tex(tostring(v), { font_size = size, color = color_of(i, j) or m.WHITE }))
    end
    cells:arrange(m.DOWN, opts.row_buff or 0.25)
    cols:add(cells)
  end
  cols:arrange(m.RIGHT, opts.buff or 0.35)
  local lo, hi = cols:get_bounds()
  local pad, arm = 0.1, 0.1
  local y0, y1 = lo[2] - pad, hi[2] + pad
  local x0, x1 = lo[1] - 0.12, hi[1] + 0.12
  local w = opts.stroke_width or 2.5
  local left = m.VMobject({ { x0 + arm, y1 }, { x0, y1 }, { x0, y0 }, { x0 + arm, y0 } },
    { color = m.WHITE, stroke_width = w })
  local right = m.VMobject({ { x1 - arm, y1 }, { x1, y1 }, { x1, y0 }, { x1 - arm, y0 } },
    { color = m.WHITE, stroke_width = w })
  return m.VGroup(left, cols, right), cols
end

--- Pieces (mobjects or TeX strings) side by side on one line.
function H.row(pieces, opts)
  opts = opts or {}
  local g = m.VGroup()
  for _, p in ipairs(pieces) do
    if type(p) == 'string' then
      p = m.Tex(p, { font_size = opts.font_size or 36, color = opts.color })
    end
    g:add(p)
  end
  return g:arrange(m.RIGHT, opts.buff or 0.12)
end

--- A mobject on a dark box, for legibility over the grid.
--- Both draw above the grid: a BackgroundRectangle alone sits one z level
--- under its mobject, which is under the plane drawn later.
function H.boxed(mob, buff)
  local box = m.BackgroundRectangle(mob, { buff = buff or 0.15, fill_opacity = 0.85 })
  box:set_z_index(10)
  mob:set_z_index(11)
  return m.VGroup(box, mob)
end

--- Places `mob` at a corner (or edge) of the 4:3 area every view shows.
--- The text's figures are 4:3 while the frame is 16:9, so labels at the
--- frame's corners would be cut off there. `view` is { focus, zoom }.
function H.corner(mob, dir, view, buff)
  view = view or {}
  local z = view.zoom or 1
  local f = m.tovec(view.focus or m.ORIGIN)
  local hh = m.FRAME_HEIGHT / 2 / z
  local hw = hh * 4 / 3
  buff = (buff or 0.3) / z
  local x, y = f[1], f[2]
  if dir[1] > 0 then x = f[1] + hw - buff - mob:get_width() / 2 end
  if dir[1] < 0 then x = f[1] - hw + buff + mob:get_width() / 2 end
  if dir[2] > 0 then y = f[2] + hh - buff - mob:get_height() / 2 end
  if dir[2] < 0 then y = f[2] - hh + buff + mob:get_height() / 2 end
  return mob:move_to(m.vec(x, y, 0))
end

return H
