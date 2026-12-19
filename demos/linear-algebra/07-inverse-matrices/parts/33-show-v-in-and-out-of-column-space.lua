-- ShowVInAndOutOfColumnSpace: v on the line: solutions; off it: none.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Lucky enough to be on the line', { source = 450 })
  C.linear_system(scene)
  local t_matrix = { { 2, 1 }, { -2, -1 } }
  local v_out = m.Vector({ 1, -1 })
  local v_in = m.Vector({ -4, -2 })
  v_out.words, v_out.words_color = 'No solution exists', m.RED
  v_in.words, v_in.words_color = 'Solutions exist', m.YELLOW
  scene:apply_transposed_matrix(t_matrix, { path_arc = 0 })
  scene:wait()
  for _, v in ipairs({ v_in, v_out }) do
    scene:add_vector(v)
    local words = m.TexText(v.words)
    words:set_color(v.words_color)
    words:next_to(v:get_end(), m.DR)
    words:add_background_rectangle()
    scene:play(m.Write(words), { run_time = 2 })
  end
  scene:wait()
end
