-- Wrapper: a title over a screen rectangle that frames another clip, and
-- MoreTopics (calculus branching into later subjects), shared by the
-- wrapper scenes and TopicsAfterSingleVariable.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local W = {}

--- Wrapper.construct: the title is there, the rectangle (`screen_height`
--- 6) is drawn, then `wait_time` (2). Returns `title, rect`.
function W.play(scene, title_tex, opts)
  opts = opts or {}
  local title = m.TexText(title_tex, opts.title_kwargs)
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = opts.screen_height or 6 })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait(opts.wait_time or 2)
  return title, rect
end

--- MoreTopics.construct: "Calculus" branching out to the subjects after it.
--- Returns its pieces (`calculus`, `lines`, `other_topics`, `rect`).
function W.more_topics(scene)
  local calculus = m.TexText('Calculus')
  calculus:next_to(m.LEFT, m.LEFT)
  calculus:set_color(m.YELLOW)
  calculus:add_background_rectangle()
  local others = m.VGroup(m.TexText('Multivariable calculus'), m.TexText('Complex analysis'),
    m.TexText('Differential geometry'), m.TexText('$\\vdots$'))
  for _, word in ipairs(others.submobjects) do word:add_background_rectangle() end
  others:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  others:next_to(m.RIGHT, m.RIGHT)
  local lines = m.VGroup()
  for _, word in ipairs(others.submobjects) do
    lines:add(m.Line(calculus:get_right(), word:get_left(), { buff = m.MED_SMALL_BUFF }))
  end
  local rect = m.FullScreenRectangle({ stroke_width = 0, fill_color = m.BLACK, fill_opacity = 0.7 })
  scene:add(rect, calculus)
  scene:play(m.LaggedStartMap(m.Create, lines, { run_time = 2 }), m.LaggedStartMap(m.Write, others, { run_time = 2 }))
  scene:wait()
  return { calculus = calculus, lines = lines, other_topics = others, rect = rect }
end

return W
