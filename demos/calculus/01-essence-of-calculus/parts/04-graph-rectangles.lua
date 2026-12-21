-- GraphRectangles: the rings as a sum of 2 pi r dr, the values of r on an
-- axis, the rings unwrapped into rectangles standing on it, the graph of
-- 2 pi r, thinner rectangles filling the triangle beneath it, its area
-- pi R squared, and the circle unwrapping into that triangle.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'
local G = require 'parts.graph-rectangles'

return function(scene)
  scene:section('Summing the rings', { source = 247 })
  scene:clear()
  local g = G.setup()
  local s, axes = g.s, g.axes

  -- draw_ring_sum
  local rings = C.get_rings(s)
  rings:set_stroke(m.BLACK, 1)
  local ring_sum, draw_ring_sum_anims = G.get_ring_sum(s, rings)
  local area_label = m.Tex('\\text{Area}', '\\approx', '2\\pi', 'r', '\\,dr')
  area_label:set_color_by_tex('r', m.YELLOW, { substring = false })
  area_label:next_to(ring_sum, m.RIGHT, nil, m.UP)
  local arrow_start = area_label:get_part_by_tex('Area'):get_corner(m.DL)
  local arrows = m.VGroup()
  for _, ring in ipairs(rings.submobjects) do
    if (ring.target.fill_opacity or 0) > 0 then
      local c = ring.target:get_center()
      local dir = arrow_start - c
      dir = dir / math.sqrt(dir[1] ^ 2 + dir[2] ^ 2)
      local edge = c + dir * (ring.target:get_width() / 2)
      arrows:add(m.Arrow(arrow_start, edge, { color = ring:copy():set_stroke(nil, 0):get_color() }))
    end
  end
  scene:add(rings, s.radius_group)
  scene:wait()
  draw_ring_sum_anims[#draw_ring_sum_anims + 1] = m.FadeOut(s.radius_group)
  scene:play(unpack(draw_ring_sum_anims))
  scene:play(m.Write(area_label, { run_time = 2 }))
  scene:play(m.Create(arrows))
  scene:wait()
  area_label:add(arrows)

  -- draw_r_values
  scene:section('Values of r', { source = 262 })
  local x_axis = axes.x_axis
  local values_of_r = m.TexText('Values of ', '$r$')
  values_of_r:set_color_by_tex('r', m.YELLOW)
  values_of_r:next_to(x_axis, m.UP, 2 * m.LARGE_BUFF, m.LEFT)
  local r_ticks = G.r_ticks(axes, 0.1)
  local function tick_arrow(tick)
    return m.Arrow(values_of_r:get_part_by_tex('r'):get_bottom(), tick:get_top(),
      { buff = m.SMALL_BUFF, color = m.YELLOW, tip_length = 0.15 })
  end
  local first_tick = r_ticks[1]:copy()
  local moving_arrow = tick_arrow(r_ticks[1])
  local dr_brace = m.Brace(m.VGroup(r_ticks[3], r_ticks[4]), m.DOWN)
  local dr_label = m.Tex('dr'):next_to(dr_brace, m.DOWN, m.SMALL_BUFF, m.LEFT)
  local dr_group = m.VGroup(dr_brace, dr_label)
  scene:play(m.FadeIn(values_of_r), m.FadeIn(x_axis))
  scene:play(m.Create(moving_arrow), m.Create(first_tick))
  scene:play(m.Indicate(rings[1]))
  scene:wait()
  scene:play(m.Transform(moving_arrow, tick_arrow(r_ticks[r_ticks:len()])),
    m.Create(r_ticks, { lag_ratio = 0.5 }), { run_time = 2 })
  scene:play(m.Indicate(rings[rings:len()]))
  scene:wait()
  scene:play(m.FadeIn(dr_group))
  scene:wait()
  scene:play(m.FadeOut(moving_arrow), m.FadeOut(values_of_r))
  scene:remove(first_tick)

  -- unwrap_rings_onto_graph
  scene:section('Rectangles on the r axis', { source = 282 })
  local graph = axes:get_graph(function(r) return 2 * math.pi * r end, { color = m.BLUE })
  local rects = G.rects(axes, graph, 0.1, rings)
  local transformed, ghosts = G.ring_targets(scene, axes, rings, rects)
  scene:play(m.MoveToTarget(transformed[3], { path_arc = -math.pi / 2, run_time = 2 }))
  scene:wait(2)
  local moves = {}
  for i, ring in ipairs(transformed.submobjects) do
    local alpha = 0.75 * (i - 1) / (transformed:len() - 1)
    moves[#moves + 1] = m.MoveToTarget(ring, { path_arc = -math.pi / 2, run_time = 4,
      rate_func = m.squish_rate_func(m.smooth, alpha, alpha + 0.25) })
  end
  scene:play(unpack(moves))
  scene:add(x_axis, area_label)
  scene:wait()

  -- The height of one rectangle.
  scene:section('The height of one rectangle', { source = 295 })
  local highlighted = transformed[7]:copy()
  local original_ring = transformed[7].original_ring
  original_ring:move_to(highlighted, m.RIGHT)
  original_ring:set_fill(nil, 1)
  highlighted:save_state()
  local side_brace = m.Brace(highlighted, m.RIGHT)
  local height_label = side_brace:get_tex('2\\pi', 'r')
  height_label:set_color_by_tex('r', m.YELLOW, { substring = false })
  scene:play(transformed:animate():set_fill(nil, 0.2))
  scene:add(highlighted, x_axis, area_label)
  scene:play(dr_group:animate():arrange(m.DOWN):next_to(highlighted, m.DOWN, m.SMALL_BUFF))
  scene:wait()
  scene:play(m.GrowFromCenter(side_brace), m.Write(height_label))
  scene:wait()
  scene:play(m.Transform(highlighted, original_ring))
  scene:wait()
  scene:play(m.Restore(highlighted))
  scene:wait()
  scene:play(transformed:animate():set_fill(nil, 1), m.FadeOut(side_brace), m.FadeOut(height_label))
  scene:remove(highlighted)
  scene:wait()

  -- Rescale.
  scene:section('Rescaling', { source = 309 })
  local rescale = {}
  for _, ring in ipairs(transformed.submobjects) do
    rescale[#rescale + 1] = ring:animate():replace(ring.rect, nil, true)
  end
  rescale[#rescale + 1] = m.Write(axes.y_axis)
  rescale[#rescale + 1] = m.FadeOut(area_label)
  scene:play(unpack(rescale))
  scene:remove(transformed)
  scene:add(rects, x_axis, r_ticks, dr_group)
  scene:wait()

  -- draw_graph
  scene:section('The graph of 2 pi r', { source = 323 })
  local graph_label = axes:get_graph_label(graph, '2\\pi r', { direction = m.UL, x_val = 2.5, buff = m.SMALL_BUFF })
  scene:play(m.Create(graph))
  scene:play(m.Write(graph_label))
  scene:wait()
  local flat = axes:get_graph(function() return 0 end)
  local flat_rects = G.rects(axes, flat, 0.1, rings)
  local dips = {}
  for i = 1, rects:len() do
    local alpha = 0.5 * (i - 1) / (rects:len() - 1)
    dips[#dips + 1] = m.Transform(rects[i], flat_rects[i], { run_time = 2,
      rate_func = m.squish_rate_func(function(t) return 0.1 * m.there_and_back(t) end, alpha, alpha + 0.5) })
  end
  scene:play(unpack(dips))
  scene:wait(2)

  -- point_out_approximation
  scene:section('Each rectangle approximates a ring', { source = 336 })
  local rect = rects[11]
  rect:generate_target()
  rect:save_state()
  local approximation = m.TexText('= Approximation'):scale(0.8)
  local group = m.VGroup(rect.target, approximation)
  group:arrange(m.RIGHT)
  group:to_edge(m.RIGHT)
  scene:play(m.MoveToTarget(rect), m.Write(approximation))
  scene:wait(2)
  scene:play(m.Restore(rect), m.FadeOut(approximation))
  scene:wait()

  -- let_dr_approah_zero
  scene:section('Smaller and smaller dr', { source = 351 })
  scene:play(m.FadeOut(r_ticks), m.FadeOut(dr_group))
  for n = 1, 4 do
    local thinner = G.rects(axes, graph, 1 / (10 * 2 ^ n), rings, 1 / 2 ^ n)
    scene:play(m.Transform(rects, thinner, { lag_ratio = 0.5, run_time = 2 }))
    scene:add(graph)
    scene:wait()
  end
  scene:play(m.ApplyWave(rects, { direction = m.RIGHT, run_time = 2 }))
  scene:wait()

  -- compute_area_under_graph
  scene:section('The area of the triangle', { source = 375 })
  local formula, formula_with_R = G.area_formula('3'), G.area_formula('R')
  local brace = m.Brace(rects, m.RIGHT)
  local height3 = brace:get_text('$2\\pi \\cdot 3$')
  local heightR = brace:get_text('$2\\pi \\cdot R$')
  local base_line = m.Line(axes:c2p(0, 0), axes:c2p(3, 0), { color = m.YELLOW })
  local fresh_rings = C.get_rings(s, 0.025)
  fresh_rings:set_stroke(nil, 0)
  s.radius_label:restore()
  m.VGroup(fresh_rings, s.radius_group):to_corner(m.UL, m.SMALL_BUFF)
  scene:play(m.Write(formula.top_line, { run_time = 2 }))
  scene:play(m.Flash(base_line:get_center(), { flash_radius = 1.6 }))
  scene:play(m.Create(base_line))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(height3))
  scene:wait()
  scene:play(m.Indicate(formula.top_line))
  scene:play(m.Write(formula.mid_line))
  scene:wait()
  scene:play(m.Write(formula.bottom_line))
  scene:wait(2)
  scene:play(m.FadeOut(ghosts), m.FadeOut(ring_sum.tex_mobs))
  scene:play(m.FadeIn(fresh_rings), m.FadeIn(s.radius_group))
  scene:wait()
  scene:play(m.Transform(formula, formula_with_R), m.Transform(height3, heightR))
  scene:wait(2)

  -- show_circle_unwrapping
  scene:section('The circle unwraps into the triangle', { source = 395 })
  fresh_rings:rotate(math.pi)
  local reversed = {}
  for i = fresh_rings:len(), 1, -1 do reversed[#reversed + 1] = fresh_rings[i] end
  fresh_rings.submobjects = reversed
  local ghost_rings = fresh_rings:copy():set_fill(nil, 0.25)
  scene:add(ghost_rings, fresh_rings, s.radius_group)
  local unwrapped = m.VGroup()
  for _, ring in ipairs(fresh_rings.submobjects) do unwrapped:add(C.get_unwrapped(s, ring, false)) end
  unwrapped:stretch_to_fit_height(1)
  unwrapped:stretch_to_fit_width(2)
  unwrapped:move_to(m.ORIGIN, m.DOWN)
  unwrapped:apply_points(function(x, y, z) return x - y, y, z end)
  unwrapped:rotate(math.pi / 2)
  unwrapped:replace(rects, nil, true)
  scene:play(rects:animate():fade(0.8))
  scene:play(m.Transform(fresh_rings, unwrapped, { run_time = 5, lag_ratio = 0.5 }))
  scene:add(s.radius_group)
  scene:wait()
end
