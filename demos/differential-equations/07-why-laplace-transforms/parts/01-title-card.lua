-- TitleCard (derivative_supplements.py): the transform's name on a grey
-- card.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Laplace transform', 52)
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0)
  bg:scale(3):shift(m.IN * 0.05)
  scene:add(bg)
  local title = m.Text('Laplace Transform', { font_size = 72 }):to_edge(m.UP)
  -- The screen plays the last video's f(t) -> F(s) (a still of it).
  local screen = m.Screen({ height = 5.5, content = function()
    local arrow = C.tex('f(@t) \\xrightarrow{\\mathcal{L}} F(@s)', { font_size = 48 })
    local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -1, 2, 1 }, width = 3.4, height = 1.9 })
    local wave = axes:plot(function(t) return 0.6 * math.exp(-(t - 2) ^ 2) + 1.4 * math.exp(-(t - 5) ^ 2 / 1.5) end,
      { color = m.BLUE })
    local graph = m.VGroup(axes, wave)
    arrow:move_to(m.UP * 1.4)
    graph:next_to(arrow, m.DOWN, 0.4):shift(m.LEFT * 1.6)
    return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), arrow, graph)
  end })
  screen:next_to(title, m.DOWN):shift(m.IN * 0.02)
  screen.content:shift(m.OUT * 0.02)
  scene:play(m.Write(title), m.FadeIn(screen))
  scene:wait()
end
