-- StockPrices: random walks of five stock prices.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

-- A fixed pseudo-random sequence, so every load draws the same lines.
local seed = 7
local function random()
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
end

--- StockLine: 15 random steps of 0.5 to the right.
local function stock_line(color)
  local pts, y = { { 0, 0, 0 } }, 0
  for k = 1, 15 do
    y = y + 2 * (random() - 0.5)
    pts[#pts + 1] = { 0.5 * k, y, 0 }
  end
  return m.VMobject(pts, { color = color, stroke_width = 3 })
end

return function(scene)
  scene:section('Stock prices', { source = 64 })
  scene:clear()
  scene:add(m.TexText('Stock prices'):to_edge(m.UP))
  local x_axis = m.Line(m.ORIGIN, m.RIGHT * (m.FRAME_WIDTH / 2))
  local y_axis = m.Line(m.ORIGIN, m.UP * (m.FRAME_HEIGHT / 2))
  local everyone = m.VGroup(x_axis, y_axis)
  local lines = m.VGroup()
  for _, color in ipairs({ m.TEAL, m.PINK, m.YELLOW, m.RED, m.BLUE }) do
    local sl = stock_line(color)
    sl:move_to(y_axis:get_center(), m.LEFT)
    everyone:add(sl)
    lines:add(sl)
  end
  everyone:center()
  scene:add(x_axis, y_axis)
  scene:play(m.ShowCreation(lines, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()
end
