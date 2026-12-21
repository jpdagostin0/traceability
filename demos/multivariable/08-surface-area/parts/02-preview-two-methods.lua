-- PreviewTwoMethods: "Two proofs", two thumbnails, the camera zooming into
-- each. The thumbnails are stills of the two proofs (images): flat drawings
-- of the same pictures stand in for them (the sphere in its cylinder; the
-- sphere's rings squashed onto its shadow).
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local BLUE = m.BLUE_D

-- The thin grey axes of the proofs' 3D scenes, seen from the front, in a
-- 4-unit-high screen.
local function axes()
  local g = m.VGroup(
    m.Line({ -3.4, 0, 0 }, { 3.4, -0.1, 0 }), m.Line({ 0, -2, 0 }, { 0, 2, 0 }),
    m.Line({ -0.8, 0.9, 0 }, { 0.9, -1.9, 0 }))
  g:set_stroke(m.GREY_B, 1)
  return g
end

-- A sphere of radius r: outline, latitude ellipses and longitude arcs.
local function wire_sphere(r, color, opacity, n)
  local g = m.VGroup()
  local outline = m.Circle({ radius = r })
  outline:set_stroke(color, 1.5)
  outline:set_fill(color, opacity)
  g:add(outline)
  for k = 1, n - 1 do
    local a = math.pi * (k / n - 0.5)
    local e = m.Ellipse({ width = 2 * r * math.cos(a), height = 0.25 * r * math.cos(a) })
    e:shift(m.UP * r * math.sin(a))
    e:set_stroke(color == BLUE and m.BLUE_B or m.GREY_B, 0.8)
    g:add(e)
  end
  for k = 1, n - 1 do
    local w = r * math.cos(math.pi * k / n)
    local e = m.Ellipse({ width = 2 * math.abs(w), height = 2 * r })
    e:set_stroke(color == BLUE and m.BLUE_B or m.GREY_B, 0.8)
    g:add(e)
  end
  return g
end

--- SphereSurfaceProof1's still: the sphere inside its cylinder.
local function proof1()
  local r = 1.15
  local cylinder = m.VGroup(
    m.Rectangle({ width = 2 * r, height = 2 * r }),
    m.Ellipse({ width = 2 * r, height = 0.35 }):shift(m.UP * r),
    m.Ellipse({ width = 2 * r, height = 0.35 }):shift(m.DOWN * r))
  cylinder:set_stroke(BLUE, 1)
  cylinder[1]:set_fill(BLUE, 0.35)
  cylinder[1]:set_stroke(BLUE, 0)
  local sphere = wire_sphere(r * 0.98, BLUE, 0.8, 8)
  local dot = m.Dot({ 0.6, 0.75, 0 }, { radius = 0.05, color = m.YELLOW })
  return m.VGroup(m.Rectangle({ width = 7.1, height = 4 }):set_stroke(m.BLACK, 0), axes(), cylinder, sphere, dot)
end

--- SphereSurfaceProof2's still: a wire sphere with its rings flattened
--- into concentric rings on the shadow disc.
local function proof2()
  local r = 1.15
  local sphere = wire_sphere(r, m.GREY_C, 0, 10)
  sphere:set_stroke(m.GREY_C, 0.6)
  local rings = m.VGroup()
  for k = 6, 1, -1 do
    local e = m.Ellipse({ width = 2 * r * k / 6, height = 0.5 * k / 6 })
    e:set_stroke(m.BLUE_B, 1)
    e:set_fill(k % 2 == 0 and BLUE or m.BLUE_C, 1)
    rings:add(e)
  end
  return m.VGroup(m.Rectangle({ width = 7.1, height = 4 }):set_stroke(m.BLACK, 0), axes(), sphere, rings)
end

return function(scene)
  scene:section('Two proofs', { source = 51 })
  scene:clear()
  C.flat_camera(scene)

  local thumbnails = m.VGroup(
    m.Screen({ content = proof1, buff = 0 }),
    m.Screen({ content = proof2, buff = 0 })
  )
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    thumbnail:set_width(m.FRAME_WIDTH / 2 - 1)
    thumbnail.frame:set_stroke(m.WHITE, 5)
    thumbnail.content:shift(m.OUT * 0.02)
  end
  thumbnails:arrange(m.RIGHT, m.LARGE_BUFF)

  local title = m.TexText('Two proofs')
  title:scale(2)
  title:to_edge(m.UP)

  scene:add(title)
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    scene:play(m.FadeInFromDown(thumbnail))
  end
  scene:wait()
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    -- frame.replace(thumbnail): the frame's width becomes the thumbnail's.
    scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, focus = thumbnail:get_center(),
      zoom = m.FRAME_WIDTH / thumbnail:get_width(), run_time = 2 })
    scene:wait()
    scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, focus = m.ORIGIN, zoom = 1, run_time = 2 })
  end
  scene:wait(18)
  scene:play(m.FadeOut(thumbnails), m.FadeOut(title))
end
