-- PreSumRuleDiscussion: the sum rule, for sin(x) + x squared and in general.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR = m.BLUE, m.GREEN

return function(scene)
  scene:section('The sum rule', { source = 110 })
  scene:clear()
  local title = m.TexText('Sum rule'):to_edge(m.UP)
  scene:add(title)
  local specific = m.Tex('\\frac{d}{dx}(', '\\sin(x)', '+', 'x^2', ')', '=', '\\cos(x)', '+', '2x')
  local general = m.Tex('\\frac{d}{dx}(', 'g(x)', '+', 'h(x)', ')', '=', '\\frac{dg}{dx}', '+', '\\frac{dh}{dx}')
  for _, formula in ipairs({ specific, general }) do
    formula[2]:set_color(SINE_COLOR)
    formula[7]:set_color(SINE_COLOR)
    formula[4]:set_color(X_SQUARED_COLOR)
    formula[9]:set_color(X_SQUARED_COLOR)
  end
  m.VGroup(specific, general):arrange(m.DOWN, m.LARGE_BUFF)

  -- Add on rules
  scene:add(specific)
  for _, i in ipairs({ 1, 5, 6 }) do scene:add(general[i]) end
  scene:wait(2)
  for _, indices in ipairs({ { 2, 3, 4 }, { 7 }, { 8, 9 } }) do
    local anims = {}
    for _, i in ipairs(indices) do anims[#anims + 1] = m.ReplacementTransform(specific[i]:copy(), general[i]) end
    scene:play(unpack(anims))
    scene:wait()
  end

  -- Highlight parts
  scene:section('Thinking it through', { source = 119 })
  for _, i in ipairs({ 2, 4, -1, 7, 9 }) do
    if i < 0 then
      scene:wait()
    else
      scene:play(specific[i]:animate({ rate_func = m.there_and_back }):set_color(m.YELLOW):scale(1.2))
    end
  end
  scene:wait()
end
