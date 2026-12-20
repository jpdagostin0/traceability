-- WorryAboutGenerality (_2019/diffyq/part3/wordy_scenes.py): the heat
-- equation is one member of the set of differential equations, but what
-- happens here (boundaries with their own rules, breaking things into
-- idealized pieces) are frequent themes.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'Frequent themes', 788)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  -- One Tex: it is arranged in a row (multi-part edges are not their ink's).
  local eq = H.tex('{\\partial T \\over \\partial {t}}({x}, {t}) = \\alpha \\cdot '
    .. '{\\partial^2 T \\over \\partial {x}^2}({x}, {t})', { display = true })
  local is_in = m.Tex('\\in'):scale(2)
  local words = m.TexText('Differential\\\\equations', { color = m.BLUE }):scale(1.5)
  local diffyq = m.VGroup(m.Brace(words, m.LEFT), words, m.Brace(words, m.RIGHT))
  local group = m.VGroup(eq, is_in, diffyq)
  group:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  group:set_width(math.min(group:get_width(), m.FRAME_WIDTH - 1))
  group:to_edge(m.UP)
  local arrow = m.Vector(m.DOWN, { stroke_width = 5 })
  arrow:next_to(eq, m.DOWN)
  local themes = m.TexText('Frequent themes'):scale(1.5)
  themes:next_to(arrow, m.DOWN)

  for i, mode in ipairs({ 'sad', 'tired', 'pleading' }) do staging:get_students()[i]:change_mode(mode) end
  staging.teacher:change_mode('raise_right_hand')
  scene:play(m.FadeInFromDown(eq))
  scene:play(m.Write(m.VGroup(is_in, diffyq)))
  scene:wait(2)
  for _, s in ipairs(staging:get_students()) do s:change_mode('pondering') end
  scene:play(m.Create(arrow))
  for _, s in ipairs(staging:get_students()) do s:change_mode('thinking') end
  staging.teacher:change_mode('happy')
  scene:play(m.FadeIn(themes, { shift = m.UP }))
  scene:wait(4)
end
