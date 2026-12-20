-- Prerequisites: chapter 5 (determinants) and chapter 7 (dot products
-- and duality).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Prerequisites', { source = 111 })
  scene:clear()
  local title = m.TexText('Prerequisites')
  title:to_edge(m.UP):set_color(m.YELLOW)
  local rect = C.screen_rect(1)
  rect:set_width(m.FRAME_X_RADIUS - 1)
  local left_rect = rect:copy():shift(m.DOWN / 2):to_edge(m.LEFT)
  local right_rect = rect:copy():shift(m.DOWN / 2):to_edge(m.RIGHT)
  local chapter5 = m.TexText('Chapter 5', 'Determinants')
  local chapter7 = m.TexText('Chapter 7:', 'Dot products and duality')
  for _, pair in ipairs({ { chapter5, left_rect }, { chapter7, right_rect } }) do
    local chapter, r = pair[1], pair[2]
    chapter[2]:next_to(chapter[1], m.DOWN, m.SMALL_BUFF)
    if chapter:get_width() > r:get_width() then chapter:set_width(r:get_width()) end
    chapter:next_to(r, m.UP)
  end
  scene:add(title)
  scene:play(m.Write(chapter5), m.Create(left_rect))
  scene:section('Chapter 7', { source = 116 })
  scene:play(m.Write(chapter7), m.Create(right_rect))
  scene:wait()
end
