-- ExpRotMatrixComputation: e^{Mt} for the 90 degree rotation M by the
-- series: the powers of M cycle every four, each entry of the sum is the
-- Taylor series of cos t or plus or minus sin t, so e^{Mt} is the rotation
-- matrix.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local MAT = '\\left[ \\begin{array}{cc} 0 & -1 \\\\ 1 & 0 \\end{array} \\right]'

-- X^0 + X^1 + X^2 / 2 + X^3 / 6 + ... + X^n / n! + ..., with t^k before
-- each X^k when `with_t`: a Tex of parts and the indices of the X parts.
local function series(x, with_t, color)
  local parts, xs = {}, {}
  local coefs = { '', '', '\\frac{1}{2}', '\\frac{1}{6}', false, '\\frac{1}{n!}' }
  local powers = { '0', '1', '2', '3', false, 'n' }
  for k = 1, 6 do
    if k > 1 then parts[#parts + 1] = '+' end
    if not powers[k] then
      parts[#parts + 1] = '\\cdots'
    else
      if coefs[k] ~= '' then parts[#parts + 1] = coefs[k] end
      if with_t then parts[#parts + 1] = 't^{' .. powers[k] .. '}' end
      parts[#parts + 1] = x
      xs[#xs + 1] = #parts
      parts[#parts + 1] = '^{' .. powers[k] .. '}'
    end
  end
  parts[#parts + 1] = '+'
  parts[#parts + 1] = '\\cdots'
  parts[#parts + 1] = {}
  local tex = m.Tex(unpack(parts))
  for _, i in ipairs(xs) do tex[i]:set_color(color or m.WHITE) end
  return tex, xs
end

return function(scene)
  scene:section('Computing e to the Mt', { source = 1055 })
  scene:clear()
  -- Plug Mt into series
  local mat_exp = C.get_matrix_exponential({ { 0, -1 }, { 1, 0 } })
  mat_exp[2]:set_color(m.TEAL)
  local definition = m.VGroup(m.Tex('e^X', ':='), (series('X', false)))
  definition:arrange(m.RIGHT)
  definition:set_width(m.FRAME_WIDTH - 1)
  definition:to_edge(m.UP)
  scene:add(definition)
  local mat_rhs, mat_xs = series(MAT, true, m.TEAL)
  mat_rhs:scale(0.5)
  local mat_equation = m.VGroup(mat_exp, m.Tex('='), mat_rhs)
  mat_exp:match_height(mat_rhs)
  mat_equation:arrange(m.RIGHT)
  mat_equation:set_width(m.FRAME_WIDTH - 1)
  mat_equation:next_to(definition, m.DOWN, m.LARGE_BUFF)
  scene:wait()
  scene:play(m.FadeTransform(definition:copy(), mat_equation, { run_time = 2 }))
  scene:wait(3)

  -- Show first few powers
  scene:section('Powers of the rotation matrix', { source = 1080 })
  local new_eq = mat_equation:copy()
  new_eq:shift(m.DOWN * 1.5)
  local kw = { bracket_h_buff = 0.25 }
  local mat_powers = m.VGroup(m.IntegerMatrix({ { 1, 0 }, { 0, 1 } }, kw), m.IntegerMatrix({ { 0, -1 }, { 1, 0 } }, kw),
    m.IntegerMatrix({ { -1, 0 }, { 0, -1 } }, kw), m.IntegerMatrix({ { 0, 1 }, { -1, 0 } }, kw))
  local power_colors = { m.BLUE, m.interpolate_color(m.BLUE, m.GREEN, 0.67), m.interpolate_color(m.GREEN, m.RED, 0.33), m.RED }
  local mat_h = mat_rhs:get_height() * 0.9
  local hidden = m.VGroup()
  for k, mp in ipairs(mat_powers.submobjects) do
    mp:set_color(power_colors[k])
    local idx = mat_xs[k]
    if mat_h > 0 then mp:set_height(mat_h) end
    mp:move_to(new_eq[3][idx])
    hidden:add(new_eq[3][idx], new_eq[3][idx + 1])
  end
  hidden:set_opacity(0)
  scene:play(m.TransformFromCopy(mat_equation, new_eq, { run_time = 1.5 }))
  local rect = m.SurroundingRectangle(m.VGroup(mat_rhs[mat_xs[1]], mat_rhs[mat_xs[1] + 1]), { buff = 0.05 })
  rect:set_stroke(nil, 0)
  for k, mp in ipairs(mat_powers.submobjects) do
    local source = m.VGroup(mat_rhs[mat_xs[k]], mat_rhs[mat_xs[k] + 1])
    scene:play(m.Transform(rect, m.SurroundingRectangle(source, { buff = 0.05 })), { run_time = 0.5 })
    scene:play(m.FadeTransform(source:copy(), mp))
    scene:wait(0.5)
  end
  scene:wait()

  -- Show cycling pattern
  local rows = m.VGroup()
  for i = 0, 1 do
    local row = m.VGroup()
    for j = 1, 4 do
      local mp = mat_powers[j]:copy()
      local power = tostring(4 * (i + 1) + j - 1)
      local coef = m.Tex('+\\frac{1}{' .. power .. '!} t^{' .. power .. '}', { font_size = 24 })
      coef:next_to(mp, m.LEFT, m.SMALL_BUFF)
      row:add(coef, mp)
    end
    row:shift(m.DOWN * (1.1 * (i + 1)))
    rows:add(row)
  end
  local dots = m.Tex('+ \\cdots', { font_size = 24 })
  dots:next_to(rows, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  for _, row in ipairs(rows.submobjects) do
    for j = 1, 4 do
      local coef, mp = row[2 * j - 1], row[2 * j]
      local new_rect = m.SurroundingRectangle(mp, { buff = 0.05 })
      scene:add(coef, mp, new_rect)
      scene:wait(0.5)
      scene:remove(new_rect)
    end
  end
  scene:play(m.Write(dots))
  scene:wait(4)

  -- Setup for new rhs
  scene:section('Adding term by term', { source = 1111 })
  local lhs = m.VGroup(mat_equation[1], mat_equation[2])
  scene:play(lhs:animate():scale(2):to_corner(m.UL):shift(m.DOWN), m.FadeOut(m.VGroup(mat_equation[3], rect, definition)))

  -- Show massive rhs
  local rhs = m.Matrix({
    { '1 - \\frac{t^2}{2!} + \\frac{t^4}{4!} - \\frac{t^6}{6!} + \\cdots', '-t + \\frac{t^3}{3!} - \\frac{t^5}{5!} + \\frac{t^7}{7!} - \\cdots' },
    { 't - \\frac{t^3}{3!} + \\frac{t^5}{5!} - \\frac{t^7}{7!} + \\cdots', '1 - \\frac{t^2}{2!} + \\frac{t^4}{4!} - \\frac{t^6}{6!} + \\cdots' },
  }, { h_buff = 6, v_buff = 2 })
  rhs:set_width(10)
  rhs:next_to(lhs, m.RIGHT)
  for _, e in ipairs(rhs:get_entries().submobjects) do e:set_opacity(0) end
  local power_entry_rects = { m.VGroup(), m.VGroup(), m.VGroup(), m.VGroup() }
  local groups = { mat_powers.submobjects, {}, {} }
  for i = 1, 2 do
    for j = 1, 4 do groups[i + 1][j] = rows[i][2 * j] end
  end
  for _, group in ipairs(groups) do
    for _, mp in ipairs(group) do
      for i, entry in ipairs(mp:get_entries().submobjects) do
        power_entry_rects[i]:add(m.SurroundingRectangle(entry, { buff = 0.05, color = m.YELLOW, stroke_width = 2 }))
      end
    end
  end
  scene:play(m.Write(rhs:get_brackets()))
  local last_per, last_rect
  local shown = m.VGroup()
  for i, entry in ipairs(rhs:get_entries().submobjects) do
    local visible = entry:copy():set_opacity(1)
    shown:add(visible)
    local r = m.SurroundingRectangle(visible, { stroke_width = 1 })
    local anims = { m.FadeIn(power_entry_rects[i]), m.FadeIn(visible), m.FadeIn(r) }
    if last_per then anims[#anims + 1] = m.FadeOut(last_per) end
    if last_rect then anims[#anims + 1] = m.FadeOut(last_rect) end
    scene:play(unpack(anims))
    scene:wait()
    last_per, last_rect = power_entry_rects[i], r
  end
  scene:play(m.FadeOut(last_per), m.FadeOut(last_rect))

  -- Show collapse to trig functions
  scene:section('Sines and cosines', { source = 1125 })
  local low_terms = m.VGroup(new_eq[3], mat_powers, rows, dots)
  local new_lhs = lhs:copy()
  new_lhs:next_to(rhs, m.DOWN, m.LARGE_BUFF)
  new_lhs:align_to(lhs, m.LEFT)
  local final_result = m.Matrix({ { '\\cos(t)', '-\\sin(t)' }, { '\\sin(t)', '\\cos(t)' } }, { h_buff = 2.0 })
  final_result:next_to(new_lhs, m.RIGHT)
  local colors = { m.BLUE_B, m.BLUE_D, m.BLUE_D, m.BLUE_B }
  local anims = {}
  for i, entry in ipairs(shown.submobjects) do
    anims[#anims + 1] = entry:animate():set_color(colors[i])
    final_result:get_entries()[i]:set_color(colors[i])
  end
  local final_entries = final_result:get_entries():copy()
  for _, e in ipairs(final_result:get_entries().submobjects) do e:set_opacity(0) end
  anims[#anims + 1] = m.FadeOut(low_terms, { shift = m.DOWN * 2 })
  anims[#anims + 1] = m.ReplacementTransform(m.VGroup(new_eq[1], new_eq[2]), new_lhs)
  anims[#anims + 1] = m.TransformFromCopy(rhs:get_brackets(), final_result:get_brackets())
  scene:play(unpack(anims))
  scene:wait()
  local last_rects
  for i = 1, 4 do
    local rect1 = m.SurroundingRectangle(shown[i], { stroke_width = 1 })
    local rect2 = m.SurroundingRectangle(final_entries[i], { stroke_width = 1 })
    local step = { m.FadeIn(rect1), m.FadeIn(rect2), m.FadeIn(final_entries[i]) }
    if last_rects then step[#step + 1] = m.FadeOut(last_rects) end
    scene:play(unpack(step))
    last_rects = m.VGroup(rect1, rect2)
  end
  scene:play(m.FadeOut(last_rects))
  scene:wait()

  -- Ask question
  scene:section('The rotation matrix again', { source = 1138 })
  local question = m.TexText('What transformation\\\\is this?')
  question:next_to(final_result, m.RIGHT, 1.5)
  question:shift_onto_screen()
  local arrow = m.Arrow(question:get_left(), final_result:get_right(), { buff = m.SMALL_BUFF })
  scene:play(m.FadeIn(question, { shift = m.RIGHT * 0.5 }), m.GrowArrow(arrow))
  scene:wait()
  local low_eq = m.VGroup(new_lhs, final_result, final_entries)
  local target = low_eq:copy():center():to_edge(m.UP)
  scene:play(m.LaggedStart(m.FadeOut(m.VGroup(lhs, rhs, shown), { shift = m.UP }), m.FadeOut(m.VGroup(question, arrow)),
    m.Transform(low_eq, target), { lag_ratio = 0.05 }))
  scene:wait()
end
