-- TRangingFrom0To1 (_2019/diffyq/part4/complex_functions.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The input t sweeping from 0 to 1.
local m = require 'manim'
local IO = require 'parts.io'

return function(scene)
  scene:section('t from 0 to 1', { source = 851 })
  scene:clear()
  local rect, line = IO.input_space({ width = 6, height = 2 })
  line:stretch(0.9, 1)
  scene:add(rect, line)
  local input = m.ValueTracker(0)
  local tip, label = IO.input_tip(line, input)
  scene:add(tip, label)
  scene:play(m.ChangeValue(input, 1, { rate_func = m.linear }), { run_time = 7 })
end
