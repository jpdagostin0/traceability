-- StepFunctionIntegral (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The step's coefficients as an exercise, and two more challenges.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Challenges', { source = 1386 })
  scene:clear()
  local LP = string.format('#%06X', m.interpolate_color(m.PINK, m.WHITE, 0.25))
  local t, dt, n = '{\\textcolor{' .. LP .. '}{t}}', '{\\textcolor{' .. LP .. '}{dt}}', '{\\textcolor{' .. C.YELLOW .. '}{n}}'
  local cn = m.Tex('c_' .. n .. ' = \\int_0^1 \\text{step}(' .. t .. ') e^{-' .. n .. '\\cdot 2\\pi i ' .. t .. '}' .. dt,
    { display = true })
  local expansion = m.Tex('= \\int_0^{0.5} 1 \\cdot e^{-' .. n .. '\\cdot 2\\pi i ' .. t .. '}' .. dt
    .. ' + \\int_{0.5}^1 -1 \\cdot e^{-' .. n .. '\\cdot 2\\pi i ' .. t .. '}' .. dt, { display = true })
  local group = m.VGroup(cn, expansion):arrange(m.RIGHT)
  group:set_width(m.FRAME_WIDTH - 1)
  group:to_corner(m.UL)
  local w1 = m.Tex('\\text{Challenge 1: Show that } c_' .. n .. ' = {2 \\over ' .. n .. ' \\pi i}'
    .. '\\text{ for odd } ' .. n .. '\\text{ and 0 otherwise}', { display = true })
  local w2 = m.Tex('\\begin{aligned}\\text{Challenge 2: }&\\text{Using } \\sin(x) = (e^{ix} - e^{-ix}) / 2i, '
    .. '\\text{ show that}\\\\ &\\text{step}(' .. t .. ') = \\sum_{n = -\\infty}^{\\infty} c_' .. n .. ' e^{' .. n
    .. ' \\cdot 2\\pi i ' .. t .. '} = \\sum_{n = 1, 3, 5, \\dots} {4 \\over ' .. n .. ' \\pi} \\sin\\left(' .. n
    .. ' \\cdot 2\\pi ' .. t .. '\\right)\\end{aligned}', { display = true })
  local w3 = m.TexText('Challenge 3: How can you turn this into an expansion with\\\\cosines? '
    .. '(Hint: Draw the sine waves over $[0.25, 0.75]$)')
  local words = m.VGroup(w1, w2, w3)
  words:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  words:scale(0.8)
  if words:get_width() > m.FRAME_WIDTH - 0.8 then words:set_width(m.FRAME_WIDTH - 0.8) end
  words:to_edge(m.DOWN)
  scene:add(cn)
  scene:wait()
  scene:play(m.FadeIn(expansion, { shift = m.RIGHT }))
  for i = 1, 3 do
    scene:play(m.FadeIn(words[i]))
    scene:wait()
  end
end
