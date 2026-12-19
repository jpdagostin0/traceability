-- OtherVideos: other explanations of the proof online.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The four thumbnails are titled placeholder cards.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Other explanations', 80)
  local names = { 'vcubingx', 'BriTheMathGuy', 'idan-alter.github.io', 'kconrad.math.uconn.edu' }
  local images = m.Group()
  for _, name in ipairs({ 'VCubingx thumbnail', 'Brimath thumbnail', 'Dr Alter', 'Keith Conrad' }) do
    images:add(m.ImageMobject(name, { height = 0.35 * m.FRAME_HEIGHT, aspect = 16 / 9 }))
  end
  images:arrange_in_grid({ rows = 2, cols = 2, h_buff = 2.0, v_buff = 1.0 })
  images:to_edge(m.DOWN)
  local groups = m.Group()
  for i, image in ipairs(images.submobjects) do
    local name = m.Text(names[i]):scale(0.75)
    name:move_to(image:get_top()):shift(0.25 * m.UP)
    local rect = m.SurroundingRectangle(image, { buff = 0, color = m.WHITE, stroke_width = 4 })
    groups:add(m.Group(rect, image, name))
  end
  scene:play(m.LaggedStartMap(m.FadeIn, groups, { lag_ratio = 0.5 }))
  scene:wait()
end
