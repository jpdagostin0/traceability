-- A second example: a graph below the xy plane with two peaks, and its
-- gradient field drawn on top. Near the peaks the arrows point uphill;
-- long (red) arrows sit over steep, plunging parts of the graph, short
-- (blue) ones over the shallow tops: the length is the steepness.
--
-- No source class (the video's graph was a live 3D grapher): built from
-- the captions in the manim style of the video's other scenes. The
-- function, -(|p - (1,0)|^2 |p + (1,0)|^2) / 2 - 0.4, is a stand-in with
-- the shape the narration describes.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local sqrt = math.sqrt

return function(scene)
  scene:section('Another graph', { source = 258 })
  scene:clear()
  local camera = { phi = 62 * DEG, theta = -72 * DEG, zoom = 0.95, focus = { 0, 0, -1.1 } }
  scene:set_camera_orientation(camera)
  local axes, labels = C.axes({ z_range = { -3.5, 1.5, 1 } })
  local surface = C.two_peaks()
  scene:play(m.FadeIn(axes), m.FadeIn(labels))
  scene:play(m.FadeIn(surface), { run_time = 2 })
  scene:wait(2)

  local field = m.VectorField(function(p) return m.vec(C.grad_g(p[1], p[2])) end, {
    x_min = -3, x_max = 3, y_min = -2.5, y_max = 2.5, max_magnitude = 20, z = 0.02,
    vector_config = { stroke_width = 3, tip_length = 0.12, max_tip_length_to_length_ratio = 0.25 },
  })
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait(1)

  -- 4:28, all negative, two peaks.
  scene:section('Below the plane, two peaks', { source = 268 })
  local peaks = m.VGroup()
  for _, x in ipairs({ -1, 1 }) do
    peaks:add(m.Dot({ x, 0, C.GS * C.g(x, 0) + 0.03 }, { color = m.PINK, radius = 0.09 }))
  end
  local below = C.hud(m.Text('all below the $xy$-plane, two peaks', { font_size = 32 }))
  scene:play(m.FadeIn(below), m.LaggedStartMap(m.GrowFromCenter, peaks))
  scene:wait(2)

  -- 4:32, the gradient field.
  scene:section('The gradient field', { source = 272 })
  local name = C.hud(m.Text('gradient field: the vector field of $\\nabla f$', { font_size = 32 }))
  scene:play(m.FadeOut(below), m.FadeIn(name))
  scene:wait(4)

  -- 4:38, near the peaks everything points uphill.
  scene:section('Pointing uphill, towards the peaks', { source = 278 })
  local near = m.VGroup()
  for _, arrow in ipairs(field.submobjects) do
    local q = arrow.field_point
    local d = math.min((q[1] - 1) ^ 2 + q[2] ^ 2, (q[1] + 1) ^ 2 + q[2] ^ 2)
    if d < 0.8 then near:add(arrow) end
  end
  scene:play(m.FadeOut(name))
  scene:play(m.LaggedStartMap(m.Indicate, near, { lag_ratio = 0.05, run_time = 3 }))
  scene:wait(2)
  scene:move_camera({ phi = 52 * DEG, theta = -84 * DEG, zoom = 1.25, focus = { 1, 0.3, -0.6 }, run_time = 3 })
  scene:wait(1)

  -- 4:50, the very top one stems from a point just shy of the peak.
  scene:section('Just shy of the peak', { source = 290 })
  local q = m.vec(1, 0.5, 0)
  local on_graph = m.vec(q[1], q[2], C.GS * C.g(q[1], q[2]) + 0.03)
  local drop = m.DashedLine(q + m.vec(0, 0, 0.02), on_graph, { color = m.PINK, stroke_width = 3 })
  local spot = m.Dot(on_graph, { color = m.PINK, radius = 0.07 })
  scene:play(m.Create(drop), m.GrowFromCenter(spot), { run_time = 1.5 })
  scene:wait(4)
  local uphill = C.hud(m.TexText('each arrow: the direction of steepest ascent', { font_size = 32 }))
  scene:play(m.FadeIn(uphill))
  scene:wait(5)
  scene:play(m.FadeOut(drop), m.FadeOut(spot))
  scene:move_camera({ phi = camera.phi, theta = camera.theta, zoom = camera.zoom, focus = camera.focus, run_time = 3 })

  -- 5:07, what does the length mean? Red: very long, the graph steep.
  scene:section('What does the length mean?', { source = 307 })
  local question = C.hud(m.TexText('What does the length mean?', { font_size = 34, color = m.YELLOW }))
  scene:play(m.FadeOut(uphill), m.FadeIn(question))
  scene:wait(2)
  -- 5:10, the red vectors: a long cue, given a second more than the video has.
  scene:section('Red: very long', { source = 310 })
  local long, short = m.VGroup(), m.VGroup()
  for _, arrow in ipairs(field.submobjects) do
    local p = arrow.field_point
    local gx, gy = C.grad_g(p[1], p[2])
    local n = sqrt(gx * gx + gy * gy)
    if n > 15 then long:add(arrow) elseif n < 1.5 then short:add(arrow) end
  end
  scene:play(m.LaggedStartMap(m.Indicate, long, { lag_ratio = 0.02, run_time = 2.5 }))
  scene:wait(4.5)

  -- 5:16, those points of the graph are way off screen.
  scene:section('Steep, way off screen', { source = 316 })
  local plunges = m.VGroup()
  for _, p in ipairs({ { 2.5, 1 }, { -2.5, -1 }, { 2, -2 }, { -2, 2 } }) do
    plunges:add(m.DashedLine({ p[1], p[2], 0.02 }, { p[1], p[2], -6 }, { color = m.RED, stroke_width = 2 }))
  end
  scene:play(m.LaggedStartMap(m.Create, plunges, { lag_ratio = 0.2, run_time = 2.5 }))
  scene:wait(5)

  -- 5:27, blue ones: a shallow slope; at the peaks things level off.
  scene:section('Blue: shallow slopes', { source = 327 })
  scene:play(m.FadeOut(plunges))
  scene:play(m.LaggedStartMap(m.Indicate, short, { lag_ratio = 0.05, run_time = 2.5 }))
  scene:wait(1)

  -- 5:35, the length is the steepness of that direction.
  scene:section('Length = steepness', { source = 335 })
  local length = C.hud(m.Text('length of $\\nabla f$ = steepness of the steepest ascent', { font_size = 30 }))
  scene:play(m.FadeOut(question), m.FadeIn(length))
  scene:wait(4)
end
