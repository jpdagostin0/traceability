-- RecapCircleSolution: a hard problem becomes a sum of many small values
-- 2 pi r dr, dr is both a factor and the spacing of the r values, smaller
-- dr gives a better approximation, and the sum approaches the area under
-- the graph of 2 pi r. TwoThingsToNotice (a TeacherStudentsScene) cuts in
-- as an overlay before the two things.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'
local G = require 'parts.graph-rectangles'

--- The approximation labels `~ 2 pi (r)(dr)` beside the visible rings.
local function approximations_for(rings, dR)
  local visible = {}
  for _, ring in ipairs(rings.submobjects) do
    if (ring.target.fill_opacity or 0) > 0 then visible[#visible + 1] = ring end
  end
  local labels = m.VGroup()
  for i, ring in ipairs(visible) do
    local radius = i == #visible and 3 - dR or dR * (i - 1)
    local label = m.Tex('\\approx', '2\\pi', '(' .. m.format_number(radius, dR < 0.1 and 2 or 1) .. ')',
      '(' .. m.format_number(dR, dR < 0.1 and 2 or 1) .. ')')
    label[3]:set_color(m.YELLOW)
    label[4]:set_color(m.GREEN)
    label:scale(0.75)
    label:next_to(ring.target, m.RIGHT)
    labels:add(label)
  end
  labels[labels:len()]:shift(m.UP + m.LEFT * 0.5)
  return labels, visible
end

return function(scene)
  scene:section('Recap: a sum of small values', { source = 419 })
  scene:clear()
  local g = G.setup()
  local s, axes = g.s, g.axes
  local dR = s.dR

  -- break_up_circle
  local rings = C.get_rings(s)
  rings:set_stroke(m.BLACK, 1)
  local ring_sum, draw_ring_sum_anims = G.get_ring_sum(s, rings)
  local integral_condition = m.VGroup(m.TexText('Hard problem'), m.Tex('\\Downarrow'),
    m.TexText('Sum of many \\\\ small values'))
  integral_condition:arrange(m.DOWN)
  integral_condition:scale(0.8)
  integral_condition:to_corner(m.UR)
  scene:add(rings, s.radius_group)
  scene:play(m.FadeIn(integral_condition, { lag_ratio = 0.5 }))
  scene:wait()
  draw_ring_sum_anims[#draw_ring_sum_anims + 1] = m.FadeOut(s.radius_group)
  scene:play(unpack(draw_ring_sum_anims))

  -- show_sum
  scene:section('Each ring is about 2 pi r dr', { source = 433 })
  local approximations, visible = approximations_for(rings, dR)
  local radial_lines = m.VGroup()
  for _, ring in ipairs(visible) do
    local line = m.Line(m.ORIGIN, m.RIGHT * (ring:get_width() / 2), { color = m.YELLOW })
    line:rotate(math.pi / 4, { about_point = m.ORIGIN })
    line:shift(ring:get_center())
    radial_lines:add(line)
  end
  local area_label = m.Tex('2\\pi', 'r', '\\, dr')
  area_label:set_color_by_tex('r', m.YELLOW, { substring = false })
  area_label:set_color_by_tex('dr', m.GREEN)
  area_label:next_to(approximations, m.RIGHT, 2 * m.LARGE_BUFF)
  local area_arrows = m.VGroup()
  for _, a in ipairs(approximations.submobjects) do
    area_arrows:add(m.Arrow(area_label:get_left(), a:get_right(), { color = m.WHITE }))
  end
  scene:play(m.Write(area_label))
  local anims = { m.Create(area_arrows), m.FadeIn(radial_lines) }
  for _, a in ipairs(approximations.submobjects) do
    anims[#anims + 1] = m.ReplacementTransform(area_label:copy(), m.VGroup(a[2], a[3], a[4]))
  end
  scene:play(unpack(anims))
  scene:wait()
  local approx_signs = m.VGroup()
  for _, a in ipairs(approximations.submobjects) do approx_signs:add(a[1]) end
  scene:play(m.Write(approx_signs))
  scene:wait()

  -- TwoThingsToNotice, over the recap.
  scene:section('Two things to notice', { source = 453 })
  local curtain = m.Rectangle({ width = m.FRAME_WIDTH + 1, height = m.FRAME_HEIGHT + 1, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  local staging = m.TeacherStudents(scene)
  local cut = m.VGroup(curtain, staging:get_pi_creatures())
  cut:set_z_index(200)
  scene:add(cut)
  local words = m.TexText('Two things to \\\\ note about', '$dr$')
  words:set_color_by_tex('dr', m.GREEN)
  local bubble = staging:teacher_says(words, { run_time = 1 })
  bubble:set_z_index(201)
  scene:wait(2)
  scene:remove(cut, bubble)

  -- dr_indicates_spacing
  scene:section('dr is the spacing', { source = 456 })
  local r_ticks = G.r_ticks(axes, dR)
  local index = math.floor(0.75 * r_ticks:len()) + 1
  local dr_brace = m.Brace(m.VGroup(r_ticks[index], r_ticks[index + 1]), m.UP)
  local dr = area_label:get_part_by_tex('dr')
  local dr_copy = dr:copy()
  local circle = m.Circle({ color = m.RED }):replace(dr, nil, true):scale(1.3)
  scene:play(m.Create(circle))
  scene:play(m.FadeOut(circle))
  scene:play(m.ReplacementTransform(dr:copy(), approximations[1][4], { run_time = 2, path_arc = math.pi / 2 }))
  scene:wait()
  scene:play(m.FadeIn(axes.x_axis))
  scene:play(m.Write(r_ticks, { run_time = 1 }))
  scene:wait()
  scene:play(m.GrowFromCenter(dr_brace), dr_copy:animate():next_to(dr_brace:copy(), m.UP))
  scene:wait()

  -- smaller_dr (transition_to_alt_config with dR = 0.05)
  scene:section('Smaller dr', { source = 466 })
  dR = 0.05
  local alt = C.get_rings(s, dR)
  alt:set_stroke(m.BLACK, 1)
  local alt_sum = G.get_ring_sum(s, alt)
  local alt_targets = m.VGroup()
  for _, ring in ipairs(alt.submobjects) do alt_targets:add(ring.target) end
  local alt_approximations = approximations_for(alt, dR)
  local alt_ticks = G.r_ticks(axes, dR)
  local alt_index = math.floor(0.75 * alt_ticks:len()) + 1
  local alt_brace = m.Brace(m.VGroup(alt_ticks[alt_index], alt_ticks[alt_index + 1]), m.UP)
  scene:play(m.Transform(rings, alt_targets), m.Transform(ring_sum.tex_mobs, alt_sum.tex_mobs),
    m.Transform(approximations, alt_approximations), m.Transform(r_ticks, alt_ticks),
    m.Transform(dr_brace, alt_brace), dr_copy:animate():next_to(alt_brace, m.UP), { run_time = 2 })
  scene:wait()

  -- show_riemann_sum
  scene:section('Rectangles under 2 pi r', { source = 472 })
  local graph = axes:get_graph(function(r) return 2 * math.pi * r end, { color = m.BLUE })
  local graph_label = axes:get_graph_label(graph, '2\\pi r', { x_val = 2.5, direction = m.UL })
  local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = dR })
  scene:play(m.Write(axes.y_axis, { run_time = 2 }), m.FadeOut(approximations), m.FadeOut(area_label),
    m.FadeOut(area_arrows), m.FadeOut(m.VGroup(dr_brace, dr_copy)), m.FadeOut(r_ticks), m.FadeOut(radial_lines))
  scene:play(m.ReplacementTransform(rings:copy(), rects, { run_time = 2, lag_ratio = 0.5 }))
  scene:add(axes.x_axis)
  scene:play(m.Create(graph))
  scene:play(m.Write(graph_label))
  scene:wait()

  -- limiting_riemann_sum
  scene:section('The sum approaches the area', { source = 482 })
  for n = 1, 3 do
    local thinner = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 1 / (10 * 2 ^ n),
      stroke_width = 1 / 2 ^ n, start_color = rects[1]:get_color(), end_color = rects[rects:len()]:get_color() })
    scene:play(m.Transform(rects, thinner, { lag_ratio = 0.5, run_time = 2 }))
    scene:add(graph)
    scene:wait()
  end

  -- full_precision
  scene:section('Area under a graph', { source = 499 })
  local words2 = m.TexText('Area under \\\\ a graph')
  local group = m.VGroup(m.Tex('\\Downarrow'), words2)
  group:arrange(m.DOWN)
  group:set_color(m.YELLOW)
  group:scale(0.8)
  group:next_to(integral_condition, m.DOWN)
  local arc = m.Arc({ start_angle = 2 * math.pi / 3, angle = 2 * math.pi / 3 })
  arc:scale(2)
  arc:add_tip()
  arc:add_tip({ at_start = true })
  local next_to_group = m.VGroup(integral_condition[1], words2)
  arc:set_height(next_to_group:get_height() - m.MED_LARGE_BUFF)
  arc:next_to(next_to_group, m.LEFT, m.SMALL_BUFF)
  scene:play(m.Write(group))
  scene:wait()
  scene:play(m.Create(arc))
  scene:wait()
end
