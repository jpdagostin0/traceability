-- LastVideoFrame: the previous video, on the central limit theorem, playing
-- in a screen on a grey backdrop under its title. The video shows a clip of
-- the previous video in the screen: a still of its dice-sum simulation
-- (histogram, dice, the bell-shaped bars of sums) stands in for the first
-- part of it; parts/10 plays the BuildUpGaussian part of the clip in the
-- same screen (the camera frames the whole manim frame into it).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local exp = math.exp
local unpack = unpack or table.unpack

--- The screen's camera: the full 14.22 x 8 frame drawn inside the screen
--- (height 6.5, its bottom MED_SMALL_BUFF above the frame's).
local SCREEN_H = 6.5
local SCREEN_Y = -m.FRAME_HEIGHT / 2 + m.MED_SMALL_BUFF + SCREEN_H / 2
local ZOOM = SCREEN_H / m.FRAME_HEIGHT

--- Puts the screen back on an emptied scene (parts/10 calls it after its
--- section starts): backdrop and the screen's black inside in the plane
--- under the clip, outline and title fixed in the frame.
function C.last_video_screen(scene, frame)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = ZOOM, focus = m.vec(0, -SCREEN_Y / ZOOM, 0) })
  scene:add(frame.backdrop, frame.inside, frame.outline, frame.title)
end

--- A still of the previous video's dice-sum simulation, full frame.
local function clt_still()
  local g = m.VGroup()
  -- Top left: the distribution of one die.
  local probs = { 0.08, 0.29, 0.22, 0.17, 0.13, 0.11 }
  for i, p in ipairs(probs) do
    local bar = m.Rectangle({ width = 0.42, height = 4.2 * p })
    bar:set_fill(m.BLUE_D, 1):set_stroke(m.WHITE, 1)
    bar:move_to(m.vec(-6.0 + 0.42 * i, 1.6, 0), m.DOWN)
    g:add(bar)
  end
  local base = m.Line(m.vec(-5.9, 1.6, 0), m.vec(-3.0, 1.6, 0))
  base:set_stroke(m.GREY_B, 1)
  g:add(base)
  -- Top right: a grid of dice.
  for r = 0, 2 do
    for c = 0, 4 do
      local die = m.Square({ side_length = 0.62 })
      die:set_fill(m.GREY_E, 1):set_stroke(m.GREY_A, 1)
      die:move_to(m.vec(2.6 + 0.85 * c, 3.0 - 0.85 * r, 0))
      local n = (r * 5 + c * 3) % 6 + 1
      local spots = { { 0, 0 } }
      if n == 2 then spots = { { -1, 1 }, { 1, -1 } } end
      if n == 3 then spots = { { -1, 1 }, { 0, 0 }, { 1, -1 } } end
      if n == 4 then spots = { { -1, 1 }, { 1, 1 }, { -1, -1 }, { 1, -1 } } end
      if n == 5 then spots = { { -1, 1 }, { 1, 1 }, { 0, 0 }, { -1, -1 }, { 1, -1 } } end
      if n == 6 then spots = { { -1, 1 }, { 1, 1 }, { -1, 0 }, { 1, 0 }, { -1, -1 }, { 1, -1 } } end
      local d = m.VGroup(die)
      for _, s in ipairs(spots) do
        d:add(m.Dot(die:get_center() + m.vec(0.16 * s[1], 0.16 * s[2], 0), { radius = 0.04, color = m.WHITE }))
      end
      g:add(d)
    end
  end
  local sum = m.Tex('\\text{Sum} = 27', { font_size = 40 })
  sum:move_to(m.vec(4.3, 0.75, 0))
  local count = m.Tex('\\# \\text{ Sums} = 1{,}374', { font_size = 30 })
  count:move_to(m.vec(-4.6, 0.6, 0))
  g:add(sum, count)
  -- Bottom: the bell-shaped bars of the sums.
  local axis = m.Line(m.vec(-6.6, -3.2, 0), m.vec(6.6, -3.2, 0))
  axis:set_stroke(m.GREY_B, 2)
  g:add(axis)
  for k = -28, 28 do
    local x = 0.22 * k
    local h = 2.6 * exp(-(k / 11) ^ 2) * (1 + 0.12 * math.sin(k * 2.3))
    if h > 0.03 then
      local bar = m.Rectangle({ width = 0.2, height = h })
      bar:set_fill(m.GREEN_D, 1):set_stroke(m.GREEN_B, 1)
      bar:move_to(m.vec(x, -3.2, 0), m.DOWN)
      g:add(bar)
    end
  end
  return g
