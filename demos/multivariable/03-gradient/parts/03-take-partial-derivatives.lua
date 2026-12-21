-- Taking the partial derivatives of f(x, y) = x^2 + y^2 on the board:
-- d/dx treats y as a constant (2x), d/dy treats x as one (2y), written as
-- the vector (2x, 2y) under the vector of partials.
--
-- The video does this by hand beside the graph; the full-screen
-- TakePartialDerivatives of _2017/gradient.py (github.com/3b1b/videos)
-- belongs to another lesson, so this part follows the video's board.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  local B = C.B
  local partials = B.partials:get_entries()
  local result = B.result:get_entries()

  scene:section('Taking the partial derivatives', { source = 58 })
  scene:play(m.Write(B.eq), m.Write(B.result:get_brackets()))

  -- d/dx: x^2 is the variable, its derivative 2x.
  scene:section('d/dx: x is the variable', { source = 61 })
  scene:play(m.Indicate(partials[1], { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Indicate(B.f[2], { color = m.WHITE, run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.TransformFromCopy(B.f[2], result[1], { run_time = 1.5 }))
  scene:wait(3)

  -- y^2 is a constant: its derivative is 0.
  scene:section('y is a constant: 0', { source = 75 })
  scene:play(m.Indicate(B.f[4], { color = m.WHITE, run_time = 1.5 }))
  scene:wait(3)

  -- d/dy: the roles reverse.
  scene:section('d/dy: things reverse', { source = 82 })
  scene:play(m.Indicate(partials[2], { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Indicate(B.f[2], { color = m.WHITE, run_time = 1.5 }))

  -- y^2 is the variable: 2y.
  scene:section('y is the variable: 2y', { source = 90 })
  scene:play(m.Indicate(B.f[4], { color = m.WHITE, run_time = 1 }))
  scene:play(m.TransformFromCopy(B.f[4], result[2], { run_time = 1.5 }))
  scene:wait(1)
end
