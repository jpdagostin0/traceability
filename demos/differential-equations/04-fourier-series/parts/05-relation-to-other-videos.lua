-- RelationToOtherVideos (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The three heat-equation videos under a brace, Fourier thinking beside
-- them, then the first two set aside for this one. Thumbnails and the
-- portrait are titled cards (the port cannot show images).
local m = require 'manim'

return function(scene)
  scene:section('Where this video sits', { source = 112 })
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
  scene:section('Fourier thinking', { source = 122 })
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
  scene:wait()

  -- Discount first two
  scene:section('This one is about Fourier series', { source = 130 })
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
