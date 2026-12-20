-- WriteODESolvingCode (an externally animated scene; its code is
-- _2019/diffyq/solve_pendulum_ode_sample_code.py) and InaccurateComputation
-- (staging.py): the Python loop that steps theta and theta-dot,
-- written line by line, then floating point numbers and their errors.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local CODE = {
  { 0, 'import numpy as np' },
  { 0, '' },
  { 0, '# Physical constants' },
  { 0, 'g = 9.8' },
  { 0, 'L = 2' },
  { 0, 'mu = 0.1' },
  { 0, '' },
  { 0, 'THETA_0 = np.pi / 3  # 60 degrees' },
  { 0, 'THETA_DOT_0 = 0  # No initial angular velocity' },
  { 0, '' },
  { 0, '# Definition of ODE' },
  { 0, 'def get_theta_double_dot(theta, theta_dot):' },
  { 1, 'return -mu * theta_dot - (g / L) * np.sin(theta)' },
  { 0, '' },
  { 0, '# Solution to the differential equation' },
  { 0, 'def theta(t):' },
  { 1, '# Initialize changing values' },
  { 1, 'theta = THETA_0' },
  { 1, 'theta_dot = THETA_DOT_0' },
  { 1, 'delta_t = 0.01  # Some time step' },
  { 1, 'for time in np.arange(0, t, delta_t):' },
  { 2, '# Take many little time steps of size delta_t' },
  { 2, '# until the total time is the function\'s input' },
  { 2, 'theta_double_dot = get_theta_double_dot(' },
  { 3, 'theta, theta_dot' },
  { 2, ')' },
  { 2, 'theta += theta_dot * delta_t' },
  { 2, 'theta_dot += theta_double_dot * delta_t' },
  { 1, 'return theta' },
}

-- Which lines appear when (video seconds after the scene starts), after
-- the narration: setup, constants, the ODE, the loop, the return.
local BEATS = { { 1, 0 }, { 4, 8 }, { 9, 14 }, { 13, 18 }, { 16, 28 }, { 20, 33 }, { 21, 38 }, { 28, 46 }, { 29, 52 } }

return function(scene)
  scene:section('Writing it in Python', { source = 1459 })
  C.reset(scene)
  local lines = m.VGroup()
  for i, entry in ipairs(CODE) do
    local text = entry[2]
    local mob
    if text == '' then
      mob = m.VectorizedPoint()
    else
      local color = text:sub(1, 1) == '#' and m.GREY_B or m.WHITE
      mob = m.TexText('\\texttt{' .. text .. '}'):set_color(color)
      mob:scale(0.5)
    end
    lines:add(mob)
  end
  -- One \texttt advance is 0.525 em (0.25 units at this size): lines are
  -- placed by their centres from the character count, since a TexText's
  -- box is narrower than its typewriter ink (left edges drifted apart).
  -- Blank lines take half a line.
  local advance, pitch = 0.525 * 0.25, 0.275
  local y = 3.75
  for i, mob in ipairs(lines.submobjects) do
    local indent, text = CODE[i][1], CODE[i][2]
    local cx = -6.5 + indent * 0.6 + #text:gsub('  +', ' ') * advance / 2
    mob:move_to(m.vec(cx, y, 0), m.UP)
    y = y - (text == '' and pitch / 2 or pitch)
  end
  local shown = 0
  local t0 = scene.time
  for _, beat in ipairs(BEATS) do
    local upto, at = beat[1], beat[2]
    local wait = t0 + at - scene.time
    if wait > 0 then scene:wait(wait) end
    local group = m.VGroup()
    for k = shown + 1, upto do group:add(lines[k]) end
    shown = upto
    scene:play(m.Write(group, { run_time = math.min(3, 0.5 + 0.4 * group:len()) }))
  end
  scene:wait(4)

  -- InaccurateComputation
  scene:section('Accuracy and efficiency', { source = 1520 })
  C.reset(scene)
  local h_line = m.DashedLine(m.vec(-m.FRAME_WIDTH / 2, 0, 0), m.vec(m.FRAME_WIDTH / 2, 0, 0)):to_edge(m.UP, 1.5)
  local words = m.VGroup(m.TexText('Real number'), m.TexText('IEEE 754 \\\\ representation'), m.TexText('Error'))
  for i, word in ipairs(words.submobjects) do
    word:next_to(h_line, m.UP):shift((i - 2) * m.FRAME_WIDTH / 3 * m.RIGHT)
  end
  local vlines = m.VGroup()
  for i = 1, 2 do
    local x = -m.FRAME_WIDTH / 2 + i * m.FRAME_WIDTH / 3
    vlines:add(m.DashedLine(m.vec(x, m.FRAME_HEIGHT / 2, 0), m.vec(x, -m.FRAME_HEIGHT / 2, 0)))
  end
  scene:add(h_line, vlines, words)
  local numbers = m.VGroup(m.Tex('\\pi'):scale(2), m.Tex('e^{\\sqrt{163}\\pi}'):scale(1.5)):set_color(m.YELLOW)
  local function bits(rows)
    local g = m.VGroup()
    for _, r in ipairs(rows) do
      g:add(m.Tex((r:gsub('0', C.col(m.GREY_B, '0')))))
    end
    return g:arrange(m.DOWN, m.SMALL_BUFF)
  end
  local bit_strings = m.VGroup(bits({ '01000000', '01001001', '00001111', '11011011' }),
    bits({ '01011100', '01101001', '00101110', '00011001' }))
  local errors = m.VGroup(m.Tex('\\approx 8.7422 \\times 10^{-8}'), m.Tex('\\approx 5{,}289{,}803{,}032.00')):set_color(m.RED)
  for i, group in ipairs({ numbers, bit_strings, errors }) do
    group[2]:shift(3 * m.DOWN)
    group:move_to(m.DOWN)
    group:shift(m.vec(words[i]:get_center()[1] - group:get_center()[1], 0, 0))
    if group:get_width() > m.FRAME_WIDTH / 3 - 0.3 then group:set_width(m.FRAME_WIDTH / 3 - 0.3) end
  end
  scene:play(m.Write(numbers[1]), m.Write(numbers[2]))
  scene:play(m.TransformFromCopy(numbers, bit_strings, { run_time = 2 }))
  scene:play(m.FadeIn(errors, { shift = 3 * m.LEFT }))
  scene:wait(4)
end
