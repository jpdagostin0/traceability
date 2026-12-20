-- GeneralChallenge (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The textbook sine-and-cosine form, posed as a challenge.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A more ambitious challenge', { source = 1408 })
  scene:clear()
  local LP = string.format('#%06X', m.interpolate_color(m.PINK, m.WHITE, 0.25))
  local t, dt, n = '{\\textcolor{' .. LP .. '}{t}}', '{\\textcolor{' .. LP .. '}{dt}}', '{\\textcolor{' .. C.YELLOW .. '}{n}}'
  local title = m.TexText('More ambitious challenge'):scale(1.5):set_color(m.BLUE)
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  local line = m.Line(m.LEFT, m.RIGHT):match_width(title):next_to(title, m.DOWN, m.SMALL_BUFF)
  scene:add(title, line)
  local words1 = m.TexText('In some texts, for a function $f$ on the input range $[0, 1]$,\\\\'
    .. 'its Fourier series is presented like this:')
  local f1 = m.Tex('f(' .. t .. ') = {a_0 \\over 2} + \\sum_{n = 1}^{\\infty} \\big( a_' .. n .. ' \\cos\\left(' .. n
    .. ' \\cdot 2\\pi ' .. t .. '\\right) + b_' .. n .. ' \\sin\\left(' .. n .. ' \\cdot 2\\pi ' .. t .. '\\right) \\big)',
    { display = true })
  local words2 = m.TexText('where')
  local f2 = m.Tex('\\begin{aligned} a_' .. n .. ' &= 2\\int_0^1 f(' .. t .. ')\\cos\\left(' .. n .. ' \\cdot 2\\pi ' .. t
    .. '\\right) ' .. dt .. '\\\\ b_' .. n .. ' &= 2\\int_0^1 f(' .. t .. ')\\sin\\left(' .. n .. ' \\cdot 2\\pi ' .. t
    .. '\\right) ' .. dt .. '\\end{aligned}', { display = true })
  local words3 = m.TexText('How is this the same as what we just did?')
  local prompt = m.VGroup(words1, f1, words2, f2, words3)
  prompt:arrange(m.DOWN, m.MED_LARGE_BUFF)
  words2:align_to(words1, m.LEFT)
  words3:align_to(words1, m.LEFT)
  prompt:set_height(6)
  prompt:next_to(line, m.DOWN)
  scene:add(prompt)
  scene:wait()
end
