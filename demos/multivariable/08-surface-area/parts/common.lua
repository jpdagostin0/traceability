-- SphereCylinderScene and SpecialThreeDScene (the base classes of
-- _2018/sphere_area.py) as helpers on the chapter's one ThreeDScene, plus
-- cutaways and overlays the video cuts to in the middle of a longer scene.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local DEG = m.DEGREES
local sin, cos, PI = math.sin, math.cos, math.pi

local C = {}

-- SpecialThreeDScene's sphere_config and camera.
C.R = 2
C.RESOLUTION = { 10, 20 }
C.DEFAULT_CAMERA = { phi = 70 * DEG, theta = -110 * DEG }

local function merged(defaults, opts)
  local o = {}
  for k, v in pairs(defaults) do o[k] = v end
  for k, v in pairs(opts or {}) do o[k] = v end
  return o
end

--- SpecialThreeDScene.get_sphere: a checkerboard sphere of radius R.
function C.get_sphere(opts)
  return m.FacetedSphere(merged({ radius = C.R, resolution = C.RESOLUTION, stroke_width = 0 }, opts))
end

--- Cylinder(Sphere): the same (u, v) grid, pushed out to the cylinder, so
--- faces transform one to one.
function C.get_cylinder(opts)
  local o = merged({ radius = C.R, resolution = C.RESOLUTION }, opts)
  local r = o.radius
  o.u_range, o.v_range = { 0.001, PI - 0.001 }, { 0, 2 * PI }
  local s = m.FacetedSurface(function(u, v) return { r * cos(v), r * sin(v), r * cos(u) } end, o)
  s.radius = r
  return s
end

--- UnwrappedCylinder: the label laid flat in the plane y = -R.
function C.get_unwrapped_cylinder(opts)
  local o = merged({ radius = C.R, resolution = C.RESOLUTION }, opts)
  local r = o.radius
  o.u_range, o.v_range = { 0.001, PI - 0.001 }, { 0, 2 * PI }
  return m.FacetedSurface(function(u, v) return { r * (v - PI), -r, r * cos(u) } end, o)
end

--- SpecialThreeDScene.get_axes: unit size 2.
function C.get_axes()
  return m.ThreeDAxes({
    x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { -2, 2, 1 },
    x_length = 12, y_length = 12, z_length = 8,
    axis_config = { stroke_width = 2 },
  })
end

--- SphereCylinderScene.get_ghost_surface.
function C.get_ghost_surface(surface)
  local g = surface:copy()
  g:set_fill(m.BLUE_E, 0.5)
  g:set_stroke(m.WHITE, 0.5, 0.5)
  return g
end

--- Pushes a point straight out (horizontally) onto the cylinder.
function C.project_point(p, radius)
  radius = radius or C.R
  local r = math.sqrt(p[1] * p[1] + p[2] * p[2])
  if r < 1e-9 then return m.vec(p[1], p[2], p[3]) end
  return m.vec(p[1] / r * radius, p[2] / r * radius, p[3])
end

function C.project_mobject(mob, radius)
  return mob:apply_function(function(p) return C.project_point(p, radius) end)
end

--- The 2D camera of a plain Scene inside the 3D chapter.
function C.flat_camera(scene, opts)
  opts = opts or {}
  scene:set_camera_orientation({ phi = 0, theta = -90 * DEG, zoom = opts.zoom or 1, focus = opts.focus or m.ORIGIN })
end

--- Plays `cut(scene)` on an empty screen seen with the 2D camera, then puts
--- back what was on screen and the camera from before.
function C.cutaway(scene, cut)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:stop_ambient_camera_rotation()
  local cam = scene.camera_state
  local before = { phi = cam.phi, theta = cam.theta, focus = cam.focus, zoom = scene.frame_height / cam.height }
  scene:clear()
  C.flat_camera(scene)
  cut(scene)
  scene:clear()
  for _, mob in ipairs(saved) do scene.mobjects[#scene.mobjects + 1] = mob end
  scene:add()
  scene:set_camera_orientation(before)
end

--- A short Scene class composited over the current picture: `mob` fixed in
--- the frame, with a dark backing so it reads over 3D content.
function C.overlay(mob)
  mob:add_background_rectangle({ opacity = 0.75, buff = 0.15 })
  mob:fix_in_frame()
  return mob
end

--- ProTipNameThings and its subclasses: a descriptor, then the tip in yellow.
function C.pro_tip(scene, descriptor, tip, hold)
  local words = m.TexText(descriptor, tip, { arg_separator = ' ' })
  words[2]:set_color(m.YELLOW)
  if words:get_width() > 12.5 then words:set_width(12.5) end
  words:to_edge(m.UP)
  local first, second = C.overlay(m.VGroup(words[1])), m.VGroup(words[2]):fix_in_frame()
  scene:add_fixed_in_frame_mobjects(first, second)
  second:set_opacity(0)
  scene:play(m.FadeIn(first))
  scene:wait()
  second:set_opacity(1)
  scene:play(m.FadeInFromDown(second))
  scene:wait(hold or 1)
  return m.VGroup(first, second)
end

--- manim's Elbow: a right-angle mark of `width` (0.2) turned by `angle`
--- about the origin.
function C.Elbow(opts)
  opts = opts or {}
  local w = opts.width or 0.2
  local e = m.VMobject({ { 0, w, 0 }, { w, w, 0 }, { w, 0, 0 } }, { color = opts.color or m.WHITE,
    stroke_width = opts.stroke_width or 2 })
  if opts.angle and opts.angle ~= 0 then e:rotate(opts.angle, { about_point = m.ORIGIN }) end
  return e
end

--- manim's Cross: two red strokes over `mob`'s box.
function C.Cross(mob, opts)
  opts = opts or {}
  local style = { color = opts.color or m.RED, stroke_width = opts.stroke_width or 6 }
  return m.VGroup(
    m.Line(mob:get_corner(m.UL), mob:get_corner(m.DR), style),
    m.Line(mob:get_corner(m.DL), mob:get_corner(m.UR), style)
  )
end

--- MoveToTarget with every leaf's stroke width times `factor` (2018 scenes
--- thinning strokes before zooming the camera in).
function C.scale_strokes(mob, factor, opts)
  mob:generate_target()
  for _, leaf in ipairs(mob.target:family_leaves()) do
    leaf.stroke_width = (leaf.stroke_width or 0) * factor
  end
  return m.MoveToTarget(mob, opts)
end

--- A deterministic random number generator in [0, 1).
function C.random(seed)
  local state = seed or 1
  return function()
    state = (state * 1103515245 + 12345) % 2147483648
    return state / 2147483648
  end
end

--- Shuffles a list in place with `rand` (Python's random.shuffle).
function C.shuffle(list, rand)
  for i = #list, 2, -1 do
    local j = math.floor(rand() * i) + 1
    list[i], list[j] = list[j], list[i]
  end
  return list
end

--- manim's ShowCreationThenDestruction: draws a stroke along its path and
--- erases it from its start (the library's version when it has one).
function C.show_creation_then_destruction(mob, opts)
  if m.ShowCreationThenDestruction then return m.ShowCreationThenDestruction(mob, opts) end
  opts = opts or {}
  local run_time = opts.run_time or 2
  return m.Succession(
    m.Create(mob, { run_time = run_time / 2 }),
    m.FadeOut(mob, { run_time = run_time / 2 })
  )
end

return C
