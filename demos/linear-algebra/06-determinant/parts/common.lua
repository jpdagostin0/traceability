-- Shared steps of the chapter's scenes: matrix arithmetic, the coloured
-- matrices, and the methods of the scene classes that several parts
-- configure differently (DiagonalExample, BreakBlobIntoGridSquares,
-- NameDeterminant).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

--- The transpose of a 2x2 matrix (manim's transposed matrices: rows are
--- where i-hat and j-hat land).
function C.transpose(t)
  return { { t[1][1], t[2][1] }, { t[1][2], t[2][2] } }
end

function C.det2(a) return a[1][1] * a[2][2] - a[1][2] * a[2][1] end

function C.mul2(a, b)
  return {
    { a[1][1] * b[1][1] + a[1][2] * b[2][1], a[1][1] * b[1][2] + a[1][2] * b[2][2] },
    { a[2][1] * b[1][1] + a[2][2] * b[2][1], a[2][1] * b[1][2] + a[2][2] * b[2][2] },
  }
end

function C.inv2(a)
  local d = C.det2(a)
  return { { a[2][2] / d, -a[1][2] / d }, { -a[2][1] / d, a[1][1] / d } }
end

--- A number as manim's str() wrote it: integers without decimals, else
--- Python's float str (`0.5`); `float` keeps `.0` on a whole number (numpy's
--- det of a matrix with decimals is never exactly whole: `3.0`).
function C.num(v, float)
  if math.abs(v - math.floor(v + 0.5)) < 1e-9 then
    v = math.floor(v + 0.5)
    return float and (string.format('%d', v) .. '.0') or string.format('%d', v)
  end
  return m.py_str(v)
end

--- Whether a matrix holds a non-integer entry.
function C.has_float(t)
  for _, row in ipairs(t) do
    for _, v in ipairs(row) do if v ~= math.floor(v) then return true end end
  end
  return false
end

--- The Matrix mobject of a transposed matrix, columns in the basis colours.
function C.matrix_of(t_matrix, colors)
  local mx = m.Matrix(C.transpose(t_matrix))
  mx:set_column_colors(unpack(colors or { m.X_COLOR, m.Y_COLOR }))
  return mx
end

--- A TexText with a backing, coloured first (a backing takes set_color too).
function C.boxed(mob, color)
  if color then mob:set_color(color) end
  mob:add_background_rectangle()
  return mob
end

--- DiagonalExample.construct, with its CONFIG (`show_square`,
--- `show_coordinates`, `transposed_matrix`).
function C.diagonal_example(scene, cfg)
  scene:setup_linear_transformation({ show_coordinates = cfg.show_coordinates })
  local t = cfg.transposed_matrix
  local matrix = C.matrix_of(t)
  matrix:next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  local matrix_background = m.BackgroundRectangle(matrix)
  scene:play(m.Create(matrix_background), m.Write(matrix))
  if cfg.show_square then scene:add_unit_square({ animate = true }) end
  scene:add_foreground_mobject(matrix_background, matrix)
  scene:wait()
  scene:apply_transposed_matrix({ t[1], { 0, 1 } })
  scene:apply_transposed_matrix({ { 1, 0 }, t[2] })
  scene:wait()
  if not cfg.show_square then return end

  local bottom_brace = m.Brace(scene.i_hat, m.DOWN)
  local right_brace = m.Brace(scene.square, m.RIGHT)
  local width = m.Tex(C.num(t[1][1]))
  local height = m.Tex(C.num(t[2][2]))
  width:next_to(bottom_brace, m.DOWN)
  height:next_to(right_brace, m.RIGHT)
  for _, mob in ipairs({ bottom_brace, width, right_brace, height }) do
    mob:add_background_rectangle()
    scene:play(m.Write(mob, { run_time = 0.5 }))
  end
  scene:wait()

  local width_target, height_target = m.Tex(C.num(t[1][1])), m.Tex(C.num(t[2][2]))
  local times, eq_det = m.Tex('\\times'), m.Tex('=' .. C.num(C.det2(t)))
  local words = m.TexText('New area $=$')
  local equation = m.VGroup(words, width_target, times, height_target, eq_det)
  equation:arrange(m.RIGHT, 0.2)
  equation:next_to(scene.square, m.UP, m.MED_SMALL_BUFF, m.LEFT)
  equation:shift(m.RIGHT * 0.5)
  local background_rect = m.BackgroundRectangle(equation)
  -- The numbers fly from the braced labels (which carry backings) into the
  -- equation. Transforming fresh copies into targets that were never on
  -- screen drew nothing ("New area = x = 1"): move the targets instead.
  local width_pos, height_pos = width_target:get_center(), height_target:get_center()
  width_target:move_to(width)
  height_target:move_to(height)
  scene:add(background_rect, width_target, height_target)
  scene:play(
    m.Create(background_rect),
    width_target:animate():move_to(width_pos),
    height_target:animate():move_to(height_pos),
    m.Write(words), m.Write(times), m.Write(eq_det)
  )
  scene:wait()
