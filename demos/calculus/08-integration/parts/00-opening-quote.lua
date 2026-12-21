-- Chapter8OpeningQuote: Grothendieck on proving only the almost obvious,
-- a pi creature presenting the author, and a derivative proof that is
-- anything but obvious.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

local function get_formula()
  -- One TeX string: h and d theta in green, as set_color_by_tex does.
  local h = '\\textcolor{#83C167}{h}'
  local result = m.Tex('\\frac{d(\\sin(\\theta))}{\\textcolor{#83C167}{d\\theta}} = \\lim_{' .. h .. ' \\to 0}'
    .. '\\frac{\\sin(\\theta+' .. h .. ') - \\sin(\\theta)}{' .. h .. '} = \\lim_{' .. h .. ' \\to 0}'
    .. '\\frac{\\big[ \\sin(\\theta)\\cos(' .. h .. ') + \\sin(' .. h .. ')\\cos(\\theta)\\big] - \\sin(\\theta)}{'
    .. h .. '} = \\dots')
  result:set_width(m.FRAME_WIDTH - 2 * m.MED_SMALL_BUFF)
  return result
end

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  local quote, author = m.play_opening_quote(scene, {
    quote = { ' One should never try to prove anything that \\\\ is not ', 'almost obvious', '. ' },
    quote_arg_separator = '',
    highlighted_quote_terms = { ['almost obvious'] = m.BLUE },
    author = 'Alexander Grothendieck',
    run_time = 5,
  })
  -- The video's PiCreatureScene creature: Mortimer in the lower right.
  local pi_creature = m.Mortimer({ height = 2.5 }):to_corner(m.DR)
  local words_copy = quote:get_part_by_tex('obvious'):copy()
  author:save_state()
  local formula = get_formula()
  -- MED_LARGE_BUFF in the source, whose smaller quote sat higher: closer
  -- here, so the formula stays clear of the words by the creature.
  formula:next_to(author, m.DOWN, m.SMALL_BUFF)
  formula:to_edge(m.LEFT)

  scene:section('Almost obvious', { source = 12 })
  scene:play(m.FadeIn(pi_creature))
  scene:play(author:animate():next_to(pi_creature:get_corner(m.UL), m.UP):shift_onto_screen(),
    pi_creature:animate():change_mode('raise_right_hand'))
  scene:wait(3)
  scene:play(m.Restore(author), pi_creature:animate():change_mode('plain'))
  scene:play(words_copy:animate():next_to(pi_creature, m.LEFT, m.MED_SMALL_BUFF, m.UP),
    pi_creature:animate():change('thinking', words_copy))
  scene:wait(2)
  scene:section('Formulas before intuition', { source = 18 })
  scene:play(m.Write(formula), pi_creature:animate():change('confused', formula))
  scene:wait()
end
