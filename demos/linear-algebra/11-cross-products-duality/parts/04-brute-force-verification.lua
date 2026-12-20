-- BruteForceVerification: the numerical formula, and the facts you
-- could (painfully) verify computationally.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Brute force', { source = 103 })
  scene:clear()
  local v = C.column({ 'v_1', 'v_2', 'v_3' }, C.V_COLOR)
  local w = C.column({ 'w_1', 'w_2', 'w_3' }, C.W_COLOR)
  local cross = m.Matrix({ 'v_2 w_3 - v_3 w_2', 'v_3 w_1 - v_1 w_3', 'v_1 w_2 - v_2 w_1' })
  local cross_product = m.VGroup(v, m.Tex('\\times'), w, m.Tex('='), cross)
  cross_product:arrange(m.RIGHT, 0.2)
  cross_product:scale(0.75)

  local formula_word = m.TexText('Numerical formula')
  local computation_words = m.TexText('Facts you could (painfully)', 'verify computationally')
  computation_words[2]:next_to(computation_words[1], m.DOWN, m.SMALL_BUFF)
  computation_words:scale(0.75)
  local h_line = m.Line(m.LEFT * m.FRAME_X_RADIUS, m.RIGHT * m.FRAME_X_RADIUS)
  local v_line = m.Line(m.UP * m.FRAME_Y_RADIUS, m.DOWN * m.FRAME_Y_RADIUS)
  computation_words:to_edge(m.UP, m.MED_SMALL_BUFF / 2)
  h_line:next_to(computation_words, m.DOWN)
  formula_word:next_to(h_line, m.UP, m.MED_SMALL_BUFF)
  computation_words:shift(m.RIGHT * m.FRAME_X_RADIUS / 2)
  formula_word:shift(m.LEFT * m.FRAME_X_RADIUS / 2)
  cross_product:next_to(formula_word, m.DOWN, m.LARGE_BUFF)
  if cross_product:get_width() > m.FRAME_X_RADIUS - 0.5 then cross_product:set_width(m.FRAME_X_RADIUS - 0.5) end
  cross_product:set_x(-m.FRAME_X_RADIUS / 2)

  scene:add(formula_word, computation_words)
  scene:play(m.Create(h_line), m.Create(v_line), m.Write(cross_product))

  local v_tex, w_tex = C.ctex(C.vect_tex('v'), C.V_COLOR), C.ctex(C.vect_tex('w'), C.W_COLOR)
  local th = C.ctex('\\theta', m.GREEN)
  local lines = {
    m.Tex(v_tex .. '\\cdot(' .. v_tex .. '\\times ' .. w_tex .. ') = 0'),
    m.Tex(w_tex .. '\\cdot(' .. v_tex .. '\\times ' .. w_tex .. ') = 0'),
    m.Tex(th .. ' = \\cos^{-1}\\big(' .. v_tex .. '\\cdot ' .. w_tex .. '/(\\|' .. v_tex .. '\\|\\cdot\\|' .. w_tex .. '\\|)\\big)'),
    m.Tex('\\|' .. v_tex .. '\\times ' .. w_tex .. '\\| = (\\|' .. v_tex .. '\\|)(\\|' .. w_tex .. '\\|)\\sin(' .. th .. ')'),
  }
  local last_point = h_line:get_center() + m.RIGHT * m.FRAME_X_RADIUS / 2
  local max_width = m.FRAME_X_RADIUS - 1
  local prev
  for _, mob in ipairs(lines) do
    if prev then mob:next_to(prev, m.DOWN, m.MED_SMALL_BUFF) else mob:next_to(last_point, m.DOWN, m.MED_SMALL_BUFF) end
    if mob:get_width() > max_width then mob:set_width(max_width) end
    mob:set_x(m.FRAME_X_RADIUS / 2)
    prev = mob
    scene:play(m.FadeIn(mob))
  end
  scene:wait()
end
