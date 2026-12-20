-- ODEvsPDEinFrames (staging.py): ordinary versus partial
-- differential equations side by side: one input against several.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Ordinary and partial', { source = 75 })
  C.reset(scene)
  scene:add(C.grey_background())
  local frames = m.VGroup()
  for _ = 1, 2 do
    frames:add(m.ScreenRectangle({ height = 3.5, fill_opacity = 1, fill_color = m.BLACK, stroke_width = 1,
      stroke_color = m.WHITE }))
  end
  frames:arrange(m.RIGHT, m.LARGE_BUFF):shift(0.5 * m.DOWN)

  local titles = m.VGroup()
  for i, first in ipairs({ 'Ordinary', 'Partial' }) do
    local title = m.VGroup(m.TexText(first), m.TexText('Differential'), m.TexText('Equations'))
    title:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
    title:next_to(frames[i], m.UP, m.MED_LARGE_BUFF)
    titles:add(title)
  end

  -- ODE content.
  local ode = C.get_ode():set_width(frames[1]:get_width() - m.MED_LARGE_BUFF)
  ode:next_to(frames[1]:get_top(), m.DOWN)
  local one_input = m.TexText('One input'):next_to(frames[1]:get_bottom(), m.UP)
  local o_arrows = m.VGroup()
  for i, x in ipairs({ -0.33, 0.02, 0.4 }) do
    local target = ode:get_center() + m.vec(x * ode:get_width(), -0.25, 0)
    o_arrows:add(m.CurvedArrow(one_input:get_top() + m.UP * 0.2, target, { angle = ({ -0.7, 0, 0.7 })[i],
      stroke_width = 3, tip_length = 0.15 }))
  end
  local frame1 = m.VGroup(frames[1], ode, one_input, o_arrows)

  -- PDE content.
  local pde = m.Tex('\\frac{\\partial T}{\\partial t}(x, y, t) = \\frac{\\partial^2 T}{\\partial x^2}(x, y, t)' ..
    ' + \\frac{\\partial^2 T}{\\partial y^2}(x, y, t)', { display = true })
  pde:set_width(frames[2]:get_width() - m.MED_LARGE_BUFF)
  pde:next_to(frames[2]:get_top(), m.DOWN)
  local multi_input = m.TexText('Multiple inputs'):next_to(frames[2]:get_bottom(), m.UP)
  local p_arrows = m.VGroup()
  for i, x in ipairs({ -0.28, 0.08, 0.42 }) do
    local target = pde:get_center() + m.vec(x * pde:get_width(), -0.3, 0)
    p_arrows:add(m.CurvedArrow(multi_input:get_top() + m.UP * 0.2, target, { angle = ({ -0.7, 0, 0.7 })[i],
      stroke_width = 3, tip_length = 0.15 }))
  end

  scene:add(frames[1], ode, titles[1])
  scene:play(m.Write(one_input), m.Create(o_arrows, { lag_ratio = 0.5 }))
  scene:wait(2)
  local initials = m.VGroup(titles[1][1], titles[1][2], titles[1][3])
  scene:play(initials:animate():set_color(m.BLUE))
  scene:wait(7)

  -- Transition.
  scene:section('Partial differential equations', { source = 90 })
  scene:play(m.TransformFromCopy(titles[1], titles[2]), m.TransformFromCopy(frame1, m.VGroup(frames[2], pde,
    multi_input, p_arrows)))
  scene:wait()
  scene:play(titles[2]:animate():set_color(m.YELLOW))
  scene:wait(30)
end