end

--- BreakBlobIntoGridSquares.construct with `square_size` (0.5) and
--- `blob_height` (3).
function C.break_blob(scene, cfg)
  local size = cfg.square_size or 0.5
  local blob_height = cfg.blob_height or 3
  scene:setup_linear_transformation()
  local blob = m.Blob({ height = blob_height, random_seed = 5, random_nudge_size = 0.2 })
  blob:next_to(m.ORIGIN, m.UR)
  scene:add_transformable_mobject(blob)
  local squares = m.VGroup()
  local n = math.floor(blob_height / size + 1e-9) + 1
  for i = 0, n do
    for j = 0, n do
      local point = m.vec(i * size, j * size, 0)
      if blob:probably_contains(point) then
        local square = m.Square({ side_length = size, color = m.YELLOW, stroke_width = 2,
          fill_color = m.YELLOW, fill_opacity = 0.3 })
        squares:add(square:shift(point))
      end
    end
  end
  scene:play(m.Create(squares, { lag_ratio = 0.5, run_time = 2 }))
  scene:add_transformable_mobject(squares)
  scene:wait()
  scene:apply_transposed_matrix({ { 1, -1 }, { 0.5, 1 } })
  scene:wait()
end

--- NameDeterminant.construct with its CONFIG (`t_matrix`, plane options,
--- `show_basis_vectors`).
function C.name_determinant(scene, cfg)
  local t = cfg.t_matrix
  scene:setup_linear_transformation({
    foreground_plane_kwargs = cfg.foreground_plane_kwargs,
    show_basis_vectors = cfg.show_basis_vectors,
  })
  scene.plane:fade(0.3)
  scene:add_unit_square({ color = m.YELLOW_E, opacity = 0.5 })
  local title = m.TexText('The', '“determinant”', 'of a transformation', { arg_separator = ' ' })
  title[2]:set_color(m.YELLOW)
  scene:add_title(title)

  local matrix = C.matrix_of(t)
  matrix:next_to(scene.title_mobject, m.DOWN, 0.5)
  matrix:shift(m.LEFT * 2)
  local matrix_background = m.BackgroundRectangle(matrix)
  local det_text = m.get_det_text(matrix)
  scene:add_foreground_mobject(matrix_background, matrix)

  local area_label = m.Tex('A')
  area_label:move_to(scene.square)
  local det = C.det2(t)
  local det_str = C.num(det, C.has_float(t))
  local area_label_target = m.Tex(det_str, '\\cdot', 'A')
  if det < 1 and det > 0 then area_label_target:scale(det) end
  scene:add_moving_mobject(area_label, area_label_target)

  scene:wait()
  scene:apply_transposed_matrix(t)
  scene:wait()
  local new_det_mob = m.Tex(det_str)
  new_det_mob:next_to(det_text, m.RIGHT, 0.2)
  new_det_mob:add_background_rectangle()
  scene:play(m.Write(det_text))
  scene:play(m.TransformFromCopy(area_label_target[1], new_det_mob))
  scene:wait()
end

return C
