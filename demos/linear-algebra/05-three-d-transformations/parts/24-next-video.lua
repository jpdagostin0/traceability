-- NextVideo: the determinant comes next.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Next video', { source = 272 })
  scene:clear()
  S.flat_camera(scene)
  local title = m.TexText('Next video: The determinant')
  title:set_width(m.FRAME_WIDTH - 2)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  -- The screen showed chapter 6's opening in the video: the "determinant"
  -- title over a sheared grid, the unit square turned into a parallelogram.
  local c = rect:get_center()
  local hw, hh = rect:get_width() / 2 - 0.05, rect:get_height() / 2 - 0.05
  local function clip(p, d)
    local t0, t1 = -math.huge, math.huge
    for k, half in ipairs({ hw, hh }) do
      local a, b = (-half - p[k]) / d[k], (half - p[k]) / d[k]
      if d[k] == 0 then
        if math.abs(p[k]) > half then return nil end
      else
        if a > b then a, b = b, a end
        t0, t1 = math.max(t0, a), math.min(t1, b)
      end
    end
    if t1 <= t0 then return nil end
    return m.vec(p[1] + t0 * d[1], p[2] + t0 * d[2], 0) + c, m.vec(p[1] + t1 * d[1], p[2] + t1 * d[2], 0) + c
  end
  local u = 0.7
  local i_vec, j_vec = { 1.5 * u, 0 }, { 0.5 * u, 1 * u }
  local inside = m.VGroup()
  for _, pair in ipairs({ { i_vec, j_vec }, { j_vec, i_vec } }) do
    for k = -12, 12 do
      local a, b = clip({ k * pair[1][1], k * pair[1][2] }, pair[2])
      if a then inside:add(m.Line(a, b, { color = k == 0 and m.WHITE or m.BLUE_D, stroke_width = 1.5 })) end
    end
  end
  inside:add(m.Polygon(c, c + m.vec(i_vec[1], i_vec[2], 0), c + m.vec(i_vec[1] + j_vec[1], i_vec[2] + j_vec[2], 0),
    c + m.vec(j_vec[1], j_vec[2], 0), { color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = 0.4 }))
  local words = m.TexText('The', '“determinant”', 'of a transformation', { arg_separator = ' ' })
  words[2]:set_color(m.YELLOW)
  words:scale(0.6)
  words:add_background_rectangle()
  words:move_to(rect:get_top() + m.DOWN * 0.45)
  inside:add(words)
  scene:add(inside)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end
