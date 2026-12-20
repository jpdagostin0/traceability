-- Introduce3DSystem with MysteryInputLabel: three equations in x, y, z as a
-- 3x3 matrix times the mystery input.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.system'

return function(scene)
  scene:section('Three dimensions', { source = 647 })
  local st = S.new(scene, {
    matrix = { { 3, 2, -7 }, { 1, 2, -4 }, { 4, 0, 1 } }, output_vect = { 4, 2, 5 },
    compare_to_big_system = false, transition_to_geometric_view = false,
  })
  S.remove_grid(st)
  S.introduce_system(st)
  S.from_system_to_matrix(st)
  local input = st.matrix_system.input_vect_mob
  local brace = m.Brace(input, m.DOWN)
  local text = m.TexText('Mystery input')
  text:next_to(brace, m.DOWN, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace), m.Write(text))
  scene:wait()
end
