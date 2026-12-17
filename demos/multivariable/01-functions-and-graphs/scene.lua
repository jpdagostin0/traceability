-- Functions of two variables and their graphs
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Introduction to 3d graphs", "Contour plots"), drawing on
-- _2017/gradient.py and _2020/surface_play.py of github.com/3b1b/videos.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- f(x, y) = sin(x) cos(y) over the square [-3, 3]^2. An input point lifts
-- to the height f(x, y); all of them together make the graph. A vertical
-- plane slices it into a curve, a horizontal plane cuts out a level curve,
-- and the level curves drop onto a floor map below: the contour map, seen
-- at last from straight above.

local m = require 'manim'

local DEG = m.DEGREES
local sin, cos, floor = math.sin, math.cos, math.floor

local function f(x, y) return sin(x) * cos(y) end

local R = 3          -- the square of inputs is [-R, R]^2
local FLOOR = -2.2   -- height of the contour map below the graph

-- Level curves by marching squares on a grid of f's values; each curve is a
-- list of { x, y } points (closed curves repeat their first point).
local N = 60
local grid = { xs = {}, ys = {}, v = {} }
for i = 0, N do
  grid.xs[i] = -R + 2 * R * i / N
  grid.ys[i] = -R + 2 * R * i / N
end
for j = 0, N do
  grid.v[j] = {}
  for i = 0, N do grid.v[j][i] = f(grid.xs[i], grid.ys[j]) end
end

-- Edges of a cell crossed by the level, by corner pattern (a, b, c, d =
-- bottom left, bottom right, top right, top left): 0 bottom, 1 right, 2 top, 3 left.
local CASES = {
  [1] = { 3, 0 }, [2] = { 0, 1 }, [3] = { 3, 1 }, [4] = { 1, 2 }, [5] = { 3, 0, 1, 2 },
  [6] = { 0, 2 }, [7] = { 3, 2 }, [8] = { 2, 3 }, [9] = { 0, 2 }, [10] = { 0, 1, 2, 3 },
  [11] = { 1, 2 }, [12] = { 1, 3 }, [13] = { 0, 1 }, [14] = { 0, 3 },
}

local function level_curves(level)
  local xs, ys, v = grid.xs, grid.ys, grid.v
  local point_of, segs, adj = {}, {}, {}
  -- Edge ids: horizontal edge from (i, j) to (i + 1, j) is 2k, vertical edge
  -- from (i, j) to (i, j + 1) is 2k + 1, with k = j (N + 1) + i.
  local function edge(i, j, side)
    if side == 0 then return 2 * (j * (N + 1) + i) end
    if side == 2 then return 2 * ((j + 1) * (N + 1) + i) end
    if side == 3 then return 2 * (j * (N + 1) + i) + 1 end
    return 2 * (j * (N + 1) + i + 1) + 1
  end
  local function crossing(id)
    local p = point_of[id]
    if p then return p end
    local k = floor(id / 2)
    local i, j = k % (N + 1), floor(k / (N + 1))
    local i2, j2 = i, j
    if id % 2 == 0 then i2 = i + 1 else j2 = j + 1 end
    local a, b = v[j][i], v[j2][i2]
    local t = (level - a) / (b - a)
    p = { xs[i] + (xs[i2] - xs[i]) * t, ys[j] + (ys[j2] - ys[j]) * t }
    point_of[id] = p
    return p
  end
  for j = 0, N - 1 do
    local row, up = v[j], v[j + 1]
    for i = 0, N - 1 do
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

-- The level curves of `level` as paths at height `z` (default: the level).
local function level_paths(level, z, opts)
  local group = m.VGroup()
  for _, c in ipairs(level_curves(level)) do
    local pts = {}
    for k, p in ipairs(c) do pts[k] = { p[1], p[2], z or level } end
    if #pts >= 2 then group:add(m.VMobject(pts, opts)) end
  end
  return group
end

-- The scene.

local scene = m.ThreeDScene({ title = 'Functions of two variables' })
scene:set_camera_orientation({ phi = 66 * DEG, theta = -62 * DEG, zoom = 0.78, focus = { 0, 0, -0.7 } })

local axes = m.ThreeDAxes({
  x_range = { -R, R, 1 }, y_range = { -R, R, 1 }, z_range = { -1.6, 1.6, 1 },
  x_length = 2 * R, y_length = 2 * R, z_length = 3.2,
})
local labels = m.VGroup(
  m.Tex('x', { font_size = 40 }):move_to({ R + 0.45, 0, 0 }),
  m.Tex('y', { font_size = 40 }):move_to({ 0, R + 0.45, 0 }),
  m.Tex('z', { font_size = 40 }):move_to({ 0, 0, 1.95 })
)

