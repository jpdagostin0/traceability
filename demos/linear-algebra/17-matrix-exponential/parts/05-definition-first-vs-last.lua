-- DefinitionFirstVsLast: the textbook progression (definition, theorem,
-- proof, examples) against the discovery progression (specific problem,
-- general problems, helpful constructs, definition); then the two specific
-- problems, love and quantum mechanics.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Definitions come last', { source = 359 })
  scene:clear()
  -- Setup objects
  local top_title = m.Text('Textbook progression')
  local low_title = m.Text('Discovery progression')
  local top_prog = m.VGroup(m.TexText('Definition', { color = m.BLUE }), m.TexText('Theorem'), m.TexText('Proof'),
    m.TexText('Examples'))
  local low_prog = m.VGroup(m.TexText('Specific\\\\problem'), m.TexText('General\\\\problems'),
    m.TexText('Helpful\\\\constructs'), m.TexText('Definition', { color = m.BLUE }))
  local progs = m.VGroup(top_prog, low_prog)
  for _, progression in ipairs(progs.submobjects) do progression:arrange(m.RIGHT, 1.2) end
  progs:arrange(m.DOWN, 3)
  progs:set_width(m.FRAME_WIDTH - 2)
  for _, progression in ipairs(progs.submobjects) do
    local arrows = m.VGroup()
    for i = 1, 3 do
      arrows:add(m.Arrow(progression[i]:get_right(), progression[i + 1]:get_left()))
    end
    progression.arrows = arrows
  end
  local top_dots = m.Tex('\\dots', { font_size = 72 })
  top_dots:next_to(top_prog.arrows[1], m.RIGHT)
  local low_dots = top_dots:copy()
  low_dots:next_to(low_prog.arrows[3], m.LEFT)
  local top_rect = m.SurroundingRectangle(top_prog, { buff = m.MED_SMALL_BUFF, color = m.TEAL, stroke_width = 2 })
  top_title:next_to(top_rect, m.UP)
  top_title:set_color(m.TEAL)
  local low_rect = m.SurroundingRectangle(low_prog, { buff = m.MED_SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  low_title:next_to(low_rect, m.UP)
  low_title:set_color(m.YELLOW)
  local versus = m.Text('vs.')

  -- Show progressions
  scene:add(top_prog[1])
  scene:play(m.GrowArrow(top_prog.arrows[1]), m.FadeIn(top_dots, { shift = m.RIGHT * 0.2, lag_ratio = 0.1 }))
  scene:wait()
  local kw = { path_arc = -90 * m.DEGREES }
  scene:play(m.LaggedStart(m.TransformFromCopy(top_prog[1], low_prog[4], kw),
    m.TransformFromCopy(top_prog.arrows[1], low_prog.arrows[3], kw), m.TransformFromCopy(top_dots, low_dots, kw)),
    m.Write(versus))
  scene:wait()
  scene:play(m.ShowCreation(top_rect), m.FadeIn(top_title, { shift = m.UP * 0.25 }))
  scene:play(m.FadeOut(top_dots), m.FadeIn(top_prog[2]))
  for i = 2, 3 do
    scene:play(m.GrowArrow(top_prog.arrows[i]), m.FadeIn(top_prog[i + 1], { shift = m.RIGHT * 0.25 }))
  end
  scene:wait()

  scene:section('The discovery progression', { source = 371 })
  scene:play(m.ShowCreation(low_rect), m.FadeIn(low_title, { shift = m.UP * 0.25 }),
    versus:animate():move_to((low_title:get_top() + top_rect:get_bottom()) * 0.5))
  scene:wait()
  scene:play(m.FadeIn(low_prog[1]))
  scene:play(m.GrowArrow(low_prog.arrows[1]), m.FadeIn(low_prog[2], { shift = m.RIGHT * 0.25 }))
  scene:play(m.GrowArrow(low_prog.arrows[2]), m.FadeIn(low_prog[3], { shift = m.RIGHT * 0.25 }), m.FadeOut(low_dots))
  scene:wait()

  -- Highlight specific example
  scene:section('Love and quantum mechanics', { source = 389 })
  local full_rect = m.FullScreenRectangle({ fill_color = m.BLACK, fill_opacity = 0.75, stroke_width = 0 })
  local sp = low_prog[1]:copy()
  scene:add(full_rect, sp)
  scene:play(m.FadeIn(full_rect))
  scene:wait()

  -- Love and quantum
  local love = C.heart():set_height(1)
  local quantum = m.Tex('|\\psi\\rangle', { color = m.BLUE })
  quantum:set_height(1)
  local group = m.VGroup(quantum, love)
  group:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  group:next_to(sp, m.UP, m.MED_LARGE_BUFF)
  love:save_state()
  love:set_x(sp:get_x())
  scene:play(m.DrawBorderThenFill(love))
  scene:wait()
  scene:play(m.Restore(love), m.FadeIn(quantum, { shift = m.LEFT * 0.5 }))
  scene:wait()
  local opaque = full_rect:copy():set_fill(m.BLACK, 1)
  scene:play(love:animate():center():scale(1.5), m.FadeOut(quantum), m.FadeOut(sp), m.Transform(full_rect, opaque))
  scene:wait()
end
