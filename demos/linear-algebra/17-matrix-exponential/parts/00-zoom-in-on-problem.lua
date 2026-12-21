-- ArnoldBookClip and ZoomInOnProblem: the old differential equations
-- textbook (a titled card stands in for the book clip and the page image),
-- its exercise "compute e^{At}" and the matrices it offers for A.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local F = require 'parts.phase_flow_scene'
local FLOW = { { -1, -1 }, { 1, 0 } }

return function(scene)
  scene:section('A textbook exercise', { source = 0 })
  scene:clear()
  -- ArnoldBookClip (an external animation of the book): a card.
  local book = C.clip_card('Differential equations textbook', 'an exercise on matrix exponents')
  scene:play(m.FadeIn(book))
  scene:wait(2)
  scene:play(m.FadeOut(book))

  -- Highlight problem
  scene:section('Compute e to the At', { source = 4 })
  local image = m.ImageMobject('Exercise page', { height = m.FRAME_HEIGHT, aspect = 0.75,
    caption = 'Compute the matrix $e^{At}$ if A has the form...' })
  image.label:set_opacity(0.4)
  -- At the page's foot: centred, it sat under "A =" and its matrices.
  image.label:move_to(m.vec(0, -3.35, 0))
  local prob_rect = m.Rectangle({ width = 3.25, height = 0.35, color = m.BLUE, stroke_width = 2 })
  prob_rect:move_to(m.vec(-2.5, -2.5, 0))
  local examples_rect = m.Rectangle({ width = 2.0, height = 0.8, color = m.YELLOW, stroke_width = 3 })
  examples_rect:move_to(m.vec(1.8, 2.8, 0))
  local dim = m.FullScreenRectangle({ fill_color = m.BLACK, fill_opacity = 0.6, stroke_width = 0 })
  scene:add(image)

  -- Write problem
  local problem = m.TexText('Compute the ', 'matrix', ' ', '$e^{At}$', '\\\\', 'if the ', 'matrix A', ' has the form...')
  problem:to_corner(m.UL)
  local prob_arrow = m.Arrow(prob_rect:get_center(), problem:get_bottom(), { color = m.BLUE })
  local mat_underline = m.Underline(problem[2]):set_color(m.YELLOW)
  scene:play(m.ShowCreation(prob_rect), m.FadeIn(dim), m.FadeTransform(prob_rect:copy(), problem), m.GrowArrow(prob_arrow))
  scene:wait()
  for _, part in ipairs({ problem[4], problem[7] }) do
    scene:play(m.FlashAround(part, { run_time = 2, time_width = 4 }))
    scene:wait()
  end
  scene:play(m.ShowCreation(mat_underline))
  scene:wait()
  scene:play(m.Uncreate(mat_underline))
  scene:wait()

  -- Show inputs
  scene:section('Matrices to plug in', { source = 18 })
  local examples_label = m.TexText('Various matrices to\\\\plug in for $A$', { font_size = 40 })
  examples_label:next_to(examples_rect, m.RIGHT)
  local lhs = m.Tex('A = ', { font_size = 96 })
  local matrices = {
    m.IntegerMatrix({ { 1, 0 }, { 0, 2 } }),
    m.IntegerMatrix({ { 0, 1 }, { 0, 0 } }),
    m.IntegerMatrix({ { 0, 1 }, { -1, 0 } }),
    m.IntegerMatrix({ { 0, 1, 0 }, { 0, 0, 1 }, { 0, 0, 0 } }),
  }
  local eq = m.VGroup(lhs, matrices[4])
  eq:arrange(m.RIGHT)
  eq:next_to(examples_rect, m.DOWN, m.LARGE_BUFF, m.LEFT)
  eq:shift_onto_screen()
  for _, matrix in ipairs(matrices) do matrix:move_to(matrices[4], m.LEFT) end
  scene:play(m.ShowCreation(examples_rect), m.FadeIn(examples_label), m.FadeIn(lhs), m.FadeIn(matrices[1]))
  scene:wait()
  for i = 1, 3 do
    scene:play(m.FadeTransform(matrices[i], matrices[i + 1]))
    scene:wait()
  end
  -- The video then previews a later scene (editing): the flow of
  -- [[-1, -1], [1, 0]] with e^{Mt} above it, from 0:27.6 to 0:37.
  scene:sync(27.6)
  F.play(scene, FLOW, 33 - 27.6, { inset = true })
end
