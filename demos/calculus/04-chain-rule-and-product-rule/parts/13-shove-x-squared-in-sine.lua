-- ShoveXSquaredInSine: g(x) = sin(x) and h(x) = x squared composed into
-- g(h(x)) = sin(x squared). What is its derivative?
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR = m.BLUE, m.GREEN

return function(scene)
  scene:section('Function composition', { source = 521 })
  scene:clear()
  local title = m.TexText('Function composition'):to_edge(m.UP)
  local sine = m.Tex('g(', 'x', ')', '=', '\\sin(', 'x', ')', { color = SINE_COLOR })
  local x_squared = m.Tex('h(x)', '=', 'x^2', { color = X_SQUARED_COLOR })
  local group = m.VGroup(sine, x_squared)
  group:arrange(m.RIGHT, m.LARGE_BUFF)
  group:shift(m.UP)
  local composition = m.Tex('g(', 'h(x)', ')', '=', '\\sin(', 'x^2', ')')
  for _, i in ipairs({ 1, 3, 5, 7 }) do composition[i]:set_color(SINE_COLOR) end
  for _, i in ipairs({ 2, 6 }) do composition[i]:set_color(X_SQUARED_COLOR) end
  composition:next_to(group, m.DOWN, m.LARGE_BUFF)
  local brace = m.Brace(m.VGroup(composition[5], composition[6], composition[7]), m.DOWN)
  local deriv_q = brace:get_text('Derivative?')

  scene:add(group)
  scene:play(m.Write(title))
  scene:wait()
  local triplets = {
    { sine, { 1, 3 }, { 1, 3 } },
    { x_squared, { 1 }, { 2 } },
    { sine, { 4, 5, 7 }, { 4, 5, 7 } },
    { x_squared, { 3 }, { 6 } },
  }
  for _, triplet in ipairs(triplets) do
    local anims = {}
    for k, i in ipairs(triplet[2]) do
      anims[#anims + 1] = m.ReplacementTransform(triplet[1][i]:copy(), composition[triplet[3][k]])
    end
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(deriv_q))
  scene:wait()
end
