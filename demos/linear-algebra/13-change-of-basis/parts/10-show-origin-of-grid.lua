-- ShowOriginOfGrid: both grids share the origin, (0, 0), what any vector
-- scaled by zero becomes.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('A shared origin', { source = 233 })
  local S = J.jennifer_scene(scene)
  S.plane:fade(0.3)
  S.jenny_plane:fade(0.3)
  scene:add(S.jenny_plane)
  S.jenny_plane:save_state()

  local origin_word = m.TexText('Origin')
  origin_word:shift(m.RIGHT * 2 + m.UP * 2.5)
  origin_word:add_background_rectangle()
  local arrow = J.arrow(origin_word, m.ORIGIN, { color = m.RED })
  local origin_dot = m.Dot(m.ORIGIN, { radius = 0.1, color = m.RED })
  local coords = m.Matrix({ 0, 0 })
  coords:add_background_rectangle()
  coords:next_to(m.ORIGIN, m.DL)
  local vector = m.Vector({ 3, -2 }, { color = m.PINK })

  scene:play(m.Write(origin_word), m.ShowCreation(arrow))
  scene:play(m.ShowCreation(origin_dot))
  scene:wait()
  scene:play(m.Transform(S.jenny_plane, S.plane))
  scene:wait()
  scene:play(m.Write(coords))
  scene:wait()
  scene:play(m.FadeIn(vector))
  scene:wait()
  scene:play(m.Transform(vector, vector:copy():scale(0.001, { about_point = m.ORIGIN })))
  scene:remove(vector)
  scene:wait()
  scene:section('Different axes and spacing', { source = 243 })
  scene:play(m.Restore(S.jenny_plane))
  for _, vect in ipairs({ S.b1, S.b2 }) do
    scene:play(m.ShowCreation(vect), m.Write(vect.label))
  end
  scene:wait()
end
