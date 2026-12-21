-- The gradient as an operator: nabla f(x, y) is the vector of the partial
-- derivatives df/dx and df/dy, written on the board beside the graph.
--
-- The video writes this by hand next to the graph (ShowGradient in
-- _2017/gradient.py of github.com/3b1b/videos is a different, full-screen
-- take on the same formula and is not what this video shows), so the
-- part follows the video: the board's second line appears piece by piece.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  local B = C.B
  scene:section('The gradient operator', { source = 27 })
  scene:wait(4)
  -- 0:33, the upside-down triangle; 0:37, a vector-valued function of x, y.
  scene:play(m.Write(B.nabla, { run_time = 2 }))
  scene:wait(3)
  scene:play(m.Indicate(B.nabla, { run_time = 1.5 }))

  -- 0:43, its two components are the partial derivatives.
  scene:section('Components: the partial derivatives', { source = 43 })
  local entries = B.partials:get_entries()
  scene:play(m.Write(B.partials:get_brackets()))
  scene:wait(2)
  scene:play(m.Write(entries[1], { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Write(entries[2], { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Indicate(B.partials, { run_time = 1.5 }))
end
