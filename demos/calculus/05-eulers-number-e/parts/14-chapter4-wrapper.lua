-- Chapter4Wrapper: a frame for the chain rule intuition of chapter 4.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Chain rule intuition, chapter 4', { source = 559 })
  scene:clear()
  local title = m.TexText('Chapter 4 chain rule intuition')
  title:to_edge(m.UP)
  -- Chapter 4's three number lines (x, x^2 and the input t) in the frame.
  local rect = m.Screen({ height = 1.5 * m.FRAME_HEIGHT / 2, content = function()
    local function line(max, step, numbers)
      local l = m.NumberLine({ x_range = { 0, max, step }, length = 4.2, include_numbers = false })
      for _, n in ipairs(numbers) do
        l:add(m.Tex(tostring(n), { font_size = 20 }):next_to(l:n2p(n), m.DOWN, 0.12))
      end
      return l
    end
    local lines = m.VGroup(line(3, 1, { 0, 1, 2, 3 }), line(3, 1, { 0, 1, 2, 3 }), line(9, 1, { 0, 3, 6, 9 }))
    lines:arrange(m.DOWN, 0.75)
    local top = lines[1]
    local marker = m.Triangle({ fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
    marker:rotate(math.pi):set_height(0.1):next_to(top:n2p(0.4), m.UP, 0.02)
    local t = m.Tex('t', { font_size = 24 }):next_to(marker, m.UP, 0.05)
    local group = m.VGroup(lines, marker, t)
    -- The lines sit in the left part of the video's screen.
    group:shift(m.LEFT * 1.2)
    return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), group)
  end })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait(3)
end
