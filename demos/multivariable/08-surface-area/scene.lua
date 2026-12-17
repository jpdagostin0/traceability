-- Surface area of a sphere
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "But why is a sphere's
-- surface area four times its shadow?" (scenes in _2018/sphere_area.py of
-- github.com/3b1b/videos: MapSphereOntoCylinder, ShowProjection,
-- JustifyLengthStretch). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Archimedes' argument: push every point of a sphere straight out,
-- horizontally, onto the cylinder that wraps it. A small patch is stretched
-- sideways by 1/sin(phi) and squashed vertically by sin(phi), so areas are
-- kept, and the sphere's area is the cylinder's, 2 pi R * 2R = 4 pi R^2: four
-- times the area of its shadow.
local m = require 'manim'

local sin, cos, PI, TAU = math.sin, math.cos, math.pi, 2 * math.pi
local R = 1.5
local DEG = m.DEGREES

local k = m.ValueTracker(0) -- sphere (0) to cylinder (1)
local a = m.ValueTracker(0) -- cylinder (0) to unrolled rectangle (1)

--- The point at azimuth th (in (-pi, pi)) and polar angle ph, partway from
--- the sphere to the cylinder (kk) and from the cylinder to the plane (aa).
local function pos(th, ph, kk, aa)
  local w = R * (sin(ph) + (1 - sin(ph)) * kk) -- distance from the z-axis
  local z = R * cos(ph)
  local x, y
  local s, d = R * th, R - w -- arc length along the cylinder, depth inside it
  if aa < 1e-4 then
    x, y = w * cos(th), w * sin(th)
  elseif aa > 1 - 1e-4 then
    x, y = R - d, s
  else
    -- Unroll: the circle touching x = R at (R, 0) straightens as its radius grows.
    local rho = R / (1 - aa)
    x, y = R - rho + (rho - d) * cos(s / rho), (rho - d) * sin(s / rho)
  end
  return { x, y, z }
end

local scene = m.ThreeDScene({ title = 'Surface area of a sphere' })
local VIEW = { phi = 68 * DEG, theta = -60 * DEG, zoom = 1.2, focus = { 0, 0, -0.2 } }
scene:set_camera_orientation(VIEW)

local function label(...)
  local g = m.VGroup()
  for _, tex in ipairs({ ... }) do g:add(m.Tex(tex, { font_size = 28 })) end
  g:arrange(m.DOWN, 0.15)
  g:to_edge(m.UP, 0.3):fix_in_frame()
  return g
end

local BODY = m.interpolate_color(m.BLUE_E, m.BLACK, 0.3)
local TH0, TH1, PH0, PH1 = -75 * DEG, -45 * DEG, 30 * DEG, 45 * DEG -- the patch

