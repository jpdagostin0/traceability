-- WhatHappensToOneSquareHappensToAll: grid squares of every size scale alike.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Every grid square scales alike', { source = 116 })
  scene:setup_linear_transformation()
  scene:add_unit_square()
  local pairs_ = {
    { m.RIGHT * 2 + m.UP, 1 },
    { m.LEFT * 3, 2 },
    { m.LEFT * 2 + m.DOWN, 0.5 },
    { m.RIGHT * 3.5 + m.UP * 2.5, 1.5 },
    { m.RIGHT + m.DOWN * 2, 0.25 },
    { m.LEFT * 3 + m.DOWN * 3, 1 },
  }
  local squares = m.VGroup()
  for _, pair in ipairs(pairs_) do
    local square = scene.square:copy()
    square:scale(pair[2])
    square:shift(pair[1])
    squares:add(square)
  end
  scene:play(m.FadeIn(squares, { lag_ratio = 0.5, run_time = 3 }))
  scene:add_transformable_mobject(squares)
  scene:apply_transposed_matrix({ { 1, -1 }, { 0.5, 1 } })
  scene:wait()
end
