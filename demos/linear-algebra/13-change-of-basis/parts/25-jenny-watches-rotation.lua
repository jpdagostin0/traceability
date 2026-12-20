-- JennyWatchesRotation: how would Jennifer write the same rotation?
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('The rotation, as Jennifer sees it', { source = 590 })
  local S = J.jennifer_scene(scene)
  local jenny = S.jenny
  scene:add(S.jenny_plane:copy():fade())
  scene:add(S.jenny_plane)
  scene:add(jenny)
  for _, vect in ipairs({ S.b1, S.b2 }) do scene:add_vector(vect) end

  local matrix = m.Matrix({ { '?', '?' }, { '?', '?' } })
  matrix:get_entries():set_color_by_gradient(m.X_COLOR, m.Y_COLOR)
  jenny.bubble = J.small_bubble(jenny)
  J.add_content(jenny.bubble, matrix)
  matrix:scale(0.8)

  scene:play(m.ApplyMethod(jenny, function(c) c:change_mode('sassy') end),
    m.ShowCreation(jenny.bubble), m.Write(matrix))
  local anims = {}
  for _, mob in ipairs({ S.jenny_plane, S.b1, S.b2 }) do
    anims[#anims + 1] = m.Rotate(mob, math.pi / 2, { run_time = 3, about_point = m.ORIGIN })
  end
  scene:play(unpack(anims))
  scene:play(m.ApplyMethod(jenny, function(c) c:change_mode('pondering') end))
  scene:play(m.Blink(jenny))
  scene:wait()
end
