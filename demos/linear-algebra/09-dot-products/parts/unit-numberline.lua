-- ProjectOntoUnitVectorNumberline's setup and helpers, shared by its
-- subclasses (ProjectLineOfDots, ProjectSingleVectorOnUHat,
-- ProjectBasisVectors, ShowSingleProjection, ScaleUpUHat, ...): a faded
-- plane, a copy of the number line tilted through the origin, and the unit
-- vector u-hat whose tip sits on its 1.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local U = {}

U.CONFIG = { randomize_dots = true, animate_setup = true, zoom_factor = 1, u_hat_color = m.YELLOW,
  tilt_angle = math.pi / 6 }

local function tilted_line(angle, unit)
  local number_line = m.NumberLine({ x_range = { -9, 9, 1 }, unit_size = unit or 1, color = m.BLUE })
  local numbers = number_line:add_numbers(nil, { include_zero = true, font_size = 36 })
  number_line:remove(numbers)
  number_line:rotate(angle, { about_point = m.ORIGIN })
  numbers:rotate(angle, { about_point = m.ORIGIN })
  -- The labels turn with the line, as manim rotated the whole group.
  return number_line, numbers
end

--- Sets the scene up (manim's setup) and returns the state table `s`
--- (`s.number_line`, `s.numbers`, `s.u_hat`, `s.plane`, the config).
function U.setup(scene, cfg)
  local s = {}
  for k, v in pairs(U.CONFIG) do s[k] = v end
  for k, v in pairs(cfg or {}) do s[k] = v end
  C.vector_scene(scene)
  local plane = scene:add_plane()
  plane:fade()

  local angle = s.tilt_angle
  local u_hat = m.Vector({ 1, 0 }, { color = s.u_hat_color })
  local u_brace = m.Brace(u_hat, m.UP)
  u_hat:rotate(angle, { about_point = m.ORIGIN })
  u_hat.label = m.Tex('\\hat{\\textbf{u}}')
  u_hat.label:set_color(u_hat:get_color())
  u_hat.label:next_to(u_hat:get_end(), m.UL)
  local one = m.Tex('1')
  one:next_to(u_brace, m.UP, m.SMALL_BUFF)
  local brace_group = m.VGroup(u_brace, one)
  brace_group:rotate(angle, { about_point = m.ORIGIN })
  one:rotate(-angle)

  local number_line, numbers = tilted_line(angle)
  if s.animate_setup then
    scene:play(m.ShowCreation(number_line), m.Write(numbers), { run_time = 3 })
    scene:wait()
    scene:play(m.ShowCreation(u_hat))
    scene:play(m.FadeIn(brace_group))
    scene:play(m.FadeOut(brace_group))
    scene:play(m.Write(u_hat.label))
    scene:wait()
  else
    scene:add(number_line, numbers, u_hat)
  end

  if s.zoom_factor ~= 1 then
    local z = s.zoom_factor
    local plane_target = plane:copy():scale(z, { about_point = m.ORIGIN })
    local u_target = m.Vector(u_hat:get_end() * z, { color = s.u_hat_color })
    local line_target, numbers_target = tilted_line(angle, z)
    scene:play(m.Transform(plane, plane_target), m.Transform(u_hat, u_target),
      m.Transform(number_line, line_target), m.Transform(numbers, numbers_target))
    scene:wait()
  end
  s.plane, s.number_line, s.numbers, s.u_hat = plane, number_line, numbers, u_hat
  return s
end

-- A fixed shuffle of the ten heights (manim's random.shuffle).
local SHUFFLE = { 7, 2, 9, 4, 1, 10, 5, 3, 8, 6 }

function U.get_vectors(num_vectors, randomize)
  num_vectors = num_vectors or 10
  local x_max, y_max = C.FRAME_X_RADIUS - 1, C.FRAME_Y_RADIUS - 1
  local vectors = m.VGroup()
  for i = 1, num_vectors do
    local j = randomize and SHUFFLE[i] or i
    local x = -x_max + 2 * x_max * (i - 1) / (num_vectors - 1)
    local y = y_max - 2 * y_max * (j - 1) / (num_vectors - 1)
    vectors:add(m.Vector({ x, y }))
  end
  vectors:set_color_by_gradient(m.PINK, m.MAROON_B)
  return vectors
end

function U.get_dots(vectors)
  local dots = m.VGroup()
  for _, v in ipairs(vectors.submobjects) do
    dots:add(m.Dot(v:get_end(), { color = v:get_color(), radius = 0.075 }))
  end
  return dots
end

function U.get_proj_dots(s, dots)
  local out = m.VGroup()
  for _, dot in ipairs(dots.submobjects) do
    out:add(dot:copy():move_to(C.get_projection(dot:get_center(), s.u_hat:get_end())))
  end
  return out
end

function U.get_proj_lines(dots, proj_dots)
  local out = m.VGroup()
  for i, d1 in ipairs(dots.submobjects) do
    out:add(m.DashedLine(d1:get_center(), proj_dots.submobjects[i]:get_center(),
      { color = d1:get_color(), dash_length = 0.15 }))
  end
  return out
end

--- ProjectOntoUnitVectorNumberline.construct: vectors become dots, and the
--- dots drop straight onto the tilted line.
function U.construct(scene, s)
  local vectors = U.get_vectors(10, s.randomize_dots)
  local dots = U.get_dots(vectors)
  local proj_dots = U.get_proj_dots(s, dots)
  local proj_lines = U.get_proj_lines(dots, proj_dots)
  scene:wait()
  scene:play(m.FadeIn(vectors, { lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.Transform(vectors, dots))
  scene:wait()
  scene:play(m.ShowCreation(proj_lines))
  scene:wait()
  scene:play(s.number_line:animate():set_stroke(nil, 2), m.Transform(vectors, proj_dots),
    m.Transform(proj_lines, proj_dots), { lag_ratio = 0.5, run_time = 2 })
  scene:wait()
end

return U
