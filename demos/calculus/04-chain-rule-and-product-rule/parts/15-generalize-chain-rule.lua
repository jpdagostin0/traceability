-- GeneralizeChainRule: d/dx sin(x^2) = cos(x^2) 2x read as outer and
-- inner, the same for any g(h(x)), named the chain rule; why dg is over dh,
-- and the dh's cancelling, which is more than a notational trick.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR = m.BLUE, m.GREEN

return function(scene)
  scene:section('Notice the pattern', { source = 730 })
  scene:clear()
  local example = m.Tex('\\frac{d}{dx}', '\\sin(', 'x^2', ')', '=', '\\cos(', 'x^2', ')', '\\,2x')
  local general = m.Tex('\\frac{d}{dx}', 'g(', 'h(x)', ')', '=', '{dg', '\\over', 'dh}', '(', 'h(x)', ')',
    '{dh', '\\over', 'dx}', '(x)')
  example:to_edge(m.UP, m.LARGE_BUFF)
  example:shift(m.RIGHT)
  general:next_to(example, m.DOWN, 1.5 * m.LARGE_BUFF)
  for _, mob in ipairs({ example, general }) do
    mob:set_color(SINE_COLOR)
    mob[1]:set_color(m.WHITE)
    for _, tex in ipairs({ 'x^2', '2x', '(x)', '{dh', 'dx}' }) do
      mob:set_color_by_tex(tex, X_SQUARED_COLOR)
    end
  end
  general[13]:set_color(X_SQUARED_COLOR)

  local example_outer = m.VGroup(example[2], example[3], example[4])
  local example_inner = example[3]
  local d_example_outer = m.VGroup(example[6], example[7], example[8])
  local d_example_inner = example[7]
  local d_example_d_inner = example[9]
  local general_outer = m.VGroup(general[2], general[3], general[4])
  local general_inner = general[3]
  local d_general_outer = m.VGroup(general[6], general[7], general[8], general[9], general[10], general[11])
  local d_general_d_inner = m.VGroup(general[12], general[13], general[14], general[15])

  local function brace(mob, direction, text, opts)
    local b = m.Brace(mob, direction)
    if text then
      b.text = b:get_text(text, opts)
    end
    return b
  end
  local example_outer_brace = brace(example_outer, m.DOWN, 'Outer')
  local example_inner_brace = brace(example_inner, m.UP, 'Inner')
  local d_example_outer_brace = brace(d_example_outer, m.DOWN, 'd(Outer)')
  d_example_outer_brace.text:shift(m.LEFT * m.SMALL_BUFF)
  local d_example_d_inner_brace = brace(d_example_d_inner, m.UP, 'd(Inner)')
  local general_outer_brace = brace(general_outer, m.DOWN, 'Outer')
  local general_inner_brace = brace(general_inner, m.UP, 'Inner')
  local d_general_outer_brace = brace(d_general_outer, m.DOWN, 'd(Outer)')
  d_general_outer_brace.text:shift(m.LEFT * m.SMALL_BUFF)
  local d_general_d_inner_brace = brace(d_general_d_inner, m.UP, 'd(Inner)')

  -- d(out)d(in) for example
  scene:add(example)
  for _, b in ipairs({ example_outer_brace, example_inner_brace, d_example_outer_brace }) do
    scene:play(m.GrowFromCenter(b))
    scene:play(m.Write(b.text, { run_time = 1 }))
    scene:wait()
  end
  scene:wait()
  scene:play(example_inner:animate({ rate_func = m.there_and_back }):scale(1.2):set_color(m.YELLOW),
    d_example_inner:animate({ rate_func = m.there_and_back }):scale(1.2):set_color(m.YELLOW))
  local copy = example_inner:copy()
  scene:play(m.Transform(copy, d_example_inner:copy(), { path_arc = -math.pi / 2 }))
  scene:remove(copy)
  scene:wait()
  scene:play(m.GrowFromCenter(d_example_d_inner_brace), m.Write(d_example_d_inner_brace.text))
  copy = example_inner:copy()
  scene:play(m.Transform(copy, d_example_d_inner:copy(), { path_arc = -math.pi / 2, run_time = 2 }))
  scene:remove(copy)
  scene:wait()

  -- Generalize
  scene:section('Any two functions g and h', { source = 745 })
  scene:play(m.FadeIn(m.VGroup(general[1], general[2], general[3], general[4], general[5])))
  scene:wait()
  scene:play(m.Transform(example_outer_brace, general_outer_brace),
    m.Transform(example_outer_brace.text, general_outer_brace.text),
    m.Transform(example_inner_brace, general_inner_brace),
    m.Transform(example_inner_brace.text, general_inner_brace.text))
  scene:wait()
  scene:play(m.Transform(d_example_outer_brace, d_general_outer_brace),
    m.Transform(d_example_outer_brace.text, d_general_outer_brace.text))
  scene:play(m.Write(d_general_outer))
  scene:wait(2)
  scene:play(m.Transform(d_example_d_inner_brace, d_general_d_inner_brace),
    m.Transform(d_example_d_inner_brace.text, d_general_d_inner_brace.text))
  scene:play(m.Write(d_general_d_inner))
  scene:wait(2)

  -- Name chain rule
  scene:section('The chain rule', { source = 767 })
  local name = m.TexText("``Chain rule''")
  name:scale(1.2)
  name:set_color(m.YELLOW)
  name:to_corner(m.UL)
  scene:play(m.Write(name))
  scene:wait()

  -- Point out dh bottom
  scene:section('dg over dh', { source = 772 })
  local morty = m.Mortimer({ flip = false })
  morty:to_corner(m.DL)
  local d_general_outer_copy = d_general_outer:copy()
  local copy_target = d_general_outer_copy:copy()
  copy_target:next_to(morty:get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)
  copy_target:shift_onto_screen()
  morty:change_mode('raise_left_hand')
  morty:look(m.UL)
  scene:play(m.FadeIn(morty), m.Transform(d_general_outer_copy, copy_target))
  scene:wait()
  local circle = m.Circle({ color = m.YELLOW })
  circle:replace(d_general_outer_copy[3])
  circle:scale(1.4)
  scene:play(m.Create(circle))
  scene:play(m.Blink(morty))
  scene:wait()
  local inner = d_general_outer_copy[5]
  scene:play(morty:animate():change('hooray', inner), inner:animate():shift(m.UP))
  scene:play(inner:animate():shift(m.DOWN))
  scene:wait()
  morty:change_mode('pondering')
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.FadeOut(d_general_outer_copy), m.FadeOut(circle))

  -- Show cancelation
  scene:section('The dh cancel', { source = 833 })
  local fades = {}
  for _, b in ipairs({ d_example_d_inner_brace, d_example_outer_brace, example_inner_brace, example_outer_brace }) do
    fades[#fades + 1] = m.FadeOut(b)
    fades[#fades + 1] = m.FadeOut(b.text)
  end
  scene:play(unpack(fades))
  local to_collapse = m.VGroup(m.VGroup(general[9], general[10], general[11]), general[15])
  local dg_dh = m.VGroup(general[6], general[7], general[8])
  local dh_dx = m.VGroup(general[12], general[13], general[14])
  local dh_dx_target = dh_dx:copy():next_to(dg_dh)
  scene:play(m.FadeOut(to_collapse, { shift = m.LEFT * 0.5 }), m.Transform(dh_dx, dh_dx_target),
    morty:animate():look_at(dg_dh))
  scene:wait()
  for _, mob in ipairs({ general[6], general[8], general[12], general[14] }) do
    local c = m.Circle({ color = m.YELLOW })
    c:replace(mob)
    c:scale(1.3)
    scene:play(m.Create(c))
    scene:wait()
    scene:play(m.FadeOut(c))
  end
  local strikes = m.VGroup()
  for _, dh in ipairs({ general[8], general[12] }) do
    local strike = m.Tex('/')
    strike:stretch(2, 1)
    strike:rotate(-math.pi / 12)
    strike:move_to(dh)
    strike:set_color(m.RED)
    strikes:add(strike)
  end
  scene:play(m.Write(strikes))
  morty:change_mode('hooray')
  local equals_dg_dx = m.Tex('= \\frac{dg}{dx}')
  equals_dg_dx:next_to(dh_dx)
  scene:play(m.Write(equals_dg_dx))
  scene:play(m.Blink(morty))
  scene:wait(2)

  -- More than a notational trick
  scene:section('More than a notational trick', { source = 863 })
  local says = m.PiCreatureSays(morty, 'This is more than a \\\\ notational trick')
  local group = m.VGroup(dg_dh, dh_dx, equals_dg_dx, strikes, general[1], general[2], general[3], general[4], general[5])
  scene:play(says, group:animate():shift(m.DOWN), m.FadeOut(example))
  scene:wait()
  scene:play(m.Blink(morty))
  scene:wait()
  scene:section('Sum, product and chain rule', { source = 876 })
end
