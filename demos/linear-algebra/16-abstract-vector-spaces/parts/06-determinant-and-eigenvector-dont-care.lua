-- DeterminantAndEigenvectorDontCare: the determinant and eigenvectors stay the same whatever grid is drawn.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local T_MATRIX = { { 3, 1 }, { 1, 2 } }

local function get_eigenvectors()
  -- The symmetric matrix's eigenvalues (5 +- sqrt 5) / 2, eigenvectors (1, lambda - 3).
  local result = {}
  for _, s in ipairs({ 1, -1 }) do
    local lambda = (5 + s * math.sqrt(5)) / 2
    local x, y = 1, lambda - 3
    local n = math.sqrt(x * x + y * y)
    x, y = x / n, y / n
    local vectors = m.VGroup()
    for k = 7, 1, -1 do
      for _, u in ipairs({ -1, 1 }) do vectors:add(m.Vector({ u * k * x, u * k * y })) end
    end
    vectors:set_color_by_gradient(m.MAROON_A, m.MAROON_C)
    for _, v in ipairs(vectors.submobjects) do result[#result + 1] = v end
  end
  return result
end

local function special_rate_func(t)
  if t < 0.3 then return m.smooth(t / 0.3) end
  if t > 0.7 then return m.smooth((1 - t) / 0.3) end
  return 1
end

return function(scene)
  scene:section('Determinant and eigenvectors', { source = 84 })
  scene:setup_linear_transformation({
    include_background_plane = false, show_basis_vectors = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 1 },
  })
  local words = C.text('Determinant', 'and', 'eigenvectors', "don't \\\\ care about the coordinate system")
  words[1]:set_color(m.YELLOW)
  words[3]:set_color(m.MAROON_B)
  words:add_background_rectangle()
  words:to_edge(m.UP)
  local dark_yellow = m.interpolate_color(m.YELLOW, m.BLACK, 0.5)
  local blob = m.Blob({ stroke_color = m.YELLOW, fill_color = dark_yellow, fill_opacity = 1 })
  blob:shift(m.LEFT * 2 + m.UP)
  local det_label = m.Tex('A')
  det_label:move_to(blob)
  local det_label_target = m.Tex('\\det(M)\\cdot', 'A')
  local eigenvectors = m.VGroup(unpack(get_eigenvectors()))

  scene:add_foreground_mobject(words)
  scene:wait()
  scene:play(m.FadeIn(blob), m.Write(det_label))
  scene:play(m.Create(eigenvectors, { run_time = 2 }))
  scene:wait()

  scene:add_transformable_mobject(blob)
  scene:add_moving_mobject(det_label, det_label_target)
  for _, vector in ipairs(eigenvectors.submobjects) do scene:add_vector(vector, { animate = false }) end

  for k, cob in ipairs({ false, { { 1, -1 }, { -3, -1 } }, { { -1, 2 }, { -0.5, -1 } } }) do
    if cob then
      scene:section('Another coordinate system', { source = k == 2 and 95 or 104 })
      scene:play(m.FadeOut(scene.plane))
      scene.plane:apply_function(scene:get_transposed_matrix_transformation(cob))
      scene:play(m.FadeIn(scene.plane))
      scene:wait()
    end
    scene:apply_transposed_matrix(T_MATRIX, { rate_func = special_rate_func, run_time = 8 })
  end
end
