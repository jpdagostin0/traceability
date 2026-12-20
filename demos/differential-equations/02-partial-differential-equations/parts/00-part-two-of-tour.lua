-- PartTwoOfTour (_2019/diffyq/part2/staging.py, a TourOfDifferentialEquations
-- from part1/staging.py): the tour's five thumbnails on a curve; the frame
-- zooms into the first (ODEs), comes back, and flies into the second, the
-- partial differential equation of this chapter.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The thumbnails held stills of the series' videos (images): here each is a
-- titled card.
local m = require 'manim'
local C = require 'parts.common'

local function bezier(a, b, c, d, t)
  local s = 1 - t
  return a * (s * s * s) + b * (3 * s * s * t) + c * (3 * s * t * t) + d * (t * t * t)
end

return function(scene)
  C.start(scene, 'The tour, part two', 0)
  local backdrop = m.Rectangle({ width = 60, height = 40, fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 })
  backdrop:set_z_index(-20)
  local title = m.TexText('A Tourist\'s Guide \\\\to Differential\\\\Equations', { font_size = 72 })
  title:to_corner(m.UR)

  local a, b, c, d = m.vec(-5.25, 3, 0), m.vec(2.75, 3, 0), m.vec(-3.25, -3, 0), m.vec(4.75, -3, 0)
  local line = m.ParametricCurve(function(t) return bezier(a, b, c, d, t) end, { t_range = { 0, 1 }, color = m.WHITE })
  local names = { 'Phase space', 'Heat equation', 'Fourier series', 'Matrix exponent', 'Laplace transform' }
  local thumbnails = m.VGroup()
  for i, name in ipairs(names) do
    local rect = m.ScreenRectangle({ height = 1.5, stroke_width = 2, stroke_color = m.WHITE, fill_color = m.BLACK,
      fill_opacity = 1 })
    local label = m.TexText(name, { font_size = 20, color = m.GREY_B })
    local thumb = m.VGroup(rect, label:move_to(rect))
    thumb:move_to(bezier(a, b, c, d, (i - 1) / 4))
    thumbnails:add(thumb)
  end
  local dots = m.Tex('\\dots'):next_to(thumbnails[5], m.RIGHT)

  local ode = m.TexText('Ordinary\\\\', 'Differential Equation')
  local pde = m.TexText('Partial\\\\', 'Differential Equation')
  for i, pair in ipairs({ { ode, m.DOWN }, { pde, m.UP } }) do
    pair[1]:set_width(thumbnails[i]:get_width())
    pair[1]:next_to(thumbnails[i], pair[2])
  end
  ode[1]:set_color(m.BLUE)
  pde[1]:set_color(m.YELLOW)

  scene:add(backdrop, title, line, thumbnails, dots, ode)
  local zoom = 8 / (1.3 * thumbnails[1]:get_height())
  scene:move_camera({ zoom = zoom, focus = thumbnails[1]:get_center(), run_time = 1 })
  scene:move_camera({ zoom = 1, focus = m.ORIGIN, run_time = 3 })
  scene:play(m.TransformFromCopy(ode, pde))
  scene:move_camera({ zoom = zoom, focus = thumbnails[2]:get_center(), run_time = 3 })
end
