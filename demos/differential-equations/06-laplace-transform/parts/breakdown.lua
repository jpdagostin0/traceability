-- BreakDownLaplaceTransform's machine: the s-plane with |F(s)| over it on the
-- left (3D), and on the right, fixed in frame, the integrand f(t)e^{-st} as a
-- path (upper plane) and its unit-interval averages added tip to tail with
-- the integral's vector (lower plane). Also LaplaceTransformOfCos's base.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/
-- integration.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

local B = {}

--- Builds the pieces (not added): `opts.F` (L.exp_sum), `opts.func_tex`,
--- `opts.s0` = { re, im }, `opts.t_max`, `opts.x_range` of the s-plane.
function B.core(opts)
  local st = {}
  local F = opts.F
  st.F = F
  st.ct = L.ComplexTracker(opts.s0[1], opts.s0[2])
  local ct = st.ct
  local xr = opts.x_range or { -3, 3 }
  local s_plane = L.plane(xr, xr, { width = 6, font_size = 16 })
  s_plane:move_to(m.vec(-3.6, -0.5, 0))
  st.s_plane = s_plane
  st.s_dot, st.s_label = L.s_dot_and_label(s_plane, ct, { font_size = 24, places = opts.places or 1 })
  local unit = s_plane.x_axis:get_unit_size()
  local cap = opts.cap or 5
  st.graph = m.get_complex_graph(s_plane, function(x, y) return F.transform(x, y) end,
    { resolution = opts.resolution or { 61, 61 }, max_height = cap, mesh_resolution = { 31, 31 } })
  st.tracer = L.redraw(function()
    local sr, si = ct.get()
    local fr, fi = F.transform(sr, si)
    local h = L.height(L.cabs(fr, fi), unit, cap)
    local p = s_plane:n2p(sr, si)
    local top = p + m.vec(0, 0, h)
    return m.VGroup(m.Line(p, top, { color = m.WHITE, stroke_width = 3 }),
      m.Dot(top, { radius = 0.07, color = m.TEAL }))
  end)
  -- Right panel.
  local exp_plane = L.exp_plane({ -1, 1 }, 3)
  exp_plane:move_to(m.vec(3.1, 1.9, 0))
  local int_plane = L.exp_plane({ -2, 2 }, 3)
  int_plane:move_to(m.vec(3.1, -2.0, 0))
  L.add_labels(int_plane, 12)
  local func_tex = opts.func_tex
  exp_plane.label = L.tex(func_tex .. ' e^{-{s}{t}}', { font_size = 30 })
  exp_plane.label:next_to(exp_plane, m.RIGHT, 0.2, m.UP)
  int_plane.label = L.tex('\\int_0^\\infty ' .. func_tex .. ' e^{-{s}{t}} d{t}', { font_size = 22 })
  int_plane.label:next_to(int_plane, m.RIGHT, 0.2, m.UP)
  local back = m.Rectangle({ width = 6, height = 9, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
  back:move_to(m.vec(4.45, 0, 0))
  st.panel = m.VGroup(back, exp_plane, int_plane, exp_plane.label, int_plane.label)
  st.panel:fix_in_frame()
  st.exp_plane, st.int_plane = exp_plane, int_plane
  local t_max = opts.t_max or 40
  st.t_max = t_max
  st.path = L.dynamic_path(exp_plane, F, ct, { t_max = t_max, fixed = true })
  st.path = L.redraw(function()
    local sr, si = ct.get()
    local g = m.VGroup()
    for n = 0, t_max - 1 do
      local pts = {}
      local far = false
      for k = 0, 8 do
        local x, y = F.value(n + k / 8, sr, si)
        local r = L.cabs(x, y)
        if r > 4 then x, y, far = 4 * x / r, 4 * y / r, true end
        pts[#pts + 1] = exp_plane:n2p(x, y)
      end
      if far then break end
      g:add(m.VMobject(pts, { color = L.STAGGERED[n % 2 + 1], stroke_width = 2 }))
    end
    return g
  end, true)
  st.count = m.ValueTracker(t_max)
  st.vsum = L.redraw(function()
    local sr, si = ct.get()
    local n = math.floor(st.count:get_value())
    return (L.vector_sum(int_plane, F, sr, si, n, { stroke_width = 2 }))
  end, true)
  st.int_vect = L.redraw(function()
    local sr, si = ct.get()
    local fr, fi = F.transform(sr, si)
    local r = L.cabs(fr, fi)
    if r > 2.2 then fr, fi = fr * 2.2 / r, fi * 2.2 / r end
    return m.VGroup(L.arrow(int_plane, 0, 0, fr, fi, { color = m.WHITE, stroke_width = 3 }),
      m.Dot(int_plane:n2p(fr, fi), { radius = 0.05, color = m.PINK }))
  end, true)
  return st
end

--- add_core_pieces: everything on screen.
function B.add(scene, st)
  scene:add(st.s_plane, st.graph, st.tracer, st.s_dot, st.s_label, st.panel, st.path, st.vsum, st.int_vect)
end

--- draw_upper_plot: the path and the vector sum grow together over
--- `draw_time` (12) seconds, `rate_multiple` (2) unit pieces a second.
function B.draw_upper_plot(scene, st, draw_time, rate_multiple)
  draw_time = draw_time or 12
  local n = math.floor((rate_multiple or 2) * draw_time)
  local t = m.ValueTracker(0)
  local sr, si = st.ct.get()
  local F, exp_plane = st.F, st.exp_plane
  local growing = L.redraw(function()
    local tt = t:get_value()
    local pts = {}
    local steps = math.max(2, math.floor(tt * 10))
    for k = 0, steps do
      local x, y = F.value(tt * k / steps, sr, si)
      local r = L.cabs(x, y)
      if r > 4 then x, y = 4 * x / r, 4 * y / r end
      pts[#pts + 1] = exp_plane:n2p(x, y)
    end
    local ex, ey = F.value(tt, sr, si)
    local er = L.cabs(ex, ey)
    if er > 4 then ex, ey = 4 * ex / er, 4 * ey / er end
    local g = m.VGroup(m.VMobject(pts, { color = m.TEAL, stroke_width = 2 }),
      L.arrow(exp_plane, 0, 0, ex, ey, { color = m.YELLOW, stroke_width = 3 }))
    g:add((L.vector_sum(st.int_plane, F, sr, si, math.ceil(tt), { stroke_width = 2 })))
    return g
  end, true)
  scene:remove(st.path, st.vsum, st.int_vect)
  scene:add(growing)
  scene:play(m.ChangeValue(t, n, { rate_func = m.linear }), { run_time = draw_time })
  scene:remove(growing)
  scene:add(st.path, st.vsum, st.int_vect)
  scene:wait()
end

return B
