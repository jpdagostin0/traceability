-- DiscreteSetup (_2019/diffyq/part2/heat_equation.py): the rod as eleven
-- points; each tends towards the average of its two neighbours. Three of
-- them, x1, x2, x3 with temperatures T1, T2, T3, lead to
-- dT2/dt = alpha ((T1 + T3) / 2 - T2) = (alpha / 2)(dT2 - dT1), a second
-- difference. The video cuts away once (AskWhyRewriteIt), so the scene is
-- two parts sharing this module's state.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim moves T2 with an updater (dT2/dt = (T1 - 2 T2 + T3) / 4 on screen)
-- while T1 and T3 are animated; here the three heights are simulated once
-- over the planned moves (`Trio`), so any frame can be drawn on its own.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

local D = {}
local SMALL = m.SMALL_BUFF

-- Trio: the three example dots' heights over scene time ----------------------

local Trio = {}
Trio.__index = Trio

local function new_trio(scene, y0)
  return setmetatable({ scene = scene, events = {}, ode = {}, y0 = y0, t_start = scene.time }, Trio)
end

--- Moves dots to `targets` ({ [1] = y1, [2] = y2, [3] = y3 }) over
--- `run_time` with `rate` (smooth), playing `anims` meanwhile.
function Trio:move(targets, run_time, anims, rate)
  run_time = run_time or 1
  local t0 = self.scene.time
  for i = 1, 3 do
    if targets[i] then
      self.events[#self.events + 1] = { i = i, t0 = t0, t1 = t0 + run_time, to = targets[i], rate = rate or m.smooth,
        relative = targets.relative }
    end
  end
  local list = { m.Wait(run_time) }
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  self.scene:play(unpack(list))
end

