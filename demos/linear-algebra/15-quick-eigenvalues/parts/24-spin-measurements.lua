-- SpinMeasurements: a Stern-Gerlach style magnet; each particle lands either
-- at +1 or at -1 on the screen, never in between.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- manim's get_prism: a flat polygon extruded by `depth` along OUT.
local function prism(verts, depth)
  local g = m.VGroup()
  local zv = m.vec(0, 0, depth)
  local bottom = m.Polygon(unpack(verts))
  bottom:set_fill(m.GREY, 1)
  bottom:set_stroke(m.GREY_D, 1)
  g:add(bottom)
  local n = #verts
  for i = 1, n do
    local a, b = m.tovec(verts[i]), m.tovec(verts[i % n + 1])
    local face = m.Polygon(a, b, b + zv, a + zv)
    face:set_fill(m.GREY_B, 1)
    face:set_stroke(m.GREY_D, 1)
    g:add(face)
  end
  local top = m.Polygon(unpack(verts))
  top:shift(zv)
  top:set_fill(m.GREY_A, 1)
  top:set_stroke(m.GREY_D, 1)
  g:add(top)
  return g
end

return function(scene)
  C.start(scene, 'Spin measurements are +1 or -1', 483)
  scene:set_camera_orientation({ phi = 70 * m.DEGREES, theta = (-70 - 90) * m.DEGREES, zoom = 0.8,
    focus = { 0, 1.5, 0 } })
  scene:begin_ambient_camera_rotation(0.01)
  local UL, UR, DL, DR, UP, DOWN, LEFT, RIGHT = m.UL, m.UR, m.DL, m.DR, m.UP, m.DOWN, m.LEFT, m.RIGHT
  local north_bar = prism({ UL + 0.5 * DOWN, UR + 0.5 * DOWN, DR, 2 * DOWN, DL }, 2)
  local south_bar = prism({ DOWN + 2 * LEFT, UP + 2 * LEFT, UL, LEFT, RIGHT, UR, UP + 2 * RIGHT, DOWN + 2 * RIGHT }, 2)
  local N = m.Text('N', { color = m.BLACK })
  N:move_to(north_bar:get_center() + m.vec(0, 0, 1.03))
  local S = m.Text('S', { color = m.BLACK })
  S:move_to(south_bar:get_center() + m.vec(0, 0, 1.03))
  S:set_y(-0.5)
  north_bar:add(N)
  south_bar:add(S)
  south_bar:move_to(m.ORIGIN, m.UP)
  south_bar:shift(0.5 * UP)
  north_bar:move_to(south_bar:get_top(), DOWN)
  local machine = m.VGroup(north_bar, south_bar)

  local screen = m.Rectangle({ width = 5 * 16 / 9, height = 5, fill_color = m.GREY_D, fill_opacity = 1,
    stroke_color = m.WHITE, stroke_width = 2 })
  local axes = m.VGroup(m.Line({ -3, 0, 0 }, { 3, 0, 0 }), m.Line({ 0, -3, 0 }, { 0, 3, 0 }))
  local pz = m.Tex('+z')
  pz:next_to(m.vec(0, 2, 0), m.RIGHT)
  local mz = m.Tex('-z')
  mz:next_to(m.vec(0, -2, 0), m.RIGHT)
  axes:add(pz, mz)
  axes:shift(0.1 * m.OUT)
  screen:shift(5 * m.IN)
  axes:shift(5 * m.IN)
  local everything = m.VGroup(screen, axes, machine)
  everything:rotate(89.5 * m.DEGREES, { axis = m.RIGHT, about_point = m.ORIGIN })
  scene:play(m.FadeIn(screen), m.FadeIn(axes), m.FadeIn(machine))
  scene:wait()

  local function path(t)
    local z
    if t < -1 then z = 0 elseif t < 1 then z = 0.25 * (t + 1) ^ 2 else z = t end
    return { 0, t, z / 5 }
  end
  local high = m.ParametricCurve(path, { t_range = { -5, 5 }, color = m.BLUE, stroke_width = 10 })
  local low = high:copy():stretch(-1, 3, { about_point = m.ORIGIN })
  -- manim draws 20 random beams; these are the first ten of a fixed draw.
  for _, spin in ipairs({ 1, -1, -1, 1, -1, 1, 1, -1, 1, -1 }) do
    local beam = spin > 0 and high or low
    local circ = m.Circle({ radius = 0.5, color = m.BLUE, stroke_width = 6 })
    circ:rotate(90 * m.DEGREES, { axis = m.RIGHT })
    circ:move_to(m.vec(0, 5, spin))
    local tex = m.Tex(spin > 0 and '+1' or '-1')
    tex:rotate(90 * m.DEGREES, { axis = m.RIGHT })
    tex:move_to(circ:get_left() + m.vec(-0.3, 0, 0))
    scene:play(m.LaggedStart(m.VShowPassingFlash(beam:copy(), { time_width = 0.5 }),
      m.AnimationGroup(m.VFadeInThenOut(circ), m.VFadeInThenOut(tex)), { lag_ratio = 0.6 }))
  end
  scene:stop_ambient_camera_rotation()
end
