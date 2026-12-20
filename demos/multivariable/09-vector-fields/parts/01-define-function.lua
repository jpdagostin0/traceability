-- DefineFunction: what a vector field visualizes, and the example
-- function f(x, y) = (y^3 - 9y, x^3 - 9x).
--
-- Built from the captions of the Khan Academy video "Vector fields,
-- introduction" (Grant Sanderson), which writes this on a blackboard; no
-- 3b1b/videos scene exists for it. The function is the one
-- VectorFieldExample (_2015/ka_playgrounds/fluid_flow.py) draws.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

--- The function, `f(x, y) =` and its output column; `ctx.formula` keeps it.
local function formula()
  local lhs = m.Tex('\\vec{\\textbf{f}}(x, y)', '=')
  lhs[1]:set_color(m.YELLOW)
  local column = m.Matrix({ { 'y^3 - 9y' }, { 'x^3 - 9x' } }, { v_buff = 0.9 })
  local group = m.VGroup(lhs, column)
  group:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  return group, lhs, column
end

return function(scene, ctx)
  scene:section('Same dimensions in and out', { source = 16 })
  scene:clear()
  local words = m.VGroup(
    m.TexText('Visualizes functions with'),
    m.Tex('\\text{2D input} \\rightarrow \\text{2D output}'))
  words:arrange(m.DOWN, m.MED_SMALL_BUFF)
  words:to_edge(m.UP, m.LARGE_BUFF)
  scene:play(m.Write(words[1]))
  scene:play(m.FadeIn(words[2]))
  scene:wait(3)

  scene:section('A function of x and y', { source = 25 })
  local group, lhs, column = formula()
  group:next_to(words, m.DOWN, m.LARGE_BUFF)
  scene:play(m.Write(lhs))
  scene:wait(2)
  scene:play(m.Create(column:get_brackets()))
  scene:wait(2)
  local entries = column:get_entries()
  scene:play(m.Write(entries[1]), { run_time = 2 })
  scene:wait(3)
  scene:play(m.Write(entries[2]), { run_time = 2 })
  scene:wait(2)

  scene:section('Symmetric', { source = 47 })
  scene:play(m.Indicate(entries[1]), m.Indicate(entries[2]))
  scene:wait()
  ctx.formula, ctx.words = group, words
end
