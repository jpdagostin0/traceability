-- R2ToR2Wrapper with ExampleMultivariableFunction: a plane bent by
-- (x, y) -> (x + sin y, y + sin x), inside the wrapper's frame.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('R2 to R2', { source = 52.5 })
  scene:clear()
  local title = m.TexText('$\\mathbb{R}^2 \\rightarrow \\mathbb{R}^2$')
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = 6 })
  rect:next_to(title, m.DOWN)
  local c = rect:get_center()
  -- The LinearTransformationScene's plane, shrunk into the frame.
  local plane = m.NumberPlane({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 } })
  plane:add_coordinates()
  plane:scale(0.75, { about_point = m.ORIGIN })
  plane:shift(c)
  plane:prepare_for_nonlinear_transform()
  scene:add(plane, title)
  scene:play(m.Create(rect))
  local function example_function(p)
    local x, y = (p[1] - c[1]) / 0.75, (p[2] - c[2]) / 0.75
    return m.vec(c[1] + 0.75 * (x + math.sin(y)), c[2] + 0.75 * (y + math.sin(x)), 0)
  end
  scene:play(m.ApplyPointwiseFunction(example_function, plane, { run_time = 3 }))
  scene:wait(0.5)
end
