-- LabelRotatingVectors (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Six vectors in a row, frequencies 0, 1, -1, 2, -2, 3: each gets its
-- formula e^{n 2 pi i t} (one cycle per second for n = 1, the 2 pi is the
-- circumference), then a coefficient c_n sets its starting size and angle.
local m = require 'manim'
local C = require 'parts.common'
local cos, sin, PI, TAU = math.cos, math.sin, math.pi, 2 * math.pi

local P = {}

local LABEL_FREQS = { 0, 1, -1, 2, -2, 3 }

--- `get_exp_tex`: OldTex at 48, scaled 0.9.
local function exp_tex(n) return C.exp_tex(n, { font_size = 48 }):scale(0.9) end

--- `get_cn_label`: c_n (scaled 0.9) left of the exp label's 0.9 target, the
--- pair re-centred where the label was (the general one 1.3x about its top).
local function cn_label(n, f_exp)
  local target = f_exp:copy():scale(0.9)
  local term = C.cn_tex(n, { font_size = 48 }):scale(0.9)
  if type(n) == 'number' and n < 0 then
    -- manim squeezes negative subscripts to 0.17 wide: a smaller script
    -- keeps c_{-1}, c_{-2} inside their columns.
    term = m.Tex('{\\textcolor{' .. C.GREEN .. '}{c}}_{\\scriptscriptstyle\\textcolor{' .. C.YELLOW .. '}{' .. n .. '}}',
      { font_size = 43.2 })
  end
  term:next_to(target, m.LEFT, 0.06)
  local pair = m.VGroup(target, term):move_to(f_exp, m.DOWN)
  if type(n) == 'string' then pair:scale(1.3, { about_edge = m.UP }) end
  return term, target
end

--- LabelRotatingVectors' CONFIG on the common helper.
function P.new(scene, opts)
  local cfg = {
    n_vectors = 6, center_point = m.DOWN * 1.5, top_rect_height = 3, top_row_x_spacing = 1.9,
    top_row_center = m.UP * 3 + m.LEFT * 0.2, slow_factor = 0.1, max_circle_stroke_width = 1,
    top_row_copy_scale_factor = 0.6,
    plane_config = { unit_size = 1.75, x_min = -2.5, x_max = 2.5, y_min = -1.25, y_max = 1.25, axis_color = m.GREY_B },
  }
  for k, v in pairs(opts or {}) do cfg[k] = v end
  return C.new(scene, cfg)
end

--- `get_vector_in_plane_group`: vector `i` drawn from the plane's origin at
--- twice its size (as manim's `plane.n2p(2 * coefficient)`), with its circle.
function P.vector_in_plane(fc, vectors, i, opts)
  opts = opts or {}
  local plane = fc.plane
  local scale = opts.scale or 2
  local origin = plane:n2p(0)
  local unit = plane:n2p(1)[1] - origin[1]
  local v = vectors:get_vector_copy(i, origin, { scale = scale * unit, stroke_width = 6 })
  local c = fc:get_circle(vectors, i, { center = origin, scale = scale * unit, color = fc.colors[(i - 1) % 4 + 1],
    stroke_width = 1 })
  return m.VGroup(v, c)
end

function P.run(scene)
  scene:section('Labeling the rotating vectors', { source = 858 })
  scene:clear()
  local fc = P.new(scene)
  C.setup_plane(fc)
  local plane = fc.plane

  -- setup_top_row: six vectors of length 0.5 in a row (the chain itself is
  -- only used through the row).
  local half = {}
  for i = 1, 6 do half[i] = 0.5 end
  local vectors = fc:get_rotating_vectors({ freqs = LABEL_FREQS, coefficients = half })
  local circles = fc:get_circles(vectors)
  local row = C.get_top_row(fc, vectors, circles)
  row:shift(m.DOWN * 0.5 + m.RIGHT * 0.25)
  local labels = row.labels
  labels:to_edge(m.UP, m.MED_SMALL_BUFF)
  local freq_label = m.TexText('Frequencies:'):to_edge(m.LEFT, m.MED_SMALL_BUFF)
  freq_label:set_y(labels:get_y())
  m.VGroup(freq_label, labels):set_color(m.YELLOW)
  -- The row copies were placed before the shift: re-place them.
  local shift = m.DOWN * 0.5 + m.RIGHT * 0.25
  for _, mob in ipairs(row.vectors.submobjects) do mob.center_point = mob.center_point + shift end
  local rv, rc = m.VGroup(), m.VGroup()
  for i = 1, 6 do
    local center = row.vectors[i].center_point
    rv:add(vectors:get_vector_copy(i, center, { scale = fc.top_row_copy_scale_factor }))
    rc:add(fc:get_circle(vectors, i, { center = center, scale = fc.top_row_copy_scale_factor,
      color = fc.colors[(i - 1) % 4 + 1], stroke_width = 1 }))
    rc[i].center_point = center
  end
  scene:add(rv, rc, row.dots, freq_label, labels)

  -- ask_about_labels
  -- SMALL_BUFF (manim: MED_SMALL_BUFF) keeps a gap before c_{-2} in MathJax's wider glyphs.
  local formulas = m.TexText('Formulas:')
  formulas:next_to(rc, m.DOWN)
  formulas:to_edge(m.LEFT, m.SMALL_BUFF)
  local q_marks = m.VGroup()
  for i = 1, 6 do q_marks:add(m.Tex('??'):next_to(rc[i].center_point + m.DOWN * 0.6, m.DOWN)) end
  formulas:set_y(q_marks:get_y())
  scene:play(m.FadeIn(formulas, { shift = m.DOWN }))
  local qa = {}
  for i = 1, 6 do qa[i] = m.FadeIn(q_marks[i], { shift = m.UP }) end
  qa[#qa + 1] = { lag_ratio = 0.2, run_time = 3 }
  scene:play(m.LaggedStart(unpack(qa)))
  scene:wait(3)

  -- initialize_at_one
  scene:section('Each starts at the number 1', { source = 865 })
  fc.vector_clock:suspend_updating()
  scene:play(fc.vector_clock:animate_to(0), { run_time = 2 })
  local zero_vect = m.Arrow(rc[1].center_point, rc[1].center_point + m.RIGHT * 0.3, { buff = 0 })
  local one_label = m.Tex('1'):move_to(q_marks[1])
  scene:play(zero_vect:animate():put_start_and_end_on(plane:n2p(0), plane:n2p(1)))
  fc.vector_clock:resume_updating()
  scene:wait()
  scene:play(m.FadeOut(q_marks[1], { shift = m.UP }), m.FadeIn(one_label, { shift = m.DOWN }))
  scene:wait(3)

  -- show_complex_exponents: vector 1
  scene:section('One cycle per second', { source = 873 })
  local v1_rect = m.SurroundingRectangle(m.VGroup(rc[2], q_marks[2], labels[2]), { color = m.GREY, stroke_width = 2 })
  local f_exp = {}
  f_exp[1] = exp_tex(1):move_to(q_marks[2], m.DOWN)
  scene:play(m.FadeOut(zero_vect), m.FadeIn(v1_rect))
  local vg1 = P.vector_in_plane(fc, vectors, 2)
  scene:play(m.FadeIn(vg1))
  local function cps(n)
    local word = n == 1 and 'cycle' or 'cycles'
    return m.Tex('{\\textcolor{' .. C.YELLOW .. '}{' .. n .. '}}\\,\\frac{\\text{' .. word .. '}}{\\text{second}}')
      :next_to(plane:n2p(2), m.UR)
  end
  local cps1 = cps(1)
  scene:play(m.FadeIn(cps1, { shift = m.DOWN }))
  scene:wait(1)
  scene:play(m.FadeOut(q_marks[2], { shift = m.UP }), m.FadeIn(f_exp[1], { shift = m.DOWN }))
  scene:wait(2)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(f_exp[1])))
  local arc = m.ValueTracker(0)
  local unit = plane:n2p(1)[1] - plane:n2p(0)[1]
  local arc_copy = m.always_redraw(function()
    local a = arc:get_value()
    local pts = {}
    local n = math.max(2, math.floor(a / TAU * 64))
    for k = 0, n do
      local u = a * k / n
      pts[#pts + 1] = plane:n2p(0) + m.vec(cos(u), sin(u), 0) * unit
    end
    local g = m.VGroup(m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 }))
    g:add(m.DecimalNumber(a, { num_decimal_places = 3 }):scale(0.8):next_to(pts[#pts], m.UR, m.SMALL_BUFF))
    return g
  end)
  scene:add(arc_copy)
  scene:play(m.ChangeValue(arc, TAU), { run_time = 3 })
  scene:wait()
  scene:play(m.FadeOut(arc_copy))
  scene:section('Slowed down by a factor of ten', { source = 887 })
  scene:wait(7)
  local rect_to = v1_rect:copy():move_to(rc[3].center_point):set_y(v1_rect:get_y())
  scene:play(m.Transform(v1_rect, rect_to), m.FadeOut(vg1), m.FadeOut(cps1))

  -- Vector -1
  scene:section('The other direction', { source = 895 })
  local vgm1 = P.vector_in_plane(fc, vectors, 3)
  local cpsm1 = cps(-1)
  f_exp[2] = exp_tex(-1):move_to(q_marks[3], m.DOWN)
  scene:play(m.FadeIn(vgm1), m.FadeInFromDown(cpsm1))
  scene:wait(2)
  scene:play(m.FadeOut(q_marks[3], { shift = m.UP }), m.FadeInFromDown(f_exp[2]), v1_rect:animate():stretch(1.4, 1))
  scene:wait(4)
  local rect_to2 = v1_rect:copy():move_to(rc[4].center_point):set_y(v1_rect:get_y())
  scene:play(m.Transform(v1_rect, rect_to2), m.FadeOut(vgm1), m.FadeOut(cpsm1))

  -- Vector 2
  scene:section('Two rotations per second', { source = 904 })
  local vg2 = P.vector_in_plane(fc, vectors, 4)
  local cps2 = cps(2)
  f_exp[3] = exp_tex(2):move_to(q_marks[4], m.DOWN)
  scene:play(m.FadeIn(vg2), m.FadeInFromDown(cps2))
  scene:wait()
  scene:play(m.FadeOut(q_marks[4], { shift = m.UP }), m.FadeInFromDown(f_exp[3]))
  scene:wait(2)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(f_exp[3])))
  arc:set_value(0)
  scene:add(arc_copy)
  scene:play(m.ChangeValue(arc, 2 * TAU), { run_time = 5 })
  scene:wait(2)
  scene:play(m.FadeOut(arc_copy))
  scene:play(m.FadeOut(vg2), m.FadeOut(cps2), m.FadeOut(v1_rect))

  -- Show all formulas
  scene:section('All integers, positive and negative', { source = 920 })
  local fm2 = exp_tex(-2):move_to(q_marks[5], m.DOWN)
  local f3 = exp_tex(3):move_to(q_marks[6], m.DOWN)
  local f1_new = exp_tex(1):move_to(q_marks[2], m.DOWN)
  local f0 = exp_tex(0):move_to(q_marks[1], m.DOWN)
  local f_general = exp_tex('n'):next_to(formulas, m.DOWN)
  local v_lines = m.VGroup()
  local xs = {}
  for i = 1, 6 do xs[i] = rc[i].center_point[1] end
  table.sort(xs)
  for i = 1, 5 do
    v_lines:add(m.DashedLine(m.vec((xs[i] + xs[i + 1]) / 2, 3.5, 0), m.vec((xs[i] + xs[i + 1]) / 2, 0.5, 0),
      { stroke_width = 1 }))
  end
  scene:play(m.FadeOut(m.VGroup(q_marks[5], q_marks[6])), m.FadeOut(f_exp[1]), m.FadeIn(f1_new), m.FadeInFromDown(fm2),
    m.FadeInFromDown(f3), m.FadeIn(v_lines, { lag_ratio = 0.2 }))
  scene:play(m.FadeIn(f_general, { shift = m.UP }))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(f_general)))
  scene:wait(3)
  scene:play(m.FadeOut(one_label, { shift = m.UP }), m.TransformFromCopy(f_general, f0))
  scene:wait(5)
  local f_labels = { f0, f1_new, f_exp[2], f_exp[3], fm2, f3 }

  -- tweak_initial_states
  scene:section('A complex constant for each', { source = 940 })
  local cn_terms = m.VGroup()
  local moves = {}
  for i, n in ipairs(LABEL_FREQS) do
    local term, target = cn_label(n, f_labels[i])
    cn_terms:add(term)
    moves[i] = m.Transform(f_labels[i], target)
  end
  local cn_general, general_target = cn_label('n', f_general)
  local new_coefs = {
    { 0.5, 0 }, m.complex_polar(1, TAU / 8), m.complex_polar(0.7, -TAU / 8), m.complex_polar(0.6, TAU / 3),
    m.complex_polar(1.1, -TAU / 12), m.complex_polar(0.3, TAU / 12),
  }
  local scaled = {}
  for i, c in ipairs(new_coefs) do scaled[i] = { 0.5 * c[1], 0.5 * c[2] } end
  fc.vector_clock:suspend_updating()
  scene:play(fc.vector_clock:animate_to(math.floor(fc.vector_clock:get_value())))
  local fades = { m.FadeInFromDown(cn_general) }
  for i = 1, 6 do fades[#fades + 1] = m.FadeInFromDown(cn_terms[i]) end
  local shifts = { m.Transform(f_general, general_target) }
  for i = 1, 6 do shifts[#shifts + 1] = moves[i] end
  scene:play(m.LaggedStart(unpack(shifts)), m.LaggedStart(unpack(fades)), vectors:animate_coefficients(scaled),
    { run_time = 2 })
  scene:wait()
  local flashes = {}
  for i = 1, 6 do
    flashes[i] = m.ShowCreationThenDestruction(m.SurroundingRectangle(cn_terms[i], { buff = 0.05, stroke_width = 2 }))
  end
  flashes[#flashes + 1] = { lag_ratio = 0.05 }
  scene:play(m.LaggedStart(unpack(flashes)))

  -- constant_examples: c0
  scene:section('c0 = 0.5', { source = 953 })
  local c0_brace = m.Brace(cn_terms[1], m.DOWN, { buff = m.SMALL_BUFF })
  local c0_label = m.Tex('0.5'):next_to(c0_brace, m.DOWN, m.SMALL_BUFF):add_background_rectangle()
  local vip0 = P.vector_in_plane(fc, vectors, 1)
  scene:play(m.FadeIn(vip0))
  scene:wait()
  scene:play(m.GrowFromCenter(c0_brace), m.GrowFromCenter(c0_label))
  scene:wait(2)
  scene:play(m.FadeOut(c0_brace), m.FadeOut(c0_label), m.FadeOut(vip0))

  -- c1 term
  scene:section('c1 rotates and scales', { source = 962 })
  local c1_brace = m.Brace(cn_terms[2], m.DOWN, { buff = m.SMALL_BUFF })
  local c1_label = m.Tex('e^{(\\pi / 4)i}'):next_to(c1_brace, m.DOWN, m.SMALL_BUFF)
  local approx = m.Tex('\\approx'):next_to(c1_label, m.RIGHT, m.MED_SMALL_BUFF)
  local c1_dec = m.Tex('0.707 + 0.707i'):next_to(approx, m.RIGHT, m.MED_SMALL_BUFF)
  local c1_dec2 = m.Tex('0.212 + 0.212i'):move_to(c1_dec, m.LEFT)
  local scalar = m.Tex('0.3'):next_to(c1_label, m.LEFT, m.SMALL_BUFF)
  local vip1 = P.vector_in_plane(fc, vectors, 2)
  scene:play(m.FadeIn(vip1))
  scene:wait(2)
  scene:play(m.GrowFromCenter(c1_brace), m.FadeIn(c1_label))
  scene:play(m.Write(approx), m.Write(c1_dec))
  scene:wait(2)
  local c1 = {}
  for i, c in ipairs(scaled) do c1[i] = c end
  c1[2] = { 0.5 * 0.3 * cos(PI / 4), 0.5 * 0.3 * sin(PI / 4) }
  scene:play(m.FadeIn(scalar), m.FadeOut(c1_dec), m.FadeIn(c1_dec2), vectors:animate_coefficients(c1))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(c1_brace, c1_label, approx, c1_dec2, scalar, vip1)))

  -- The others
  scene:section('Every vector has its constant', { source = 976 })
  local fade = {}
  for i = 3, 6 do
    local rect = m.SurroundingRectangle(cn_terms[i], { buff = 0.025, stroke_width = 2 })
    local c = c1[i]
    local dec = m.Tex(string.format('%.2f %s %.2fi', c[1], c[2] < 0 and '-' or '+', math.abs(c[2])), { font_size = 30 })
    dec:next_to(rect, m.DOWN):add_background_rectangle()
    if i == 5 then dec:shift(m.RIGHT * 0.7) end
    local anims = { m.Create(rect), m.FadeIn(dec) }
    for _, a in ipairs(fade) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
    scene:wait()
    fade = { m.FadeOut(rect), m.FadeOut(dec) }
  end
  scene:play(unpack(fade))
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
