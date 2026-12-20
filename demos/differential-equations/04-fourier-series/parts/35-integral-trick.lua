-- IntegralTrick (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- f(t) as the sum of the rotating vectors drawing an eighth note; c_0 is the
-- drawing's centre of mass: the average of f over evenly spaced inputs,
-- finer and finer, which is the integral of f(t) from 0 to 1.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'
local IO = require 'parts.io'
local floor = math.floor

local P = {}

--- IntegralTrick's set-up: plane, eighth-note vectors, input space, a top
--- row up to frequency 2 and the sum f(t) = ... + c_n e^{n 2 pi i t} + ...
function P.setup(scene, opts)
  scene:clear()
  local cfg = {
    n_vectors = 101, slow_factor = 0.1, start_drawn = true, max_circle_stroke_width = 1,
    center_point = m.DOWN * 1.5 + m.RIGHT * 3, top_row_center = m.UP * 2 + m.RIGHT, top_row_x_spacing = 2.25,
    top_row_copy_scale_factor = 0.6, top_rect_height = 3,
    plane_config = { unit_size = 1.75, x_min = -1.75, x_max = 1.75, y_min = -1.25, y_max = 1.25, axis_color = m.GREY_B },
  }
  for k, v in pairs(opts or {}) do cfg[k] = v end
  local fc = C.new(scene, cfg)
  C.setup_plane(fc)
  local path = S.place(opts and opts.shape or S.eighth_note(), opts and opts.path_height or 3.5,
    fc.center_point + m.vec(0.5, 0.5, 0))
  C.add_vectors_circles_path(fc, path)
  -- setup_input_space: the rectangle with its line, left of the plane.
  local rect, line = IO.input_space({ width = 6, height = 1.5 })
  line:next_to(rect:get_bottom(), m.UP)
  local group = m.VGroup(rect, line)
  group:set_y(fc.plane:n2p(0)[2])
  group:to_edge(m.LEFT)
  fc.input_rect, fc.input_line = rect, line
  scene:add(rect, line)
  -- setup_top_row (labels left out)
  local row = C.get_top_row(fc, fc.vectors, fc.circles, opts and opts.max_freq or 2)
  fc.top_row = row
  scene:add(row.vectors, row.circles, row.dots)
  -- setup_sum
  local terms = m.VGroup()
  for i, v in ipairs(row.vectors.submobjects) do
    local term = C.term_tex(v.freq, { font_size = 32 })
    term:move_to(v.center_point + m.UP)
    terms:add(term)
  end
  local ordered = {}
  for i = 1, #terms.submobjects do ordered[i] = terms[i] end
  table.sort(ordered, function(a, b) return a:get_x() < b:get_x() end)
  local plusses = m.VGroup()
  for i = 1, #ordered - 1 do
    plusses:add(m.Tex('+'):scale(0.7):move_to((ordered[i]:get_right() + ordered[i + 1]:get_left()) / 2))
  end
  local ldots = m.Tex('\\cdots'):next_to(ordered[1], m.LEFT, m.MED_LARGE_BUFF)
  local rdots = m.Tex('\\cdots'):next_to(ordered[#ordered], m.RIGHT, m.MED_LARGE_BUFF)
  plusses:add(m.Tex('+'):scale(0.7):move_to((ldots:get_right() + ordered[1]:get_left()) / 2))
  plusses:add(m.Tex('+'):scale(0.7):move_to((ordered[#ordered]:get_right() + rdots:get_left()) / 2))
  local ft_eq = m.Tex('f({\\textcolor{' .. C.PINK .. '}{t}})', '=')
  ft_eq:next_to(ldots, m.LEFT)
  -- Keep the whole sum on screen.
  local sum = m.VGroup(ft_eq, ldots, terms, plusses, rdots)
  if sum:get_width() > m.FRAME_WIDTH - 0.6 then
    sum:set_width(m.FRAME_WIDTH - 0.6)
    sum:set_x(0)
  end
  scene:add(terms, plusses, ldots, rdots, ft_eq)
  fc.terms, fc.plusses, fc.ft_eq = terms, plusses, ft_eq
  fc.path_fn = IO.path_function(fc.path_points)
  return fc
end

--- The input tip on the input line following `get_input()`.
function P.input_tip(fc, get_input)
  return m.always_redraw(function()
    local p = fc.input_line:n2p(get_input())
    return m.Polygon(p + m.vec(0, 0.02, 0), p + m.vec(-0.1, 0.2, 0), p + m.vec(0.1, 0.2, 0),
      { fill_color = m.PINK, fill_opacity = 1, stroke_width = 0 })
  end)
end

function P.run(scene)
  scene:section('The sum of all the vectors', { source = 992 })
  local fc = P.setup(scene)
  local vectors, circles, drawn = fc.vectors, fc.circles, fc.drawn_path
  scene:remove(vectors, circles, drawn)
  fc.vector_clock:suspend_updating()

  -- introduce_sum
  local input = m.ValueTracker(0)
  local tip = P.input_tip(fc, function() return input:get_value() end)
  scene:add(tip)
  local rect = m.SurroundingRectangle(fc.ft_eq[1])
  scene:play(m.Create(rect))
  scene:wait()
  local f = fc.path_fn
  local dot = m.always_redraw(function() return m.Dot(f(input:get_value()), { color = m.WHITE }) end)
  scene:play(m.ReplacementTransform(rect, m.Dot(f(0))))
  local trace = m.always_redraw(function() return IO.partial_curve(f, input:get_value(), { stroke_width = 2 }) end)
  scene:add(trace, dot)
  local slow = function(t) return m.smooth(t) * 0.5 + t * 0.5 end
  scene:play(m.ChangeValue(input, 1, { rate_func = slow }), { run_time = 3 })
  scene:wait()
  scene:remove(tip)
  local clock_tip = P.input_tip(fc, function() return fc.vector_clock:get_value() % 1 end)
  scene:add(clock_tip)
  fc.vector_clock:set_value(1)
  fc.vector_clock:resume_updating()
  scene:add(vectors, circles)
  scene:play(m.FadeOut(trace), m.FadeOut(dot), m.FadeIn(drawn))
  local terms_rect = m.SurroundingRectangle(m.VGroup(fc.terms, fc.plusses), { color = m.YELLOW, stroke_width = 1.5 })
  scene:play(m.FadeIn(terms_rect))
  scene:wait()
  scene:play(m.FadeOut(terms_rect))
  local fade = {}
  for i = 1, #fc.terms.submobjects do
    local r = m.SurroundingRectangle(fc.terms[i])
    local anims = { m.FadeIn(r) }
    for _, a in ipairs(fade) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
    fade = { m.FadeOut(r) }
  end
  scene:play(unpack(fade))
  scene:wait(2)
  fc.vector_clock:suspend_updating()

  -- issolate_c0
  scene:section('The constant term', { source = 1011 })
  local c0_rect = m.SurroundingRectangle(m.VGroup(fc.top_row.circles[1], fc.terms[1]), { color = m.WHITE, stroke_width = 1 })
  local base = vectors:get_coefficients(scene.time)
  local c0 = base[1]
  local path = m.always_redraw(function()
    local now = vectors:get_coefficients()[1]
    local d = m.vec(now[1] - c0[1], now[2] - c0[2], 0)
    local pts = {}
    for k = 0, 200 do pts[#pts + 1] = f(k / 200) + d end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 1 })
  end)
  scene:play(m.Create(c0_rect))
  local dim = {}
  for i = 2, #vectors.submobjects do dim[#dim + 1] = vectors[i]:animate():set_opacity(0.2) end
  for i = 1, #circles.submobjects do dim[#dim + 1] = circles[i]:animate():set_stroke(nil, nil, 0.2) end
  scene:play(m.FadeOut(drawn), m.FadeIn(path), unpack(dim))
  local moved = {}
  for i, c in ipairs(base) do moved[i] = c end
  moved[1] = { c0[1] - 1.5, c0[2] + 0.6 }
  scene:play(vectors:animate_coefficients(moved), { run_time = 4, rate_func = m.there_and_back })

  -- show_center_of_mass
  scene:section('The centre of mass', { source = 1019 })
  local function sample_dots(dt, radius)
    local ins, outs = m.VGroup(), m.VGroup()
    local n = floor(1 / dt + 0.5)
    for k = 0, n do
      local t = k / n
      ins:add(m.Dot(fc.input_line:n2p(t), { color = m.PINK, radius = radius }))
      outs:add(m.Dot(f(t), { color = m.PINK, radius = radius }))
    end
    return ins, outs
  end
  local function mass(outs)
    local sx, sy, n = 0, 0, #outs.submobjects
    for i = 1, n do
      local c = outs[i]:get_center()
      sx, sy = sx + c[1], sy + c[2]
    end
    return m.vec(sx / n, sy / n, 0)
  end
  local sets = { { sample_dots(0.05, 0.04) }, { sample_dots(0.01, 0.03) }, { sample_dots(0.0025, 0.02) } }
  local ins, outs = sets[1][1], sets[1][2]
  scene:play(m.LaggedStartMap(m.FadeIn, ins, { lag_ratio = 0.5, run_time = 2 }))
  scene:wait()
  scene:play(m.TransformFromCopy(ins, outs), { run_time = 3 })
  scene:wait()
  local v0_dot = m.Dot(mass(outs), { color = m.RED, radius = 0.06 })
  local gather = {}
  for i = 1, #outs.submobjects do
    local a = m.Transform(outs[i]:copy(), v0_dot:copy())
    a._finish = function(self, sc) sc:remove(self.mobject) end
    gather[#gather + 1] = a
  end
  scene:play(unpack(gather))
  scene:add(v0_dot)
  scene:wait()
  for k = 2, 3 do
    local ins2, outs2 = sets[k][1], sets[k][2]
    local new_dot = m.Dot(mass(outs2), { color = m.RED, radius = 0.06 })
    scene:play(m.FadeOut(ins), m.LaggedStartMap(m.FadeIn, ins2, { lag_ratio = 4 / #ins2.submobjects, run_time = 2 }))
    scene:play(m.TransformFromCopy(ins2, outs2), m.FadeOut(outs), { run_time = 2 })
    scene:play(m.FadeOut(v0_dot), m.FadeIn(new_dot))
    v0_dot = new_dot
    ins, outs = ins2, outs2
  end
  scene:wait()

  -- write_integral
  scene:section('An integral is an average', { source = 1040 })
  local expression = m.Tex('{\\textcolor{' .. C.GREEN .. '}{c}}_{\\textcolor{' .. C.YELLOW .. '}{0}} = \\int_0^1 '
    .. 'f({\\textcolor{' .. C.PINK .. '}{t}})\\,d{\\textcolor{' .. C.PINK .. '}{t}}', { display = true })
  expression:next_to(fc.input_rect, m.UP)
  local brace = m.Brace(expression, m.UP, { buff = m.SMALL_BUFF })
  local average = m.TexText('Average'):next_to(brace, m.UP, m.SMALL_BUFF)
  scene:play(m.FadeInFromDown(expression), m.GrowFromCenter(brace), m.FadeIn(average))
  fc.vector_clock:set_value(0)
  scene:remove(clock_tip)
  local t_tip = P.input_tip(fc, function() return fc.vector_clock:get_value() end)
  scene:add(t_tip)
  scene:play(fc.vector_clock:animate_to(0.999), { run_time = 8, rate_func = slow })
  scene:wait()
  fc.dots = m.VGroup(ins, outs, v0_dot)
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
