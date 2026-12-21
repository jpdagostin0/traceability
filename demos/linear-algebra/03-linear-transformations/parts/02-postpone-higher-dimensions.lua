-- PostponeHigherDimensions: a student asks about three dimensions; all in
-- due time. The video cuts this scene: after the Introduction's title
-- moves up, a preview of a transformed grid plays under "Linear
-- transformations", then the matrix product (03) starts below the same
-- title. That preview is what this part shows.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

--- The title the Introduction leaves at the top (03 keeps it).
local function title()
  local t = m.TexText('Linear transformations', { color = m.YELLOW })
  return t:to_edge(m.UP)
end

return function(scene)
  scene:section('Two dimensions for now', { source = 26 })
  local t0 = scene.time
  scene:clear()
  local heading = title()
  scene:add(heading)
  -- The grid below the title, cut off at the frame's sides (measured on
  -- the video: 10.7 wide, squares of 0.78).
  local faint = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -6, 6, 1 },
    background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 0.6 } })
  faint:get_axes():set_stroke(m.GREY, 1, 0.6)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -6, 6, 1 } })
  plane:get_axes():set_stroke(m.WHITE, 2)
  local center = m.vec(0, -0.55, 0)
  for _, mob in ipairs({ faint, plane }) do
    mob:scale(0.78, { about_point = m.ORIGIN })
    mob:shift(center)
  end
  local function mask(w, h, center)
    local r = m.Rectangle({ width = w, height = h, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 1 })
    return r:move_to(center)
  end
  local half_w, top = 10.7 / 2, 3.1
  local masks = m.VGroup(mask(m.FRAME_WIDTH, 2, m.vec(0, top + 1, 0)),
    mask(4, m.FRAME_HEIGHT, m.vec(-half_w - 2, 0, 0)), mask(4, m.FRAME_HEIGHT, m.vec(half_w + 2, 0, 0)))
  masks:set_z_index(10)
  heading:set_z_index(11)
  scene:wait(3)
  scene:add(faint, plane, masks)
  scene:play(m.ApplyMatrix({ { 2, 1 }, { 1, 2 } }, plane, { about_point = center, run_time = 3 }))
  scene:wait(math.max(0, t0 + 9 - scene.time))
end
