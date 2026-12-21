-- RecommendChapter3: a screen for a clip of chapter 3 (a still of it: the
-- grid with i-hat and j-hat under a product of two matrices).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Watch chapter 3', { source = 283 })
  scene:clear()
  local title = m.TexText("Definitely watch Chapter 3 \\\\ if you haven't already")
  title:to_edge(m.UP)
  local rect = m.Screen({ height = 6, color = m.BLUE, buff = 0, content = function()
    local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -2.25, 2.25, 1 } })
    plane:scale(4 / 4.5, { about_point = m.ORIGIN })
    local u = 4 / 4.5
    local i_hat = m.Vector({ u, 0 }, { color = m.X_COLOR, stroke_width = 3 })
    local j_hat = m.Vector({ 0, u }, { color = m.Y_COLOR, stroke_width = 3 })
    local a = m.Matrix({ { 3, 1 }, { 1, 2 } }):set_column_colors(m.X_COLOR, m.Y_COLOR)
    local b = m.Matrix({ { -1 }, { 2 } }):set_column_colors(m.YELLOW)
    local product = m.VGroup(a, b):arrange(m.RIGHT, 0.1):scale(0.45)
    product:add_background_rectangle()
    product:move_to(m.vec(-3.555 + 0.1, 2 - 0.1, 0), m.UL)
    return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), plane, i_hat, j_hat, product)
  end })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
