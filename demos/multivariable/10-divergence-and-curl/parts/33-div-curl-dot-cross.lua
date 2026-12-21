-- DivCurlDotCross: four screens, divergence and curl over dot and cross
-- product.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

-- The video fills the four screens with stills of the scenes that follow
-- (the nudges views and ShowDotProduct/ShowCrossProduct); library-drawn
-- stills stand in, built for a 4-unit-high screen.
local function grid()
  local g = m.VGroup()
  for x = -3, 3 do g:add(m.Line(m.vec(x, -2, 0), m.vec(x, 2, 0), { color = m.BLUE_D, stroke_width = 1, stroke_opacity = 0.6 })) end
  for y = -2, 2 do g:add(m.Line(m.vec(-3.55, y, 0), m.vec(3.55, y, 0), { color = m.BLUE_D, stroke_width = 1, stroke_opacity = 0.6 })) end
  g:add(m.Line(m.vec(-3.55, 0, 0), m.vec(3.55, 0, 0), { stroke_width = 2 }))
  g:add(m.Line(m.vec(0, -2, 0), m.vec(0, 2, 0), { stroke_width = 2 }))
  return g
end

local function nudges(curl)
  return function()
    local g = grid()
    local n = 16
    for k = 0, n - 1 do
      local a = 2 * math.pi * k / n
      local u = m.vec(math.cos(a), math.sin(a), 0)
      local tip = u * 1.3
      g:add(m.Arrow(m.ORIGIN, tip, { buff = 0, color = m.TEAL, stroke_width = 3, tip_length = 0.18 }))
      local d = curl and m.vec(-u[2], u[1], 0) * 0.6 or u * 0.6
      g:add(m.Arrow(tip, tip + d, { buff = 0, color = m.RED, stroke_width = 4, tip_length = 0.2 }))
    end
    g:add(m.Dot(m.ORIGIN, { radius = 0.06 }))
    return g
  end
end

local function product(cross, value)
  return function()
    local g = grid()
    local a, b = m.vec(1.6, 0.1, 0), m.vec(0.1, 1.6, 0)
    if cross then
      g:add(m.Polygon(m.ORIGIN, a, a + b, b, { stroke_color = m.YELLOW, stroke_width = 3, fill_color = m.YELLOW, fill_opacity = 0.3 }))
    end
    g:add(m.Vector(a, { color = m.BLUE }), m.Vector(b, { color = m.YELLOW }))
    local op = cross and '\\times' or '\\cdot'
    local label = m.Tex('\\textcolor{' .. string.format('#%06X', m.BLUE) .. '}{\\vec{\\textbf{v}}} ' .. op
      .. ' \\textcolor{' .. string.format('#%06X', m.YELLOW) .. '}{\\vec{\\textbf{w}}} = ' .. value)
    label:scale(1.2)
    label:to_corner(m.UL, 0.2)
    label:move_to(m.vec(-1.6, 1.5, 0))
    g:add(label)
    return g
  end
end

return function(scene)
  scene:section('Dot and cross products', { source = 669 })
  scene:clear()
  local rects = m.VGroup()
  for _, content in ipairs({ nudges(false), nudges(true), product(false, '0.13'), product(true, '0.99') }) do
    rects:add(m.Screen({ height = 2.5, content = content, buff = 0 }))
  end
  rects:arrange_in_grid({ rows = 2, buff = m.LARGE_BUFF })
  rects[3]:shift(m.DOWN * m.MED_LARGE_BUFF)
  rects[4]:shift(m.DOWN * m.MED_LARGE_BUFF)
  local titles = m.VGroup()
  for i, word in ipairs({ 'Divergence', 'Curl', 'Dot product', 'Cross product' }) do
    local title = m.TexText(word)
    title:next_to(rects[i], m.UP)
    titles:add(title)
  end
  scene:add(rects, titles)
  scene:wait(5)
end
