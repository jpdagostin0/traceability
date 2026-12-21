-- Stills for what the video filled in during editing: the green-screen
-- thought bubble of GoPlay (a transformed grid with i-hat and j-hat) and the
-- next-video screen (a transformed 3D lattice, as chapter 5 shows it).
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local S = {}

--- The part of the line p + t d inside the box |x| <= hw, |y| <= hh, or nil.
local function clip(p, d, hw, hh)
  local t0, t1 = -math.huge, math.huge
  for k, half in ipairs({ hw, hh }) do
    local pk, dk = p[k], d[k]
    if math.abs(dk) < 1e-9 then
      if math.abs(pk) > half then return nil end
    else
      local a, b = (-half - pk) / dk, (half - pk) / dk
      if a > b then a, b = b, a end
      t0, t1 = math.max(t0, a), math.min(t1, b)
    end
  end
  if t1 <= t0 then return nil end
  return { p[1] + t0 * d[1], p[2] + t0 * d[2], 0 }, { p[1] + t1 * d[1], p[2] + t1 * d[2], 0 }
end

--- A transformed grid inside a `width` x `height` box centred on the origin:
--- grid lines through the images of integer points of i' and j' (a unit of
--- `unit`), with the moved i-hat (green) and j-hat (red).
function S.transformed_grid(width, height, i_vec, j_vec, unit, opts)
  opts = opts or {}
  local hw, hh = width / 2, height / 2
  local i = { i_vec[1] * unit, i_vec[2] * unit }
  local j = { j_vec[1] * unit, j_vec[2] * unit }
  local group = m.VGroup()
  for _, pair in ipairs({ { i, j }, { j, i } }) do
    local step, dir = pair[1], pair[2]
    for k = -24, 24 do
      local a, b
      if math.abs(dir[1]) + math.abs(dir[2]) > 1e-6 then a, b = clip({ k * step[1], k * step[2] }, dir, hw, hh) end
      if a then
        local axis = k == 0 and not opts.color
        group:add(m.Line(a, b, { color = axis and m.WHITE or (opts.color or m.BLUE_D),
          stroke_width = axis and 2 or 1.5, stroke_opacity = opts.opacity or 1 }))
      end
    end
  end
  if opts.lines_only then return group end
  group:add(m.Arrow(m.ORIGIN, { i[1], i[2], 0 }, { buff = 0, color = m.X_COLOR, stroke_width = 4 }))
  group:add(m.Arrow(m.ORIGIN, { j[1], j[2], 0 }, { buff = 0, color = m.Y_COLOR, stroke_width = 4 }))
  return group
end

--- A lattice of 3D grid lines through the matrix `rows` (rows-first),
--- projected obliquely and coloured by position, fitted to `height`.
function S.space_still(height, rows)
  rows = rows or { { 1, 0.5, 0.2 }, { -0.3, 1, 0.4 }, { 0.2, -0.2, 1 } }
  local theta, phi = -0.55, 1.05
  local function project(p)
    local q = {
      rows[1][1] * p[1] + rows[1][2] * p[2] + rows[1][3] * p[3],
      rows[2][1] * p[1] + rows[2][2] * p[2] + rows[2][3] * p[3],
      rows[3][1] * p[1] + rows[3][2] * p[2] + rows[3][3] * p[3],
    }
    local x = q[1] * math.cos(theta) - q[2] * math.sin(theta)
    local y = q[1] * math.sin(theta) + q[2] * math.cos(theta)
    return { x, y * math.cos(phi) + q[3] * math.sin(phi), 0 }
  end
  local colors = { m.RED, m.YELLOW, m.GREEN, m.BLUE, m.PURPLE }
  local group = m.VGroup()
  local n = 2
  for a = -n, n do
    for b = -n, n do
      local c = colors[a + n + 1]
      local c2 = colors[b + n + 1]
      group:add(m.Line(project({ -n, a, b }), project({ n, a, b }), { color = c2, stroke_width = 1.2, stroke_opacity = 0.8 }))
      group:add(m.Line(project({ a, -n, b }), project({ a, n, b }), { color = c, stroke_width = 1.2, stroke_opacity = 0.8 }))
      group:add(m.Line(project({ a, b, -n }), project({ a, b, n }), { color = c, stroke_width = 1.2, stroke_opacity = 0.8 }))
    end
  end
  for k, color in ipairs({ m.X_COLOR, m.Y_COLOR, m.BLUE }) do
    local e = { 0, 0, 0 }
    e[k] = 1
    group:add(m.Arrow(m.ORIGIN, project(e), { buff = 0, color = color, stroke_width = 4 }))
  end
  group:set_height(height)
  return group
end

--- A cut-in of MoreComplicatedExampleWithJustIHat/JHat (the video shows it
--- small at the lower right while "First here" is up): the plane with one
--- vector `v_coords`, carried by `t_matrix1` and then `t_matrix2`
--- (transposed: rows are where i-hat and j-hat land) as `tracker` goes 0 -> 1
--- -> 2. Returns the always_redraw mobject.
function S.inset(tracker, t_matrix1, t_matrix2, v_coords, v_color, opts)
  opts = opts or {}
  local width, height, unit = opts.width or 5.2, opts.height or 2.9, opts.unit or 0.36
  local center = opts.center or { m.FRAME_X_RADIUS - 0.1 - width / 2, -m.FRAME_Y_RADIUS + 0.1 + height / 2, 0 }
  local function apply(t, v) return { v[1] * t[1][1] + v[2] * t[2][1], v[1] * t[1][2] + v[2] * t[2][2] } end
  local function lerp(a, b, s) return { a[1] + (b[1] - a[1]) * s, a[2] + (b[2] - a[2]) * s } end
  local function images(v)
    local a = apply(t_matrix1, v)
    local b = apply(t_matrix2, a)
    local t = tracker:get_value()
    local s = m.smooth(math.min(math.max(t, 0), 1))
    if t <= 1 then return lerp(v, a, s) end
    return lerp(a, b, m.smooth(math.min(t - 1, 1)))
  end
  return m.always_redraw(function()
    local box = m.Rectangle({ width = width, height = height, stroke_color = m.GREY, stroke_width = 1,
      fill_color = m.BLACK, fill_opacity = 1 })
    local group = m.VGroup(box)
    local background = S.transformed_grid(width, height, { 1, 0 }, { 0, 1 }, unit, { lines_only = true, color = m.GREY, opacity = 0.4 })
    group:add(background)
    group:add(S.transformed_grid(width, height, images({ 1, 0 }), images({ 0, 1 }), unit, { lines_only = true }))
    local tip = images(v_coords)
    group:add(m.Arrow(m.ORIGIN, { tip[1] * unit, tip[2] * unit, 0 }, { buff = 0, color = v_color, stroke_width = 4 }))
    group:shift(center)
    return group
  end)
end

return S
