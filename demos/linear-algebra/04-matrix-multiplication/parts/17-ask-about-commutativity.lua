-- AskAboutCommutativity: M1 M2 = M2 M1 ???
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Does order matter?', { source = 447 })
  scene:clear()
  local symbols = m.VGroup()
  for _, s in ipairs({ 'M_1', 'M_2', '=', 'M_2', 'M_1' }) do symbols:add(m.Tex(s)) end
  symbols:arrange(m.RIGHT, 0.15):scale(1.5)
  local l_m1, l_m2, eq, r_m2, r_m1 = symbols[1], symbols[2], symbols[3], symbols[4], symbols[5]
  m.VGroup(l_m1, r_m1):set_color(m.YELLOW)
  m.VGroup(l_m2, r_m2):set_color(m.PINK)
  local q_marks = m.TexText('???', { color = m.TEAL })
  q_marks:next_to(eq, m.UP)
  local neq = m.Tex('\\neq')
  neq:scale(1.5):move_to(eq)

  scene:play(m.Write(l_m1), m.Write(l_m2), m.Write(eq))
  -- manim's play(..., path_arc = -pi) arcs every animation; the library's
  -- play options don't carry path_arc, so each Transform gets it.
  scene:play(m.Transform(l_m1:copy(), r_m1, { path_arc = -math.pi }),
    m.Transform(l_m2:copy(), r_m2, { path_arc = -math.pi }), { run_time = 2 })
  scene:play(m.Write(q_marks))
  scene:wait()
  scene:play(m.Transform(m.VGroup(eq, q_marks), m.VGroup(neq), { lag_ratio = 0.5 }))
  scene:wait()
end