local body = m.always_redraw(function()
  local kk, aa = k:get_value(), a:get_value()
  local g = m.VGroup()
  g:add(m.Surface(function(th, ph) return pos(th, ph, kk, aa) end, {
    u_range = { -PI + 1e-3, PI - 1e-3 }, v_range = { 0, PI }, resolution = { 48, 24 }, color = BODY, opacity = 0.8,
  }))
  for j = 1, 5 do
    local ph = PI * j / 6
    local pts = {}
    for i = 0, 64 do pts[#pts + 1] = pos(-PI + 1e-3 + (TAU - 2e-3) * i / 64, ph, kk, aa) end
    g:add(m.VMobject(pts, { color = m.BLUE_B, stroke_width = 1.5 }))
  end
  for i = -5, 6 do
    local th = PI * i / 6 - (i == 6 and 1e-3 or 0)
    local pts = {}
    for j = 0, 24 do pts[#pts + 1] = pos(th, PI * j / 24, kk, aa) end
    g:add(m.VMobject(pts, { color = m.BLUE_B, stroke_width = 1.5 }))
  end
  return g
end)

local patch = m.always_redraw(function()
  local kk, aa = k:get_value(), a:get_value()
  local s = m.Surface(function(th, ph)
    local p = pos(th, ph, kk, aa)
    -- Lift slightly off the body so it is not hidden in it.
    local n = aa > 0.5 and { 1, 0, 0 } or { cos(th), sin(th), 0 }
    return { p[1] + 0.01 * n[1], p[2] + 0.01 * n[2], p[3] }
  end, { u_range = { TH0, TH1 }, v_range = { PH0, PH1 }, resolution = { 6, 6 }, color = m.YELLOW, opacity = 0.95 })
  return s
end)

-- Horizontal projection rays from the patch's corners on the sphere to the cylinder.
local rays = m.VGroup()
for _, c in ipairs({ { TH0, PH0 }, { TH1, PH0 }, { TH0, PH1 }, { TH1, PH1 } }) do
  rays:add(m.Line(pos(c[1], c[2], 0, 0), pos(c[1], c[2], 1, 0), { color = m.WHITE, stroke_width = 2 }))
end
local ghost_patch = m.Surface(function(th, ph) return pos(th, ph, 0, 0) end,
  { u_range = { TH0, TH1 }, v_range = { PH0, PH1 }, resolution = { 6, 6 }, color = m.YELLOW_E, opacity = 0.5 })

local shadow = m.Surface(function(r, th) return { r * cos(th), r * sin(th), -R - 0.02 } end,
  { u_range = { 0, R }, v_range = { 0, TAU }, resolution = { 4, 48 }, color = m.GREY_C, opacity = 0.55 })
local shadow_label = m.Tex('\\pi R^2', { font_size = 40, color = m.GREY_A }):move_to({ R * 0.9, -R * 0.9, -R })

local ask = label('\\text{area of the sphere} = \\;?', '\\text{shadow} = \\pi R^2')
local project = label('\\text{push each point horizontally}', '\\text{onto the cylinder}')
local factors = label('\\text{width} \\times \\dfrac{1}{\\sin\\varphi},\\quad \\text{height} \\times \\sin\\varphi',
  '\\text{area} \\times 1')
local result = label('2\\pi R \\cdot 2R = 4\\pi R^2', '= 4 \\times \\text{shadow}')

local dims = m.VGroup(
  m.Line({ R, -PI * R, R + 0.2 }, { R, PI * R, R + 0.2 }, { color = m.YELLOW, stroke_width = 5 }),
  m.Tex('2\\pi R', { font_size = 44, color = m.YELLOW }):move_to({ R, 0, R + 0.55 }),
  m.Line({ R, PI * R + 0.2, -R }, { R, PI * R + 0.2, R }, { color = m.RED, stroke_width = 5 }),
  m.Tex('2R', { font_size = 44, color = m.RED }):move_to({ R, PI * R + 0.65, 0 })
)

-- Section 1: the sphere and its shadow.
scene:play(m.FadeIn(body, { run_time = 1.5 }), m.FadeIn(ask))
scene:play(m.FadeIn(shadow), m.FadeIn(shadow_label))
scene:wait(1)
scene:play(m.FadeIn(patch))

-- Section 2: project onto the cylinder.
scene:play(m.FadeOut(ask), m.FadeIn(project), { run_time = 0.7 })
scene:play(m.ChangeValue(k, 1, { run_time = 3 }))
scene:wait(1)

-- Section 3: the patch up close.
local c = pos((TH0 + TH1) / 2, (PH0 + PH1) / 2, 0.5, 0)
scene:move_camera({ phi = 75 * DEG, theta = -45 * DEG, zoom = 3, focus = c, run_time = 2,
  added_anims = { m.FadeOut(project), m.FadeIn(factors), m.FadeIn(rays), m.FadeIn(ghost_patch),
    m.FadeOut(shadow), m.FadeOut(shadow_label) } })
scene:play(m.ChangeValue(k, 0, { run_time = 2 }))
scene:play(m.ChangeValue(k, 1, { run_time = 2 }))
scene:wait(1)

-- Section 4: unroll the cylinder.
scene:move_camera({ phi = 80 * DEG, theta = -20 * DEG, zoom = 0.8, focus = { 0, 0, 0 }, run_time = 2,
  added_anims = { m.FadeOut(rays), m.FadeOut(ghost_patch), m.FadeOut(factors) } })
scene:move_camera({ phi = 90 * DEG, theta = 0, zoom = 0.5, focus = { R, 0.3, 0 }, run_time = 3.5,
  added_anims = { m.ChangeValue(a, 1, { run_time = 3.5 }) } })
scene:play(m.Create(dims:get(1)), m.FadeIn(dims:get(2)))
scene:play(m.Create(dims:get(3)), m.FadeIn(dims:get(4)))
scene:play(m.FadeIn(result))
scene:wait(1.5)

-- Section 5: roll it back up into a sphere.
scene:move_camera({ phi = VIEW.phi, theta = VIEW.theta, zoom = VIEW.zoom, focus = VIEW.focus, run_time = 3,
  added_anims = { m.FadeOut(dims:get(1)), m.FadeOut(dims:get(2)), m.FadeOut(dims:get(3)), m.FadeOut(dims:get(4)),
    m.FadeOut(result), m.ChangeValue(a, 0, { run_time = 3 }) } })
local final = label('\\text{area} = 4\\pi R^2', '= 4 \\times \\text{shadow}')
scene:play(m.ChangeValue(k, 0, { run_time = 2.5 }), m.FadeIn(shadow), m.FadeIn(shadow_label), m.FadeIn(final))
scene:begin_ambient_camera_rotation(0.15)
scene:wait(3)
scene:stop_ambient_camera_rotation()

scene:install()
