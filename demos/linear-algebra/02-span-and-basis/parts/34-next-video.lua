-- NextVideo: matrices as linear transformations, in a 16:9 frame. The video
-- plays a preview in the frame: the plane transformed by the matrix with
-- columns (3, 1) and (1, 2), i-hat (green) and j-hat (red) riding along.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

--- The preview: the plane with i-hat and j-hat, the matrix beside them,
--- laid out full frame (the caller shrinks it into the screen).
local function preview()
  local faint = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 },
    background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 0.5 } })
  faint:get_axes():set_stroke(m.GREY, 1, 0.5)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -6, 6, 1 } })
  plane:get_axes():set_stroke(m.WHITE, 2)
  local i_hat = m.Vector(m.RIGHT, { color = m.GREEN })
  local j_hat = m.Vector(m.UP, { color = m.RED })
  local matrix = m.Matrix({ { '3', '1' }, { '1', '2' } })
  matrix:get_columns()[1]:set_color(m.GREEN)
  matrix:get_columns()[2]:set_color(m.RED)
  local vector = m.Matrix({ { '-1' }, { '2' } })
  vector:get_entries():set_color(m.YELLOW)
  local product = m.VGroup(matrix, vector):arrange(m.RIGHT, 0.1)
  product:to_corner(m.UL, 0.3)
  local backing = m.BackgroundRectangle(product)
  return faint, m.VGroup(plane, i_hat, j_hat), m.VGroup(backing, product)
end

return function(scene)
  scene:section('Next video', { source = 573 })
  scene:clear()
  local title = m.TexText('Next video: Matrices as linear transformations')
  -- 2016 text set larger: the title's width measured on the video.
  title:set_width(12)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)

  local faint, moving, product = preview()
  local scale = rect:get_height() / m.FRAME_HEIGHT
  for _, mob in ipairs({ faint, moving, product }) do
    mob:scale(scale, { about_point = m.ORIGIN })
    mob:shift(rect:get_center())
  end
  -- Black margins clip the preview to the screen.
  local function mask(w, h, at, edge)
    local r = m.Rectangle({ width = w, height = h, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 1 })
    return r:move_to(at, edge)
  end
  local fw, fh = m.FRAME_WIDTH * 2, m.FRAME_HEIGHT * 2
  local masks = m.VGroup(
    mask(fw, fh, rect:get_top(), m.DOWN), mask(fw, fh, rect:get_bottom(), m.UP),
    mask(fw, fh, rect:get_left(), m.RIGHT), mask(fw, fh, rect:get_right(), m.LEFT))
  scene:add(faint, moving, product, masks, title)
  scene:play(m.ShowCreation(rect))
  scene:play(m.ApplyMatrix({ { 3, 1 }, { 1, 2 } }, moving, { about_point = rect:get_center() }))
end