function Trio:ode_on() self.ode[#self.ode + 1] = { t0 = self.scene.time, t1 = math.huge } end
function Trio:ode_off() if self.ode[#self.ode] then self.ode[#self.ode].t1 = self.scene.time end end
function Trio:finish() self.t_end = self.scene.time end

local DT = 1 / 60

function Trio:simulate(t_stop)
  local y = { self.y0[1], self.y0[2], self.y0[3] }
  local samples = { { y[1], y[2], y[3] } }
  local from = {}
  local t = self.t_start
  while t < t_stop do
    local nt = t + DT
    local moved = {}
    for k, e in ipairs(self.events) do
      if nt > e.t0 and t < e.t1 then
        if not from[k] then from[k] = y[e.i] end
        local to = e.relative and from[k] + e.to or e.to
        local a = math.min(1, (nt - e.t0) / (e.t1 - e.t0))
        y[e.i] = from[k] + (to - from[k]) * e.rate(a)
        moved[e.i] = true
      end
    end
    if not moved[2] then
      for _, iv in ipairs(self.ode) do
        if nt > iv.t0 and t < iv.t1 then
          y[2] = y[2] + 0.25 * (y[1] - 2 * y[2] + y[3]) * DT
          break
        end
      end
    end
    t = nt
    samples[#samples + 1] = { y[1], y[2], y[3] }
  end
  return samples
end

--- The heights at scene time `t`.
function Trio:at(t)
  if self.t_end then
    if not self.samples then self.samples = self:simulate(self.t_end + 1) end
    local k = math.floor((t - self.t_start) / DT + 0.5) + 1
    return self.samples[math.max(1, math.min(#self.samples, k))]
  end
  local s = self:simulate(t)
  return s[#s]
end

local function now(scene) return m.frame_time(scene.time) end

-- Setup --------------------------------------------------------------------

function D.new(scene)
  local h = H.new({
    kind = 'sines', alpha = 0.1, shift = m.RIGHT * 0.3,
    freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 }, { 21, 0.1 } },
  })
  local st = { scene = scene, h = h, xs = {}, index = 3 }
  for k = 0, 10 do st.xs[k + 1] = k end
  return st
end

local function catmull(ys, x)
  local n = #ys
  local i = math.max(1, math.min(n - 1, math.floor(x) + 1))
  local u = x - (i - 1)
  local p0, p1, p2, p3 = ys[math.max(1, i - 1)], ys[i], ys[i + 1], ys[math.min(n, i + 2)]
  return 0.5 * (2 * p1 + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u ^ 3)
end

--- DiscreteSetup.add_graph: a smooth curve through the eleven samples.
function D.smooth_graph(st, t)
  local h, ys = st.h, {}
  for k, x in ipairs(st.xs) do ys[k] = h:T(x, t or 0) end
  return h:graph(0, { f = function(x) return catmull(ys, x) end })
end

local function dot_at(st, x, y)
  local T = (y - st.h.oy) / st.h.y_unit
  return m.Dot(m.vec(st.h.ox + x, y, 0), { radius = 0.08, color = st.h:y_to_color(T) })
end

local function v_line(st, x, y)
  return m.DashedLine(m.vec(st.h.ox + x, st.h.oy, 0), m.vec(st.h.ox + x, y - 0.08, 0), { stroke_width = 2 })
end

local function screen_y(st, x, t) return st.h:P(x, st.h:T(x, t or 0))[2] end

function D.discretize(st)
  local h, scene = st.h, st.scene
  st.graph = D.smooth_graph(st)
  scene:add(h.axes_group, st.graph)
  st.time = m.ValueTracker(0)
  st.all_dots = m.always_redraw(function()
    local g = m.VGroup()
    for _, x in ipairs(st.xs) do g:add(dot_at(st, x, screen_y(st, x, st.time:get_value()))) end
    return g
  end)
  st.all_v_lines = m.always_redraw(function()
    local g = m.VGroup()
    for _, x in ipairs(st.xs) do g:add(v_line(st, x, screen_y(st, x, st.time:get_value()))) end
    return g
  end)
  st.rod_pieces = m.VGroup()
  for _, x in ipairs(st.xs) do
    local p = h:P(x, 0)
    st.rod_pieces:add(m.Line(p + m.LEFT / 6, p + m.RIGHT / 6, { stroke_width = 6, color = h:y_to_color(h:T(x, 0)) }))
  end
  local word = m.TexText('Discrete version', { font_size = 72 })
  word:next_to(h:P(5, 0), m.UP)
  scene:play(m.FadeOut(st.graph), m.FadeIn(st.all_dots), m.Write(word, { run_time = 1 }))
  scene:play(m.FadeIn(st.rod_pieces, { shift = m.UP * 0.2 }), m.Create(st.all_v_lines))
  scene:play(m.FadeOut(word))
  scene:wait()
end

function D.let_time_pass(st)
  local h, scene = st.h, st.scene
  h.time = st.time
  h:setup_clock(false)
  scene:add(h.clock, h.time_label)
  h:run_clock(scene, 5)
  scene:wait()
  scene:play(m.ChangeValue(st.time, 0), m.FadeOut(h.clock), m.FadeOut(h.time_label))
end

--- Swaps the all-dots view for the static others and the live trio.
local function split_dots(st)
  local scene, i0 = st.scene, st.index
  local others, other_lines = m.VGroup(), m.VGroup()
  local y0 = {}
  for k, x in ipairs(st.xs) do
    local y = screen_y(st, x, 0)
    if k >= i0 and k <= i0 + 2 then y0[k - i0 + 1] = y
    else others:add(dot_at(st, x, y)) other_lines:add(v_line(st, x, y)) end
  end
  st.trio = new_trio(scene, y0)
  st.ex = { st.xs[i0], st.xs[i0 + 1], st.xs[i0 + 2] }
  st.ys = function() return st.trio:at(now(scene)) end
  st.trio_dots = m.always_redraw(function()
    local y, g = st.ys(), m.VGroup()
    for k = 1, 3 do g:add(dot_at(st, st.ex[k], y[k])) end
    return g
  end)
  st.trio_lines = m.always_redraw(function()
    local y, g = st.ys(), m.VGroup()
    for k = 1, 3 do g:add(v_line(st, st.ex[k], y[k])) end
    return g
  end)
  st.others, st.other_lines = others, other_lines
  scene:remove(st.all_dots, st.all_v_lines)
  scene:add(others, other_lines, st.trio_lines, st.trio_dots)
end

function D.show_neighbor_rule(st)
  local h, scene = st.h, st.scene
  split_dots(st)
  local p2 = st.rod_pieces[st.index + 1]
  local point_label = m.TexText('Point', { font_size = 34 })
  local neighbors_label = m.TexText('Neighbors', { font_size = 34 })
  point_label:add_background_rectangle()
  neighbors_label:add_background_rectangle()
  point_label:next_to(p2, m.DOWN)
  neighbors_label:next_to(p2, m.UP, 1)
  local bottom = neighbors_label:get_bottom()
  local arrows = m.VGroup(
    m.Arrow(bottom, st.rod_pieces[st.index]:get_center(), { buff = 0.1, stroke_width = 2, tip_length = 0.15 }),
    m.Arrow(bottom, st.rod_pieces[st.index + 2]:get_center(), { buff = 0.1, stroke_width = 2, tip_length = 0.15 }))
  local ring = m.Dot(p2:get_center(), { radius = 0.5, color = m.GREY, fill_opacity = 0.2 })
  scene:add(ring)
  scene:play(m.FadeOut(ring, { scale = 0 }), m.FadeIn(point_label, { shift = m.DOWN * 0.3 }))
  scene:play(m.FadeIn(neighbors_label, { shift = m.DOWN * 0.3 }), m.GrowArrow(arrows[1]), m.GrowArrow(arrows[2]))
  scene:wait()

  st.trio:move({ 3, nil, 3 })
  st.v_fade = m.ValueTracker(0)
  st.v_vect = m.always_redraw(function()
    local y = st.ys()
    local v = 0.25 * (y[1] - 2 * y[2] + y[3])
    local p = m.vec(h.ox + st.ex[2], y[2], 0)
    if math.abs(v) < 0.03 then return m.VectorizedPoint(p) end
    return m.Arrow(p, p + m.UP * v, { buff = 0, color = C.temperature_to_color(v, -2, 2), stroke_width = 5,
      tip_length = math.min(0.3, 0.5 * math.abs(v)), opacity = st.v_fade:get_value() })
  end)
  scene:add(st.v_vect)
  st.trio:ode_on()
  scene:play(m.ChangeValue(st.v_fade, 1))
  scene:wait(2)
  st.trio:move({ 0, nil, 0 })
  scene:wait(3)
  scene:play(m.FadeOut(m.VGroup(point_label, neighbors_label, arrows)))
end

function D.focus_on_three_points(st)
  local h, scene = st.h, st.scene
  st.trio:ode_off()
  scene:remove(st.v_vect)
  local pieces = m.VGroup(st.rod_pieces[st.index], st.rod_pieces[st.index + 1], st.rod_pieces[st.index + 2])
  local rest = m.VGroup()
  for k = 1, 11 do if k < st.index or k > st.index + 2 then rest:add(st.rod_pieces[k]) end end
  local x_labels = m.VGroup()
  for k = 1, 3 do
    local xl = m.Tex('x_' .. k, { font_size = 38 })
    xl:next_to(pieces[k], m.DOWN)
    xl:add_background_rectangle()
    x_labels:add(xl)
  end
  st.T_labels = m.always_redraw(function()
    local y, g = st.ys(), m.VGroup()
    for k = 1, 3 do
      g:add(m.Tex('T_' .. k, { font_size = 38 }):next_to(m.vec(h.ox + st.ex[k] + 0.08, y[k], 0), m.RIGHT, SMALL))
    end
    return g
  end)
  scene:play(C.flash_around(pieces), m.FadeOut(st.others), m.FadeOut(st.other_lines), m.FadeOut(rest))
  scene:play(m.LaggedStartMap(m.FadeIn, x_labels, { lag_ratio = 0.3, run_time = 2 }))
  st.trio:move({ 0, 0.25, 1 })
  scene:wait()
  scene:play(m.FadeIn(st.T_labels, { shift = m.RIGHT * 0.2, run_time = 2 }))
  scene:wait()
  st.x_labels = x_labels

  -- Lines to the y axis and the neighbours' average.
  local function hline(k, y)
    return m.DashedLine(m.vec(h.ox, y, 0), m.vec(h.ox + st.ex[k] - 0.08, y, 0),
      { stroke_width = 2, color = h:y_to_color((y - h.oy) / h.y_unit) })
  end
  local h13 = m.always_redraw(function() local y = st.ys() return m.VGroup(hline(1, y[1]), hline(3, y[3])) end)
  local h2 = m.always_redraw(function() local y = st.ys() return hline(2, y[2]) end)
  local function avg() local y = st.ys() return (y[1] + y[3]) / 2 end
  local pointer = m.always_redraw(function()
    local p = m.vec(h.ox, avg(), 0)
    return m.Polygon(p, p + m.vec(-0.2, 0.05, 0), p + m.vec(-0.2, -0.05, 0),
      { color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = 1, stroke_width = 0 })
  end)
  local avg_arrows = m.always_redraw(function()
    local y = st.ys()
    local tip = m.vec(h.ox, avg(), 0)
    local g = m.VGroup()
    for _, k in ipairs({ 1, 3 }) do
      if math.abs(y[k] - avg()) > 0.1 then
        g:add(m.Arrow(m.vec(h.ox, y[k], 0), tip, { buff = 0, stroke_width = 2, tip_length = 0.12 }))
      end
    end
    return g
  end)
  -- average_label: {T_1 + T_3 \\over 2} scaled 0.5 (display style), boxed by
  -- a SurroundingRectangle, the words matching the box's width above it.
  local function label_at()
    return m.Tex('{T_1 + T_3 \\over 2}', { display = true, font_size = 24 })
      :next_to(m.vec(h.ox - 0.2, avg(), 0), m.LEFT, SMALL)
  end
  local function rect_at() return m.SurroundingRectangle(label_at(), { color = m.YELLOW }) end
  local avg_label = m.always_redraw(label_at)
  local avg_rect = m.always_redraw(rect_at)
  local avg_words = m.always_redraw(function()
    local rect = rect_at()
    return m.TexText('Neighbor\\\\average', { color = m.YELLOW }):match_width(rect):next_to(rect, m.UP, SMALL)
  end)
  scene:play(m.Create(h13), m.FadeOut(h.y_numbers), m.FadeIn(avg_label))
  scene:play(m.FadeIn(pointer), m.Create(avg_arrows))
  scene:play(m.Create(avg_rect), m.FadeIn(avg_words))
  scene:play(m.Create(h2))
  scene:wait()
  st.avg_group = m.VGroup(h13, h2, pointer, avg_arrows, avg_label, avg_rect, avg_words)

  -- The formula and its value.
  local formula = C.tex({ '\\Big(', '\\frac{T_1 + T_3}{2}', '-', 'T_2', '\\Big)' }, { buff = 0.1 })
  formula:to_corner(m.UR, m.MED_LARGE_BUFF)
  formula:shift(m.LEFT * 1.9)
  local brace = m.Brace(formula, m.DOWN)
  local diff_value = m.always_redraw(function()
    local y = st.ys()
    return m.Tex(string.format('%+.2f', (avg() - y[2]) / h.y_unit)):next_to(brace, m.DOWN)
  end)
  scene:play(m.TransformFromCopy(avg_label, formula[2]), m.FadeIn(formula[3]), m.FadeIn(formula[4]),
    m.FadeIn(formula[1]), m.FadeIn(formula[5]), m.GrowFromCenter(brace), m.FadeIn(diff_value))
  scene:wait()

  -- Changes
  scene:play(m.FadeIn(st.v_vect))
  st.trio:ode_on()
  scene:wait(5)
  st.trio:move({ 3, -2, 3 }, 1)
  scene:wait(5)
  st.trio:move({ -1, nil, 1 }, 1)
  scene:wait(4)
  st.formula, st.brace, st.diff_value = formula, brace, diff_value
end

function D.show_derivative(st)
  local scene = st.scene
  local lhs = C.tex({ '\\frac{dT_2}{dt}', '=', '\\alpha' })
  lhs:next_to(st.formula, m.LEFT, SMALL)
  scene:play(m.Write(lhs))
  scene:play(C.flash_around(lhs[1]))
  scene:wait()
  scene:play(C.flash_around(lhs[3]))
  scene:wait()
  scene:play(m.FadeOut(st.brace), m.FadeOut(st.diff_value))
  st.lhs = lhs
end

function D.show_difference_formula(st)
  local scene, lhs, rhs = st.scene, st.lhs, st.formula
  local new_rhs = C.tex({ '=', '\\frac{\\alpha}{2}', '\\Big(', '(T_3 - T_2)', '-', '(T_2 - T_1)', '\\Big)' }, { buff = 0.1 })
  new_rhs:next_to(rhs, m.DOWN)
  new_rhs:align_to(lhs[2], m.LEFT)
  scene:play(m.TransformFromCopy(lhs[2], new_rhs[1]), m.TransformFromCopy(rhs[1], new_rhs[3]),
    m.TransformFromCopy(rhs[5], new_rhs[7]), m.TransformFromCopy(lhs[3], new_rhs[2]))
  scene:play(m.TransformFromCopy(rhs[2], new_rhs[4]), m.TransformFromCopy(rhs[4], new_rhs[4]))
  scene:play(m.TransformFromCopy(rhs[4], new_rhs[6]), m.TransformFromCopy(rhs[3], new_rhs[5]),
    m.TransformFromCopy(rhs[2], new_rhs[6]))
  scene:wait()
  st.rhs2 = new_rhs
  -- Checking the two agree, term by term (half of T1, half of T3, the T2s).
  scene:wait(5)
  scene:section('A quick check', { source = 568 })
  scene:wait(2.6)
  scene:section('Half of T1', { source = 570 })
  scene:play(C.flash_around(rhs[2]), C.flash_around(new_rhs[6]))
  scene:wait(8)
  scene:play(C.flash_around(rhs[2]), C.flash_around(new_rhs[4]))
  scene:wait(3)
  scene:play(C.flash_around(rhs[4]), C.flash_around(new_rhs[4]), C.flash_around(new_rhs[6]))
end

--- After the cutaway: the two differences as Delta T1 and Delta T2.
function D.show_deltas(st)
  local h, scene, new_rhs = st.h, st.scene, st.rhs2
  local brace1, brace2 = m.Brace(new_rhs[6], m.DOWN, { buff = SMALL }), m.Brace(new_rhs[4], m.DOWN, { buff = SMALL })
  local dT1 = m.Tex('\\Delta T_1', { color = m.BLUE }):next_to(brace1, m.DOWN, SMALL)
  local dT2 = m.Tex('\\Delta T_2', { color = m.RED }):next_to(brace2, m.DOWN, SMALL)
  local minus = m.Tex('-'):move_to((dT1:get_left() + dT2:get_right()) / 2)
  local function lil(k, color, name)
    return m.always_redraw(function()
      local y = st.ys()
      local x = h.ox + st.ex[1] - 0.25
      local lo, hi = math.min(y[k], y[k + 1]), math.max(y[k], y[k + 1])
      if hi - lo < 0.08 then return m.VGroup() end
      local seg = m.Line(m.vec(x, lo, 0), m.vec(x, hi, 0))
      local brace = m.Brace(seg, m.LEFT)
      local label = m.Tex(name, { color = color, font_size = 30 }):next_to(brace, m.LEFT, SMALL)
      return m.VGroup(brace, label)
    end)
  end
  local lil1, lil2 = lil(1, m.BLUE, '\\Delta T_1'), lil(2, m.RED, '\\Delta T_2')
  local dd_brace = m.Brace(m.VGroup(dT1, dT2), m.DOWN)
  local dd_words = m.TexText('Difference of differences')
  dd_words:next_to(dd_brace, m.DOWN)
  scene:play(m.GrowFromCenter(brace1), m.FadeIn(lil1), m.FadeIn(dT1))
  scene:wait()
  scene:play(m.GrowFromCenter(brace2), m.FadeIn(lil2), m.FadeIn(dT2))
  scene:wait()
  scene:play(m.Write(minus), m.GrowFromCenter(dd_brace), m.Write(dd_words))
  scene:wait()
  st.braces, st.deltas, st.delta_minus = m.VGroup(brace1, brace2), m.VGroup(dT1, dT2), minus
  st.lil = m.VGroup(lil1, lil2)
  st.dd_brace, st.dd_words = dd_brace, dd_words
end

function D.gut_check(st)
  local scene = st.scene
  scene:play(C.flash_around(st.lil[1]))
  scene:play(C.flash_around(st.lil[2]))
  scene:wait()
  st.trio:move({ nil, m.MED_SMALL_BUFF, nil, relative = true }, 1, nil, m.there_and_back)
  scene:wait()
  st.trio:move({ -0.5, nil, 3 })
  scene:wait(5)
  st.trio:move({ -2, nil, 1.5 })
  scene:wait(5)
end

function D.write_second_difference(st)
  local scene = st.scene
  local dd = m.Tex('\\Delta \\Delta T_1', { color = m.MAROON_B })
  dd:move_to(st.dd_words, m.UP)
  local word = m.TexText('“Second difference”')
  word:next_to(dd, m.DOWN)
  scene:play(m.FadeOut(st.dd_words, { shift = m.UP }), m.FadeIn(dd, { shift = m.UP }))
  scene:wait()
  scene:play(m.Write(word))
  scene:wait()
  st.trio:move({ -0.5, nil, 3 })
  scene:wait(5)
  st.trio:move({ -2, nil, 1.5 })
  scene:wait(5)
  st.delta_delta, st.second_difference_word = dd, word
end

function D.emphasize_final_expression(st)
  local scene, lhs = st.scene, st.lhs
  local full_rhs = m.VGroup(lhs[3], st.formula, st.rhs2, st.braces, st.deltas, st.delta_minus, st.dd_brace,
    st.delta_delta, st.second_difference_word)
  local target = full_rhs:copy()
  target:to_edge(m.DOWN, m.LARGE_BUFF)
  scene:play(m.Transform(full_rhs, target))
  local ao2 = st.rhs2[2]:copy()
  local dd = st.delta_delta:copy()
  local new_rhs = m.VGroup(ao2, dd)
  local placed = m.VGroup(st.rhs2[2]:copy(), st.delta_delta:copy())
  placed:arrange(m.RIGHT, SMALL)
  placed:next_to(m.VGroup(lhs[1], lhs[2]), m.RIGHT)
  scene:play(m.Transform(ao2, placed[1]), m.Transform(dd, placed[2]))
  scene:add(new_rhs)
  scene:play(C.flash_around(m.VGroup(lhs[1], lhs[2], placed)))
  scene:wait()
  st.trio:finish()
end

return D
