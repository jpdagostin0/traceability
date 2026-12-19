-- FullFormulaExplanation: a diagram for the bc term: (a+b)(c+d) less the corner triangles and rectangles.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The full formula, for pondering', { source = 516 })
  scene:setup_linear_transformation()
  scene:add_unit_square()
  scene:apply_transposed_matrix({ { 3, 1 }, { 1, 2 } }, { run_time = 0 })
  local function corners()
    local i_end, j_end = scene.i_hat:get_end(), scene.j_hat:get_end()
    return m.RIGHT * i_end[1], m.RIGHT * j_end[1], m.UP * i_end[2], m.UP * j_end[2]
  end

  -- add_braces
  local a, b, c, d = corners()
  local quads = {
    { m.ORIGIN, a, m.DOWN, 'a' },
    { a, a + b, m.DOWN, 'b' },
    { a + b, a + b + c, m.RIGHT, 'c' },
    { a + b + c, a + b + c + d, m.RIGHT, 'd' },
    { a + b + c + d, b + c + d, m.UP, 'a' },
    { b + c + d, d + c, m.UP, 'b' },
    { d + c, d, m.LEFT, 'c' },
    { d, m.ORIGIN, m.LEFT, 'd' },
  }
  local braces = m.VGroup()
  for _, q in ipairs(quads) do
    local line = m.Line(q[1], q[2])
    local brace = m.Brace(line, q[3])
    local color = (q[4] == 'a' or q[4] == 'c') and m.X_COLOR or m.Y_COLOR
    local text = m.Tex(q[4], { color = color })
    text:next_to(brace, q[3], m.SMALL_BUFF)
    text:add_background_rectangle()
    braces:add(brace, text)
  end
  scene:play(m.Write(braces), { run_time = 1 })

  -- add_polygons
  local shapes = {
    { m.Polygon(m.ORIGIN, a, a + c), m.MAROON, 'ac/2' },
    { m.Polygon(m.ORIGIN, d + b, d, d), m.TEAL, '\\dfrac{bd}{2}' },
    { m.Polygon(a + c, a + b + c, a + b + c, a + b + c + d), m.TEAL, '\\dfrac{bd}{2}' },
    { m.Polygon(b + d, a + b + c + d, b + c + d), m.MAROON, 'ac/2' },
    { m.Polygon(a, a + b, a + b + c, a + c), m.PINK, 'bc' },
    { m.Polygon(d, d + b, d + b + c, d + c), m.PINK, 'bc' },
  }
  local everyone = m.VGroup()
  for _, entry in ipairs(shapes) do
    local shape = entry[1]
    shape:set_stroke(nil, 0)
    shape:set_fill(entry[2], 0.7)
    local tex_mob = m.Tex(entry[3])
    tex_mob:scale(0.7)
    tex_mob:move_to(shape:get_center())
    everyone:add(shape, tex_mob)
  end
  scene:play(m.FadeIn(everyone, { lag_ratio = 0.5, run_time = 1 }))

  -- show_formula
  local matrix = m.Matrix({ { 'a', 'b' }, { 'c', 'd' } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:shift(m.DOWN * 2 + m.LEFT * 4)
  local det_text = m.get_det_text(matrix)
  local formula = m.Tex('=(a+b)(c+d)-ac-bd-2bc=ad-bc')
  formula:next_to(det_text, m.RIGHT)
  local all = m.VGroup(det_text, matrix, formula)
  all:set_width(m.FRAME_WIDTH - 1)
  all:next_to(m.DOWN, m.DOWN)
  local background_rect = m.BackgroundRectangle(all)
  scene:play(m.Create(background_rect), m.Write(all))
  scene:wait()
end
