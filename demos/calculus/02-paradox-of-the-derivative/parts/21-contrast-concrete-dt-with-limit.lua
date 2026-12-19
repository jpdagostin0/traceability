-- ContrastConcreteDtWithLimit: with dt of a specific size the quotient for
-- t cubed is messy; as dt -> 0 it is simply 3 t squared.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

return function(scene)
  scene:section('Messy and simple', { source = 832 })
  scene:clear()
  local v_line = m.Line(m.UP * 4, m.DOWN * 4)
  scene:add(v_line)
  local l_title = m.TexText('If ', '$dt$', ' has a \\\\ specific size.', { arg_separator = '' })
  l_title[2]:set_color(G.TIME_COLOR)
  local r_title = m.Tex('dt', '\\to 0')
  r_title[1]:set_color(G.TIME_COLOR)
  for _, pair in ipairs({ { l_title, m.LEFT }, { r_title, m.RIGHT } }) do
    pair[1]:to_edge(m.UP)
    pair[1]:set_x(pair[2][1] * m.FRAME_WIDTH / 4)
    scene:add(pair[1])
  end
  local l_formula = m.Tex('{d(t^3) \\over', 'dt}', '=', '{t^3+3t^2\\,', 'dt', '+3t\\,(', 'dt', ')^2+(', 'dt', ')^3-t^3',
    '\\over', 'dt}')
  for _, i in ipairs({ 2, 5, 7, 9, 12 }) do l_formula[i]:set_color(G.TIME_COLOR) end
  l_formula:set_width(m.FRAME_WIDTH / 2 - m.MED_LARGE_BUFF)
  l_formula:to_edge(m.LEFT)
  local l_brace = m.Brace(l_formula, m.DOWN)
  local l_text = l_brace:get_text('Messy'):set_color(m.RED)
  local r_formula = m.Tex('{d(t^3) \\over', 'dt}', '= 3t^2')
  r_formula[2]:set_color(G.TIME_COLOR)
  r_formula:shift(m.RIGHT * (m.FRAME_WIDTH / 4))
  local r_brace = m.Brace(r_formula, m.DOWN)
  local r_text = r_brace:get_text('Simple'):set_color(m.GREEN)
  for _, trio in ipairs({ { l_formula, l_brace, l_text }, { r_formula, r_brace, r_text } }) do
    scene:play(m.Write(trio[1], { run_time = 1 }))
    scene:play(m.GrowFromCenter(trio[2]), m.Write(trio[3]))
    scene:wait(2)
  end
end
