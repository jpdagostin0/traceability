-- SPlane's pieces (exponentials.py): the s-plane with a draggable s, the
-- output plane where e^{st} moves, the graph of Re[e^{st}], and the
-- position and velocity vectors. A state table holds the trackers (s as
-- two trackers, re and im, and the time t).
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/exponentials.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = {}
local exp, abs, max, min = math.exp, math.abs, math.max, math.min

function P.new(s_re, s_im)
  local st = { sr = m.ValueTracker(s_re or -1), si = m.ValueTracker(s_im or 0), t = m.ValueTracker(0) }
  function st.s() return st.sr:get_value(), st.si:get_value() end
  return st
end

--- Animations moving s to `a + bi`.
function P.set_s(st, a, b, opts)
  return m.ChangeValue(st.sr, a, opts), m.ChangeValue(st.si, b, opts)
end

function P.s_plane(range)
  range = range or { -2, 2 }
  local plane = m.ComplexPlane({ x_range = range, y_range = range, width = 7, height = 7,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2 } })
  plane:to_edge(m.LEFT, m.SMALL_BUFF)
  plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  return plane
end

local function s_text(a, b)
  local parts = {}
  if abs(a) > 0.05 or abs(b) < 0.05 then parts[#parts + 1] = string.format('%+.1f', a) end
  if abs(b) > 0.05 then parts[#parts + 1] = string.format('%+.1fi', b) end
  return table.concat(parts, ' ')
end

--- The yellow dot at s and its label `s = a + bi`.
function P.s_dot_and_label(st, plane)
  return m.always_redraw(function()
    local p = plane:n2p(st.s())
    local dot = m.GlowDot(p, { color = m.YELLOW, radius = 0.2 })
    local label = m.Tex('s = ' .. s_text(st.s()), { font_size = 36, color = C.S_COLOR })
    label:next_to(p, m.UR, m.SMALL_BUFF)
    C.backed(label, 0.04)
    return m.VGroup(dot, label)
  end)
end

function P.exp_plane()
  local plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 4, height = 4,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  plane:to_corner(m.DR):shift(m.LEFT * 0.5)
  return plane
end

function P.exp_plane_label(plane, tex)
  local label = C.backed(m.Tex(tex or C.est(), { font_size = 60 }))
  label:next_to(plane:get_corner(m.UL), m.DL, 0.2)
  return label
end

--- The output dot at e^{st} and its label e^{s · t}.
function P.output_dot_and_label(st, plane, s_tex)
  return m.always_redraw(function()
    local a, b = st.s()
    local x, y = C.cexp(a, b, st.t:get_value())
    local p = plane:n2p(x, y)
    local label = m.Tex('e^{' .. C.c(C.S_COLOR, s_tex or 's') .. ' \\cdot ' ..
      C.c(C.T_COLOR, string.format('%.2f', st.t:get_value())) .. '}', { font_size = 36 })
    label:next_to(p, m.UR, m.SMALL_BUFF)
    return m.VGroup(m.GlowDot(p, { color = m.GREEN, radius = 0.2 }), C.backed(label, 0.04))
  end)
end

--- The path of e^{st} from time 0 to `get_t()`.
function P.output_path(st, plane, get_t, opts)
  opts = opts or {}
  return m.always_redraw(function()
    local a, b = st.s()
    local T = get_t and get_t() or st.t:get_value()
    local n = max(2, min(600, math.floor(T * 30)))
    return C.curve(function(t) return plane:n2p(C.cexp(a, b, t)) end, 0, T, n,
      { color = opts.color or m.TEAL, stroke_width = opts.stroke_width or 2, stroke_opacity = opts.opacity or 1 })
  end)
end

function P.graph_axes(width)
  local axes = m.Axes({ x_range = { 0, 24, 1 }, y_range = { -2, 2, 1 }, width = width or 11, height = 2,
    axis_config = { tick_size = 0.05 } })
  local x_label = m.Tex(C.c(C.T_COLOR, 't'), { font_size = 36 }):next_to(axes.x_axis:get_right(), m.UP, 0.15)
  local y_label = m.Tex('\\text{Re}\\left[' .. C.est() .. '\\right]', { font_size = 36 })
  y_label:next_to(axes.y_axis:get_top(), m.UP, m.SMALL_BUFF)
  axes:add(x_label, y_label)
  axes:next_to(m.ORIGIN, m.RIGHT, m.MED_LARGE_BUFF)
  axes:to_edge(m.UP, 0.5)
  return axes
end

--- The graph of Re[e^{st}] for the current s, clipped to the axes.
function P.exp_graph(st, axes)
  return m.always_redraw(function()
    local a, b = st.s()
    return axes:plot(function(t) local x = C.cexp(a, b, t) return x end,
      { color = m.TEAL, stroke_width = 3, samples = 240, clip = true })
  end)
end

function P.graph_v_line(st, axes)
  return m.always_redraw(function()
    local a, b = st.s()
    local t = st.t:get_value()
    local x = C.cexp(a, b, t)
    x = max(-2, min(2, x))
    return m.Line(axes:c2p(t, 0), axes:c2p(t, x), { color = m.WHITE, stroke_width = 2 })
  end)
end

--- Position (blue) and velocity s · position (yellow) vectors.
function P.pv_vectors(st, plane)
  local function arrow(p, q, color)
    return m.Arrow(p, q, { buff = 0, color = color, stroke_width = 4, tip_length = 0.2,
      max_tip_length_to_length_ratio = 0.35 })
  end
  local o = plane:n2p(0, 0)
  local position = m.always_redraw(function()
    local a, b = st.s()
    return arrow(o, plane:n2p(C.cexp(a, b, st.t:get_value())), m.BLUE)
  end)
  local velocity = m.always_redraw(function()
    local a, b = st.s()
    local x, y = C.cexp(a, b, st.t:get_value())
    local vx, vy = C.cmul(a, b, x, y)
    return arrow(plane:n2p(x, y), plane:n2p(x + vx, y + vy), m.YELLOW)
  end)
  return position, velocity
end

--- Lets time run from 0 to `time` (manim's play_time_forward).
function P.play_time_forward(scene, st, time, added)
  st.t:set_value(0)
  local list = { m.ChangeValue(st.t, time, { run_time = time, rate_func = m.linear }) }
  for _, a in ipairs(added or {}) do list[#list + 1] = a end
  scene:play(unpack(list))
end

--- A small graph of Re[e^{st}] in a framed box (get_exp_graph_icon).
function P.exp_graph_icon(a, b)
  local axes = m.Axes({ x_range = { 0, 7 }, y_range = { -4, 4 }, width = 1, height = 1,
    axis_config = { tick_size = 0.035, stroke_width = 1, include_tip = false } })
  local k = a > 0 and 0.1 or 0.2
  local graph = axes:plot(function(t) return (C.cexp(a * k, b, t)) end,
    { color = m.YELLOW, stroke_width = 2, samples = 80, clip = true })
  local rect = m.SurroundingRectangle(axes, { color = m.WHITE, stroke_width = 1, fill_color = m.BLACK, fill_opacity = 1 })
  return m.VGroup(rect, axes, graph)
end

return P
