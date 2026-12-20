-- JennyWatchesRotationWithMatrixAndVector: her matrix times her (1, 2)
-- gives (-1, 1), the rotated vector in her coordinates.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section("Jennifer's rotation matrix at work", { source = 704 })
  local S = J.jennifer_scene(scene)
  scene:add(S.jenny_plane:copy():fade(0.8))
  scene:add(S.jenny_plane, S.jenny, S.b1, S.b2)

  local matrix = m.Matrix({ { '1/3', '-2/3' }, { '5/3', '-1/3' } }, { h_buff = 1.8 })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:to_corner(m.UL)
  local vector_coords = { 1, 2 }
  local vector_array = m.Matrix(vector_coords)
  vector_array:set_color(m.YELLOW)
  vector_array:next_to(matrix, m.RIGHT)
  local result = m.Matrix({ -1, 1 })
  local equals = m.Tex('=')
  equals:next_to(vector_array, m.RIGHT)
  result:next_to(equals, m.RIGHT)
  for _, array in ipairs({ matrix, vector_array, result }) do array:add_background_rectangle() end

  local cob = J.COB
  local vector = m.Vector({ cob[1][1] * 1 + cob[1][2] * 2, cob[2][1] * 1 + cob[2][2] * 2 }, { color = J.V_COLOR })

  scene:add(matrix)
  scene:play(m.Write(vector_array))
  scene:play(m.ShowCreation(vector))
  scene:play(m.Blink(S.jenny))
  local anims = {}
  for _, mob in ipairs({ S.jenny_plane, S.b1, S.b2, vector }) do
    anims[#anims + 1] = m.Rotate(mob, math.pi / 2, { run_time = 3, about_point = m.ORIGIN })
  end
  scene:play(unpack(anims))
  scene:play(m.ApplyMethod(S.jenny, function(c) c:change_mode('pondering') end), m.Write(equals), m.Write(result))
  scene:play(m.Blink(S.jenny))
  scene:wait()
end
