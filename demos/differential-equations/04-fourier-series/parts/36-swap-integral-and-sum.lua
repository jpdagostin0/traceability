-- SwapIntegralAndSum (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The average of the sum is the sum of the averages: every rotating term
-- averages to 0 except c_0. Multiplying f by e^{-2 2 pi i t} shifts every
-- frequency down by 2, so the same average now leaves c_2; the general
-- formula c_n = int f(t) e^{-n 2 pi i t} dt follows.
--
-- Equations are rows of separate Tex pieces (braces and transforms need
-- each piece's own box), not one Tex with parts.
local m = require 'manim'
local C = require 'parts.common'
local floor, PI, TAU = math.floor, math.pi, 2 * math.pi

local Y, P_, LP = C.YELLOW, C.PINK, m.interpolate_color(m.PINK, m.WHITE, 0.25)
local LPX = string.format('#%06X', LP)

local function n_str(n)
  if type(n) == 'number' and n < 0 then return '-' .. (-n) end
  return tostring(n)
end

--- c_n e^{k 2 pi i t} (k defaults to n).
local function term(n, k)
  k = k or n
  return m.Tex('c_{\\textcolor{' .. Y .. '}{' .. n_str(n) .. '}}e^{{\\textcolor{' .. Y .. '}{' .. n_str(k)
    .. '}} \\cdot 2\\pi i {\\textcolor{' .. P_ .. '}{t}}}', { font_size = 36 })
end
local function int() return m.Tex('\\int_0^1', { display = true, font_size = 36 }) end
local function dt() return m.Tex('{\\textcolor{' .. LPX .. '}{dt}}', { font_size = 36 }) end
local function tx(s) return m.Tex(s, { font_size = 36 }) end

local NS = { -1, 0, 1, 2 }

--- A seeded pseudo-random number in [0, 1) for diagram `key`.
local function rnd(key)
  local x = math.sin(key * 12.9898 + 78.233) * 43758.5453
  return x - floor(x)
end

return function(scene)
  scene:section('Swapping the integral and the sum', { source = 1062 })
  scene:clear()
  -- perform_swap
  local int_ft = m.VGroup(int(), tx('f({\\textcolor{' .. P_ .. '}{t}})'), dt()):arrange(m.RIGHT, 0.08)
  local is = { eq = tx('='), int = int(), lp = tx('\\Big('), dots1 = tx('\\cdots +'), terms = {}, plus = {},
    dots2 = tx('+ \\cdots'), rp = tx('\\Big)'), dt = dt() }
  local int_sum = m.VGroup(is.eq, is.int, is.lp, is.dots1)
  for i, n in ipairs(NS) do
    is.terms[i] = term(n)
    int_sum:add(is.terms[i])
    if i < #NS then
      is.plus[i] = tx('+')
      int_sum:add(is.plus[i])
    end
  end
  int_sum:add(is.dots2, is.rp, is.dt)
  int_sum:arrange(m.RIGHT, 0.1)
  local si = { eq = tx('= \\cdots +'), ints = {}, terms = {}, dts = {}, plus = {}, dots = tx('+ \\cdots'), groups = {} }
  local sum_int = m.VGroup(si.eq)
  for i, n in ipairs(NS) do
    si.ints[i], si.terms[i], si.dts[i] = int(), term(n), dt()
    si.groups[i] = m.VGroup(si.ints[i], si.terms[i], si.dts[i])
    sum_int:add(si.ints[i], si.terms[i], si.dts[i])
    if i < #NS then
      si.plus[i] = tx('+')
      sum_int:add(si.plus[i])
    end
  end
  sum_int:add(si.dots)
  sum_int:arrange(m.RIGHT, 0.1)
  local group = m.VGroup(int_ft, int_sum, sum_int)
  group:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  group:set_width(m.FRAME_WIDTH - 1)
  group:to_corner(m.UL)
  int_ft:shift(m.RIGHT * (is.int:get_left()[1] - int_ft:get_left()[1] + 0.2))

  local breakdown = m.TexText('Break this down')
  local arrow = m.Vector(m.LEFT)
  arrow:next_to(int_ft, m.RIGHT)
  breakdown:next_to(arrow, m.RIGHT)
  local aos = m.TexText('Average of a sum')
  aos:next_to(m.ORIGIN, m.RIGHT, 2)
  aos:to_edge(m.UP)
  local soa = m.TexText('Sum over averages')
  soa:move_to(m.DOWN * 2.5)
  local aos_arrow = m.Arrow(aos:get_corner(m.DL), int_sum:get_top() + m.RIGHT * 2, { buff = 0.3 })
  local soa_arrow = m.Arrow(soa:get_top(), sum_int:get_bottom(), { buff = 0.3 })

  scene:add(int_ft)
  scene:play(m.FadeIn(breakdown, { shift = m.LEFT }), m.GrowArrow(arrow))
  scene:wait()
  local plus_all = m.VGroup()
  for _, p in ipairs(is.plus) do plus_all:add(p) end
  scene:play(m.FadeOut(breakdown), m.FadeOut(arrow), m.FadeIn(m.VGroup(is.eq, is.lp, is.dots1, is.dots2, is.rp, plus_all)),
    m.TransformFromCopy(int_ft[1], is.int), m.TransformFromCopy(int_ft[3], is.dt))
  local grows = {}
  for i = 1, #NS do grows[i] = m.GrowFromPoint(is.terms[i], int_ft[2]:get_center()) end
  grows[#grows + 1] = { lag_ratio = 0.1 }
  scene:play(m.LaggedStart(unpack(grows)))
  scene:wait()
  scene:play(m.FadeIn(aos), m.GrowArrow(aos_arrow))
  local copies = { m.FadeIn(soa), m.GrowArrow(soa_arrow), m.TransformFromCopy(is.dots1, si.eq),
    m.TransformFromCopy(is.dots2, si.dots) }
  for i = 1, #NS do copies[#copies + 1] = m.TransformFromCopy(is.terms[i], si.terms[i]) end
  for i = 1, #NS - 1 do copies[#copies + 1] = m.TransformFromCopy(is.plus[i], si.plus[i]) end
  copies[#copies + 1] = { run_time = 2 }
  scene:play(unpack(copies))
  local ints = {}
  for i = 1, #NS do
    ints[#ints + 1] = m.TransformFromCopy(is.int, si.ints[i])
    ints[#ints + 1] = m.FadeIn(si.dts[i])
  end
  ints[#ints + 1] = { run_time = 2 }
  scene:play(unpack(ints))
  scene:wait()
  scene:play(m.FadeOut(soa_arrow), soa:animate():to_edge(m.DOWN))

  -- show_average_of_individual_terms
  scene:section('Average each term on its own', { source = 1077 })
  local braces = m.VGroup()
  for i = 1, #NS do braces:add(m.Brace(si.groups[i], m.DOWN, { buff = m.SMALL_BUFF })) end
  scene:play(m.LaggedStartMap(m.GrowFromCenter, braces), m.FadeOut(soa))
  local diagrams = {}
  local results = {}
  local function show_individual_average(i, n, cn_tex)
    local brace = braces[i]
    local result
    if n == 0 then
      result = m.Tex(cn_tex or 'c_{\\textcolor{' .. Y .. '}{0}}')
    else
      result = m.Tex('0'):set_color(LP)
    end
    result:next_to(brace, m.DOWN, m.SMALL_BUFF)
    local plane = m.ComplexPlane({ x_range = { -1.25, 1.25, 1 }, y_range = { -1.25, 1.25, 1 }, x_length = 1.875,
      y_length = 1.875, axis_config = { color = m.GREY_B, stroke_width = 1 },
      background_line_style = { stroke_color = m.GREY_B, stroke_width = 1 } })
    plane:next_to(result, m.DOWN, m.SMALL_BUFF)
    local o = plane:n2p(0)
    local unit = plane:n2p(1)[1] - o[1]
    local key = brace:get_x() + 1
    local r, a0 = (0.2 + 0.8 * rnd(key)) * unit, TAU * rnd(key + 0.5)
    local vector = m.Arrow(o, o + m.vec(r * math.cos(a0), r * math.sin(a0), 0), { buff = 0, color = m.WHITE })
    local circle = m.Circle({ radius = r, color = m.BLUE, stroke_width = 2 }):move_to(o)
    local shown = m.ValueTracker(0)
    local function dot_at(k)
      local a = a0 + TAU * ((n * k / 25) % 1)
      return o + m.vec(r * math.cos(a), r * math.sin(a), 0)
    end
    local dots = m.always_redraw(function()
      local g = m.VGroup()
      for k = 0, math.ceil(shown:get_value()) - 1 do
        g:add(m.Dot(dot_at(k), { radius = 0.04, color = m.PINK, fill_opacity = 0.75 }))
      end
      return g
    end)
    scene:play(m.FadeIn(plane), m.FadeIn(circle), m.FadeIn(vector))
    local rate = function(t) return m.smooth(t) * 0.5 + t * 0.5 end
    scene:play(m.Rotate(vector, n * TAU, { about_point = o }), m.ChangeValue(shown, 25), { rate_func = rate, run_time = 3 })
    local copies2 = m.VGroup()
    local cx, cy = 0, 0
    for k = 0, 24 do
      local p = dot_at(k)
      cx, cy = cx + p[1] / 25, cy + p[2] / 25
    end
    for k = 0, 24 do copies2:add(m.Dot(dot_at(k), { radius = 0.04, color = m.PINK, fill_opacity = 0.75 })) end
    scene:add(copies2)
    scene:play(copies2:animate():move_to(m.vec(cx, cy, 0)))
    scene:play(m.TransformFromCopy(copies2[1], result))
    scene:wait()
    local d = m.VGroup(plane, circle, vector, dots, copies2, result)
    d.vector, d.origin, d.result = vector, o, result
    diagrams[i], results[i] = d, result
    return result
  end
  show_individual_average(1, -1)
  show_individual_average(3, 1)
  show_individual_average(4, 2)
  local c0 = show_individual_average(2, 0)
  local eq = m.Tex('=')
  eq:next_to(int_ft, m.RIGHT)
  local c0_copy = c0:copy()
  scene:play(m.FadeIn(eq), c0_copy:animate():next_to(eq, m.RIGHT), { run_time = 2 })
  scene:wait()
  local eq_c0 = m.VGroup(eq, c0_copy)

  -- ask_about_c2
  scene:section('What about c2?', { source = 1128 })
  local c2_rect = m.SurroundingRectangle(is.terms[4], { buff = 0.05, color = m.WHITE, stroke_width = 2 })
  local q_marks = m.Tex('???'):next_to(c2_rect, m.UP)
  local big_rect = m.SurroundingRectangle(m.VGroup(si.groups[4], diagrams[4]), { color = m.WHITE, stroke_width = 2 })
  scene:play(m.Create(c2_rect), m.FadeOut(aos_arrow), m.FadeInFromDown(q_marks))
  scene:play(m.Create(big_rect))
  scene:wait(2)
  local to_fade = m.VGroup(c2_rect, q_marks, big_rect)

  -- multiply_f_by_exp_neg_2
  scene:section('Make the c2 vector hold still', { source = 1136 })
  local new_exp = tx('e^{{\\textcolor{' .. Y .. '}{-2}} \\cdot 2\\pi i {\\textcolor{' .. P_ .. '}{t}}}')
  new_exp:next_to(int_ft[2], m.RIGHT, m.SMALL_BUFF)
  local something = m.TexText('(something)'):scale(0.8):move_to(new_exp)
  local dt_target = int_ft[3]:copy():next_to(new_exp, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.FadeOut(eq_c0), m.Write(something, { run_time = 1 }), m.Transform(int_ft[3], dt_target))
  scene:wait()
  local spins = {}
  for i, n in ipairs({ -3, -2, -1, 0 }) do
    local d = diagrams[i]
    spins[#spins + 1] = m.Rotate(d.vector, n * TAU, { about_point = d.origin, run_time = 3 })
  end
  scene:play(unpack(spins))
  scene:wait()
  scene:play(m.FadeOut(something, { shift = m.UP }), m.FadeIn(new_exp, { shift = m.DOWN }))
  scene:play(m.FadeOut(to_fade))
  -- Go through each term
  scene:section('Each frequency shifts down by two', { source = 1146 })
  local moving = m.VGroup(tx('\\times'), new_exp:copy()):arrange(m.RIGHT, 0.08)
  local start = moving:copy():move_to(new_exp)
  moving:move_to(new_exp)
  scene:add(moving)
  for i, n in ipairs(NS) do
    local t1, t2 = is.terms[i], si.terms[i]
    scene:play(moving:animate():next_to(t1, m.UP, m.SMALL_BUFF))
    local r1 = term(n, n - 2):match_height(t1):move_to(t1)
    local r2 = term(n, n - 2):match_height(t2):move_to(t2)
    scene:play(m.Transform(t1, r1))
    scene:play(m.Transform(t2, r2), m.FadeOut(diagrams[i]))
  end
  scene:play(m.Transform(moving, start), m.FadeOut(m.VGroup(unpack(results))))
  scene:remove(moving)

  -- show_modified_averages
  scene:section('Only c2 survives', { source = 1169 })
  for i, n in ipairs({ -3, -2, -1, 0 }) do
    show_individual_average(i, n, 'c_{\\textcolor{' .. Y .. '}{2}}')
  end
  local eq2 = m.Tex('=')
  eq2:next_to(int_ft, m.RIGHT)
  local c2_copy = diagrams[4].result:copy()
  scene:play(m.FadeIn(eq2), c2_copy:animate():next_to(eq2, m.RIGHT))
  scene:wait()

  -- add_general_expression
  scene:section('The general formula', { source = 1202 })
  local expression = m.Tex('c_{\\textcolor{' .. Y .. '}{n}} = \\int_0^1 f({\\textcolor{' .. P_ .. '}{t}})'
    .. 'e^{-{\\textcolor{' .. Y .. '}{n}} \\cdot 2\\pi i {\\textcolor{' .. P_ .. '}{t}}}{\\textcolor{' .. LPX .. '}{dt}}',
    { display = true })
  local rect = m.SurroundingRectangle(expression, { buff = m.MED_SMALL_BUFF })
  rect:set_fill(m.GREY_D, 1)
  rect:set_stroke(m.WHITE, 3)
  local box = m.VGroup(rect, expression)
  box:to_edge(m.UP, m.SMALL_BUFF)
  box:to_edge(m.RIGHT, m.LARGE_BUFF)
  scene:play(m.FadeOut(aos), m.FadeIn(rect), m.FadeIn(expression))
  scene:wait()
end
