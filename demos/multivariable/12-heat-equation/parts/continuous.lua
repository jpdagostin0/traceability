-- TransitionToContinuousCase (_2019/diffyq/part2/heat_equation.py): on the
-- continuous graph, the change Delta T over a fixed distance becomes
-- partial T over partial x as the step shrinks; its rate of change gives
-- the second derivative, whose sign follows the curvature; then time runs
-- with arrows of the rate of change. ShowManyVLines (part 33) reuses it.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

local T = {}
local SMALL = m.SMALL_BUFF

function T.new(scene)
  local h = H.new({
    kind = 'sines', alpha = 0.1, shift = m.LEFT * m.MED_SMALL_BUFF,
    freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 }, { 21, 0.1 } },
  })
  local st = { scene = scene, h = h }
  st.G = function(x) return h:P(x, h:T(x, h.time:get_value())) end
  return st
end

function T.add_graph(st)
  local h, scene = st.h, st.scene
  scene:add(h.axes_group)
  st.graph = h:live_graph()
  scene:play(m.Create(st.graph, { run_time = 3 }))
  scene:wait()
end

--- get_v_line: from the axis up to the graph at x.
function T.v_line(st, x, dashed, color)
  local cls = dashed == false and m.Line or m.DashedLine
  return cls(st.h:P(x, 0), st.G(x), { stroke_width = 2, color = color or m.WHITE })
end

function T.show_temperature_difference(st)
  local scene = st.scene
  local x_tracker, dx_tracker = m.ValueTracker(2), m.ValueTracker(1)
  st.show_syms = m.ValueTracker(0)
  st.show_tan = m.ValueTracker(0)
  local function corners()
    local x, dx = x_tracker:get_value(), dx_tracker:get_value()
    local p0, p2 = st.G(x), st.G(x + dx)
    return p0, m.vec(p2[1], p0[2], 0), p2
  end
  local lines = m.always_redraw(function()
    local p0, p1, p2 = corners()
    local g = m.VGroup(m.Line(p0, p1, { stroke_width = 2 }), m.Line(p1, p2, { color = m.RED, stroke_width = 2 }))
    if st.show_tan:get_value() > 0.5 then
      local d = m.normalize(p2 - p0) * 1.5
      local mid = (p0 + p2) / 2
      g:add(m.Line(mid - d, mid + d, { stroke_width = 2 }))
    end
    return g
  end)
  local syms = m.always_redraw(function()
    local p0, p1, p2 = corners()
    local g = m.VGroup()
    if st.show_syms:get_value() < 0.5 then return g end
    local dxs, dTs = m.Tex('\\partial x'), m.Tex('\\partial T', { color = m.RED })
    dxs:set_width(math.min(0.5, math.max(0.05, (p1 - p0)[1])))
    dTs:set_height(math.min(0.5 * 0.45, math.max(0.03, 0.7 * math.abs(p2[2] - p1[2]))))
    dxs:next_to((p0 + p1) / 2, (p2[2] >= p1[2]) and m.DOWN or m.UP, SMALL)
    dTs:next_to((p1 + p2) / 2, m.RIGHT, SMALL)
    g:add(dxs, dTs)
    return g
  end)
  local p0, p1, p2 = corners()
  local brace = m.Brace(m.Line(p0, p1), m.UP)
  local fixed = m.TexText('Fixed\\\\distance', { font_size = 32 })
  fixed:next_to(brace, m.UP)
  local delta_T = m.Tex('\\Delta T', { color = m.RED }):next_to((p1 + p2) / 2, m.RIGHT, SMALL)
  scene:play(m.Create(lines), m.FadeIn(delta_T, { shift = m.LEFT * 0.3 }))
  scene:play(m.GrowFromCenter(brace), m.FadeInFromDown(fixed))
  scene:wait()
  scene:add(syms)
  st.show_syms:set_value(1)
  scene:play(m.FadeOut(delta_T, { shift = m.UP * 0.3 }), m.FadeOut(brace, { shift = m.UP * 0.3 }),
    m.FadeOut(fixed, { shift = m.UP * 0.3 }))
  scene:play(m.ChangeValue(dx_tracker, 0.01, { run_time = 5 }))
  scene:wait()
  scene:play(m.ChangeValue(dx_tracker, 0.3))

  -- Rate of change
  local to_zero = m.Tex('\\rightarrow 0', { font_size = 30 })
  to_zero:next_to(st.G(2.3) + m.RIGHT * 0.6, m.RIGHT, SMALL)
  local ratio = C.tex({ '\\frac{\\partial T}{\\partial x}' })
  ratio:to_edge(m.UP)
  scene:play(C.flash_around(syms, { buff = 0.05, stroke_width = 1 }))
  scene:play(m.FadeIn(to_zero, { shift = m.RIGHT * 0.2 }))
  scene:wait()
  scene:play(m.TransformFromCopy(syms, ratio))
  st.show_tan:set_value(1)
  scene:play(m.FadeOut(to_zero))
  scene:wait()

  -- Look at neighbours
  local x0, dx = x_tracker:get_value(), dx_tracker:get_value()
  local v_line = T.v_line(st, x0)
  local lv, rv = T.v_line(st, x0 - dx, true, m.BLUE), T.v_line(st, x0 + dx, true, m.BLUE)
  scene:play(m.Create(v_line))
  scene:play(m.TransformFromCopy(v_line, lv), m.TransformFromCopy(v_line, rv))
  scene:wait()
  scene:play(m.FadeOut(lv), m.FadeOut(rv), m.ChangeValue(dx_tracker, 0.01, { run_time = 2 }))
  scene:remove(v_line)

  st.line_group = m.VGroup(lines, syms)
  st.deriv, st.x_tracker, st.dx_tracker = ratio, x_tracker, dx_tracker
  st.v_line = m.always_redraw(function() return T.v_line(st, x_tracker:get_value()) end)
  scene:add(st.v_line)
