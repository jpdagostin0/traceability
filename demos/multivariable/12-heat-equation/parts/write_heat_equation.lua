-- WriteHeatEquation (_2019/diffyq/part2/wordy_scenes.py): the title and the
-- one-dimensional heat equation; boxes around its two sides, the 2s
-- outlined, "To be explained shortly...", the partial symbols outlined, and
-- the title turns into "Partial Differential Equation". The video shows it
-- twice: up to the note at 1:11, the whole of it at 6:52.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, name, source, whole)
  C.start(scene, name, source)
  local title = m.TexText('The Heat Equation')
  title:to_edge(m.UP)
  local equation = C.d1_equation()
  equation:next_to(title, m.DOWN)
  local dt_rect = m.SurroundingRectangle(equation[1], { color = m.YELLOW, stroke_width = 2 })
  local dx_rect = m.SurroundingRectangle(equation[4], { color = m.GREEN, stroke_width = 2 })
  local to_be_explained = m.TexText('To be explained shortly...', { font_size = 34 })
  to_be_explained:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)
  local pde = m.TexText('Partial Differential Equation')
  pde:move_to(title)

  scene:play(m.FadeIn(title, { shift = m.DOWN * 0.5 }), m.FadeIn(equation, { shift = m.UP * 0.5 }))
  scene:wait()
  scene:play(m.Create(dt_rect))
  scene:wait()
  scene:play(m.TransformFromCopy(dt_rect, dx_rect))
  -- The 2s of the second derivative are outlined.
  scene:play(C.flash_around(equation[4], { stroke_width = 2 }))
  scene:wait()
  scene:play(m.Write(to_be_explained, { run_time = 1 }))
  if not whole then
    scene:wait()
    return
  end
  scene:wait(2)
  local dels = m.VGroup(
    m.SurroundingRectangle(equation[1], { color = m.YELLOW, stroke_width = 2, buff = 0.02 }),
    m.SurroundingRectangle(equation[4], { color = m.YELLOW, stroke_width = 2, buff = 0.02 }))
  scene:play(m.ShowCreationThenDestruction(dels, { lag_ratio = 0.1 }))
  scene:play(m.FadeOut(title, { shift = m.UP }), m.FadeIn(pde, { shift = m.DOWN }), m.FadeOut(dt_rect),
    m.FadeOut(dx_rect), m.FadeOut(to_be_explained))
  scene:wait()
end
