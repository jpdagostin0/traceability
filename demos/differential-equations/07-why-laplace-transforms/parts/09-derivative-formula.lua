-- DerivativeFormula (derivatives.py), first half: the square of arrows
-- f(t) -> f'(t) and F(s) -> sF(s) - f(0): differentiating in time is
-- multiplying by s in the s domain, almost; Randolph objects to the - f(0),
-- Mortimer calls it the initial condition, and Randolph asks why.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local D = {}
C.derivative = D

local kw = { font_size = 72 }

local function add_arrow_label(arrow, label_tex, direction, buff)
  arrow.label = C.tex(label_tex, kw)
  arrow.label:next_to(arrow, direction, buff or 0.1)
end

local function grow_arrow(arrow, run_time)
  local v = arrow:get_end() - arrow:get_start()
  return m.AnimationGroup(m.GrowArrow(arrow), m.FadeIn(arrow.label, { shift = v * 0.25 }), { run_time = run_time or 1 })
end
D.grow_arrow, D.add_arrow_label = grow_arrow, add_arrow_label

return function(scene)
  C.start(scene, 'The derivative rule', 282.5)

  -- Set up commutative diagram
  local ft = C.tex('f(@t)', kw)
  local Fs = C.tex('F(@s)', kw)
  local dft = C.tex("f'(@t)", kw)
  local sFs = C.tex('@s', 'F(@s)', ' - ', 'f(0)', kw)
  ft:move_to({ -2.6, 2.3, 0 }, m.LEFT)
  dft:move_to({ 2.2, 2.3, 0 }, m.LEFT)
  Fs:move_to({ -2.6, -1.7, 0 }, m.LEFT)
  sFs:move_to({ 2.2, -1.7, 0 }, m.LEFT)
  local terms = m.VGroup(ft, Fs, dft, sFs)
  D.terms = terms

  local dist = (ft:get_bottom()[2] - Fs:get_top()[2]) - 0.5
  local lt_arrows = m.VGroup()
  for _, term in ipairs({ ft, dft }) do
    local a = m.Vector(m.DOWN * dist, { stroke_width = 6, color = m.GREY_A, tip_length = 0.3 })
    a:next_to(term, m.DOWN)
    add_arrow_label(a, '\\mathcal{L}', m.RIGHT)
    lt_arrows:add(a)
  end
  local deriv_arrow = m.Arrow(ft:get_right(), dft:get_left(), { stroke_width = 6, tip_length = 0.3 })
  local s_mult_arrow = m.Arrow(Fs:get_right(), sFs:get_left(), { stroke_width = 6, tip_length = 0.3 })
  add_arrow_label(deriv_arrow, 'd / d@t', m.UP)
  add_arrow_label(s_mult_arrow, '\\times @s', m.UP)
  D.lt_arrows, D.deriv_arrow, D.s_mult_arrow = lt_arrows, deriv_arrow, s_mult_arrow

  -- Add terms
  local L_df = C.tex("\\mathcal{L}\\big\\{f'(@t)\\big\\}", kw)
  L_df:move_to(sFs, m.LEFT)
  local equals = m.Tex('=', { font_size = 72 }):rotate(90 * m.DEGREES)
  local sF_box = C.rect({ sFs[1], sFs[2] }, { buff = 0 })
  equals:next_to(sF_box, m.DOWN)

  scene:play(m.Write(ft), { run_time = 1 })
  scene:wait()
  scene:section('Differentiate, then transform', { source = 283.24 })
  scene:play(m.LaggedStart(grow_arrow(deriv_arrow),
    m.TransformFromCopy(ft, dft, { run_time = 1, path_arc = 45 * m.DEGREES }), { lag_ratio = 0.25 }))
  scene:wait()
  scene:play(m.LaggedStart(grow_arrow(lt_arrows[2]),
    m.TransformFromCopy(dft, L_df, { run_time = 1.5, path_arc = 45 * m.DEGREES }), { lag_ratio = 0.25 }))
  scene:wait()
  scene:play(m.LaggedStart(grow_arrow(lt_arrows[1]),
    m.TransformFromCopy(ft, Fs, { run_time = 1.5, path_arc = 45 * m.DEGREES }), { lag_ratio = 0.25 }))
  scene:wait()
  local L_df_target = L_df:copy():scale(0.7):next_to(equals, m.DOWN)
  scene:play(m.LaggedStart(
    grow_arrow(s_mult_arrow),
    m.FadeTransform(Fs:copy(), sFs[2]),
    m.TransformFromCopy(Fs, sFs[1]),
    m.Transform(L_df, L_df_target),
    m.Write(equals),
    { lag_ratio = 0.1 }))
  scene:wait()

  -- Correction
  scene:section('Almost: minus f(0)', { source = 298 })
  local almost = m.Text('Almost...', { color = m.RED }):next_to(equals, m.RIGHT, 0.25)
  scene:play(m.FadeIn(almost, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.LaggedStart(
    m.TransformFromCopy(ft, sFs[4], { path_arc = -45 * m.DEGREES, run_time = 2 }),
    m.Write(sFs[3])))
  scene:play(m.FadeOut(almost),
    m.VGroup(equals, L_df):animate():next_to(sFs, m.DOWN, 0.35))
  scene:wait()

  -- Highlight parts
  scene:section('Differentiation becomes multiplication', { source = 311 })
  local rect = C.rect(deriv_arrow.label, { color = m.TEAL, stroke_width = 4 })
  local mid_lt_arrow = lt_arrows[1]:copy()
  mid_lt_arrow:set_x(deriv_arrow:get_x())
  add_arrow_label(mid_lt_arrow, '\\mathcal{L}', m.RIGHT)
  local mid_arrow_group = m.VGroup(mid_lt_arrow, mid_lt_arrow.label)
  mid_arrow_group:shift(m.UP * 0.25):set_opacity(0.5)
  scene:play(m.Create(rect))
  scene:wait()
  scene:play(m.Transform(rect, C.rect(s_mult_arrow.label, { color = m.TEAL, stroke_width = 4 })),
    grow_arrow(mid_lt_arrow))
  scene:play(m.FadeOut(mid_arrow_group), m.FadeOut(rect))
  scene:wait()

  -- Comment on -f(0)
  scene:section('A built-in initial condition', { source = 332 })
  local randy = m.Randolph():flip()
  randy:next_to(sFs, m.DR, 0.7):shift(m.LEFT * 0.5)
  local morty = m.Mortimer():flip()
  morty:next_to(randy, m.LEFT, 2.0)
  local quirk = m.VGroup(sFs[3], sFs[4])
  local quirk_rect = C.rect({ sFs[3], sFs[4] }, { color = m.RED, stroke_width = 5 })
  local ic_words = m.Text('Initial\nCondition', { font_size = 72 })
  -- (above the box: the portrait pane has no room to its right)
  ic_words:next_to(quirk_rect, m.UP, 0.9):shift(m.RIGHT * 0.8)
  local ic_arrow = m.CurvedArrow(ic_words:get_bottom(), quirk_rect:get_right(), { angle = -90 * m.DEGREES })

  C.frame_to(scene, { 2.0, -0.79 }, 9.49, { added_anims = {
    m.FadeOut(equals), m.FadeOut(L_df), m.Create(quirk_rect), m.FadeIn(randy),
    randy:animate():change('angry', quirk),
  } })
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.FadeIn(morty), morty:animate():change('tease', randy), randy:animate():change('hesitant', morty))
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(morty:animate():change('raise_right_hand', ic_words), randy:animate():change('pondering', ic_words),
    m.FadeIn(ic_words, { lag_ratio = 0.1, run_time = 1 }), m.Create(ic_arrow))
  scene:wait()

  -- Ask why
  scene:section('Why?', { source = 349 })
  scene:play(m.PiCreatureSays(randy, 'Why?', { target_mode = 'maybe' }),
    morty:animate():change('thinking', lt_arrows),
    m.FadeOut(ic_words), m.FadeOut(ic_arrow), m.FadeOut(quirk_rect))
  scene:play(m.Blink(randy))
  -- Group(frame, randy, morty, bubble).animate.scale(1.25, about_edge=UL)
  C.frame_to(scene, { 2.0 + 0.125 * 16.87, -0.79 - 0.125 * 9.49 }, 9.49 * 1.25)
  -- A frame where the video cuts in the exponential's derivative (SimpleFrameForExpDeriv).
  local exp_property_frame = m.Rectangle({ width = 16 * 0.45, height = 9 * 0.45, color = m.BLUE, stroke_width = 3 })
  exp_property_frame:next_to(terms, m.RIGHT, 1.0)
  local exp_property = C.tex('\\frac{d}{d@t} e^{@s@t} = @s e^{@s@t}', { font_size = 60, display = true })
  exp_property:move_to(exp_property_frame)
  scene:play(randy:animate():change('raise_left_hand', exp_property_frame),
    morty:animate():change('pondering', exp_property_frame),
    m.FadeIn(exp_property_frame), m.FadeIn(exp_property),
    m.RemovePiCreatureBubble(randy))
  scene:wait()
  local flash_rect = quirk_rect:copy()
  scene:play(m.ShowCreationThenDestruction(flash_rect, { run_time = 1 }),
    morty:animate():look_at(quirk), randy:animate():change('sassy', quirk))
  scene:play(m.Blink(randy))
  scene:play(m.Blink(morty))
  scene:wait()

  -- Reset
  scene:play(m.FadeOut(exp_property_frame), m.FadeOut(exp_property))
  C.frame_to(scene, { -1.0, -0.61 }, 9.39, { run_time = 2, added_anims = {
    m.LaggedStart(m.FadeOut(morty, { shift = m.DOWN }), m.FadeOut(randy, { shift = m.DOWN })),
  } })
  D.equals, D.L_df, D.ft, D.Fs, D.dft, D.sFs = equals, L_df, ft, Fs, dft, sFs
  C.save('derivative', scene)
end
