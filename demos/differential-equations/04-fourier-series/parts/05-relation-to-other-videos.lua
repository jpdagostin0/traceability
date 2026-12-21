-- FourierSeriesIllustraiton (_2019/diffyq/part3/staging.py), shown again
-- here, and RelationToOtherVideos (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- First the real-valued picture Fourier started from: cosine waves adding
-- up, one by one, to a step. Then the three heat-equation videos under a
-- brace, Fourier thinking beside them, and the first two set aside for this
-- one. Thumbnails and the portrait are titled cards (the port cannot show
-- images).
local m = require 'manim'
local R = require 'parts.rods'

local COLORS = { m.BLUE, m.GREEN, m.RED, m.YELLOW, m.PINK }

--- FourierSeriesIllustraiton's construct, cut where the video moves on.
local function illustration(scene)
  local function make()
    local a = m.Axes({ x_range = { 0, 1, 0.25 }, y_range = { -1, 1, 1 }, x_length = 4, y_length = 2,
      axis_config = { include_tip = false } })
    a.x_axis:add_numbers({ 0.5, 1 }, { num_decimal_places = 1 })
    a.y_axis:add_numbers({ -1, 1 }, { direction = m.LEFT, num_decimal_places = 1 })
    return a
  end
  local axes1, axes2 = make(), make()
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local aaa = m.VGroup(axes1, arrow, axes2)
  aaa:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  aaa:shift(m.UP * 2)
  aaa:shift_onto_screen()
  axes2:add(R.step_graph(axes2, { color = m.YELLOW }))

  local sum_tex = m.Tex('{4 \\over \\pi} \\Big(', '{\\cos(\\pi x) \\over 1}', '-{\\cos(3\\pi x) \\over 3}',
    '+{\\cos(5\\pi x) \\over 5}', '- \\cdots \\Big)'):scale(0.75)
  sum_tex:next_to(axes1, m.DOWN, m.LARGE_BUFF)
  sum_tex:shift(m.RIGHT)
  local target = m.Tex('\\begin{cases} 1 & \\text{if } x < 0.5 \\\\ 0 & \\text{if } x = 0.5 \\\\ -1 & '
    .. '\\text{if } x > 0.5 \\end{cases}'):scale(0.75)
  target:next_to(axes2, m.DOWN)
  target:match_y(sum_tex)
  local eq = m.Tex('=')
  eq:move_to((target:get_left() + sum_tex:get_right()) / 2)
  local range_words = m.TexText('For $0 \\le x \\le 1$')
  range_words:next_to(m.VGroup(sum_tex, target), m.DOWN)
  scene:add(aaa, sum_tex, eq, target, range_words)

  local curr = axes1:plot(function() return 0 end):set_stroke(m.WHITE, 1)
  scene:add(curr)
  for k = 1, 9 do
    local n = 2 * k - 1
    local color = COLORS[(k - 1) % 5 + 1]
    local sine = axes1:plot(function(x) return R.nth(n, x) end, { samples = 120 }):set_stroke(color, 3)
    local psum = axes1:plot(function(x) return R.partial(k, x) end, { samples = 160 }):set_stroke(color, 3)
    local rect = k <= 3 and m.SurroundingRectangle(sum_tex[k + 1]):set_stroke(color, 3) or nil
    if rect then
      scene:play(m.Create(sine), m.Create(rect))
      scene:play(curr:animate():set_stroke(nil, 0), m.ReplacementTransform(sine, psum), m.FadeOut(rect))
    else
      scene:play(m.Create(sine))
      scene:play(curr:animate():set_stroke(nil, 0), m.ReplacementTransform(sine, psum))
    end
    scene:remove(curr)
    curr = psum
    if k == 5 then scene:section('Fourier thinking', { source = 122 }) end
  end
end

return function(scene)
  scene:section('Where this video sits', { source = 112 })
  scene:clear()
  illustration(scene)

  scene:section('This one is about Fourier series', { source = 130 })
  scene:sync(131)
  scene:clear()
  local bg = m.FullScreenRectangle():set_fill(m.GREY_D, 1):set_stroke(nil, 0)
  bg:scale(3)
  scene:add(bg)
  local videos = m.VGroup(
    m.ImageMobject('Part 2', { caption = 'Heat equation', aspect = 16 / 9, height = 2.2 }),
    m.ImageMobject('Part 3', { caption = 'Solving it', aspect = 16 / 9, height = 2.2 }),
    m.ImageMobject('Part 4', { caption = 'Fourier series', aspect = 16 / 9, height = 2.2 })
  )
  videos:arrange(m.RIGHT, m.LARGE_BUFF)
  videos:set_width(m.FRAME_WIDTH - 1)
  local brace = m.Brace(videos, m.UP)
  local text = m.TexText('Heat equation'):scale(2)
  text:next_to(brace, m.UP)
  local anims = {}
  for i = 1, 3 do anims[i] = m.FadeIn(videos[i], { shift = m.RIGHT, run_time = 1 }) end
  scene:play(m.LaggedStart(anims[1], anims[2], anims[3], { lag_ratio = 0.4, run_time = 2 }),
    m.GrowFromCenter(brace), m.FadeInFromDown(text))
  scene:wait()
  local group = m.VGroup(text, brace, videos)

  -- Show Fourier thinking
  scene:sync(135)
  local fourier = m.ImageMobject('Joseph Fourier', { height = 4, aspect = 0.8 })
  fourier:to_edge(m.RIGHT)
  group:generate_target()
  group.target:to_edge(m.DOWN)
  fourier:align_to(group.target[1], m.DOWN)
  local bubble = m.ThoughtBubble(m.VGroup(), { direction = m.RIGHT })
  bubble:move_to(fourier:get_center() + m.LEFT * 2.5)
  bubble:to_edge(m.UP, m.SMALL_BUFF)
  scene:play(m.MoveToTarget(group), m.FadeIn(fourier, { shift = m.LEFT }))
  scene:play(m.Write(bubble, { run_time = 1 }))

  -- Discount first two
  scene:sync(138)
  scene:section('Who cares?', { source = 138 })
  scene:sync(139)
  local first_two = m.VGroup(videos[1], videos[2])
  first_two:generate_target()
  first_two.target:scale(0.5)
  first_two.target:to_corner(m.DL)
  local new_brace = m.Brace(first_two.target, m.UP)
  local text_target = text:copy():scale(0.7)
  text_target:next_to(new_brace, m.UP)
  local fourier_target = fourier:copy():set_x(new_brace:get_center()[1]):to_edge(m.UP)
  scene:play(m.Transform(fourier, fourier_target), m.MoveToTarget(first_two), m.Transform(brace, new_brace),
    m.Transform(text, text_target), m.FadeOut(bubble, { shift = m.LEFT }))
  local v3 = videos[3]:copy():scale(1.7):to_corner(m.UR)
  scene:play(m.Transform(videos[3], v3))
  scene:wait()
end
