-- AnalyzeExponentRatio (chapter5.py) for any base: the derivative of
-- base^t written as a ratio, 2^(t + dt) split by the exponential property
-- into 2^t 2^dt, 2^t factored out of the limit, dt values typed into a
-- calculator, and the constant they approach. `opts.skip_to_values` jumps
-- over the algebra to the calculator, as the later bases do in the video;
-- `opts.values_only` also stops after the calculator.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local E = {}

local function colorize(tex)
  tex:set_color_by_tex('t', m.YELLOW)
  tex:set_color_by_tex('dt', m.GREEN)
  return tex
end

local function try_specific_dt_values(scene, base, B, creature)
  local expressions = {}
  for _, num_zeros in ipairs({ 1, 2, 4, 7 }) do
    local dt_str = '0.' .. string.rep('0', num_zeros) .. '1'
    local dt_num = tonumber(dt_str)
    local output_str = string.format('%.7f\\dots', (base ^ dt_num - 1) / dt_num)
    local e = m.Tex('{' .. B .. '^', '{' .. dt_str .. '}', '-1', '\\over \\,', dt_str .. '}', '=', output_str)
    e[2]:set_color(m.GREEN)
    e[5]:set_color(m.GREEN)
    e[7]:set_color(m.BLUE)
    e:to_corner(m.UR)
    expressions[#expressions + 1] = e
  end
  local curr = expressions[1]
  scene:play(m.Write(curr), creature:animate():change_mode('pondering'))
  scene:wait(2)
  for k = 2, #expressions do
    scene:play(m.Transform(curr, expressions[k]))
    scene:wait(2)
  end
  -- A fresh number: parts of a fraction also draw its rule.
  local value = m.Tex(expressions[#expressions][7].tex_string):set_color(m.BLUE)
  return value:move_to(curr[7])
end

--- Plays AnalyzeExponentRatio for `opts.base` (2) shown as `opts.base_str`;
--- `opts.sections[step] = { name, video_s }` starts sections at its steps.
function E.play(scene, opts)
  opts = opts or {}
  local base, B = opts.base or 2, opts.base_str or '2'
  local function mark(key)
    local sec = opts.sections and opts.sections[key]
    if sec then scene:section(sec[1], { source = sec[2] }) end
  end
  -- Lower right, so the limit term can go to the lower left corner.
  local creature = m.Randolph({ height = 2.2, flip = true }):to_corner(m.DR)
  scene:add(creature)

  local func_def = colorize(m.Tex('M(', 't', ')', '= ', B .. '^', 't'))
  func_def:to_corner(m.UL)
  scene:add(func_def)

  local ratio = m.Tex('{ {' .. B .. '^', '{t', '+', 'dt}', '-', B .. '^', 't}', '\\over \\,', 'dt}')
  ratio:shift(m.UP + m.LEFT)
  local lhs = m.Tex('{dM', '\\over \\,', 'dt}', '(', 't', ')', '=')
  lhs:next_to(ratio, m.LEFT)

  local two_to_t_plus_dt = m.VGroup(ratio[1], ratio[2], ratio[3], ratio[4])
  local two_to_t = m.VGroup(ratio[6], ratio[7])
  local tttd = m.Tex(B .. '^', 't', B .. '^', '{dt}')
  tttd:move_to(two_to_t_plus_dt, m.DL)
  local exp_prop_brace = m.Brace(tttd, m.UP)

  local one = m.Tex('1')
  one:move_to(ratio[6], m.DOWN)
  local parens = m.Tex('(', ')')
  local lp, rp = parens[1], parens[2]
  parens:stretch(1.3, 2)
  parens:set_height(ratio:get_height())
  lp:next_to(ratio, m.LEFT, 0)
  rp:next_to(ratio, m.RIGHT, 0)

  local extracted = m.Tex(B .. '^', 't')
  extracted:next_to(lp, m.LEFT, m.SMALL_BUFF)
  for _, e in ipairs({ ratio, tttd, extracted, lhs, func_def }) do colorize(e) end

  if opts.skip_to_values then scene:force_skipping() end

  -- Apply exponential property
  scene:play(m.Write(ratio), m.Write(lhs), creature:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  scene:play(two_to_t_plus_dt:animate():next_to(exp_prop_brace, m.UP), creature:animate():change_mode('pondering'))
  scene:play(m.ReplacementTransform(two_to_t_plus_dt:copy(), tttd, { run_time = 2, path_arc = math.pi }),
    m.FadeIn(exp_prop_brace))
  scene:wait(2)

  -- Talk about exponential property
  mark('property')
  local add_exp_rect = m.Rectangle({ stroke_color = m.BLUE, stroke_width = 2 })
  add_exp_rect:replace(m.VGroup(ratio[2], ratio[3], ratio[4])):scale(1.1)
  local mult_rect = m.Rectangle({ stroke_color = m.BLUE, stroke_width = 2 })
  mult_rect:replace(tttd):scale(1.1)
  local words = m.VGroup(m.TexText('Additive', ' ideas'), m.TexText('Multiplicative', ' ideas'))
  words[1]:move_to(words[2], m.LEFT)
  words:set_color(m.BLUE)
  words:next_to(two_to_t_plus_dt, m.RIGHT, 1.5 * m.LARGE_BUFF)
  local arrows = m.VGroup(
    m.Arrow(words[1]:get_left(), add_exp_rect:get_right(), { color = m.BLUE }),
    m.Arrow(words[2]:get_left(), mult_rect:get_right(), { color = m.BLUE }))
  scene:play(m.Create(add_exp_rect))
  scene:wait()
  scene:play(m.ReplacementTransform(add_exp_rect:copy(), mult_rect))
  scene:wait()
  creature:change_mode('happy')
  scene:play(m.Write(words[1], { run_time = 2 }))
  scene:play(m.Create(arrows[1]))
  scene:wait()
  scene:play(m.Transform(words[1], words[2]), m.Transform(arrows[1], arrows[2]))
  scene:wait(2)
  scene:play(m.FadeOut(words[1]), m.FadeOut(arrows[1]), m.FadeOut(add_exp_rect), m.FadeOut(mult_rect),
    m.FadeOut(two_to_t_plus_dt), m.FadeOut(exp_prop_brace))

  -- Factor out base^t
  mark('factor')
  local late = m.squish_rate_func(m.smooth, 0.5, 1)
  local extra = extracted:copy()
  scene:play(m.FadeIn(one, { run_time = 2, rate_func = late }), m.FadeIn(lp, { run_time = 2, rate_func = late }),
    m.FadeIn(rp, { run_time = 2, rate_func = late }),
    m.ReplacementTransform(two_to_t, extracted, { path_arc = math.pi / 2, run_time = 2 }),
    m.ReplacementTransform(m.VGroup(tttd[1], tttd[2]), extra, { path_arc = math.pi / 2, run_time = 2 }),
    lhs:animate():next_to(extracted, m.LEFT))
  scene:remove(extra)
  creature:change_mode('pondering')
  local stretcher = m.VGroup(lp, ratio[8], rp)
  -- manim moves the numerator's pieces over the bar as a group; parts here
  -- carry the whole expression's box, so each piece morphs into its place
  -- in a typeset "2^dt - 1 over dt" whose dt sits on the one on screen.
  local numerator = colorize(m.Tex('{' .. B .. '^', '{dt}', '-', '1', '\\over \\,', 'dt}'))
  local to_place = ratio[9]:get_center() - numerator[6]:get_center()
  numerator:shift(to_place)
  -- The same fraction as one mobject, for its box (the parts' boxes are
  -- the whole expression's): the green rectangle below frames it.
  local fraction_box = m.Tex('{' .. B .. '^{dt}-1 \\over \\, dt}'):shift(to_place)
  scene:play(m.Transform(tttd[3], numerator[1]), m.Transform(tttd[4], numerator[2]),
    m.Transform(ratio[5], numerator[3]), m.Transform(one, numerator[4]), stretcher:animate():stretch(0.9, 1))
  scene:wait(2)

  -- Ask about dt -> 0
  mark('dt0')
  local brace = m.Brace(m.VGroup(extracted, stretcher), m.DOWN)
  local alt_brace = m.Brace(m.VGroup(lp, rp), m.DOWN)
  local dt_to_zero = m.Tex('dt', '\\to 0')
  dt_to_zero:set_color_by_tex('dt', m.GREEN)
  dt_to_zero:next_to(brace, m.DOWN)
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(dt_to_zero))
  scene:wait(2)

  -- Who cares
  mark('who')
  local randy = m.Randolph({ height = 2 })
  randy:to_edge(m.DOWN)
  scene:play(m.FadeIn(randy), creature:animate():change_mode('plain'))
  local bubble = randy:get_bubble('Who cares?')
  randy:change_mode('angry')
  scene:play(m.GrowFromCenter(bubble.shape), m.Write(bubble.content))
  scene:wait(2)
  scene:play(m.FadeOut(bubble), m.FadeOut(randy), creature:animate():change('hooray', parens))
  scene:play(m.Transform(brace, alt_brace), dt_to_zero:animate():next_to(alt_brace, m.DOWN))
  scene:wait()

  -- Highlight separation
  mark('separate')
  local rects = {
    m.Rectangle({ stroke_color = m.GREEN, stroke_width = 2 }),
    m.Rectangle({ stroke_color = m.YELLOW, stroke_width = 2 }),
  }
  rects[1]:replace(m.VGroup(lp, rp, fraction_box, dt_to_zero), nil, true):scale(1.1)
  rects[2]:replace(extracted, nil, true):scale(1.1)
  scene:play(m.Create(rects[1]))
  scene:wait(2)
  scene:play(m.ReplacementTransform(rects[1]:copy(), rects[2]))
  creature:change_mode('happy')
  scene:wait()
  scene:play(m.FadeOut(rects[1]), m.FadeOut(rects[2]))

  if opts.skip_to_values then scene:revert_to_original_skipping_status() end

  -- Plug in specific values
  mark('values')
  local constant = try_specific_dt_values(scene, base, B, creature)
  if opts.values_only then
    scene:wait()
    return
  end

  -- Replace with actual constant
  mark('constant')
  local limit_term = m.VGroup(brace, dt_to_zero, ratio[5], one, rects[1], ratio[8], ratio[9], tttd[3], tttd[4])
  scene:play(m.FadeIn(rects[1]))
  scene:play(limit_term:animate():to_corner(m.DL))
  local lp_t = lp:copy():stretch(0.5, 2):stretch(0.8, 1)
  lp_t:next_to(extracted, m.RIGHT, m.SMALL_BUFF)
  local const_t = constant:copy():next_to(lp_t, m.RIGHT, m.SMALL_BUFF)
  local rp_t = rp:copy():stretch(0.5, 2):stretch(0.8, 1)
  rp_t:next_to(const_t, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.Transform(lp, lp_t), m.Transform(rp, rp_t), m.Transform(constant, const_t))
  scene:wait()
  creature:change_mode('confused')
  scene:wait()

  -- Indicate distinction between dt group and t group again
  for _, mob in ipairs({ limit_term, extracted }) do
    scene:play(m.FocusOn(mob))
    scene:play(m.Indicate(mob))
  end
  scene:wait()

  -- hold_final_value
  mark('final')
  local new_lhs = colorize(m.Tex('{d(', B .. '^', 't', ')', '\\over \\,', 'dt}', '='))
  new_lhs:next_to(extracted, m.LEFT)
  scene:play(m.Transform(lhs, new_lhs))
  scene:wait()
  local derivative = m.VGroup(lhs, extracted, lp, rp, constant)
  scene:play(derivative:animate():next_to(creature, m.UP):to_edge(m.RIGHT),
    creature:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  for _, mob in ipairs({ extracted, constant }) do
    scene:play(m.Indicate(mob))
    scene:wait()
  end
  scene:wait(2)
end

return E
