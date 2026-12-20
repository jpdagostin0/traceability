-- IntegrateByParts (derivatives.py), first part: explanation two, the
-- textbook one: the definition of L{f'(t)} and integration by parts, which
-- lead to s times F(s) minus f(0).
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Explanation two: integration by parts', 1225)
  local ibp_rule = m.VGroup(m.Text('Integration by parts: '),
    m.Tex('\\int {\\textcolor{' .. C.hex(m.PINK) .. '}{u}}\\, d{\\textcolor{' .. C.hex(m.RED) .. '}{v}} = ' ..
      '{\\textcolor{' .. C.hex(m.PINK) .. '}{u}}{\\textcolor{' .. C.hex(m.RED) .. '}{v}} - \\int ' ..
      '{\\textcolor{' .. C.hex(m.RED) .. '}{v}}\\, d{\\textcolor{' .. C.hex(m.PINK) .. '}{u}}', { display = true }))
  ibp_rule:arrange(m.RIGHT, 0.5):to_edge(m.UP, 0.5)
  local lines = m.VGroup(
    C.dtex("\\mathcal{L}\\big\\{f'(@t)\\big\\}", " = \\int_0^\\infty f'(@t) e^{-@s@t} d@t"),
    C.dtex('= \\Big[f(@t) e^{-@s@t} \\Big]_0^\\infty - \\int_0^\\infty f(@t) (-@s) e^{-@s@t} d@t'),
    C.dtex('= -f(0) + @s \\int_0^\\infty f(@t) e^{-@s@t} d@t'),
    C.dtex('=', ' @s', ' \\mathcal{L}\\big\\{f(@t)\\big\\}', ' -f(0)'))
  lines:arrange(m.DOWN, nil, { aligned_edge = m.LEFT })
  -- Lines 2-4 start under line 1's `=` (a part's box is the whole line's,
  -- so measure the left side alone; a thick space precedes the `=`).
  local lhs_width = C.dtex("\\mathcal{L}\\big\\{f'(@t)\\big\\}"):get_width()
  local eq_x = lines[1]:get_left()[1] + lhs_width + 0.14
  for i = 2, 4 do lines[i]:align_to(m.vec(eq_x, 0, 0), m.LEFT) end
  lines:next_to(ibp_rule, m.DOWN, m.LARGE_BUFF, m.LEFT)
  lines:shift_onto_screen()

  -- Show Definition
  local definition = lines[1]
  definition:save_state()
  definition:set_height(1.6):center()
  local brace = m.Brace(definition[2], m.UP)
  local def_words = m.Text('Definition', { font_size = 60 }):next_to(brace, m.UP)
  scene:add(definition[1])
  scene:wait()
  scene:play(m.LaggedStart(m.GrowFromCenter(brace), m.FadeIn(def_words, { shift = m.UP * 0.5 }),
    m.Write(definition[2], { lag_ratio = 0.1 }), { lag_ratio = 0.2 }))
  scene:wait()
  scene:play(m.LaggedStart(m.FadeOut(brace), m.FadeOut(def_words), m.FadeIn(ibp_rule, { lag_ratio = 0.1 }),
    { lag_ratio = 0.2 }))
  scene:wait()

  -- Show remaining lines
  scene:section('A short derivation', { source = 1238 })
  scene:play(m.Restore(definition))
  -- A FadeTransform from the rule dragged it across line 1; fade the line in
  -- under it while the rule flashes.
  scene:play(m.FadeIn(lines[2], { shift = m.DOWN * 0.5 }),
    m.ShowCreationThenDestruction(m.SurroundingRectangle(ibp_rule[2], { color = m.YELLOW, stroke_width = 2 }), { run_time = 1 }))
  scene:wait()
  for i = 3, 4 do
    scene:play(m.FadeIn(lines[i], { shift = m.DOWN * 0.5 }))
    scene:wait()
  end
  C.saved.ibp_lines = lines
  C.save('ibp', scene)
end
