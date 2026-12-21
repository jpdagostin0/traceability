-- NextVideo: approximating functions with higher derivatives is the next
-- chapter, Taylor series. The video shows that chapter's footage in the
-- screen; it is rebuilt here as a still: the derivatives at 0 down the
-- left, the Taylor polynomial P(x) built from them, and a function with its
-- cubic approximation around 0.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local PI = math.pi

--- The Taylor series still, built on the whole frame and shrunk into `rect`.
local function taylor_still(rect)
  local colors = { m.BLUE, m.YELLOW, m.GREEN, m.RED, m.MAROON_B }
  local derivs = m.VGroup()
  for n = 0, 4 do
    local tex
    if n == 0 then tex = 'f(0)'
    elseif n == 1 then tex = '\\frac{df}{dx}(0)'
    else tex = '\\frac{d^' .. n .. 'f}{dx^' .. n .. '}(0)' end
    derivs:add(m.Tex(tex, { color = colors[n + 1] }))
  end
  derivs:arrange(m.DOWN, m.MED_LARGE_BUFF)
  derivs:set_height(m.FRAME_HEIGHT - 1)
  derivs:to_edge(m.LEFT, m.MED_LARGE_BUFF)

  local terms = { 'P(x) =', '{f(0)}', '+', '{\\frac{df}{dx}(0)}', '\\frac{x^1}{1!}', '+',
    '{\\frac{d^2f}{dx^2}(0)}', '\\frac{x^2}{2!}', '+', '{\\frac{d^3f}{dx^3}(0)}', '\\frac{x^3}{3!}', '+\\cdots' }
  local P = m.Tex(unpack(terms))
  for i, k in ipairs({ 2, 4, 7, 10 }) do P[k]:set_color(colors[i]) end
  P:set_width(m.FRAME_WIDTH - derivs:get_width() - 2)
  P:next_to(derivs, m.RIGHT, m.LARGE_BUFF)
  P:to_edge(m.UP, m.MED_LARGE_BUFF)
  local brace = m.Brace(m.VGroup(unpack(P.submobjects, 2)), m.DOWN)

  local axes = m.Axes({ x_range = { -4, 7, 1 }, y_range = { -2.5, 2.5, 1 }, width = 9, height = 4.4,
    axis_config = { include_tip = false } })
  axes:next_to(derivs, m.RIGHT, m.LARGE_BUFF)
  axes:to_edge(m.DOWN, m.MED_SMALL_BUFF)
  local function f(x) return 1.4 * math.exp(-(x - 0.9) ^ 2) + 0.3 * math.exp(-(x + 1.2) ^ 2) end
  local h = 1e-2
  local d1 = (f(h) - f(-h)) / (2 * h)
  local d2 = (f(h) - 2 * f(0) + f(-h)) / (h * h)
  local d3 = (f(2 * h) - 2 * f(h) + 2 * f(-h) - f(-2 * h)) / (2 * h ^ 3)
  local function p(x) return f(0) + d1 * x + d2 * x ^ 2 / 2 + d3 * x ^ 3 / 6 end
  local graph = axes:plot(f, { color = m.BLUE })
  local poly = axes:plot(p, { x_range = { -1.6, 1.6 }, color = m.PINK })
  local dot = m.Dot(axes:c2p(0, f(0)), { color = m.YELLOW })
  local labels = m.VGroup()
  for _, entry in ipairs({ { '-\\pi', -PI }, { '\\pi', PI }, { '2\\pi', 2 * PI } }) do
    labels:add(m.Tex(entry[1]):scale(0.8):next_to(axes:c2p(entry[2], 0), m.DOWN))
  end
  labels:add(m.Tex('x'):next_to(axes:c2p(7, 0), m.UL, m.SMALL_BUFF))

  local still = m.VGroup(derivs, P, brace, axes, graph, poly, dot, labels)
  still:scale(0.95 * rect:get_height() / m.FRAME_HEIGHT)
  still:move_to(rect)
  return still
end

return function(scene)
  scene:section('Next: Taylor series', { source = 306 })
  scene:clear()
  local title = m.TexText('Chapter 10: Taylor series')
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = 6 })
  rect:next_to(title, m.DOWN)
  scene:add(rect, taylor_still(rect))
  scene:play(m.Write(title))
  scene:wait()
end
