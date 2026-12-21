-- NextVideo: matrix multiplication as composition. The video plays a
-- preview in the frame: the plane under M1 (columns (1, 1) and (-2, 0)),
-- then M2 (columns (0, 1) and (2, 0)), the two matrices braced above it.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local M1 = { { 1, -2 }, { 1, 0 } }
local M2 = { { 0, 2 }, { 1, 0 } }

--- The preview laid out full frame (the caller shrinks it into the screen):
--- the faint fixed grid, the moving plane with i-hat and j-hat, and the
--- braced matrices M2 M1.
local function preview()
  local faint = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 },
    background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 0.5 } })
  faint:get_axes():set_stroke(m.GREY, 1, 0.5)
  local plane = m.NumberPlane({ x_range = { -12, 12, 1 }, y_range = { -8, 8, 1 } })
  plane:get_axes():set_stroke(m.WHITE, 2)
  local i_hat = m.Vector(m.RIGHT, { color = m.X_COLOR })
  local j_hat = m.Vector(m.UP, { color = m.Y_COLOR })
  local m2, m1 = m.Matrix(M2), m.Matrix(M1)
  m2:set_color(m.PINK)
  m1:set_color(m.YELLOW)
  local product = m.VGroup(m2, m1):arrange(m.RIGHT, 0.1)
  local labels = m.VGroup()
  for k, mat in ipairs({ m2, m1 }) do
    local brace = m.Brace(mat, m.UP)
    local name = m.Tex(k == 1 and 'M_2' or 'M_1')
    name:next_to(brace, m.UP, 0.1)
    labels:add(brace, name)
  end
  local top = m.VGroup(labels, product)
  top:to_corner(m.UL, 0.4)
  local backing = m.BackgroundRectangle(product)
  return faint, m.VGroup(plane, i_hat, j_hat), m.VGroup(backing, top)
end

return function(scene)
  scene:section('Next video', { source = 641 })
  scene:clear()
  local title = m.TexText('Next video: Matrix multiplication as composition')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)

  local faint, moving, matrices = preview()
  local scale = rect:get_height() / m.FRAME_HEIGHT
  for _, mob in ipairs({ faint, moving, matrices }) do
    mob:scale(scale, { about_point = m.ORIGIN })
    mob:shift(rect:get_center())
  end
  -- Black margins clip the preview to the screen.
  local function mask(w, h, center)
    local r = m.Rectangle({ width = w, height = h, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 1 })
    return r:move_to(center)
  end
  local c, hw, hh = rect:get_center(), rect:get_width() / 2, rect:get_height() / 2
  local masks = m.VGroup(
    mask(m.FRAME_WIDTH * 2, 4, c + m.vec(0, hh + 2, 0)), mask(m.FRAME_WIDTH * 2, 4, c - m.vec(0, hh + 2, 0)),
    mask(6, m.FRAME_HEIGHT * 2, c - m.vec(hw + 3, 0, 0)), mask(6, m.FRAME_HEIGHT * 2, c + m.vec(hw + 3, 0, 0)))
  masks:set_z_index(5)
  matrices:set_z_index(6)
  title:set_z_index(6)
  rect:set_z_index(6)
  scene:add(faint, moving, masks, matrices, title)
  scene:play(m.Create(rect))
  scene:play(m.ApplyMatrix(M1, moving, { about_point = c }))
  scene:play(m.ApplyMatrix(M2, moving, { about_point = c }))
end
