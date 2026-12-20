-- FinalExercise: a challenge: the n-ball volumes from the same integral trick.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The four parts are typeset as lines of text and display formulas
-- (the source: one TexText each).
local m = require 'manim'
local C = require 'parts.common'

local kw = { ['I_n'] = '#FFFF00', ['I_1'] = '#FFFF00', ['I_2'] = '#FFFF00', ['I_{n - 2}'] = '#FFFF00',
  ['C_2'] = '#5CD0B3', ['C_3'] = '#5CD0B3', ['C_4'] = '#5CD0B3', ['C_5'] = '#5CD0B3', ['C_n'] = '#5CD0B3',
  ['C_{n - 2}'] = '#5CD0B3', ['{r}'] = '#58C4DD' }

local function L(text) return m.TexText(text, { font_size = 30 }) end
local function M(tex) return C.ctex(tex, { font_size = 30, display = true }, kw) end
-- Inline math in the text lines gets the same colours.
local function colour(text)
  return (text:gsub('%$(.-)%$', function(math_part) return '$' .. C.colorize(math_part, kw) .. '$' end))
end

return function(scene)
  C.start(scene, 'Challenge for the ambitious viewer', 1449)
  local rects = m.VGroup()
  for _ = 1, 4 do rects:add(m.Rectangle({ width = m.FRAME_WIDTH / 2, height = 3.5, color = m.WHITE, stroke_width = 2 })) end
  rects:arrange_in_grid({ rows = 2, cols = 2, buff = 0 })
  rects:to_edge(m.DOWN, 0)
  scene:add(rects)
  local title = m.Text('Challenge for the ambitious viewer', { font_size = 60, color = m.RED })
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:add(title)
  local parts = {
    { '\\textbf{Part 1}', 'Define $I_n$ to be the integral below. For example, we showed in this',
      'video that $I_1 = \\sqrt{\\pi}$ and $I_2 = \\pi$.',
      { 'I_n = \\underbrace{\\int_{-\\infty}^\\infty \\cdots \\int_{-\\infty}^\\infty}_{n \\text{ times}} e^{-(x_1^2 + \\cdots + x_n^2)} dx_1 \\cdots dx_n' },
      'Explain why $I_n = \\pi^{n / 2}$. Specifically, factor the expression then integrate',
      'along each of the $n$ coordinate axes.' },
    { '\\textbf{Part 2}', 'We all learn that the circumference of a circle is $2\\pi {r}$, and the surface area',
      'of a sphere is $4\\pi {r}^2$. In general, the boundary of an $n$-dimensional ball has',
      'an $(n-1)$-dimensional volume of $C_n {r}^{n - 1}$ for some constant $C_n$. For',
      'example, $C_2 = 2\\pi$ and $C_3 = 4 \\pi$. Our goal is to figure out this value $C_n$',
      'for each dimension $n$.',
      'Explain why the integral from the previous problem can also be interpreted as',
      { 'I_n = \\int_0^\\infty C_n {r}^{n - 1} e^{-{r}^2} d{r}' } },
    { '\\textbf{Part 3}', 'Using integration by parts, show that',
      { 'I_n = \\int_0^\\infty C_n {r}^{n - 1} e^{-{r}^2} d{r} = \\frac{n - 2}{2} C_n \\int_0^\\infty {r}^{n - 3} e^{-{r}^2} d{r}' },
      { '= \\frac{n - 2}{2} C_n \\cdot { I_{n - 2} \\over C_{n - 2}}' },
      '(Hint, let $u = {r}^{n - 2}$ and $dv = {r} e^{-{r}^2} d{r}$)' },
    { '\\textbf{Part 4}', 'Combine parts 1 and 3 to deduce $C_n = \\frac{2\\pi}{n - 2} C_{n - 2}$ for $n > 2$. Use this',
      'to write the values of $C_3$, $C_4$, $C_5$, and as many more as you\'d like.',
      'Considering the recurrence relation above, together with the assumption',
      'that $(-1/2)! = \\sqrt{\\pi}$ (a story for another day), can you explain why',
      'the formula below for the $(n-1)$-dimensional boundary of a $n$-dimensional',
      'ball makes sense?', { 'n {\\pi^{n/2} \\over (n/2)!} {r}^{n - 1}' } },
  }
  local groups = m.VGroup()
  for i, lines in ipairs(parts) do
    local g = m.VGroup()
    for _, line in ipairs(lines) do
      if type(line) == 'table' then g:add(M(line[1])) else g:add(L(colour(line))) end
    end
    g:arrange(m.DOWN, 0.1, { aligned_edge = m.LEFT })
    for _, sub in ipairs(g.submobjects) do sub:align_to(g, m.LEFT) end
    local rect = rects[i]
    local w, h = rect:get_width() - 0.3, rect:get_height() - 0.3
    if g:get_width() > w then g:set_width(w) end
    if g:get_height() > h then g:set_height(h) end
    g:move_to(rect:get_corner(m.UL) + 0.15 * m.DR, m.UL)
    groups:add(g)
  end
  scene:play(m.LaggedStartMap(m.FadeIn, groups, { lag_ratio = 0.7, run_time = 3 }))
  scene:wait(3)
end
