-- FourierSeriesIntro (_2019/diffyq/part2/wordy_scenes.py): "Fourier Series"
-- and Joseph Fourier; then the chain Heat -> heat equation -> Fourier
-- Series, with a thought bubble from the heat.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The portrait of Fourier is a titled card.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Fourier series', 115)
  local title = m.TexText('Fourier Series', { font_size = 72 })
  title:to_edge(m.UP)
  local details = m.TexText('Details coming...', { color = m.GREY_B })
  details:next_to(title:get_corner(m.DR), m.DOWN)

  local heat = m.VGroup(m.TexText('H', { color = m.YELLOW, font_size = 72 }), m.TexText('e', { color = 0xFFB000, font_size = 72 }),
    m.TexText('a', { color = 0xFF7000, font_size = 72 }), m.TexText('t', { color = m.RED, font_size = 72 }))
  heat:arrange(m.RIGHT, 0.03)
  local physics = C.general_equation({ extra = { ['{T}'] = m.RED } })
  local arrow1, arrow2 = m.Arrow(m.LEFT, m.RIGHT), m.Arrow(m.LEFT, m.RIGHT)
  local target = title:copy()
  local row = m.VGroup(heat, arrow1, physics, arrow2, target)
  row:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  row:set_width(math.min(row:get_width(), 13))
  row:to_edge(m.UP)

  local image = m.ImageMobject('Joseph Fourier', { height = 5 })
  image:next_to(title, m.DOWN, m.LARGE_BUFF)
  image:to_edge(m.LEFT)
  local name = m.TexText('Joseph Fourier')
  name:next_to(image, m.DOWN)

  -- ThoughtBubble(direction=RIGHT) around the heat, its small circles
  -- trailing down towards Fourier.
  local bubble = m.VGroup()
  local body = m.Ellipse({ width = 2.5, height = 1.6, color = m.WHITE, stroke_width = 3 })
  body:move_to(heat:get_center())
  local from = body:get_center() + m.vec(-0.9, -0.75, 0)
  for i, r in ipairs({ 0.2, 0.13, 0.08 }) do
    bubble:add(m.Circle({ radius = r, color = m.WHITE, stroke_width = 2 }):move_to(from + m.vec(-0.35 * i, -0.4 * i, 0)))
  end
  bubble:add(body)

  scene:add(title)
  scene:play(m.FadeInFromDown(image), m.TransformFromCopy(title, name, { path_arc = 90 * C.DEG }))
  scene:play(m.Write(details, { run_time = 1 }))
  scene:play(m.FadeOut(details, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeIn(physics, { shift = m.RIGHT }), m.GrowArrow(arrow2), m.FadeIn(heat, { shift = m.RIGHT }),
    m.GrowArrow(arrow1), m.Transform(title, target))
  scene:play(m.Create(bubble))
  -- The letters of "Heat" cycle between yellow and red while it waits.
  local spin = m.ValueTracker(0)
  local glow = m.always_redraw(function()
    local g = heat:copy()
    for i = 1, 4 do
      local a = (math.cos(spin:get_value() + i * math.pi / 2) + 1) / 2
      g[i]:set_color(m.interpolate_color(m.YELLOW, m.RED, a))
    end
    return g
  end)
  scene:remove(heat)
  scene:add(glow)
  scene:play(m.ChangeValue(spin, 10, { run_time = 10, rate_func = m.linear }))
end
