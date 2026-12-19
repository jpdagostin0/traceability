-- The two-dimensional transformations of the last two chapters, as the
-- video recalls them (footage reused from chapter 3; footnote.py has no
-- class for it): a plane with i-hat and j-hat moved by two matrices.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Two dimensions so far', { source = 19 })
  scene:clear()
  S.flat_camera(scene)
  local background = m.NumberPlane({ x_range = { -14, 14, 1 }, y_range = { -8, 8, 1 },
    axis_config = { color = m.GREY }, background_line_style = { stroke_color = m.GREY, stroke_width = 1 },
    faded_line_ratio = 0 })
  local plane = m.NumberPlane({ x_range = { -14, 14, 1 }, y_range = { -8, 8, 1 } })
  local i_hat = m.Vector({ 1, 0 }, { color = S.X_COLOR })
  local j_hat = m.Vector({ 0, 1 }, { color = S.Y_COLOR })
  scene:add(background)
  scene:play(m.Create(plane, { run_time = 2, lag_ratio = 0.05 }), m.GrowArrow(i_hat), m.GrowArrow(j_hat))
  local moved = { plane, i_hat, j_hat }
  local function apply(matrix)
    local anims = {}
    for _, mob in ipairs(moved) do anims[#anims + 1] = m.ApplyMatrix(matrix, mob) end
    anims[#anims + 1] = { run_time = 3 }
    scene:play(unpack(anims))
  end
  apply({ { 1, 1 }, { 0, 1 } })
  scene:wait()
  apply({ { 0, -1 }, { 1, 0 } })

  scene:section('Mainly two dimensions', { source = 28 })
  local title = m.TexText('Two dimensions', { font_size = 56 })
  title:to_edge(m.UP)
  title:add_background_rectangle()
  apply({ { 1, 0.5 }, { -0.5, 1 } })
  scene:play(m.Write(title))
  scene:wait(3)
  apply({ { 2, 0 }, { 0, 0.5 } })
  scene:wait(3)
end
