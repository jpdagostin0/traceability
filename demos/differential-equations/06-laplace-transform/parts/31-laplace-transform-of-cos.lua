-- LaplaceTransformOfCos: cos(t) fed to the integrating machine: poles above
-- i and -i. With s = 0.2i, e^{-st} turns slowly, times the cosine it traces a
-- flower, and the unit averages go round a star; as the imaginary part of s
-- nears 1 the cosine and the exponential line up and the integral is flung
-- out to the right: the pole.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py, main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local B = require 'parts.breakdown'

return function(scene)
  scene:section('The machine for cos t', { source = 1658 })
  scene:clear()
  local F = L.COS
  local st = B.core({ F = F, func_tex = '\\cos({t})', s0 = { 0.2, 1 }, places = 2, t_max = 60 })
  local ct = st.ct
  B.add(scene, st)
  local cx, cy = -3.6, -0.5
  L.reorient(scene, 0, 0, { -0.44, -0.47, 0 }, 8)
  L.reorient(scene, 28, 69, { cx - 0.42, cy + 0.29, 1.36 }, 7.45, 10, { ct.to(0.02, 1, { run_time = 10 }) })
  scene:section('More complicated', { source = 1673 })
  L.reorient(scene, -38, 81, { cx - 0.24, cy + 0.38, 1.05 }, 8.77, 8, { ct.to(0.02, -1, { run_time = 8 }) })
  L.reorient(scene, 13, 72, { cx - 1.41, cy + 0.26, 1.11 }, 7.37, 6, { ct.to(0.1, 0.57, { run_time = 6 }) })
  -- The integrand.
  scene:section('The function inside the integral', { source = 1688 })
  local rect = m.SurroundingRectangle(st.int_plane.label, { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  scene:play(m.Create(rect))
  scene:wait(4.6)
  scene:section('Upper right: the integrand', { source = 1693 })
  scene:play(L.surround(rect, st.exp_plane.label))
  B.draw_upper_plot(scene, st, 7)
  -- s = 0.2i.
  scene:section('s = 0.2i', { source = 1703 })
  st.graph.graph:set_opacity(0.5)
  L.reorient(scene, 0, 15, { cx - 1.05, cy - 1.03, 0.59 }, 4.66, 4, { ct.to(0, 0.2, { run_time = 4 }) })
  local clock = m.ValueTracker(0)
  local EP = st.exp_plane
  local exp_vect = L.redraw(function()
    local t = clock:get_value()
    local x, y = L.cexp(0, -0.2 * t)
    return L.arrow(EP, 0, 0, x, y, { color = m.YELLOW, stroke_width = 4, tip_length = 0.15 })
  end, true)
  local full = m.ValueTracker(0)
  local full_vect = L.redraw(function()
    local g = m.VGroup()
    if full:get_value() < 0.5 then return g end
    local t = clock:get_value()
    local pts = {}
    local n = math.max(2, math.floor(t * 8))
    for k = 0, n do
      local x, y = F.value(t * k / n, 0, 0.2)
      pts[#pts + 1] = EP:n2p(x, y)
    end
    g:add(m.VMobject(pts, { color = m.TEAL, stroke_width = 2 }))
    local x, y = F.value(t, 0, 0.2)
    g:add(L.arrow(EP, 0, 0, x, y, { color = m.WHITE, stroke_width = 4, tip_length = 0.15 }))
    return g
  end, true)
  local sums = m.ValueTracker(0)
  local growing = L.redraw(function()
    if sums:get_value() < 0.5 then return m.VGroup() end
    return (L.vector_sum(st.int_plane, F, 0, 0.2, math.floor(clock:get_value()), { stroke_width = 2 }))
  end, true)
  local t_label = L.redraw(function()
    return L.tex(string.format('{t} = %.1f', clock:get_value()), { font_size = 30 })
      :next_to(EP.label, m.DOWN, m.LARGE_BUFF, m.LEFT)
  end, true)
  local function tick(run_time, anims)
    local list = { m.ChangeValue(clock, clock:get_value() + run_time, { rate_func = m.linear }) }
    for _, a in ipairs(anims or {}) do list[#list + 1] = a end
    list[#list + 1] = { run_time = run_time }
    scene:play(unpack(list))
  end
  scene:remove(st.path, st.vsum, st.int_vect)
  scene:add(exp_vect, full_vect, growing, t_label)
  scene:section('Just the exponential', { source = 1711 })
  tick(1, { L.surround(rect, EP.label) })
  tick(10)
  scene:section('Times the cosine: a flower', { source = 1722 })
  full:set_value(1)
  tick(12)
  scene:section('Adding the averages: a star', { source = 1734 })
  sums:set_value(1)
  tick(1, { L.surround(rect, st.int_plane.label) })
  tick(10)
  scene:section('It does not converge', { source = 1745 })
  st.graph.graph:set_opacity(0.7)
  L.reorient(scene, 25, 55, { cx - 0.91, cy - 0.76, 0.83 }, 5.93, 5, {
    m.ChangeValue(clock, clock:get_value() + 5, { rate_func = m.linear }) })
  tick(4)
  scene:remove(exp_vect, full_vect, growing, t_label)
  scene:add(st.path, st.vsum, st.int_vect)
  scene:play(m.FadeOut(rect))
  -- A small real part, then raise the imaginary part.
  scene:section('A little decay', { source = 1759 })
  scene:play(ct.to(0.05, 0.2, { run_time = 3 }))
  B.draw_upper_plot(scene, st, 8, 6)
  scene:section('Frequencies line up', { source = 1777 })
  scene:play(ct.to(0.05, 1, { run_time = 14 }))
  scene:section('Imaginary part 1', { source = 1793 })
  B.draw_upper_plot(scene, st, 8, 4)
  L.reorient(scene, 29, 78, { cx - 0.48, cy + 0.16, 2.64 }, 10, 7, { ct.to(0.02, 1, { run_time = 7 }) })
  scene:section('Less decay: the pole', { source = 1810 })
  scene:play(ct.to(0.005, 1, { run_time = 6 }))
  scene:wait(4)
end
