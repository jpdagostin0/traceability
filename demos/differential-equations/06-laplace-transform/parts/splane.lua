-- SPlane (the 2025 Laplace videos' base class for e^{st}): the s-plane with
-- its s dot and label, e^{st} as a dot and path in its own plane, and the graph
-- of Re[e^{st}] over time, all following a complex tracker and a clock.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/
-- exponentials.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

local S = {}

function S.build(opts)
  opts = opts or {}
  local st = {}
  st.ct = L.ComplexTracker(opts.s0[1], opts.s0[2])
  st.clock = m.ValueTracker(0)
  local ct, clock = st.ct, st.clock
  local s_plane = L.plane({ -2, 2 }, { -2, 2 }, { width = 7 })
  s_plane:to_edge(m.LEFT, m.SMALL_BUFF)
  st.s_plane = s_plane
  st.s_dot, st.s_label = L.s_dot_and_label(s_plane, ct, { font_size = 30 })
  local exp_plane = L.exp_plane({ -2, 2 }, 4)
  exp_plane:to_corner(m.DR):shift(0.5 * m.LEFT)
  st.exp_plane = exp_plane
  st.exp_label = L.tex('e^{{s}{t}}', { font_size = 54 }):next_to(exp_plane:get_corner(m.UL), m.DL, 0.2)
  local s_tex = opts.s_tex or 's'
  local function path(t1, opacity)
    local sr, si = ct.get()
    local pts = {}
    local n = math.max(2, math.floor(t1 * 15))
    for k = 0, n do
      local x, y = L.cexp(sr * t1 * k / n, si * t1 * k / n)
      local r = L.cabs(x, y)
      if r > 3 then x, y = 3 * x / r, 3 * y / r end
      pts[#pts + 1] = exp_plane:n2p(x, y)
    end
    return m.VMobject(pts, { color = m.TEAL, stroke_width = 2, opacity = opacity })
  end
  st.preview = m.always_redraw(function() return path(opts.preview_t or 50, 0.5) end)
  st.path = m.always_redraw(function() return path(clock:get_value(), 1) end)
  st.out = m.always_redraw(function()
    local sr, si = ct.get()
    local t = clock:get_value()
    local x, y = L.cexp(sr * t, si * t)
    local p = exp_plane:n2p(x, y)
    local label = L.tex(string.format('e^{%s \\cdot {\\textcolor{%s}{%.2f}}}', s_tex == 's' and '{s}' or s_tex, L.T_HEX, t),
      { font_size = 30 })
    label:next_to(p, m.UR, 0.1)
    return m.VGroup(m.Dot(p, { radius = 0.07, color = m.GREEN }), label)
  end)
  -- The graph of Re[e^{st}] for t in [0, 12].
  local axes = m.Axes({ x_range = { 0, 12, 1 }, y_range = { -2, 2, 1 }, x_length = 6.2, y_length = 2,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:move_to(m.vec(3.9, 2.4, 0))
  st.axes = axes
  st.axes_labels = m.VGroup(
    L.tex('{t}', { font_size = 30 }):next_to(axes.x_axis:get_right(), m.UP, 0.15),
    L.tex('\\text{Re}\\left[e^{{s}{t}}\\right]', { font_size = 30 }):next_to(axes.y_axis:get_top(), m.UP, 0.1)
  )
  st.graph = m.always_redraw(function()
    local sr, si = ct.get()
    local pts = {}
    for k = 0, 120 do
      local t = 12 * k / 120
      local x = L.cexp(sr * t, si * t)
      pts[#pts + 1] = axes:c2p(t, math.max(-2.2, math.min(2.2, x)))
    end
    return m.VMobject(pts, { color = m.TEAL, stroke_width = 3 })
  end)
  st.v_line = m.always_redraw(function()
    local sr, si = ct.get()
    local t = clock:get_value()
    if t > 12 then t = 12 end
    local x = L.cexp(sr * t, si * t)
    return m.Line(axes:c2p(t, 0), axes:c2p(t, math.max(-2.2, math.min(2.2, x))), { color = m.WHITE, stroke_width = 2 })
  end)
  return st
end

function S.add(scene, st)
  scene:add(st.s_plane, st.s_dot, st.s_label, st.exp_plane, st.exp_label, st.preview, st.path, st.out,
    st.axes, st.axes_labels, st.graph, st.v_line)
end

--- Plays `anims` (or waits) for `run_time` while the clock runs (t_tracker
--- with its dt updater).
function S.tick(scene, st, run_time, anims)
  local list = { m.ChangeValue(st.clock, st.clock:get_value() + run_time, { rate_func = m.linear }) }
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  list[#list + 1] = { run_time = run_time }
  scene:play(unpack(list))
end

return S
