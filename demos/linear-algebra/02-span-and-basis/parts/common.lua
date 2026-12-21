-- Shared pieces of the chapter's parts: colours, the vector names in TeX,
-- title cards and the camera's top view.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

C.V_COLOR, C.W_COLOR, C.U_COLOR = m.MAROON_C, m.BLUE, m.RED_C
C.v, C.w, C.u = '\\vec{\\textbf{v}}', '\\vec{\\textbf{w}}', '\\vec{\\textbf{u}}'

--- manim's `self.play(Write("..."))` title scenes: the words written in the
--- middle over `run_time` (2), then a wait (2).
function C.write_words(scene, text, opts)
  opts = opts or {}
  local words = m.TexText(text)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  scene:play(m.Write(words, { run_time = opts.run_time or 2 }))
  scene:wait(opts.wait or 2)
  return words
end

--- Arrows from the top of `words` to letters of `equation`, at fractions
--- `at` of its width (Tex parts have the whole expression's box, so the
--- letters' places are given by hand).
function C.arrows_to_letters(words, equation, at)
  local arrows = m.VGroup()
  local left, w, bottom = equation:get_left()[1], equation:get_width(), equation:get_bottom()[2]
  for _, f in ipairs(at) do
    arrows:add(m.Arrow(words:get_top(), m.vec(left + w * f, bottom, 0)))
  end
  return arrows
end

--- Puts the camera back above the plane (the 2D view) at once.
function C.top_view(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

--- Shrinks `group` (laid out full frame) to half size into the upper left
--- quarter over a black box, as the video lays its word scenes over the
--- footage; both stay fixed in frame (for 3D cameras). Returns the box.
function C.into_quarter(group)
  local corner = m.vec(-m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2, 0)
  group:scale(0.5, { about_point = corner })
  local box = m.Rectangle({ width = m.FRAME_WIDTH / 2, height = m.FRAME_HEIGHT / 2, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  box:move_to(corner, m.UL)
  box:fix_in_frame()
  group:fix_in_frame()
  return box
end

return C
