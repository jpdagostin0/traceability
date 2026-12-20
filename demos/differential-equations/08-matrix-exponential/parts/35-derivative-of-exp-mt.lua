-- TransitionWrapper (time 0 to time t is e^{Mt}) and DerivativeOfExpMt: a
-- sketch of why e^{Mt} v_0 solves v' = M v: write out the series, take
-- the derivative term by term (the power rule cancels the factorials),
-- and factor M out to the left. Each line is a row of separate terms so
-- single terms can be boxed.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local unpack = unpack or table.unpack

local V0 = '\\vec{\\textbf{v}}_0'
local LHS = 'e^{tM}' .. V0
local DLHS = '{d \\over dt} e^{tM}' .. V0

local function row(terms)
  local g = m.VGroup()
  for _, t in ipairs(terms) do g:add(m.Tex(t, { display = true })) end
  g:arrange(m.RIGHT, 0.12)
  g:set_width(m.FRAME_WIDTH - 2)
  if g:get_height() > 1.0 then g:set_height(1.0) end
  g:center()
  return g
end

local LINES = {
  { LHS, '=', '\\Big(', 't^0 M^0', '+', 't^1 M^1', '+', '{t^2 \\over 2} M^2', '+', '{t^3 \\over 6} M^3', '+', '\\cdots', '+',
    '{t^n \\over n!} M^n', '+', '\\cdots', '\\Big)', V0 },
  { LHS, '=', 't^0 M^0' .. V0, '+', 't^1 M^1' .. V0, '+', '{t^2 \\over 2} M^2' .. V0, '+', '{t^3 \\over 6} M^3' .. V0, '+',
    '\\cdots', '+', '{t^n \\over n!} M^n' .. V0, '+', '\\cdots' },
  { DLHS, '=', '0', '+', '1 \\cdot t^0 M^1' .. V0, '+', '{2 t^1 \\over 2} M^2' .. V0, '+', '{3 t^2 \\over 6} M^3' .. V0, '+',
    '\\cdots', '+', '{n t^{n-1} \\over n!} M^n' .. V0, '+', '\\cdots' },
  { DLHS, '=', '0', '+', '1 \\cdot t^0 M^1' .. V0, '+', 't^1 M^2' .. V0, '+', '{t^2 \\over 2} M^3' .. V0, '+',
    '\\cdots', '+', '{t^{n-1} \\over (n-1)!} M^n' .. V0, '+', '\\cdots' },
  { DLHS, '=', 'M', '\\Big(', 't^0 M^0' .. V0, '+', 't^1 M^1' .. V0, '+', '{t^2 \\over 2} M^2' .. V0, '+', '\\cdots', '+',
    '{t^{n-1} \\over (n-1)!} M^{n-1}' .. V0, '+', '\\cdots', '\\Big)' },
  { DLHS, '=', 'M', '\\Big(' .. LHS .. '\\Big)' },
}

