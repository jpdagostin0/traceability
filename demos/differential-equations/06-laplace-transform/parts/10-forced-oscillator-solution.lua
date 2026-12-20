-- ForcedOscillatorSolutionForm: the driven oscillator's solution is a sum
-- of four exponential pieces; not just any coefficients work, and each piece
-- has its own s on the s-plane.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/exponentials.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Four exponential pieces', { source = 202 })
  scene:clear()
  L.flat(scene)
  local y, b = L.hex(m.YELLOW), L.hex(m.BLUE)
  local texs = { 'x(t) =' }
  for n = 1, 4 do
    if n > 1 then texs[#texs + 1] = '+' end
    texs[#texs + 1] = '\\textcolor{' .. b .. '}{c_' .. n .. '}'
    texs[#texs + 1] = 'e^{\\textcolor{' .. y .. '}{s_' .. n .. '} t}'
  end
  local sol = L.row(texs, { font_size = 48 })
  sol:to_edge(m.RIGHT)
  local first_two = m.VGroup(sol[1], sol[2], sol[3], sol[4], sol[5], sol[6])
  local last_two = m.VGroup(sol[7], sol[8], sol[9], sol[10], sol[11], sol[12])
  local home = first_two:get_center()
  first_two:to_edge(m.RIGHT, 1.5)
  scene:add(first_two)
  local ex = m.Tex('\\times', { font_size = 72, color = m.RED }):next_to(first_two, m.UP, m.MED_LARGE_BUFF, m.LEFT)
  local nope = m.Text('Nope!', { font_size = 60, color = m.RED }):next_to(ex, m.RIGHT)
  scene:play(m.Write(ex), m.Write(nope))
  -- Freely tune the two coefficients.
  local trackers = { m.ValueTracker(0), m.ValueTracker(0) }
  local lines = m.VGroup()
  for i, idx in ipairs({ 2, 5 }) do
    local nl = m.NumberLine({ x_range = { -3, 3, 1 }, length = 2, include_tip = false, stroke_width = 2 })
    nl:rotate(math.pi / 2)
    nl:next_to(sol[idx], m.DOWN, 0.4)
    lines:add(nl)
    lines[i].index = idx
  end
  local tips = m.always_redraw(function()
    local g = m.VGroup()
    for i = 1, 2 do
      local v = trackers[i]:get_value()
      local p = lines[i]:n2p(v)
      g:add(m.Triangle({ color = m.BLUE, fill_opacity = 1 }):scale(0.1):rotate(math.pi / 2):move_to(p + 0.15 * m.RIGHT))
      g:add(m.Tex(string.format('%.2f', v), { font_size = 22 }):next_to(p, m.RIGHT, 0.35))
    end
    return g
  end)
  local seq = { { 1.7, -2.1 }, { -0.8, 2.4 }, { 2.6, 0.3 }, { -2.2, -1.1 }, { 0.9, 1.6 }, { -1.4, -2.7 }, { 2.1, 0.8 } }
  scene:add(tips)
  scene:play(m.FadeIn(lines))
  for _, v in ipairs(seq) do
    scene:play(m.LaggedStart(m.ChangeValue(trackers[1], v[1]), m.ChangeValue(trackers[2], v[2]), { lag_ratio = 0.25 }),
      { run_time = 2 })
  end
  scene:remove(tips)
  -- Actually: four specific exponentials.
  scene:section('Specific exponentials', { source = 220 })
  local check = m.Tex('\\checkmark', { font_size = 72, color = m.GREEN })
  local actually = m.Text('Actually...', { font_size = 60, color = m.GREEN })
  local plane = L.plane({ -3, 3 }, { -2, 2 }, { width = 4.9 })
  plane:to_corner(m.UL)
  local s_values = { { 0, 1.5 }, { 0, -1.5 }, { -0.3, 1 }, { -0.3, -1 } }
  local dots, s_labels = m.VGroup(), m.VGroup()
  for n, s in ipairs(s_values) do
    local d = m.Dot(plane:n2p(s[1], s[2]), { radius = 0.08, color = m.YELLOW })
    dots:add(d)
    s_labels:add(m.Tex('s_' .. n, { font_size = 24, color = m.YELLOW }):next_to(d, n <= 2 and m.RIGHT or m.LEFT, 0.05))
  end
  scene:play(m.FadeOut(lines), m.FadeOut(m.VGroup(ex, nope)), first_two:animate():move_to(home),
    m.FadeIn(last_two, { shift = m.LEFT }), { run_time = 2 })
  check:next_to(sol, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  actually:next_to(check, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.FadeIn(m.VGroup(check, actually)), m.FadeIn(plane), m.LaggedStartMap(m.FadeIn, dots),
    m.LaggedStartMap(m.FadeIn, s_labels))
  scene:wait()
  -- Only specific c_n work.
  local c_rects, arrows = m.VGroup(), m.VGroup()
  for _, idx in ipairs({ 2, 5, 8, 11 }) do
    local r = m.SurroundingRectangle(sol[idx], { buff = 0.075, color = m.BLUE, stroke_width = 2 })
    c_rects:add(r)
    arrows:add(m.Arrow(r:get_bottom() + 0.75 * m.DOWN, r:get_bottom(), { buff = 0, color = m.BLUE, stroke_width = 4 }))
  end
  local words = m.TexText('Only specific $c_n$ work', { color = m.BLUE }):next_to(arrows, m.DOWN, m.SMALL_BUFF)
  scene:play(m.FadeIn(words), m.FadeOut(check), m.FadeOut(actually), m.LaggedStartMap(m.Create, c_rects, { lag_ratio = 0.25 }),
    m.LaggedStartMap(m.GrowArrow, arrows))
  scene:play(m.FadeOut(c_rects))
  -- Ask about each part.
  local term_rects, s_rects = m.VGroup(), m.VGroup()
  for k, idx in ipairs({ 2, 5, 8, 11 }) do
    term_rects:add(m.SurroundingRectangle(m.VGroup(sol[idx], sol[idx + 1]), { buff = 0.1, color = m.TEAL, stroke_width = 2 }))
    s_rects:add(m.SurroundingRectangle(sol[idx + 1], { buff = 0.05, color = m.YELLOW, stroke_width = 2 }))
    local _ = k
  end
  local moving = c_rects:copy()
  scene:play(m.FadeOut(words), m.FadeOut(arrows), m.Transform(moving, term_rects, { lag_ratio = 0.25 }), { run_time = 1.5 })
  scene:wait()
  scene:play(m.Transform(moving, s_rects, { lag_ratio = 0.25 }), { run_time = 1.5 })
  scene:wait()
  scene:play(m.Transform(moving, c_rects:copy(), { lag_ratio = 0.25 }), { run_time = 1.5 })
  scene:wait()
  scene:play(m.FadeOut(moving))
end