local formula = m.Tex('f(x, y) = \\sin x \\, \\cos y', { font_size = 30 })
formula:move_to({ 0, 3.45, 0 })
scene:add_fixed_in_frame_mobjects(formula)

-- The square of inputs on the plane z = 0.
local input_grid = m.VGroup()
for k = -R, R do
  input_grid:add(m.Line({ k, -R, 0 }, { k, R, 0 }, { color = m.GREY_B, stroke_width = 1, stroke_opacity = 0.6 }))
  input_grid:add(m.Line({ -R, k, 0 }, { R, k, 0 }, { color = m.GREY_B, stroke_width = 1, stroke_opacity = 0.6 }))
end

scene:play(m.Create(axes), m.Write(labels), m.Write(formula), { run_time = 1.5 })
scene:play(m.Create(input_grid, { lag_ratio = 0.05, run_time = 1.5 }))

-- One input, lifted to its output.
local x0, y0 = 1, 0.5
local z0 = f(x0, y0)
local input_dot = m.Dot({ x0, y0, 0 }, { color = m.YELLOW, radius = 0.07 })
local lift = m.Line({ x0, y0, 0 }, { x0, y0, z0 }, { color = m.YELLOW, stroke_width = 3 })
local output_dot = m.Dot({ x0, y0, z0 }, { color = m.YELLOW, radius = 0.07 })
local input_label = m.Tex('(1,\\, 0.5)', { font_size = 32, color = m.YELLOW }):move_to({ x0 + 0.4, y0 - 1.0, 0 })
local output_label = m.Tex('f(1, 0.5) \\approx 0.74', { font_size = 32, color = m.YELLOW })
  :move_to({ x0 + 2.4, y0 - 0.3, z0 + 0.35 })

scene:play(m.GrowFromCenter(input_dot), m.Write(input_label))
scene:play(m.Create(lift), m.TransformFromCopy(input_dot, output_dot), { run_time = 1.2 })
scene:play(m.Write(output_label))
scene:wait(1)

-- Every input at once: pillars over a lattice, then the whole graph.
local pillars = m.VGroup()
for x = -R + 0.5, R - 0.5, 1 do
  for y = -R + 0.5, R - 0.5, 1 do
    local z = f(x, y)
    pillars:add(m.Line({ x, y, 0 }, { x, y, z }, { color = z >= 0 and m.BLUE_B or m.MAROON_B, stroke_width = 2 }))
  end
end
scene:play(m.FadeOut(input_label), m.FadeOut(output_label), m.Create(pillars, { lag_ratio = 0.02, run_time = 2 }))

