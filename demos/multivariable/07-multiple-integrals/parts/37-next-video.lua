-- NextVideo: the next video, or rather the next one... but for real this time.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The three thumbnails are titled placeholder cards.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The next video', 1422)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 0.75, stroke_width = 0 }))
  local thumbnails = m.VGroup()
  for _, title in ipairs({ 'Convolutions', 'Central Limit Theorem', 'Why $\\sqrt{\\pi}$?' }) do
    local image = m.ImageMobject((title:gsub('%$.*%$', 'root pi')), { height = 1.6, aspect = 16 / 9 })
    local rect = m.SurroundingRectangle(image, { buff = 0, color = m.WHITE, stroke_width = 3 })
    local t = m.TexText(title, { font_size = 30 }):next_to(image, m.UP, 0.1)
    thumbnails:add(m.VGroup(rect, image, t))
  end
  thumbnails:arrange(m.DOWN, 0.3)
  thumbnails:set_height(7)
  thumbnails:to_corner(m.UL):to_edge(m.LEFT, 1.0)
  local morty = m.Mortimer({ height = 1 })
  morty:next_to(thumbnails[1], m.RIGHT, m.MED_LARGE_BUFF):align_to(thumbnails[1], m.DOWN)
  local function bubble(text)
    local b = m.SpeechBubble(m.Text(text, { font_size = 30 }), { at = morty:get_corner(m.UR) + 0.1 * m.UP, direction = m.LEFT })
    return b
  end
  scene:add(thumbnails[1])
  local b1 = bubble('In the next video...')
  scene:play(m.FadeIn(morty), m.FadeIn(b1))
  scene:play(m.FadeIn(thumbnails[2], { shift = m.DOWN }))
  local ghost = m.VGroup(morty:copy(), b1:copy()):set_opacity(0.25)
  scene:add(ghost)
  scene:remove(b1)
  scene:play(m.ApplyMethod(morty, function(mo) mo:align_to(thumbnails[2], m.DOWN) end))
  local b2 = bubble('Or rather, the next one...')
  scene:play(m.FadeIn(b2), m.FadeIn(thumbnails[3], { shift = m.DOWN }))
  local ghost2 = m.VGroup(morty:copy(), b2:copy()):set_opacity(0.25)
  scene:add(ghost2)
  scene:remove(b2)
  scene:play(m.ApplyMethod(morty, function(mo) mo:align_to(thumbnails[3], m.DOWN) end))
  local b3 = bubble('But for real this time')
  scene:play(m.FadeIn(b3))
  scene:wait(2)
  local screen = m.ScreenRectangle({ height = 4, color = m.WHITE, stroke_width = 2, fill_color = m.BLACK, fill_opacity = 1 })
  screen:to_edge(m.RIGHT)
  local arrows = m.VGroup()
  for i, v in ipairs({ m.UP, m.ORIGIN, m.DOWN }) do
    arrows:add(m.Arrow(thumbnails[i]:get_right(), screen:get_left() + v, { buff = 0.3 }))
  end
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows), m.FadeIn(screen),
    m.LaggedStartMap(m.FadeOut, m.VGroup(ghost, ghost2, morty, b3)))
  scene:wait()
end
