-- ApproximateOneRing: the circle of radius 3, ways to cut it up, rings, one
-- ring straightened into a near rectangle of width 2 pi r and thickness dr,
-- and thinner rings making the approximation better. Then
-- MoveForwardWithApproximation (a TeacherStudentsScene).
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'

local NUM_LINES = 24
local RING_INDEX_PROPORTION = 0.6
local RING_SHIFT = m.RIGHT * 6

return function(scene)
  scene:section('One ring', { source = 119 })
  scene:clear()
  local s = C.setup({ ring_colors = { m.BLUE, m.GREEN_E }, unwrapped_tip = m.RIGHT * 2 + m.UP * 0.5 })
  local pi_creature = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  scene:add(s.circle, s.radius_group, pi_creature)

  -- write_radius_three
  local three = m.Tex('3'):move_to(s.radius_label)
  scene:play(pi_creature:animate():look_at(s.circle), m.Transform(s.radius_label, three, { path_arc = math.pi }))
  scene:wait()

  -- try_to_understand_area
  scene:section('Cutting up the area', { source = 125 })
  local funcs = {
    function(a) return 1 - a end,
    function(a) return (0.5 - a) % 1 end,
    function(a) return (a + 0.4) % 1 end,
    function(a) return (a + 0.5) % 1 end,
  }
  local line_sets = {}
  for k, f in ipairs(funcs) do
    local lines = m.VGroup()
    for i = 0, NUM_LINES - 1 do
      local a = i / (NUM_LINES - 1)
      lines:add(m.Line(s.circle:point_from_proportion(a), s.circle:point_from_proportion(f(a)),
        { color = m.BLACK, stroke_width = 2 }))
    end
    line_sets[k] = lines
  end
  local lines = line_sets[1]
  scene:play(m.Create(lines, { run_time = 2, lag_ratio = 0.5 }), pi_creature:animate():change_mode('maybe'))
  scene:add(s.radius_group)
  scene:wait(2)
  for k = 2, #line_sets do
    scene:play(m.Transform(lines, line_sets[k]))
    scene:wait()
  end
  scene:wait()
  scene:play(m.FadeOut(lines))

  -- slice_into_rings
  scene:section('Concentric rings', { source = 136 })
  local rings = C.get_rings(s)
  rings:set_stroke(m.BLACK, 1)
  scene:play(m.FadeIn(rings, { lag_ratio = 0.5, run_time = 3 }), pi_creature:animate():change('pondering', s.circle))
  scene:add(s.radius_group)
  scene:wait(2)
  for _ = 1, 2 do
    scene:play(m.Rotate(rings, math.pi, { run_time = 2 }), pi_creature:animate():change_mode('happy'))
  end
  scene:wait(2)

  -- isolate_one_ring
  scene:section('Take one ring', { source = 150 })
  local index = math.floor(RING_INDEX_PROPORTION * rings:len()) + 1
  local original_ring = rings[index]
  local ring = original_ring:copy()
  local radius = m.Line(m.ORIGIN, m.RIGHT * ring.R, { color = m.WHITE }):rotate(math.pi / 4, { about_point = m.ORIGIN })
  local r_label = m.Tex('r'):next_to(radius:get_center(), m.UL, m.SMALL_BUFF)
  local area_q = m.TexText('Area', '?', { arg_separator = '', color = m.YELLOW })
  scene:play(ring:animate():shift(RING_SHIFT), original_ring:animate():set_fill(nil, 0.25))
  m.VGroup(radius, r_label):shift(ring:get_center())
  area_q:next_to(ring, m.RIGHT)
  scene:play(m.Create(radius))
  scene:play(m.Write(r_label))
  scene:wait()
  scene:play(m.Write(area_q))
  scene:wait()
  local flashes = {}
  for i = 1, rings:len() do
    local alpha = 0.85 * (i - 1) / (rings:len() - 1)
    flashes[#flashes + 1] = rings[i]:animate({ run_time = 3,
      rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.15) }):set_fill(m.YELLOW)
  end
  scene:play(unpack(flashes))
  scene:wait()
  pi_creature:change_mode('thinking')
  scene:wait()

  -- straighten_ring_out
  scene:section('Straighten it out', { source = 166 })
  local unwrapped = ring:copy()
  local trapezoid = m.TexText('Trapezoid?')
  local rectangle_ish = m.TexText('Rectangle-ish')
  for _, text in ipairs({ trapezoid, rectangle_ish }) do
    text:next_to(pi_creature:get_corner(m.UR), m.DR, m.MED_LARGE_BUFF)
  end
  local strip = C.unwrap_rings(scene, s, m.VGroup(unwrapped), { to_edge = m.RIGHT })[1]
  scene:wait()
  scene:play(m.Write(trapezoid))
  scene:wait()
  scene:play(trapezoid:animate():shift(m.DOWN))
  local strike = m.Line(trapezoid:get_left(), trapezoid:get_right(), { stroke_color = m.RED, stroke_width = 8 })
  scene:play(m.Write(rectangle_ish), m.Create(strike))
  scene:wait()
  scene:play(m.FadeOut(trapezoid), m.FadeOut(strike))

  -- approximate_as_rectangle
  scene:section('Approximate as a rectangle', { source = 180 })
  local top_brace = m.Brace(strip, m.UP)
  top_brace:scale(ring.R / (ring.R + s.dR))
  local side_brace = m.Brace(strip, m.LEFT)
  local width_label = m.Tex('2\\pi', 'r'):next_to(top_brace, m.UP, m.SMALL_BUFF)
  local dr_label = m.Tex('dr')
  local q_marks = m.Tex('???')
  local concrete_dr = m.Tex('=0.1')
  for _, mob in ipairs({ dr_label, q_marks, concrete_dr }) do mob:next_to(side_brace, m.LEFT, m.SMALL_BUFF) end
  dr_label:save_state()
  local alt_side_brace = side_brace:copy()
  alt_side_brace:move_to(m.ORIGIN, m.UR)
  alt_side_brace:rotate(-math.pi / 2)
  alt_side_brace:shift(original_ring:get_right())
  local alt_dr_label = dr_label:copy():next_to(alt_side_brace, m.UP, m.SMALL_BUFF)
  local approx = m.Tex('\\approx'):next_to(area_q:get_part_by_tex('Area'), m.RIGHT)
  local two_pi_r_dr = m.VGroup(width_label, dr_label):copy()
  two_pi_r_dr:generate_target()
  two_pi_r_dr.target:arrange(m.RIGHT, m.SMALL_BUFF, { aligned_edge = m.DOWN })
  two_pi_r_dr.target:next_to(approx, m.RIGHT, nil, m.DOWN)

  scene:play(m.GrowFromCenter(top_brace))
  scene:play(m.Write(width_label:get_part_by_tex('pi')),
    m.ReplacementTransform(r_label:copy(), width_label:get_part_by_tex('r', { substring = false })))
  scene:wait()
  scene:play(m.GrowFromCenter(side_brace), m.Write(q_marks))
  pi_creature:change_mode('confused')
  scene:wait()

  -- show_alternate_width (ReconfigurableScene): the rings and the strip
  -- with a different dr, and back.
  local function alternate(num_rings, run_time, back)
    local dR = s.radius / num_rings
    local alt_rings = C.get_rings(s, dR, { m.BLUE, m.GREEN_E })
    alt_rings:set_stroke(m.BLACK, 1)
    local alt_ring = C.get_ring(s, ring.R, dR, ring.fill_color)
    alt_ring:shift(RING_SHIFT)
    local alt_strip = C.get_unwrapped(s, alt_ring, m.RIGHT)
    local alt_side = m.Brace(alt_strip, m.LEFT)
    local saved = { rings:copy(), strip:copy(), side_brace:copy() }
    scene:play(m.Transform(rings, alt_rings), m.Transform(strip, alt_strip), m.Transform(side_brace, alt_side),
      q_marks:animate():next_to(alt_side, m.LEFT, m.SMALL_BUFF), { run_time = run_time or 1 })
    scene:wait()
    if back ~= false then
      scene:play(m.Transform(rings, saved[1]), m.Transform(strip, saved[2]), m.Transform(side_brace, saved[3]),
        q_marks:animate():next_to(saved[3], m.LEFT, m.SMALL_BUFF), { run_time = run_time or 1 })
    end
  end
  alternate(20)
  alternate(7)
  scene:play(m.ReplacementTransform(q_marks, dr_label))
  scene:play(m.ReplacementTransform(side_brace:copy(), alt_side_brace),
    m.ReplacementTransform(dr_label:copy(), alt_dr_label), { run_time = 2 })
  scene:wait()
  scene:play(dr_label:animate():next_to(concrete_dr:copy(), m.LEFT, m.SMALL_BUFF, m.DOWN),
    m.Write(concrete_dr, { run_time = 2 }), pi_creature:animate():change_mode('pondering'))
  scene:wait(2)
  scene:play(m.MoveToTarget(two_pi_r_dr), m.FadeIn(approx), area_q:get_part_by_tex('?'):animate():fade(1))
  scene:wait()
  scene:play(m.FadeOut(concrete_dr), m.Restore(dr_label))
  q_marks = dr_label
  alternate(40, 4, false)
  scene:wait(2)
  scene:play(pi_creature:animate():look_at(s.circle))
  scene:play(m.ApplyWave(rings, { amplitude = 0.1, run_time = 3 }))
  scene:wait(2)

  -- MoveForwardWithApproximation
  scene:section('Move forward with the approximation', { source = 233 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says(m.TexText('Move forward with \\\\', 'the', 'approximation', { arg_separator = ' ' }))
  staging:play_student_changes({ 'hesitant', 'erm', 'sassy' })
  scene:wait()
  local words = m.TexText('It gets better', '\\\\ for smaller ', '$dr$')
  words:set_color_by_tex('dr', m.BLUE)
  staging:teacher_says(words, { target_mode = 'shruggie' })
  scene:wait(3)
end