-- The term indices (between = and + signs) of a line built from LINES[k].
local function terms_of(k)
  local out = {}
  for i, t in ipairs(LINES[k]) do
    if i > 2 and t ~= '+' and t ~= '\\Big(' and t ~= '\\Big)' and t ~= 'M' and t ~= '\\cdots' and t ~= V0 then
      out[#out + 1] = i
    end
  end
  return out
end

return function(scene)
  scene:section('From time 0 to time t', { source = 1500 })
  scene:clear()
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screens = m.VGroup(m.ScreenRectangle(), m.ScreenRectangle())
  screens:set_width(0.4 * m.FRAME_WIDTH)
  screens[1]:to_edge(m.LEFT)
  screens[2]:to_edge(m.RIGHT)
  screens:set_fill(m.BLACK, 1)
  screens[1]:set_stroke(m.BLUE, 2)
  screens[2]:set_stroke(m.GREY_BROWN, 2)
  scene:add(screens)
  local arrow = m.Arrow(screens[1]:get_right(), screens[2]:get_left())
  local exp = m.Tex('e^{Mt}')
  exp:next_to(arrow, m.UP)
  local titles = m.VGroup(m.TexText('Time: $0$'), m.TexText('Time: $t$'))
  for i, title in ipairs(titles.submobjects) do title:next_to(screens[i], m.UP) end
  local vf_words = m.TexText('Vector field defined by $\\vec{\\textbf{v}} \\rightarrow M\\vec{\\textbf{v}}$')
  vf_words:match_width(screens[1])
  vf_words:next_to(screens[1], m.DOWN)
  scene:add(titles, vf_words)
  scene:play(m.ShowCreation(arrow))
  scene:play(m.Write(exp))
  scene:wait(8)

  scene:section('Does it solve the equation?', { source = 1512 })
  scene:clear()
  -- Show claim
  local solution = m.Tex('\\vec{\\textbf{v}}(t) = e^{Mt}' .. V0)
  local equation = m.Tex('{d \\over dt} \\vec{\\textbf{v}}(t) = M \\vec{\\textbf{v}}(t)', { display = true })
  local claim_arrow = m.Arrow(m.LEFT * 0.75, m.RIGHT * 0.75, { buff = 0 })
  local top_line = m.VGroup(solution, claim_arrow, equation)
  top_line:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  top_line:set_width(m.FRAME_WIDTH - 1)
  local solves = m.Text('Solves(?)', { font_size = 24 })
  solves:next_to(claim_arrow, m.UP, m.SMALL_BUFF)
  scene:add(solution)
  scene:play(m.GrowArrow(claim_arrow), m.FadeIn(equation, { shift = m.RIGHT }), m.FadeIn(solves))
  scene:wait()
  top_line:add(solves)

  local lines = {}
  for k = 1, 6 do lines[k] = row(LINES[k]) end

  -- Line 0
  scene:section('Multiply by the initial condition', { source = 1516 })
  scene:play(top_line:animate():set_width(6):to_edge(m.UP))
  lines[1]:set_y(1)
  scene:play(m.FadeTransform(solution:copy(), lines[1]), { run_time = 2 })
  scene:wait()
  -- 0 -> 1
  lines[2]:set_y(-1)
  scene:play(m.TransformFromCopy(lines[1], lines[2]))
  scene:play(lines[2]:animate():set_y(1), m.FadeOut(lines[1], { shift = m.UP }))
  scene:wait()

  -- 1 -> 2 -> 3: the power rule, term by term.
  scene:section('The power rule', { source = 1526 })
  lines[3]:set_y(-1)
  lines[4]:set_y(-1)
  scene:play(m.FadeIn(lines[3], { shift = m.DOWN }))
  local t2, t3 = terms_of(2), terms_of(3)
  local last
  for j = 1, math.min(#t2, #t3) do
    local rects = m.VGroup(m.SurroundingRectangle(lines[2][t2[j]]), m.SurroundingRectangle(lines[3][t3[j + 1] or t3[j]]))
    if last then scene:play(m.FadeIn(rects), m.FadeOut(last)) else scene:play(m.FadeIn(rects)) end
    scene:wait(0.5)
    last = rects
  end
  scene:play(m.FadeOut(last))
  scene:section('Cancelling the factorials', { source = 1543 })
  scene:play(lines[3]:animate():set_y(1), m.FadeOut(lines[2]), m.FadeIn(lines[4]))
  scene:wait()
  local t4 = terms_of(4)
  last = nil
  for j = 3, #t4 do
    local rects = m.VGroup(m.SurroundingRectangle(lines[3][t3[j]]), m.SurroundingRectangle(lines[4][t4[j]]))
    if last then scene:play(m.FadeIn(rects), m.FadeOut(last)) else scene:play(m.FadeIn(rects)) end
    scene:wait(0.5)
    last = rects
  end
  scene:play(m.FadeOut(last))
  scene:wait()

  -- 3 -> 4: factor M out to the left.
  scene:section('Factoring out M', { source = 1552 })
  lines[5]:set_y(-1)
  scene:play(m.FadeIn(lines[2], { shift = m.DOWN }), m.FadeOut(lines[3], { shift = m.DOWN }))
  scene:wait()
  local flashes = {}
  for _, j in ipairs(terms_of(4)) do
    if j > 3 then flashes[#flashes + 1] = m.FlashAround(lines[4][j], { time_width = 2, run_time = 1 }) end
  end
  flashes[#flashes + 1] = { lag_ratio = 0.2 }
  scene:play(m.LaggedStart(unpack(flashes)))
  scene:wait()
  scene:play(m.FadeTransform(lines[4]:copy(), lines[5]))
  scene:wait()

  -- 4 -> 5
  scene:section('M times the expression itself', { source = 1563 })
  lines[6]:set_y(-3)
  scene:play(m.TransformFromCopy(m.VGroup(lines[5][1], lines[5][2], lines[5][3]), m.VGroup(lines[6][1], lines[6][2], lines[6][3])),
    m.FadeTransform(lines[5]:copy(), lines[6][4]))
  scene:wait(5)
  scene:section('Details for rigor', { source = 1571 })
  scene:play(m.FlashAround(lines[6], { run_time = 2 }))
  scene:wait(6)
end
