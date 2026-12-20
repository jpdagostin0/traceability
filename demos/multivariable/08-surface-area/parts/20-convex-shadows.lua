-- The video's closing remark (no scene code in sphere_area.py; the shadow
-- scenes it shows come from another project), built from the captions in
-- the same style: a convex solid tumbling above a plane, its shadow
-- changing; averaged over all orientations the shadow's area is a quarter
-- of the surface area.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

return function(scene)
  scene:section('Any convex shape', { source = 915 })
  scene:clear()
  scene:set_camera_orientation({ phi = 70 * DEG, theta = -110 * DEG, zoom = 0.9, focus = m.vec(0, 0, 1) })
  local plane = m.Square({ side_length = 8 })
  plane:set_fill(m.GREY_E, 0.6)
  plane:set_stroke(m.GREY_B, 1)
  local cube = m.VGroup()
  for _, f in ipairs({
    { n = { 0, 0, 1 }, u = { 1, 0, 0 }, v = { 0, 1, 0 } }, { n = { 0, 0, -1 }, u = { 0, 1, 0 }, v = { 1, 0, 0 } },
    { n = { 1, 0, 0 }, u = { 0, 1, 0 }, v = { 0, 0, 1 } }, { n = { -1, 0, 0 }, u = { 0, 0, 1 }, v = { 0, 1, 0 } },
    { n = { 0, 1, 0 }, u = { 0, 0, 1 }, v = { 1, 0, 0 } }, { n = { 0, -1, 0 }, u = { 1, 0, 0 }, v = { 0, 0, 1 } },
  }) do
    local n, u, v = m.vec(unpack(f.n)), m.vec(unpack(f.u)), m.vec(unpack(f.v))
    local face = m.Polygon(n + u + v, n - u + v, n - u - v, n + u - v,
      { fill_color = m.BLUE_D, fill_opacity = 1, stroke_color = m.WHITE, stroke_width = 0.5 })
    face:set_shade_in_3d(true)
    cube:add(face)
  end
  cube:scale(0.8)
  cube:rotate(30 * DEG, { axis = m.RIGHT })
  cube:rotate(20 * DEG, { axis = m.UP })
  cube:shift(2.5 * m.OUT)
  local shadow = m.always_redraw(function()
    local s = cube:copy():apply_function(function(p) return m.vec(p[1], p[2], 0.01) end)
    s:set_fill(m.BLACK, 0.8)
    s:set_stroke(nil, 0)
    s:set_shade_in_3d(false)
    return s
  end)
  local words = m.Tex('\\text{Average shadow area} = \\tfrac{1}{4}\\,(\\text{Surface area})')
  words:to_edge(m.UP)
  C.overlay(words)

  scene:play(m.FadeIn(plane), m.FadeIn(cube), m.FadeIn(shadow))
  scene:begin_ambient_camera_rotation(0.02)
  for i, axis in ipairs({ m.RIGHT, m.UP + m.OUT, m.LEFT + m.UP, m.OUT + m.RIGHT }) do
    local anims = { m.Rotate(cube, 70 * DEG, { axis = axis, run_time = 3 }) }
    if i == 2 then anims[#anims + 1] = m.FadeInFromDown(words) end
    scene:play(unpack(anims))
  end
  scene:wait(4)
  scene:section('Another day', { source = 938 })
  scene:wait(6)
  scene:stop_ambient_camera_rotation()
end
