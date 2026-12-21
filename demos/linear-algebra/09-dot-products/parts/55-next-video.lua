-- NextVideo: cross products in the light of linear transformations. The
-- screen shows a still of the next video: the 3D axes with u, w, their
-- parallelogram and u x w, beside the dual transform's formula.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local U_HEX, W_HEX = '#FF862F', '#FF8080'

-- The still, laid out on a 4-unit-high screen (7.11 x 4, centred).
local function still()
  local o = m.vec(0.7, 0.1, 0)
  local function axis(a, b)
    return m.Arrow(o + m.tovec(a), o + m.tovec(b), { buff = 0, color = m.YELLOW, stroke_width = 2,
      tip_length = 0.15 })
  end
  local axes = m.VGroup(axis({ -1.3, 0.25 }, { 1.4, -0.3 }), axis({ -0.45, -0.75 }, { 0.75, 1.25 }),
    axis({ 0, -1.7 }, { 0, 1.8 }))
  local u, w = m.vec(0.9, -0.15, 0), m.vec(0.25, 0.8, 0)
  local parallelogram = m.Polygon(o, o + u, o + u + w, o + w)
  parallelogram:set_stroke(m.BLUE_E, 1):set_fill(m.BLUE_C, 0.5)
  local u_vec = m.Vector(u, { start = o, color = U_HEX, stroke_width = 3, tip_length = 0.15 })
  local w_vec = m.Vector(w, { start = o, color = m.MAROON_B, stroke_width = 3, tip_length = 0.15 })
  local cross = m.Vector(m.vec(-0.3, 0.75, 0), { start = o, color = m.WHITE, stroke_width = 3, tip_length = 0.15 })

  local box = m.Rectangle({ width = 3.6, height = 2.05, color = m.WHITE, stroke_width = 2, fill_color = m.BLACK,
    fill_opacity = 1 })
  box:move_to(m.vec(-3.555, -2, 0), m.DL)
  local words = m.TexText('Dual transform:', { font_size = 30 })
  local formula = m.Tex('L\\left(\\begin{bmatrix} x \\\\ y \\\\ z \\end{bmatrix}\\right) = \\det\\left('
    .. '\\begin{bmatrix} x & \\textcolor{' .. U_HEX .. '}{u_1} & \\textcolor{' .. W_HEX .. '}{w_1} \\\\ '
    .. 'y & \\textcolor{' .. U_HEX .. '}{u_2} & \\textcolor{' .. W_HEX .. '}{w_2} \\\\ '
    .. 'z & \\textcolor{' .. U_HEX .. '}{u_3} & \\textcolor{' .. W_HEX .. '}{w_3} \\end{bmatrix}\\right)')
  formula:set_width(3.3)
  words:move_to(box:get_corner(m.UL) + m.vec(0.12, -0.12, 0), m.UL)
  formula:next_to(words, m.DOWN, 0.15)
  formula:align_to(words, m.LEFT)
  return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), axes, parallelogram, u_vec,
    w_vec, cross, box, words, formula)
end

return function(scene)
  scene:section('Next video: cross products', { source = 822 })
  scene:clear()
  local title = m.TexText('Next video: Cross products in the \\\\ light of linear transformations')
  title:set_height(1.2)
  title:to_edge(m.UP, m.MED_SMALL_BUFF / 2)
  local rect = m.Screen({ height = 6, color = m.BLUE, buff = 0, content = still })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
