-- ExplainCircleAnimations (_2019/diffyq/part2/fourier_series.py): 100
-- rotating vectors, added tip to tail, trace a lowercase f (3 units high,
-- centred 2 below the middle); after 8 seconds copies of the nine slowest
-- circles line up across the top over their frequencies -4 ... 4.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim takes the f's outline from TeX; the script has no glyph outlines,
-- so the target is the f's pen stroke traced there and back (a closed path).
local m = require 'manim'
local C = require 'parts.common'
local F = require 'parts.fourier'

local function f_shape()
  local pts = {}
  local function add(x, y) pts[#pts + 1] = { x, y } end
  local function hook(from, to, step)
    for a = from, to, step do add(0.8 + 0.8 * math.cos(a * C.DEG), 1.6 + 0.8 * math.sin(a * C.DEG)) end
  end
  for y = -3.2, 1.6, 0.4 do add(-0.05 * (y + 3.2) * (y < -2.4 and 1 or 0), y) end
  hook(180, 30, -10)
  hook(30, 180, 10)
  add(0, 1.2)
  add(0, 0.9)
  for x = 0, -0.8, -0.2 do add(x, 0.9) end
  for x = -0.8, 0.9, 0.2 do add(x, 0.9) end
  for x = 0.9, 0, -0.2 do add(x, 0.9) end
  for y = 0.9, -3.0, -0.4 do add(0, y) end
  for _, p in ipairs(pts) do p[1], p[2] = 1.1 * p[1] - 0.1, 1.1 * p[2] + 0.4 end
  return pts
end

return function(scene)
  C.start(scene, 'A hundred circles draw an f', 142)
  local center = 2 * m.DOWN
  local shape = f_shape()
  -- path_height 3: the f is 6.2 units high as traced.
  for _, p in ipairs(shape) do p[1], p[2] = p[1] * 3 / 6.2, p[2] * 3 / 6.2 end
  local freqs = F.freqs(100)
  local coefs = F.coefficients(shape, freqs)
  local samples = F.path_points(coefs, freqs, center, 1000)
  local target = {}
  for i, p in ipairs(shape) do target[i] = m.vec(p[1], p[2], 0) + center end
  target[#target + 1] = target[1]
  local path = m.VMobject(target, { color = m.WHITE, stroke_width = 1 })

  -- organize_circles_in_a_row: the first nine circles (frequencies 0, +-1,
  -- ... +-4) sorted by frequency; their CENTRES (points) are arranged right
  -- with buff 1.45 and put 1.25 below the frame's top.
  local top = {}
  for i = 1, 9 do
    top[i] = { index = i, freq = freqs[i], r = math.sqrt(coefs[i][1] ^ 2 + coefs[i][2] ^ 2) }
  end
  table.sort(top, function(a, b) return a.freq < b.freq end)
  for k, c in ipairs(top) do c.home = m.vec((k - 5) * 1.45, m.FRAME_HEIGHT / 2 - 1.25, 0) end

  local clock, row = m.ValueTracker(0), m.ValueTracker(0)
  local drawing = m.always_redraw(function()
    local t = clock:get_value()
    local vectors, circles = F.vectors_and_circles(coefs, freqs, t, center,
      { decreasing = true, max_circle_stroke_width = 1, vector_width = 2 })
    local g = m.VGroup(F.drawn_path(samples, t, { traced = true }), circles, vectors)
    local a = row:get_value()
    if a > 0 then
      local tips = F.tips(coefs, freqs, t, center)
      for _, c in ipairs(top) do
        local from = m.vec(tips[c.index][1], tips[c.index][2], 0)
        local o = from + (c.home - from) * a
        local co = coefs[c.index]
        local ang = 2 * math.pi * c.freq * t
        local tip = o + m.vec(co[1] * math.cos(ang) - co[2] * math.sin(ang), co[1] * math.sin(ang) + co[2] * math.cos(ang), 0)
        g:add(m.Circle({ radius = math.max(c.r, 0.01), stroke_color = F.COLORS[(c.index - 1) % #F.COLORS + 1],
          stroke_width = 1.5, stroke_opacity = 0.75 }):move_to(o))
        if c.r > 0.02 then
          g:add(m.Arrow(o, tip, { buff = 0, color = m.WHITE, stroke_width = 2, tip_length = math.min(0.25, 0.35 * c.r) }))
        end
      end
    end
    return g
  end)
  scene:add(path, drawing)
  -- slow_factor 0.1: one turn every 10 seconds; 52 seconds in all. The
  -- source waits 8 s before the row; the video's cut starts later, showing
  -- the row and numbers by 2:30, so the row comes after 2 s here.
  scene:play(m.ChangeValue(clock, 0.2, { run_time = 2, rate_func = m.linear }))
  scene:play(m.ChangeValue(clock, 0.4, { run_time = 2, rate_func = m.linear }), m.ChangeValue(row, 1, { run_time = 2 }))
  scene:play(m.ChangeValue(clock, 0.6, { run_time = 2, rate_func = m.linear }))
  -- show_frequencies: the numbers under the circles, dots at both ends.
  local numbers = m.VGroup()
  for _, c in ipairs(top) do
    numbers:add(m.Integer(c.freq):next_to(c.home, m.DOWN, 1))
  end
  for i = 2, 9 do numbers[i]:align_to(numbers[1], m.DOWN) end
  local ld, rd = m.Tex('\\dots'), m.Tex('\\dots')
  ld:next_to(numbers, m.LEFT, m.MED_LARGE_BUFF)
  rd:next_to(numbers, m.RIGHT, m.MED_LARGE_BUFF)
  numbers:add_to_back(ld)
  numbers:add(rd)
  local freq_word = m.TexText('Frequencies'):scale(1.5):set_color(m.YELLOW)
  freq_word:next_to(numbers, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.ChangeValue(clock, 0.8, { run_time = 2, rate_func = m.linear }),
    m.LaggedStartMap(m.FadeInFromDown, numbers, { run_time = 2 }))
  scene:play(m.ChangeValue(clock, 0.9, { run_time = 1, rate_func = m.linear }), m.Write(freq_word))
  scene:play(m.ChangeValue(clock, 1.3, { run_time = 4, rate_func = m.linear }))
  scene:play(m.ChangeValue(clock, 1.4, { run_time = 1, rate_func = m.linear }), m.FadeOut(freq_word))
  scene:play(m.ChangeValue(clock, 5.2, { run_time = 38, rate_func = m.linear }))
end