end

--- The clip's next shot: the normal distribution's formula over its graph
--- (mu = 0.93, sigma = 1.43, area filled), full frame.
local function normal_still()
  local axes = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -1, 2, 1 }, width = m.FRAME_WIDTH, height = 6,
    background_line_style = { stroke_color = m.GREY_A, stroke_width = 2, stroke_opacity = 0.5 } })
  axes:shift(m.vec(0, -m.FRAME_HEIGHT / 2, 0) - axes:c2p(0, -1))
  local mu, sigma = 0.93, 1.43
  local function f(x) return exp(-0.5 * ((x - mu) / sigma) ^ 2) / (sigma * math.sqrt(2 * math.pi)) end
  local pts = { axes:c2p(-4, 0) }
  for i = 0, 120 do
    local x = -4 + 8 * i / 120
    pts[#pts + 1] = axes:c2p(x, f(x))
  end
  pts[#pts + 1] = axes:c2p(4, 0)
  local area = m.Polygon(unpack(pts))
  area:set_fill(m.YELLOW, 0.5):set_stroke(m.YELLOW, 0)
  local graph = axes:plot(f, { color = m.YELLOW, stroke_width = 3 })
  local hex = { ['\\mu'] = string.format('#%06X', m.PINK), ['\\sigma'] = string.format('#%06X', m.RED) }
  local formula = C.ctex('{1 \\over \\sigma \\sqrt{2\\pi}} e^{-{1 \\over 2} \\left({x - \\mu \\over \\sigma}\\right)^2}',
    { font_size = 72 }, hex)
  if formula:get_height() > 1.25 then formula:set_height(1.25) end
  formula:to_edge(m.UP)
  return m.VGroup(axes, area, graph, formula)
end

return function(scene)
  C.start(scene, 'Last video', 127)
  local backdrop = m.Rectangle({ width = 60, height = 40 })
  backdrop:set_fill(m.GREY_E, 1):set_stroke(m.GREY_E, 0)
  backdrop:shift(0.2 * m.IN)
  local inside = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT })
  inside:set_fill(m.BLACK, 1):set_stroke(m.BLACK, 0)
  inside:shift(0.1 * m.IN)
  local screen = m.ScreenRectangle({ height = SCREEN_H })
  screen:to_edge(m.DOWN, m.MED_SMALL_BUFF)
  local outline = screen:copy():set_stroke(m.BLUE_D, 2):set_fill(m.BLACK, 0)
  outline:fix_in_frame()
  local top = m.vec(0, m.FRAME_HEIGHT / 2, 0)
  local titles = {}
  for i, t in ipairs({ 'Central Limit Theorem', 'Normal Distribution', 'Normal Distribution (aka a Gaussian)' }) do
    titles[i] = m.Text(t):scale(56 / 48)
    titles[i]:move_to((screen:get_top() + top) / 2)
    titles[i]:fix_in_frame()
  end
  local frame = { backdrop = backdrop, inside = inside, outline = outline, title = titles[3] }
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = ZOOM, focus = m.vec(0, -SCREEN_Y / ZOOM, 0) })
  local still = clt_still()
  scene:add(backdrop, inside, still, titles[1])
  scene:play(m.Create(outline, { run_time = 3 }))
  scene:wait(2)
  scene:play(m.FadeOut(titles[1], { shift = m.UP }), m.FadeIn(titles[2], { shift = m.UP }), m.FadeOut(still),
    m.FadeIn(normal_still()))
  scene:wait()
  scene:play(m.ReplacementTransform(titles[2], titles[3]))
  scene:wait(3)
  C.last_video_frame = frame
end