end

function T.show_second_derivative(st)
  local scene = st.scene
  local dd = C.tex({ '\\frac{\\partial}{\\partial x}', '\\Big(', '\\frac{\\textcolor{' .. C.hex(m.RED) .. '}{\\partial T}}{\\partial x}', '\\Big)' }, { buff = 0.05 })
  dd:to_edge(m.UP)
  scene:play(m.ReplacementTransform(st.deriv, dd[3]), m.Write(m.VGroup(dd[1], dd[2], dd[4])))
  for _, change in ipairs({ -0.1, 0.1 }) do
    scene:play(m.ChangeValue(st.x_tracker, st.x_tracker:get_value() + change, { run_time = 3 }))
  end
  local eq = m.Tex('=')
  eq:next_to(dd, m.RIGHT)
  local second = C.tex({ '\\frac{\\textcolor{' .. C.hex(m.RED) .. '}{\\partial^2 T}}{\\partial x^2}' })
  second:next_to(eq, m.RIGHT)
  scene:play(m.Write(eq))
  scene:play(m.TransformFromCopy(m.VGroup(dd[1], dd[3]), second))
  scene:wait()
end

function T.show_curvature_examples(st)
  local scene = st.scene
  st.x_tracker:set_value(3.6)
  scene:wait()
  scene:play(m.ChangeValue(st.x_tracker, 3.8, { run_time = 4 }))
  scene:wait()
  st.x_tracker:set_value(6.2)
  scene:wait()
  scene:play(m.ChangeValue(st.x_tracker, 6.4, { run_time = 4 }))
  scene:wait()
  local neighbors = m.always_redraw(function()
    local x = st.x_tracker:get_value()
    return m.VGroup(T.v_line(st, x - 0.2, false, m.BLUE), T.v_line(st, x + 0.2, false, m.BLUE))
  end)
  scene:play(m.FadeOut(st.line_group))
  scene:play(m.FadeIn(neighbors))
  scene:play(m.ChangeValue(st.x_tracker, 5, { run_time = 5 }))
  scene:play(m.FadeOut(st.v_line), m.FadeOut(neighbors))
  scene:wait()
end

function T.show_time_changes(st, time)
  local h, scene = st.h, st.scene
  h:setup_clock(false)
  scene:add(h.time_label)
  if st.arrows ~= false then scene:add(h:live_arrows()) end
  scene:add(h.clock)
  h:run_clock(scene, time)
end

return T
