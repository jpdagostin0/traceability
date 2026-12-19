-- GraphRectangles' setup and helpers (chapter1.py), shared with
-- RecapCircleSolution: the circle with radius label 3, GraphScene axes for
-- r against 2 pi r, the sum of rings, ticks at the values of r, rectangles
-- and the triangle's area formula.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'

local G = {
  num_rings_in_ring_sum_start = 3,
  tick_height = 0.2,
}

--- GraphRectangles.setup: the circle scene (radius label 3, the R saved)
--- and the axes, not yet shown.
function G.setup(config)
  local s = C.setup(config)
  local axes = m.GraphAxes({
    graph_origin = m.LEFT * 3.25 + m.DOWN * 2.5,
    x_min = 0, x_max = 4, x_axis_width = 7, x_labeled_nums = { 0, 1, 2, 3, 4 }, x_axis_label = '$r$',
    y_min = 0, y_max = 20, y_tick_frequency = 2.5, y_labeled_nums = { 5, 10, 15, 20 }, y_axis_label = '',
    exclude_zero_label = false,
  })
  s.radius_label:save_state()
  local three = m.Tex('3'):move_to(s.radius_label)
  s.radius_label:become(three)
  return { s = s, axes = axes }
end

--- get_ring_sum: the first rings, `+` signs, dots and the last ring
--- stacked down the left edge as targets; the middle rings shrink into the
--- dots. Returns the group (`.tex_mobs`) and the animations drawing it.
function G.get_ring_sum(s, rings)
  local arranged, tex_mobs = m.VGroup(), m.VGroup()
  for _, ring in ipairs(rings.submobjects) do
    ring:generate_target()
    ring.target:set_stroke(nil, 0)
  end
  for i = 1, G.num_rings_in_ring_sum_start do
    local plus = m.Tex('+')
    arranged:add(rings[i].target, plus)
    tex_mobs:add(plus)
  end
  local dots, plus = m.Tex('\\vdots'), m.Tex('+')
  arranged:add(dots, plus)
  tex_mobs:add(dots, plus)
  local last = rings[rings:len()]
  arranged:add(last.target)
  arranged:arrange(m.DOWN, m.SMALL_BUFF)
  arranged:set_height(m.FRAME_HEIGHT - 1)
  arranged:to_corner(m.DL, m.MED_SMALL_BUFF)
  for _, mob in ipairs(tex_mobs.submobjects) do mob:scale(0.7) end
  local middle = {}
  for i = G.num_rings_in_ring_sum_start + 1, rings:len() - 1 do middle[#middle + 1] = rings[i] end
  for k, ring in ipairs(middle) do
    local alpha = #middle > 1 and (k - 1) / (#middle - 1) or 0
    ring.target:set_fill(nil, 0)
    ring.target:move_to(dots:get_left() + (last.target:get_center() - dots:get_left()) * alpha)
  end
  local anims = { m.Write(tex_mobs) }
  for i, ring in ipairs(rings.submobjects) do
    local alpha = 0.2 * (i - 1) / (rings:len() - 1)
    anims[#anims + 1] = m.MoveToTarget(ring, { run_time = 3, path_arc = -math.pi / 3,
      rate_func = m.squish_rate_func(m.smooth, alpha, alpha + 0.8) })
  end
  local ring_sum = m.VGroup(rings, tex_mobs)
  ring_sum.tex_mobs = tex_mobs
  return ring_sum, anims
end

--- Yellow ticks on the x axis at r = 0, dr, ..., below 3.
function G.r_ticks(axes, dR)
  local ticks = m.VGroup()
  local n = math.floor(3 / dR + 0.5)
  for k = 0, n - 1 do
    local r = k * dR
    ticks:add(m.Line(axes:c2p(r, -G.tick_height), axes:c2p(r, G.tick_height), { color = m.YELLOW }))
  end
  return ticks
end

--- Rectangles of width `dx` under `graph` from 0 to 3, coloured like the
--- rings from first to last.
function G.rects(axes, graph, dx, rings, stroke_width)
  return axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = dx, stroke_width = stroke_width,
    start_color = rings[1]:get_color(), end_color = rings[rings:len()]:get_color() })
end

--- unwrap_rings_onto_graph's targets: a ring (or a copy) for every
--- rectangle, unrolled to the rectangle's width and 2 pi r tall, standing on
--- it; visible rings leave a ghost behind. Returns the rings and ghosts.
function G.ring_targets(scene, axes, rings, rects)
  local transformed, ghosts, used = m.VGroup(), m.VGroup(), {}
  for index = 0, rects:len() - 1 do
    local rect = rects[index + 1]
    local r = index * 0.1
    local proportion = index / rects:len()
    local ring = rings[math.floor(rings:len() * proportion ^ 0.6) + 1]
    if used[ring] then ring = ring:copy() end
    used[ring] = true
    transformed:add(ring)
    if (ring.fill_opacity or 0) > 0 then
      local ghost = ring:copy():set_fill(nil, 0.25)
      scene:add(ghost, ring)
      ghosts:add(ghost)
    end
    ring.rect = rect
    local half = math.max(2, #ring.points / 6)
    local pts = {}
    for i = 0, half - 1 do pts[#pts + 1] = { 0, -i / (half - 1), 0 } end
    for i = 0, half - 1 do pts[#pts + 1] = { 1, -1 + i / (half - 1), 0 } end
    local target = m.VMobject(pts, { closed = true })
    target:replace(rect, nil, true)
    target:stretch_to_fit_height(math.max(2 * math.pi * r, 1e-3))
    target:move_to(rect, m.DOWN)
    target:set_stroke(m.BLACK, 1)
    target:set_fill(ring:get_color(), 1)
    ring.target = target
    ring.original_ring = ring:copy()
  end
  return transformed, ghosts
end

--- get_area_formula: Area = 1/2 b h = 1/2 (R)(2 pi R) = pi R^2 on three
--- lines in the upper right, with `top_line`, `mid_line`, `bottom_line`.
function G.area_formula(R)
  local f = m.Tex('\\text{Area}', '&= \\frac{1}{2}', 'b', 'h', '\\\\ &=', '\\frac{1}{2}', '(' .. R .. ')',
    '(2\\pi \\cdot ' .. R .. ')', '\\\\ &=', '\\pi ', R, '^2')
  f:set_color_by_tex('b', m.GREEN, { substring = false })
  f:set_color_by_tex('h', m.RED, { substring = false })
  f:set_color_by_tex(R, m.GREEN)
  f:set_color_by_tex('(2\\pi ', m.RED)
  f:scale(0.8)
  f:to_corner(m.UR, m.MED_SMALL_BUFF)
  f.top_line = f:get(1, 4)
  f.mid_line = f:get(5, 8)
  f.bottom_line = f:get(9, 12)
  return f
end

return G
