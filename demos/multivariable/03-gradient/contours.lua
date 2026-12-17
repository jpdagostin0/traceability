-- Level curves of a function on a rectangle, by marching squares.
--
-- Part of the "Gradient and directional derivatives" chapter
-- (CC BY-NC-SA 4.0, see demos/LICENSE).
--
--   local contours = require 'contours'
--   local grid = contours.grid(f, -2, 2, -2, 2, 60)
--   for _, curve in ipairs(contours.curves(grid, 0.5)) do ... end
--
-- Each curve is a list of { x, y } points; a closed curve repeats its first
-- point at the end.

local floor = math.floor

local M = {}

--- f sampled on an (n + 1) x (n + 1) lattice over [x0, x1] x [y0, y1].
function M.grid(f, x0, x1, y0, y1, n)
  local g = { n = n, xs = {}, ys = {}, v = {} }
  for i = 0, n do
    g.xs[i] = x0 + (x1 - x0) * i / n
    g.ys[i] = y0 + (y1 - y0) * i / n
  end
  for j = 0, n do
    g.v[j] = {}
    for i = 0, n do g.v[j][i] = f(g.xs[i], g.ys[j]) end
  end
  return g
end

-- Cell edges crossed by the level, by corner pattern (bit 1 bottom left,
-- 2 bottom right, 4 top right, 8 top left above the level): 0 bottom,
-- 1 right, 2 top, 3 left.
local CASES = {
  [1] = { 3, 0 }, [2] = { 0, 1 }, [3] = { 3, 1 }, [4] = { 1, 2 }, [5] = { 3, 0, 1, 2 },
  [6] = { 0, 2 }, [7] = { 3, 2 }, [8] = { 2, 3 }, [9] = { 0, 2 }, [10] = { 0, 1, 2, 3 },
  [11] = { 1, 2 }, [12] = { 1, 3 }, [13] = { 0, 1 }, [14] = { 0, 3 },
}

--- The level curves `f = level` of a grid from `M.grid`.
function M.curves(g, level)
  local n, xs, ys, v = g.n, g.xs, g.ys, g.v
  local point_of, segs, adj = {}, {}, {}
  -- Edge ids: the horizontal edge from lattice point (i, j) is 2k, the
  -- vertical one 2k + 1, with k = j (n + 1) + i.
  local function edge(i, j, side)
    if side == 0 then return 2 * (j * (n + 1) + i) end
    if side == 2 then return 2 * ((j + 1) * (n + 1) + i) end
    if side == 3 then return 2 * (j * (n + 1) + i) + 1 end
    return 2 * (j * (n + 1) + i + 1) + 1
  end
  local function crossing(id)
    local p = point_of[id]
    if p then return p end
    local k = floor(id / 2)
    local i, j = k % (n + 1), floor(k / (n + 1))
    local i2, j2 = i, j
    if id % 2 == 0 then i2 = i + 1 else j2 = j + 1 end
    local a, b = v[j][i], v[j2][i2]
    local t = (level - a) / (b - a)
    p = { xs[i] + (xs[i2] - xs[i]) * t, ys[j] + (ys[j2] - ys[j]) * t }
    point_of[id] = p
    return p
  end
  for j = 0, n - 1 do
    local row, up = v[j], v[j + 1]
    for i = 0, n - 1 do
      local c = (row[i] > level and 1 or 0) + (row[i + 1] > level and 2 or 0)
        + (up[i + 1] > level and 4 or 0) + (up[i] > level and 8 or 0)
      local sides = CASES[c]
      if sides then
        for s = 1, #sides, 2 do
          local e1, e2 = edge(i, j, sides[s]), edge(i, j, sides[s + 1])
          segs[#segs + 1] = { e1, e2 }
          adj[e1] = adj[e1] or {}
          adj[e2] = adj[e2] or {}
          table.insert(adj[e1], #segs)
          table.insert(adj[e2], #segs)
        end
      end
    end
  end
  local used, curves = {}, {}
  for s = 1, #segs do
    if not used[s] then
      used[s] = true
      local line = { segs[s][1], segs[s][2] }
      for _, front in ipairs({ true, false }) do
        while true do
          local e = front and line[#line] or line[1]
          local nxt
          for _, t in ipairs(adj[e]) do
            if not used[t] then nxt = t break end
          end
          if not nxt then break end
          used[nxt] = true
          local o = segs[nxt][1] == e and segs[nxt][2] or segs[nxt][1]
          if front then line[#line + 1] = o else table.insert(line, 1, o) end
        end
      end
      local pts = {}
      for k, id in ipairs(line) do pts[k] = crossing(id) end
      curves[#curves + 1] = pts
    end
  end
  return curves
end

return M
