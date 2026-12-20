-- ShowSolutionPoles (derivatives.py): X(s) for m = 1, mu = 2, k = 2,
-- omega = 2 as a surface over the s-plane, seen from the side as the camera
-- pans; then from above, with its four poles s_1 ... s_4 marked: the
-- damped pair -1 +- i and the forcing pair +-2i.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.complex_graph'

return function(scene)
  C.start(scene, 'The four poles', 766)
  local F_0, mass, k, mu, omega = 1, 1, 2, 2, 2
  local function func(s)
    local s2 = G.mul(s, s)
    local a = { s2[1] + omega * omega, s2[2] }
    local b = { mass * s2[1] + mu * s[1] + k, mass * s2[2] + mu * s[2] }
    return G.div({ F_0 * s[1], F_0 * s[2] }, G.mul(a, b))
  end
  local plane = G.s_plane({ x_range = { -3, 3 }, y_range = { -3, 3 }, unit = 1, font_size = 16, faded_line_ratio = 0 })
  local plot = G.complex_graph(plane, func, { cap = 4, resolution = 81, mesh_resolution = 41 })
  scene:add(plane, plot)

  -- Pan around
  scene:move_camera({ phi = 82 * m.DEGREES, theta = -45 * m.DEGREES, zoom = 8 / 5.71, focus = { -0.54, 0.3, 1.06 },
    run_time = 3 })
  scene:move_camera({ phi = 83 * m.DEGREES, theta = -121 * m.DEGREES, zoom = 8 / 5.71, focus = { -0.13, 0.5, 1.02 },
    run_time = 13 })
  scene:wait()

  -- Emphasize the four roots
  local roots = { { -1, 1 }, { -1, -1 }, { 0, 2 }, { 0, -2 } }
  local s_dots, s_labels = m.VGroup(), m.VGroup()
  for n, r in ipairs(roots) do
    local p = plane.n2p(r)
    s_dots:add(G.glow_dot(p))
    local label = m.Tex('s_' .. n, { color = m.YELLOW }):next_to(p, m.RIGHT)
    label:add_background_rectangle({ fill_opacity = 0.6, buff = 0.05 })
    s_labels:add(label)
  end
  scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 }, run_time = 2,
    added_anims = { plot[1]:animate():set_opacity(0.25), plot[2]:animate():set_opacity(0.01) } })
  scene:play(m.LaggedStart(m.FadeIn(s_labels[1]), m.FadeIn(s_labels[2]), m.FadeIn(s_labels[3]), m.FadeIn(s_labels[4]),
    { lag_ratio = 0.25 }),
    m.LaggedStart(m.FadeIn(s_dots[1]), m.FadeIn(s_dots[2]), m.FadeIn(s_dots[3]), m.FadeIn(s_dots[4]),
    { lag_ratio = 0.25 }))
  scene:wait()

  -- Highlight certain roots
  scene:section('Decaying oscillation, still inside', { source = 780 })
  local rect = C.rect({ s_labels[1], s_labels[2], s_dots[1], s_dots[2] }, { color = m.YELLOW })
  scene:play(m.Create(rect))
  scene:wait()
  scene:section('The forcing poles at plus and minus omega i', { source = 801 })
  scene:play(m.Transform(rect, C.rect({ s_labels[3], s_labels[4], s_dots[3], s_dots[4] }, { color = m.YELLOW })))
  scene:wait()
  scene:play(m.FadeOut(rect))
end
