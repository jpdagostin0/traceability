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
local SURFACE = m.BLUE_D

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
  -- The grapher's blue checkerboard torus.
  local torus = S.checker_torus()
  local smooth = swept(TAU)
  scene:remove(sweep)
  scene:add(smooth, st.t_circle, S.s_curve(TAU))
  local word = S.note('\\text{torus}'):scale(1.3)
  word:set_color(m.YELLOW)
  word:to_corner(m.DR, 0.4)
  scene:play(m.FadeOut(smooth), m.FadeIn(torus), m.Write(word), { run_time = 2 })
  scene:wait(2)

  st.torus, st.word, st.both = torus, word, both
end
