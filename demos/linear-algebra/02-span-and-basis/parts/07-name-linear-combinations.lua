-- NameLinearCombinations: "Linear combination" of v and w, a v + b w with
-- arrows from the word "Scalars" to a and b, in the corner of the video
-- over ShowVaryingLinearCombinations.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('Linear combination', { source = 182 })
  scene:clear()
  local words = m.TexText('“Linear combination” of', ' $' .. C.v .. '$', ' and', ' $' .. C.w .. '$')
  words[2]:set_color(C.V_COLOR)
  words[4]:set_color(C.W_COLOR)
  words:set_width(m.FRAME_WIDTH - 1)
  words:to_edge(m.UP)

  local equation = m.Tex('a', C.v, '+', 'b', C.w)
  equation[2]:set_color(C.V_COLOR)
  equation[5]:set_color(C.W_COLOR)
  equation:scale(2)
  equation:next_to(words, m.DOWN, 1)

  local scalars_word = m.TexText('Scalars')
  scalars_word:scale(1.5)
  scalars_word:next_to(equation, m.DOWN, 2)
  local arrows = C.arrows_to_letters(scalars_word, equation, { 0.06, 0.62 })

  -- The video shows this scene shrunk into the upper left corner, over
  -- the linear combinations of v and w (ShowVaryingLinearCombinations,
  -- continued in 08-linear-combinations-draw-lines).
  local corner = m.vec(-m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2, 0)
  local scale = 0.43
  local box = m.Rectangle({ width = m.FRAME_WIDTH * scale, height = m.FRAME_HEIGHT * scale, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  box:move_to(corner, m.UL)
  m.VGroup(words, equation, scalars_word, arrows):scale(scale, { about_point = corner })
  -- A shrunk picture: its strokes thin with it.
  arrows:set_stroke(nil, 6 * scale)
  for _, mob in ipairs({ box, words, equation, scalars_word, arrows }) do mob:set_z_index(50) end
  scene.name_overlay = { box, words, equation, scalars_word, arrows }

  lincomb.construct(scene, {
    scalar_pairs = { { 1.5, 0.81 } },
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true, pair_run_time = 1, pair_wait = 0,
  })
  scene:add(box)
  scene:play(m.Write(words), m.Write(equation))
  scene:play(m.ShowCreation(arrows), m.Write(scalars_word))
  scene:wait(2)
end
