-- TwoDGaussianAsADistribution in two pieces: `intro` (darts on a board,
-- then the graph of the density rising out of the plane and changing its
-- spread) and `radial` (the density depends only on the distance: a blob
-- turning about the origin, and the board turned).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Changes for the port: manimgl's GlowDots are a dot with a faint halo;
-- the camera roll (frame.set_gamma) that turns the board is the board
-- itself turning about its centre; the ambient minutes of darts at the end
-- are left out.
local m = require 'manim'
local G = require 'parts.gauss'
local H = require 'parts.herschel'

local exp, TAU, PI = math.exp, 2 * math.pi, math.pi
local D = {}

local function func(u, v, sigma) return exp(-(u * u + v * v) / (sigma * sigma)) / sigma end

local function get_graph(plane, sigma)
  local unit = plane.x_axis:get_unit_size()
  local surface = m.Surface(function(u, v)
    return plane:c2p(u, v) + m.vec(0, 0, unit * func(u, v, sigma))
  end, { u_range = { -2, 2 }, v_range = { -2, 2 }, resolution = { 40, 40 }, color = m.BLUE_E, opacity = 0.5 })
  local mesh = m.SurfaceMesh(surface, { resolution = { 9, 9 }, stroke_color = m.WHITE, stroke_width = 0.5,
    stroke_opacity = 0.5 })
  mesh:shift(0.01 * m.OUT)
  return m.Group(surface, mesh)
end

function D.intro(scene)
  local plane = H.get_plane()
  scene:add(plane)
  local dartboard = H.get_dartboard(plane)
  dartboard:save_state()
  dartboard:set_opacity(0)
  scene:add(dartboard)
  scene:play(H.twinkle(plane, 60, 6, 3))
  scene:play(H.twinkle(plane, 40, 4, 5), m.Restore(dartboard, { run_time = 4, rate_func = m.linear }))

  -- Graph
  local focus = plane:c2p(0, 0)
  local graph1 = get_graph(plane, 0.8)
  local graph2, graph3 = get_graph(plane, 1.0), get_graph(plane, 0.6)
  local flat = graph1:copy():apply_points(function(x, y, z) return x, y, focus[3] end)
  flat:set_opacity(0)
  scene:add(flat)
  scene:move_camera(G.orient(20, 70, { focus = focus + 0.5 * m.OUT, run_time = 3, added_anims = {
    m.Transform(flat, graph1, { run_time = 3 }),
  } }))
  scene:move_camera(G.orient(-20, nil, { run_time = 4 }))
  local saved = graph1:copy()
  scene:play(m.Transform(flat, graph2, { run_time = 2 }))
  scene:play(m.Transform(flat, graph3, { run_time = 2 }))
  scene:play(m.Transform(flat, saved, { run_time = 2 }))
  scene:move_camera(G.orient(0, 0, { focus = m.ORIGIN, run_time = 3, added_anims = {
    m.FadeOut(flat, { run_time = 3 }),
  } }))
  D.plane, D.dartboard = plane, dartboard
end

--- The radial-symmetry beat, on its own plane and board (a cutaway).
function D.radial(scene)
  local plane = H.get_plane()
  local dartboard = H.get_dartboard(plane, 0.2)
  scene:add(plane, dartboard)
  local blob = m.Circle({ radius = 0.2, color = m.TEAL, stroke_width = 2, fill_color = m.TEAL, fill_opacity = 0.5 })
  blob:move_to(plane:c2p(0.5, 0.5))
  local o = plane:c2p(0, 0)
  local angle = m.ValueTracker(0)
  local moving = m.always_redraw(function()
    local a = angle:get_value()
    local b = blob:copy():rotate(a, { about_point = o })
    local c = b:get_center()
    local line = m.DashedLine(o, c, { color = m.TEAL, stroke_width = 2, dash_length = 0.025 })
    local arrow = m.Arrow(c + 0.75 * m.vec(1, 1, 0), c + 0.2 * m.vec(1, 1, 0), { color = m.RED, buff = 0 })
    return m.VGroup(line, b, arrow)
  end)
  scene:play(m.FadeIn(moving))
  scene:wait()
  scene:play(m.ChangeValue(angle, TAU, { run_time = 6 }))
  scene:wait()
  scene:play(m.FadeOut(moving), m.ApplyMethod(dartboard, function(d) d:set_opacity(0.75) end))
  scene:play(m.Rotate(dartboard, -0.75 * PI, { about_point = o, run_time = 6, rate_func = m.there_and_back }))
  scene:wait()
end

return D
