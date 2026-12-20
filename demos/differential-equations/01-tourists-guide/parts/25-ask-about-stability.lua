-- AskAboutStability (phase_space.py): the two fixed points, the
-- pendulum at rest hanging and balanced upright; nudged a little, one
-- state spirals back and the other falls away.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

local DEG = math.pi / 180

return function(scene)
  scene:section('Fixed points', { source = 1207 })
  C.reset(scene)
  local plane = P.plane({ x_max = 15 })
  local field = m.VectorField(P.field_func(plane, P.BIG), { max_magnitude = 3 })
  scene:add(plane, field)
  local cfg = P.BIG
  local th1, om1 = m.ValueTracker(60 * DEG), m.ValueTracker(1)
  local d1 = P.driver(scene, th1, om1, cfg)
  d1:track()
  local state1 = P.state_picture(scene, d1, cfg)
  state1:to_edge(m.DOWN, m.SMALL_BUFF)
  P.show_state(scene, state1, d1)
  local dot1 = P.state_dot(plane, d1)
  scene:add(dot1)

  -- show_fixed_points
  scene:play(m.ChangeValue(th1, 0), m.ChangeValue(om1, 0), { run_time = 3 })
  scene:wait()
  local th2, om2 = m.ValueTracker(60 * DEG), m.ValueTracker(1)
  local d2 = P.driver(scene, th2, om2, cfg)
  d2:track()
  local state2 = P.state_picture(scene, d2, cfg)
  state2:to_corner(m.DR, m.SMALL_BUFF)
  local dot2 = P.state_dot(plane, d2, m.BLUE)
  scene:play(m.FadeIn(state2))
  P.show_state(scene, state2, d2)
  scene:add(dot2)
  scene:play(m.ChangeValue(th2, math.pi), m.ChangeValue(om2, 0), { run_time = 2 })
  scene:wait()

  -- label_fixed_points
  scene:section('Stable or not', { source = 1224 })
  local fp1, fp2 = plane:c2p(0, 0), plane:c2p(math.pi, 0)
  local label = m.TexText('Fixed points'):scale(1.5)
  label:next_to(m.VGroup(m.Dot(fp1), m.Dot(fp2)), m.UP, 2):shift(m.SMALL_BUFF * m.DOWN)
  label:add_background_rectangle({ opacity = 0.6 })
  local arrows = m.VGroup(m.Arrow(label:get_bottom(), fp1, { color = m.PINK }),
    m.Arrow(label:get_bottom(), fp2, { color = m.BLUE }))
  scene:play(field:animate():set_opacity(0.5), m.FadeInFromDown(label))
  scene:play(m.Create(arrows))
  scene:wait(2)

  -- ask_about_stability
  local question = m.TexText('Stable?'):scale(2):shift(m.FRAME_WIDTH * m.RIGHT / 4):to_edge(m.UP)
  question:add_background_rectangle({ opacity = 0.6 })
  scene:play(m.Write(question))
  scene:play(m.FadeOut(m.VGroup(label, arrows)))
  scene:wait(11)

  -- show_nudges: 0.1 up-left, then the flow for 20 s.
  scene:section('Nudging them', { source = 1232 })
  scene:play(m.ChangeValue(th1, -0.1), m.ChangeValue(om1, 0.1), m.ChangeValue(th2, math.pi - 0.1),
    m.ChangeValue(om2, 0.1), { rate_func = m.rush_from })
  local s1, s2 = d1:flow(32), d2:flow(32)
  scene:add(P.trajectory(scene, plane, s1, { color = m.PINK, stroke_width = 2 }),
    P.trajectory(scene, plane, s2, { color = m.BLUE, stroke_width = 2 }))
  scene:wait(15)
  scene:section('How to compute stability', { source = 1249 })
  scene:wait(15)
  state1.pendulum:unfollow(scene)
  state2.pendulum:unfollow(scene)
end
