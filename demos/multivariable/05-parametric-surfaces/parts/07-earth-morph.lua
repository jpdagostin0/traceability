-- The finished torus turning while the video sums up, then EarthMorph
-- (_2020/surface_play.py): a meshed globe rolls into a fat torus and then
-- the torus of radii 3 and 1, the very surface F draws.
--
-- The first section is built from the captions and continues part 06's
-- screen. EarthMorph's day/night Earth texture maps are photos: here the
-- globe is a stand-in painted by (u, v) the way a texture is, so the land
-- follows the surface through both morphs; its light-source moves (no light
-- control in the port) became a hold under the turning camera.
--
-- Adapted from 3Blue1Brown's _2020/surface_play.py (github.com/3b1b/videos)
-- and Grant Sanderson's "Parametric surfaces" (Khan Academy).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local sin, cos, PI, TAU = math.sin, math.cos, math.pi, 2 * math.pi
local DEGREES = m.DEGREES
local RES = { 64, 32 }

local OCEAN = m.rgb(m.interpolate_color(m.BLUE_E, m.BLACK, 0.15))
local LAND = m.rgb(m.interpolate_color(m.GREEN_D, m.GOLD_E, 0.3))
local ICE = m.rgb(m.GREY_A)

--- Paints a surface leaf like an Earth texture: colour by (u, v) in [0, 1].
local function paint(surface)
  local colors = {}
  local nu, nv = surface.nu, surface.nv
  for j = 0, nv do
    local v = j / nv
    for i = 0, nu do
      local u = i / nu
      local a, b = TAU * u, PI * v
      local land = sin(3 * a + 0.4) * sin(2 * b + 0.3) + 0.6 * sin(5 * a + 2) * cos(3 * b + 1)
        + 0.35 * cos(7 * a) * sin(5 * b + 0.5)
      local c = OCEAN
      if v < 0.08 or v > 0.92 then
        c = ICE
      elseif land > 0.45 then
        c = LAND
      end
      colors[#colors + 1] = c
    end
  end
  surface.vertex_colors = colors
  return surface
end

return function(scene)
  local st = scene.state
  scene:section('A fancy way of drawing a torus', { source = 344 })
  scene:play(m.FadeOut(st.word), m.FadeOut(st.both))
  scene:begin_ambient_camera_rotation(0.06)
  scene:wait(5)
  scene:section('Another video', { source = 350 })
  scene:wait(10.5)

  scene:section('The red circle and the blue circle', { source = 359 })
  scene:play(m.Indicate(st.t_circle, { color = m.BLUE_A, scale_factor = 1.05, run_time = 2 }))
  scene:wait(3)

  -- EarthMorph
  scene:section('Parametric surfaces', { source = 369 })
  scene:stop_ambient_camera_rotation()
  local fades = {}
  for _, mob in ipairs(scene.mobjects) do fades[#fades + 1] = m.FadeOut(mob) end
  scene:play(unpack(fades))
  scene:clear()
  local torus1 = m.Torus({ r1 = 1, r2 = 1, resolution = RES })
  local torus2 = m.Torus({ r1 = 3, r2 = 1, resolution = RES })
  local sphere = m.Sphere({ radius = 3, resolution = RES })
  local earths = {}
  for _, surface in ipairs({ sphere, torus1, torus2 }) do
    paint(surface)
    local mesh = m.SurfaceMesh(surface)
    mesh:set_stroke(m.BLUE, 1, 0.5)
    local earth = m.VGroup(surface)
    earth.mesh = mesh
    earths[#earths + 1] = earth
  end
  local earth = earths[1]

  scene:set_camera_orientation({ theta = -30 * DEGREES - PI / 2, phi = 70 * DEGREES, zoom = 1,
    focus = { 0, 0, 0 } })
  scene:add(earth)
  scene:play(m.ShowCreation(earth.mesh, { lag_ratio = 0.01, run_time = 3 }))
  for _, mob in ipairs(earths) do mob:add(mob.mesh) end
  scene:remove(earth.mesh)
  scene:add(earth)
  scene:play(m.Rotate(earth, PI / 2), { run_time = 2 })
  for i = 2, 3 do earths[i]:rotate(PI / 2, { about_point = m.ORIGIN }) end

  scene:play(m.Transform(earth, earths[2]), { run_time = 3 })

  scene:move_camera({ phi = 60 * DEGREES, theta = -50 * DEGREES - PI / 2, run_time = 3,
    added_anims = { m.Transform(earth, earths[3], { run_time = 3 }) } })
  scene:begin_ambient_camera_rotation(-0.1)
  scene:wait(6)
end
