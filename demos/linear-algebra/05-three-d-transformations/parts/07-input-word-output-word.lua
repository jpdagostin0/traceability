-- InputWordOutputWord: the words "Input", then "Output". The video
-- composites them over the 3D footage, beside the input vector and then
-- beside its output, so they are placed there (at the vectors' tips).
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Input and output', { source = 81 })
  scene:clear()
  S.three_d_camera(scene)
  local axes = S.axes()
  local input = { 1, 2, 1 }
  local output = {}
  for i = 1, 3 do
    output[i] = S.EXAMPLE[i][1] * input[1] + S.EXAMPLE[i][2] * input[2] + S.EXAMPLE[i][3] * input[3]
  end
  local v_in = m.Arrow3D(m.ORIGIN, input, { color = m.PINK })
  local v_out = m.Arrow3D(m.ORIGIN, output, { color = m.GREY_B })
  local in_word = m.TexText('Input'):move_to(m.vec(input[1], input[2], input[3]) * 1.35)
  local out_word = m.TexText('Output'):move_to(m.vec(output[1], output[2], output[3]) * 1.2)
  scene:add(axes, v_in, in_word)
  scene:wait(3)
  scene:remove(in_word)
  scene:add(v_out, out_word)
  scene:wait(3)
end