local surface = m.Surface(function(u, v) return { u, v, f(u, v) } end, {
  u_range = { -R, R }, v_range = { -R, R }, resolution = { 48, 48 }, color = m.BLUE_E, opacity = 0.9,
})
local mesh = m.VGroup()
for k = 0, 12 do
  local c = -R + 2 * R * k / 12
  local along_x, along_y = {}, {}
  for s = 0, 48 do
    local t = -R + 2 * R * s / 48
    along_x[#along_x + 1] = { t, c, f(t, c) }
    along_y[#along_y + 1] = { c, t, f(c, t) }
  end
  mesh:add(m.VMobject(along_x, { color = m.BLUE_B, stroke_width = 1.4, stroke_opacity = 0.8 }))
  mesh:add(m.VMobject(along_y, { color = m.BLUE_B, stroke_width = 1.4, stroke_opacity = 0.8 }))
end
scene:play(m.Create(surface, { run_time = 2.5 }), m.FadeOut(pillars, { run_time = 2.5 }))
scene:play(m.Create(mesh, { lag_ratio = 0.03, run_time = 1.5 }), m.FadeOut(lift), m.FadeOut(input_dot), m.FadeOut(output_dot))
scene:move_camera({ phi = 62 * DEG, theta = -35 * DEG, run_time = 2 })

-- Slicing with the vertical plane y = c: the graph of x -> f(x, c).
local c = m.ValueTracker(-2.5)
local slice = m.always_redraw(function()
  local cv = c:get_value()
  local plane = m.Surface(function(u, v) return { u, cv, v } end, {
    u_range = { -R, R }, v_range = { -1.3, 1.3 }, resolution = { 1, 1 }, color = m.GREY_B, opacity = 0.18,
  })
  local pts = {}
  for s = 0, 72 do
    local x = -R + 2 * R * s / 72
    pts[#pts + 1] = { x, cv, f(x, cv) + 0.02 }
  end
  return m.VGroup(plane, m.VMobject(pts, { color = m.YELLOW, stroke_width = 7 }))
end)
local slice_label = m.Tex('y = c', { font_size = 28, color = m.YELLOW })
slice_label:move_to({ 0, 3.0, 0 })
slice_label:fix_in_frame()
scene:play(m.FadeIn(slice), m.Write(slice_label))
scene:play(m.ChangeValue(c, 0, { run_time = 3 }))
scene:wait(0.5)
scene:play(m.ChangeValue(c, 2.2, { run_time = 2.5 }))
scene:play(m.FadeOut(slice), m.FadeOut(slice_label))

-- Cutting with the horizontal plane z = h: a level curve, and its shadow below.
local h = m.ValueTracker(-0.85)
local floor_frame = m.Polygon({ -R, -R, FLOOR }, { R, -R, FLOOR }, { R, R, FLOOR }, { -R, R, FLOOR },
  { color = m.GREY_B, stroke_width = 1.5, fill_color = m.GREY_E, fill_opacity = 0.35 })
local cut = m.always_redraw(function()
  local hv = h:get_value()
  local plane = m.Surface(function(u, v) return { u, v, hv } end, {
    u_range = { -R, R }, v_range = { -R, R }, resolution = { 1, 1 }, color = m.GREY_B, opacity = 0.15,
  })
  return m.VGroup(plane,
    level_paths(hv, hv + 0.01, { color = m.YELLOW, stroke_width = 7 }),
    level_paths(hv, FLOOR, { color = m.YELLOW, stroke_width = 3 }))
end)
local cut_label = m.Tex('f(x, y) = h', { font_size = 28, color = m.YELLOW })
cut_label:move_to({ 0, 3.0, 0 })
cut_label:fix_in_frame()
scene:play(m.FadeIn(floor_frame), m.FadeIn(cut), m.Write(cut_label))
scene:play(m.ChangeValue(h, 0.85, { run_time = 4.5, rate_func = m.linear }))
scene:play(m.ChangeValue(h, 0.5, { run_time = 1 }))
scene:wait(0.5)
scene:play(m.FadeOut(cut), m.FadeOut(cut_label))

-- The contour map: equally spaced levels, drawn on the graph, dropped below.
local levels = { -0.8, -0.6, -0.4, -0.2, 0, 0.2, 0.4, 0.6, 0.8 }
local colors = m.color_gradient({ m.BLUE_E, m.TEAL, m.GREEN, m.YELLOW }, #levels)
local lifted, dropped = m.VGroup(), m.VGroup()
for k, lv in ipairs(levels) do
  lifted:add(level_paths(lv, lv + 0.01, { color = colors[k], stroke_width = 3.5 }))
  dropped:add(level_paths(lv, FLOOR, { color = colors[k], stroke_width = 3.5 }))
end
scene:play(m.Create(lifted, { lag_ratio = 0.1, run_time = 2 }))
scene:play(m.TransformFromCopy(lifted, dropped, { run_time = 2.5 }))
scene:wait(0.5)

-- From straight above, the floor is a map whose curves are the heights.
local map_label = m.Text('contour map of $f$', { font_size = 28 })
map_label:move_to({ 0, 3.0, 0 })
map_label:fix_in_frame()
scene:move_camera({
  phi = 1 * DEG, theta = -90 * DEG, zoom = 0.88, focus = { 0, 0.35, FLOOR }, run_time = 3,
  added_anims = { m.FadeOut(surface), m.FadeOut(mesh), m.FadeOut(lifted), m.FadeOut(axes), m.FadeOut(labels), m.FadeOut(input_grid) },
})
scene:play(m.Write(map_label))
scene:wait(2)

-- And back to the graph above its map.
scene:move_camera({
  phi = 64 * DEG, theta = -50 * DEG, zoom = 0.78, focus = { 0, 0, -0.7 }, run_time = 3,
  added_anims = { m.FadeIn(surface), m.FadeIn(mesh), m.FadeIn(axes), m.FadeIn(labels), m.FadeIn(input_grid), m.FadeOut(map_label) },
})
scene:begin_ambient_camera_rotation(0.15)
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()
