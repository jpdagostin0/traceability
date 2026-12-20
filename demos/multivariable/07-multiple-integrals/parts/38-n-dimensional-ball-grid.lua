-- NDimensionalBallGrid: the footnote: volumes of n-dimensional balls.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Change for the port: the 3-ball is a shaded sphere drawn flat (the
-- scene is seen from the front); the shrugging creature is a stand-in.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A footnote: balls in higher dimensions', 1430)
  local N = 7
  local grid = m.VGroup()
  local col_w = (m.FRAME_WIDTH - 1) / (N + 1.5)
  local rows = {}
  for r = 1, 3 do
    local row = m.VGroup(m.Rectangle({ width = 1.5 * col_w, height = col_w, color = m.WHITE, stroke_width = 1 }))
    for _ = 1, N do row:add(m.Rectangle({ width = col_w, height = col_w, color = m.WHITE, stroke_width = 1 })) end
    row:arrange(m.RIGHT, 0)
    rows[r] = row
    grid:add(row)
  end
  grid:arrange(m.DOWN, 0)
  grid:center():to_edge(m.DOWN, 1.0)
  scene:add(grid)
  local kw = { ['{r}'] = '#58C4DD' }
  local numbers = { m.Integer(1), m.Integer(2), m.Integer(3), m.Integer(4), m.Integer(5), m.Tex('\\cdots'), m.Text('N') }
  local interiors = { '2{r}', '\\pi {r}^2', '\\frac{4}{3} \\pi {r}^3', '\\frac{1}{2} \\pi^2 {r}^4', '\\frac{8}{15} \\pi^2 {r}^5', '\\cdots',
    '\\frac{\\pi^{n / 2}}{(n / 2)!} {r}^n' }
  local exteriors = { '2', '2 \\pi {r}', '4 \\pi {r}^2', '2 \\pi^2 {r}^3', '\\frac{8}{3} \\pi^2 {r}^4', '\\cdots',
    'n \\frac{\\pi^{n / 2}}{(n / 2)!} {r}^{n - 1}' }
  local function fit(mob, square)
    if mob:get_width() > 0.8 * square:get_width() then mob:set_width(0.8 * square:get_width()) end
    return mob:move_to(square)
  end
  for i = 1, N do
    fit(numbers[i], rows[1][i + 1])
    interiors[i] = fit(C.ctex(interiors[i], nil, kw), rows[2][i + 1])
    exteriors[i] = fit(C.ctex(exteriors[i], nil, kw), rows[3][i + 1])
  end
  local titles = { m.Text('Dimension'), m.TexText('Volume of', '\\\\', '$n$-ball', { font_size = 30 }),
    m.TexText('Volume of', '\\\\', '$n$-ball boundary', { font_size = 30 }) }
  for r = 1, 3 do fit(titles[r], rows[r][1]) end
  scene:add(titles[1], titles[2], titles[3], unpack(numbers))

  local line = m.Line(m.LEFT, m.RIGHT, { color = m.BLUE_A, stroke_width = 3 })
  local one_ball = m.VGroup(line, m.Dot(line:get_start(), { color = m.BLUE }), m.Dot(line:get_end(), { color = m.BLUE }))
  local circle = m.Circle({ color = m.BLUE, stroke_width = 2, fill_color = m.BLUE, fill_opacity = 0.5 })
  local ball = m.VGroup(m.Circle({ color = m.BLUE, fill_color = m.BLUE_E, fill_opacity = 1, stroke_width = 1 }),
    m.Ellipse({ width = 2, height = 0.6, color = m.WHITE, stroke_width = 0.5, stroke_opacity = 0.5 }),
    m.Ellipse({ width = 0.6, height = 2, color = m.WHITE, stroke_width = 0.5, stroke_opacity = 0.5 }))
  local shapes = { one_ball, circle, ball, m.Randolph({ mode = 'shruggie' }), m.Tex('\\dots'), m.VectorizedPoint(), m.VectorizedPoint() }
  for i, shape in ipairs(shapes) do
    local square = rows[1][i + 1]
    if shape:get_width() > 0.7 * square:get_width() then shape:set_width(0.7 * square:get_width()) end
    shape:move_to(square:get_top())
    shape:shift(0.6 * shape:get_width() * m.UP + 0.1 * m.UP)
  end
  shapes[5]:set_y(shapes[1]:get_y())
  for i = 1, N do
    scene:play(m.FadeIn(shapes[i]), m.FadeIn(interiors[i]), { run_time = 0.6 })
    scene:play(m.TransformMatchingShapes(interiors[i]:copy(), exteriors[i], { run_time = 0.6 }))
  end
  scene:wait()
end
