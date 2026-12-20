-- ContrastChapters1And2 (_2019/diffyq/part2/staging.py): chapter 1's
-- ordinary and chapter 2's partial differential equations side by side;
-- "They're really freaking hard to solve" becomes "really, really", then
-- gets edited to "sometimes ... not too hard to solve".
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Chapter 1 and chapter 2', 98)
  local frames = m.VGroup(m.ScreenRectangle({ height = 3.5 }), m.ScreenRectangle({ height = 3.5 }))
  frames:arrange(m.RIGHT, m.LARGE_BUFF)
  local titles = m.VGroup(m.TexText('Chapter 1', { font_size = 72 }), m.TexText('Chapter 2', { font_size = 72 }))
  local ode = m.VGroup(m.TexText('\\textcolor{' .. C.hex(m.BLUE) .. '}{Ordinary} Differential Equations'),
    m.TexText('\\textcolor{' .. C.hex(m.BLUE) .. '}{O}DEs', { font_size = 72 }))
  local pde = m.VGroup(m.TexText('\\textcolor{' .. C.hex(m.YELLOW) .. '}{Partial} Differential Equations'),
    m.TexText('\\textcolor{' .. C.hex(m.YELLOW) .. '}{P}DEs', { font_size = 72 }))
  for i, de in ipairs({ ode, pde }) do
    de:arrange(m.DOWN, m.SMALL_BUFF)
    titles[i]:next_to(frames[i], m.UP)
    de[1]:set_width(frames[i]:get_width())
    de:arrange(m.DOWN, m.SMALL_BUFF)
    de:next_to(frames[i], m.DOWN)
  end
  local lt = m.Tex('<', { font_size = 96 })
  lt:move_to((ode[2]:get_right() + pde[2]:get_left()) / 2)

  local function words(second)
    local w = m.VGroup(m.TexText('They\'re ' .. second), m.TexText('freaking hard'), m.TexText('to solve'))
    w:arrange(m.DOWN, m.SMALL_BUFF)
    return w
  end
  local c1_words = words('really')
  c1_words:set_height(0.5 * frames[1]:get_height())
  c1_words:move_to(frames[1])
  local c2_words = m.VGroup(
    m.VGroup(m.TexText('They\'re'), m.TexText('really \\textit{really}')):arrange(m.RIGHT, 0.15),
    m.TexText('freaking hard'), m.TexText('to solve'))
  c2_words[1][2]:set_color(m.YELLOW)
  c2_words:arrange(m.DOWN, m.SMALL_BUFF)
  c2_words:set_height(0.5 * frames[2]:get_height())
  c2_words:move_to(frames[2])

  local strike1 = m.Line(c2_words[1][2]:get_left(), c2_words[1][2]:get_right(), { stroke_width = 8, color = m.RED })
  local sometimes = m.TexText('sometimes', { color = m.RED, font_size = 36 })
  sometimes:next_to(c2_words[1][2], m.UP, m.SMALL_BUFF)
  local edit_shift = m.RIGHT * m.MED_LARGE_BUFF
  local not_too = m.TexText('not too', { color = m.RED, font_size = 36 })
  not_too:next_to(c2_words[2], m.LEFT, m.SMALL_BUFF):shift(edit_shift)
  local strike2 = m.Line(c2_words[2]:get_left(), c2_words[2]:get_left() + m.RIGHT * 0.58 * c2_words[2]:get_width(),
    { stroke_width = 8, color = m.RED }):shift(edit_shift)

  scene:add(titles, frames, ode, pde)
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeInFromDown, c1_words, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.TransformFromCopy(c1_words, c2_words), m.Write(lt))
  scene:wait()
  scene:play(m.Write(m.VGroup(sometimes, strike1), { run_time = 1 }))
  scene:play(c2_words[2]:animate():shift(edit_shift), c2_words[3]:animate():shift(edit_shift),
    m.Write(m.VGroup(not_too, strike2)), { run_time = 1 })
  scene:wait()
end
