-- ShowSquishingAndStretching: [[2, 2], [1, 2]] stretches its eigenvectors by
-- lambda_1 and lambda_2 and areas by their product.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Eigenvalues stretch, determinants scale area', 150)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 4 / 3, focus = { 0, 0, 0 } })
  local plane = m.NumberPlane({ x_range = { -20, 20, 1 }, y_range = { -20, 20, 1 }, faded_line_ratio = 0,
    background_line_style = { stroke_width = 3 } })
  local back_plane = m.NumberPlane({ faded_line_ratio = 0 })
  back_plane:set_stroke(m.GREY_B, 1, 0.5)
  local mat = { { 2, 2 }, { 1, 2 } }
  -- Eigenvalues 2 +- sqrt 2 with eigenvectors (sqrt 2, 1) and (-sqrt 2, 1), normalised.
  local r2 = math.sqrt(2)
  local evs = { m.vec(r2, 1, 0) / math.sqrt(3), m.vec(-r2, 1, 0) / math.sqrt(3) }
  local eigenlines = m.VGroup()
  local eigenvect_mobs = m.VGroup()
  for i, ev in ipairs(evs) do
    eigenlines:add(m.Line(ev * 10, ev * -10, { color = m.GREY_B, stroke_width = 2 }))
    eigenvect_mobs:add(m.Vector(ev, { color = C.EIGEN_COLORS[i] }))
  end
  local disk = m.Circle({ radius = 1, color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = 0.25, stroke_width = 3 })
  local morpher = m.VGroup(plane, disk)
  scene:add(back_plane, morpher, eigenlines, eigenvect_mobs)
  local lams = { 2 + r2, 2 - r2 }
  scene:play(morpher:animate():apply_matrix(mat),
    eigenvect_mobs[1]:animate():scale(lams[1], { about_point = m.ORIGIN }),
    eigenvect_mobs[2]:animate():scale(lams[2], { about_point = m.ORIGIN }),
    { run_time = 4 })
  scene:wait()

  local labels = m.VGroup()
  for i = 1, 2 do
    local v = evs[i] * lams[i]
    local label = m.Tex('\\text{Stretch by }' .. '\\lambda_' .. i, { color = C.EIGEN_COLORS[i], font_size = 30 })
    label:add_background_rectangle()
    local normal = m.vec(-v[2], v[1], 0) / math.sqrt(v[1] ^ 2 + v[2] ^ 2)
    label:next_to(v * 0.5, normal, 0.1)
    labels:add(label)
  end
  scene:play(m.LaggedStartMap(m.FadeIn, labels, { lag_ratio = 0.7 }))
  scene:wait()
end
