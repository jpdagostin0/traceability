-- TwoDBodyWithManyTemperatures' body (_2019/diffyq/part2/heat_equation.py):
-- a square plate of 20 x 20 cells coloured by two_d_temp_func, and (for the
-- externally animated TwoDBodyWithManyTemperaturesGraph) the graph of that
-- temperature as a surface.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = {}
P.cells = 20

--- The plate's frame: `height` tall, centred at `center`; coordinates run
--- -5..5 across it, as the scene's axes matched to the body.
function P.new(center, height)
  local p = { center = m.tovec(center), height = height }
  p.unit = height / 10
  return p
end

function P.coords(p, point)
  return (point[1] - p.center[1]) / p.unit, (point[2] - p.center[2]) / p.unit
end

function P.temp(p, point, time)
  local x, y = P.coords(p, point)
  return C.two_d_temp_func(0.3 * x, 0.3 * y, time or 0)
end

--- The cells in manim's order (rows top to bottom, every other row
--- reversed) up to `count`, as at most two coloured surfaces.
function P.cells_up_to(p, count, time)
  local n, h = P.cells, p.height
  local cell = h / n
  local left, top = p.center[1] - h / 2, p.center[2] + h / 2
  local g = m.VGroup()
  local function rect(x0, x1, y0, y1, res)
    local s = m.Surface(function(u, v) return { u, v, 0.01 } end,
      { u_range = { x0, x1 }, v_range = { y0, y1 }, resolution = res, opacity = 1 })
    s:set_color_by_function(function(q) return C.temperature_to_color(P.temp(p, q, time)) end)
    g:add(s)
  end
  local rows = math.floor(count / n)
  if rows > 0 then rect(left, left + h, top - rows * cell, top, { n, rows }) end
  local rest = count - rows * n
  if rest > 0 and rows < n then
    local y0, y1 = top - (rows + 1) * cell, top - rows * cell
    if rows % 2 == 0 then rect(left, left + rest * cell, y0, y1, { rest, 1 })
    else rect(left + h - rest * cell, left + h, y0, y1, { rest, 1 }) end
  end
  return g
end

--- The centre of the `k`-th cell (1-based) in that order.
function P.cell_center(p, k)
  local n, h = P.cells, p.height
  local cell = h / n
  local row, col = math.floor((k - 1) / n), (k - 1) % n
  if row % 2 == 1 then col = n - 1 - col end
  return m.vec(p.center[1] - h / 2 + (col + 0.5) * cell, p.center[2] + h / 2 - (row + 0.5) * cell, 0)
end

--- The whole plate at `time`, finer than the cells.
function P.plate(p, time, res)
  local h = p.height
  local s = m.Surface(function(u, v) return { p.center[1] + u, p.center[2] + v, 0 } end,
    { u_range = { -h / 2, h / 2 }, v_range = { -h / 2, h / 2 }, resolution = res or 40, opacity = 1 })
  s:set_color_by_function(function(q) return C.temperature_to_color(P.temp(p, q, time)) end)
  return s
end

--- The temperature graph over the plate, drawn turned so a flat camera sees
--- it in perspective: tilted back by `tilt` and turned by `turn` about the
--- vertical, centred at `center`.
function P.graph(p, time, center, opts)
  opts = opts or {}
  local h, tilt, turn = p.height, opts.tilt or 60 * C.DEG, opts.turn or -30 * C.DEG
  local zs = opts.z_scale or 1.6
  local ct, st, cz, sz = math.cos(tilt), math.sin(tilt), math.cos(turn), math.sin(turn)
  local center_v = m.tovec(center)
  local function place(x, y, z)
    local x1, y1 = cz * x - sz * y, sz * x + cz * y
    return { center_v[1] + x1, center_v[2] + ct * y1 + st * z, center_v[3] - st * y1 + ct * z }
  end
  local scale = (opts.size or h) / h
  local s = m.Surface(function(u, v)
    local temp = P.temp(p, m.vec(p.center[1] + u, p.center[2] + v, 0), time)
    return place(u * scale, v * scale, zs * temp)
  end, { u_range = { -h / 2, h / 2 }, v_range = { -h / 2, h / 2 }, resolution = opts.resolution or 30, opacity = 1 })
  s:set_color_by_function(function(q)
    local z = ((q[2] - center_v[2]) * st + (q[3] - center_v[3]) * ct) / zs
    return C.temperature_to_color(z)
  end)
  return s
end

return P
