-- DefineSpan: the span of v and w is the set of all their linear
-- combinations, a v + b w with a and b varying over all real numbers. The
-- video shows this scene at half size in the lower right quarter, over
-- AnimationUnderSpanDefinition (parts 13 and 14 keep it there).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('Span', { source = 241 })
  scene:clear()
  local definition = m.TexText('The', ' “span”', ' of', ' $' .. C.v .. '$', ' and', ' $' .. C.w .. '$',
    ' is the \\\\ set of all their', ' linear combinations.')
  definition[2]:set_color(m.PINK)
  definition[4]:set_color(C.V_COLOR)
  definition[6]:set_color(C.W_COLOR)
  definition[8]:set_color(m.YELLOW)
  definition:set_width(m.FRAME_WIDTH - 1)
  definition:to_edge(m.UP)

  local equation = m.Tex('a', C.v, '+', 'b', C.w)
  equation[2]:set_color(C.V_COLOR)
  equation[5]:set_color(C.W_COLOR)
  equation:scale(2)
  equation:next_to(definition, m.DOWN, 1)

  local vary_words = m.TexText('Let $a$ and $b$ vary \\\\ over all real numbers')
  vary_words:scale(1.5)
  vary_words:next_to(equation, m.DOWN, 1.2)
  local arrows = C.arrows_to_letters(vary_words, equation, { 0.06, 0.62 })

  -- The quarter of the frame the video shrinks this scene into.
  local quarter = m.Rectangle({ width = m.FRAME_WIDTH / 2, height = m.FRAME_HEIGHT / 2, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  local group = m.VGroup(definition, equation, vary_words, arrows)
  group:scale(0.5, { about_point = m.ORIGIN })
  -- A shrunk picture: its strokes thin with it.
  arrows:set_stroke(nil, 3)
  group:shift(m.vec(m.FRAME_WIDTH / 4, -m.FRAME_HEIGHT / 4, 0))
  quarter:move_to(m.vec(m.FRAME_WIDTH / 4, -m.FRAME_HEIGHT / 4, 0))
  for _, mob in ipairs({ quarter, definition, equation, vary_words, arrows }) do mob:set_z_index(50) end
  scene.span_overlay = { quarter, definition, equation, vary_words, arrows }

  scene:add(quarter)
  scene:play(m.Write(definition))
  scene:play(m.Write(equation))
  lincomb.construct(scene, {
    scalar_pairs = { { 0.7, 1.3 }, { -1, -1.44 }, { 0.93, 0.58 }, { -2, -0.5 } },
    leave_sum_vector_copies = true,
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true, pair_run_time = 1, pair_wait = 0,
  })
  scene:play(m.FadeIn(vary_words), m.ShowCreation(arrows))
end
