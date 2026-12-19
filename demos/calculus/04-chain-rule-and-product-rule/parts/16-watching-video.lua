-- WatchingVideo (a PiCreatureScene): watching videos is no substitute for
-- practice; a pi creature at a laptop works through derivatives.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Practice', { source = 888 })
  scene:clear()
  local laptop = m.Laptop()
  laptop:scale(2)
  laptop:to_corner(m.UR)
  local randy = m.Randolph():shift(m.DOWN + m.RIGHT)
  -- At the laptop's lower left, in front of the stand-in's flat screen.
  randy:move_to(laptop, m.DL)
  randy:shift(m.UP * m.MED_SMALL_BUFF + m.LEFT * 1.5)
  randy:look_at(laptop.screen)
  local formulas = m.VGroup()
  for _, s in ipairs({
    'e^x \\sin(x)',
    '\\sin(x) \\cdot  \\frac{1}{\\cos(x)}',
    '\\cos(3x)^2',
    'e^x(x^2 + 3x + 2)',
  }) do
    formulas:add(m.Tex('\\frac{d}{dx}\\left( ' .. s .. ' \\right)'))
  end
  formulas:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  formulas:next_to(randy, m.LEFT, m.MED_LARGE_BUFF)
  formulas:shift_onto_screen()

  scene:add(laptop, randy)
  scene:wait()
  randy:change_mode('erm')
  scene:play(m.Blink(randy))
  scene:wait()
  randy:change_mode('maybe')
  scene:wait()
  scene:play(m.Blink(randy))
  for _, formula in ipairs(formulas.submobjects) do
    randy:change_mode('thinking')
    scene:play(m.Write(formula, { run_time = 2 }))
    scene:wait()
  end
  scene:section('Where these rules come from', { source = 918 })
  scene:play(m.Blink(randy))
end
