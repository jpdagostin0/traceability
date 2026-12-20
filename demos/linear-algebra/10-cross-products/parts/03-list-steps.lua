-- ListSteps: a two part chapter, the standard introduction now and the
-- deeper view with linear transformations next.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A two part chapter', { source = 27 })
  scene:clear()
  C.flat(scene)
  local title = m.TexText('Two part chapter')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_WIDTH / 2)
  h_line:next_to(title, m.DOWN)
  local randy = m.Randolph():to_corner(m.DR)
  randy:look(m.UL)

  local step_1 = m.TexText('This video: Standard introduction')
  local step_2 = m.TexText('Next video: Deeper understanding with', 'linear transformations',
    { arg_separator = ' ' })
  step_2:set_color_by_tex('linear transformations', m.BLUE)
  local steps = m.VGroup(step_1, step_2)
  steps:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  steps:next_to(randy, m.UP)
  steps:to_edge(m.LEFT, m.LARGE_BUFF)

  scene:add(title)
  scene:play(m.Create(h_line))
  for _, step in ipairs({ step_1, step_2 }) do
    scene:play(m.Write(step))
    scene:wait()
  end
  for _, step in ipairs({ step_1, step_2 }) do
    local target = step:copy()
    target:scale(1.1)
    target:set_color(m.YELLOW)
    target:set_color_by_tex('linear transformations', m.BLUE)
    step.target = target
    step.orig = step:copy()
  end
  scene:play(m.FadeIn(randy))
  scene:play(m.Blink(randy))
  randy:change_mode('happy')
  scene:play(m.MoveToTarget(step_1), step_2:animate():fade())
  scene:play(m.Blink(randy))
  local faded_1 = step_1.orig:copy()
  faded_1:fade()
  scene:play(m.Transform(step_1, faded_1), m.MoveToTarget(step_2), randy:animate():look(m.LEFT))
  randy:change_mode('erm')
  scene:wait()
  scene:wait(2)
  randy:change_mode('pondering')
  scene:wait()
  scene:play(m.Blink(randy))
end
