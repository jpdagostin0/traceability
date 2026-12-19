-- Letting both inputs run: the red circle (s free) sweeps around the z-axis
-- as t runs, and the surface it leaves behind is a torus.
--
-- Built from the captions (no 3b1b/videos Scene class: Grant Sanderson's
-- Khan Academy lesson used a 3D grapher here); continues part 05's screen.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local TAU = 2 * math.pi
local SURFACE = m.interpolate_color(m.BLUE_E, m.BLACK, 0.2)

--- The part of the torus with t in [0, upto] (manim's Torus has v from the
--- inner equator; the video's F has s from the outer one, the same surface).
local function swept(upto)
  local nu = math.max(2, math.ceil(64 * upto / TAU))
  return m.Surface(function(t, s) return S.F(t, s) end, {
    u_range = { 0, upto }, v_range = { 0, TAU }, resolution = { nu, 32 },
    color = SURFACE, opacity = 0.85,
  })
end

return function(scene)
  local st = scene.state
  scene:section('Both inputs run freely', { source = 319 })
  local both = S.note('\\text{both } ' .. S.t() .. '\\text{ and }' .. S.s() .. '\\text{ run freely}')
  both:move_to(st.t_fixed, m.LEFT)
  scene:play(m.FadeOut(st.t_fixed), m.FadeOut(st.s_free), m.FadeIn(both))
  scene:wait(2)

  scene:section('The circle sweeps through space', { source = 326 })
  local tt = m.ValueTracker(0)
  local sweep = m.always_redraw(function()
    local upto = tt:get_value()
    local circle = S.s_curve(upto)
    if upto < 0.02 then return m.VGroup(circle) end
    return m.VGroup(swept(upto), circle)
  end)
  scene:remove(st.s_circle, st.mover)
  scene:add(sweep)
  scene:move_camera(S.view(S.GRAPH_VIEW, { phi = 60 * m.DEGREES, theta = -40 * m.DEGREES, run_time = 9,
    added_anims = { m.ChangeValue(tt, TAU, { run_time = 9, rate_func = m.linear }) } }))

  scene:section('A donut: the torus', { source = 340 })
  local torus = m.Torus({ r1 = 3, r2 = 1, resolution = { 64, 32 }, color = SURFACE, opacity = 0.85 })
  local mesh = m.SurfaceMesh(torus, { resolution = { 25, 13 }, stroke_color = m.BLUE_B, stroke_width = 1,
    stroke_opacity = 0.6 })
  scene:remove(sweep)
  scene:add(torus, st.t_circle, S.s_curve(TAU))
  local word = S.note('\\text{torus}'):scale(1.3)
  word:set_color(m.YELLOW)
  word:to_corner(m.DR, 0.4)
  scene:play(m.Create(mesh, { lag_ratio = 0.02, run_time = 2 }), m.Write(word))
  scene:wait(2)

  st.torus, st.mesh, st.word, st.both = torus, mesh, word, both
end
