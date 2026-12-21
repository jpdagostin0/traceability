-- The opening's editing: the video lays its first scenes into screens on
-- a grey card (a large one for the 3D machine, small ones for the forced
-- oscillator's transform and the s-plane). These are library drawings of
-- what those screens show.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace transform?"
-- (_2025/laplace of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

local O = {}

local function colors()
  local c = m.color_gradient({ m.TEAL, m.RED }, 3)
  return L.hex(c[1]), L.hex(c[2]), L.hex(c[3])
end

--- The forced oscillator's equation, the arrow of the transform and the
--- algebraic answer X(s) (the machine solving it).
function O.machine(opts)
  opts = opts or {}
  local c1, c2, c3 = colors()
  local eq = m.Tex(string.format('m {\\textcolor{%s}{x\'\'(t)}} + \\mu {\\textcolor{%s}{x\'(t)}} + k {\\textcolor{%s}{x(t)}}'
    .. ' = F_0 \\cos({\\textcolor{%s}{\\omega}} t)', c3, c2, c1, L.hex(m.PINK)), { font_size = opts.font_size or 48 })
  local arrow = m.Arrow(m.UP, m.DOWN, { color = m.WHITE }):scale(opts.arrow_scale or 1)
  local name = m.TexText('Laplace\\\\Transform', { font_size = (opts.font_size or 48) * 0.6 })
  local xs = L.tex('X({s}) = \\frac{F_0 {s}}{({s}^2 + \\omega^2)(m{s}^2 + \\mu {s} + k)}',
    { font_size = opts.font_size or 48 })
  local col = m.VGroup(eq, arrow, xs):arrange(m.DOWN, 0.35)
  name:next_to(arrow, m.RIGHT, 0.2)
  return m.VGroup(col, name)
end

--- A flat drawing of the transform's graph: a tilted s-plane grid with two
--- spikes at the poles.
function O.spikes()
  local w, d = 4, 1.6
  local function p(x, y) return m.vec(x * w / 4 + y * d / 4 * 0.6, y * d / 4 - 0.6, 0) end
  local grid = m.VGroup()
  for k = -2, 2 do
    grid:add(m.Line(p(-2, k), p(2, k), { stroke_color = m.BLUE_D, stroke_width = 1 }))
    grid:add(m.Line(p(k, -2), p(k, 2), { stroke_color = m.BLUE_D, stroke_width = 1 }))
  end
  local spikes = m.VGroup()
  for _, y in ipairs({ -1, 1 }) do
    local base = p(0, y)
    local spike = m.Polygon(base + m.LEFT * 0.3, base + m.UP * 3 + m.LEFT * 0.05, base + m.UP * 3 + m.RIGHT * 0.05,
      base + m.RIGHT * 0.3, { stroke_width = 0 })
    spike:set_fill(y > 0 and m.TEAL or m.GREEN, 0.85)
    spikes:add(spike)
  end
  return m.VGroup(grid, spikes)
end

--- Two screens stacked at the right: the machine above, the spikes below.
function O.side_screens()
  local top = m.Screen({ height = 2.7, content = function() return O.machine() end })
  local low = m.Screen({ height = 2.7, content = O.spikes })
  local g = m.VGroup(top, low):arrange(m.DOWN, 0.5)
  g:to_edge(m.RIGHT, 0.4)
  return g
end

--- A grey card with a window on the left for the 3D scene behind it
--- (fixed in frame) and the title above.
function O.card_over_3d(title_text)
  local window = { -6.8, -3.6, 2.4, 2.6 }
  local big = 40
  local grey = m.VGroup(
    m.Rectangle({ width = big, height = big }):move_to(m.vec(0, window[4] + big / 2, 0)),
    m.Rectangle({ width = big, height = big }):move_to(m.vec(0, window[2] - big / 2, 0)),
    m.Rectangle({ width = big, height = window[4] - window[2] }):move_to(m.vec(window[1] - big / 2, (window[2] + window[4]) / 2, 0)),
    m.Rectangle({ width = big, height = window[4] - window[2] }):move_to(m.vec(window[3] + big / 2, (window[2] + window[4]) / 2, 0)))
  grey:set_fill(m.GREY_E, 1):set_stroke(nil, 0)
  local outline = m.Rectangle({ width = window[3] - window[1], height = window[4] - window[2], stroke_color = m.WHITE,
    stroke_width = 2 }):move_to(m.vec((window[1] + window[3]) / 2, (window[2] + window[4]) / 2, 0))
  local title = m.Text(title_text, { font_size = 60 }):to_edge(m.UP, 0.25)
  -- The machine's own side panels (fixed in frame, drawn over this card)
  -- fill the small screens at the right.
  local card = m.VGroup(grey, outline, title)
  card:fix_in_frame()
  return card, title
end

return O
