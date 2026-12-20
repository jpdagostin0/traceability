-- JennysGrid: Jennifer's own grid, just as made up, and (1.5, -3) in it.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section("Jennifer's grid", { source = 221 })
  local S = J.jennifer_scene(scene)
  local jenny = S.jenny
  scene:add(jenny)
  jenny:shift(m.RIGHT * 3)
  local bubble = jenny:get_bubble(m.TexText('This grid is also \\\\ just a construct'))
  local coords = { 1.5, -3 }
  local coords_mob = m.Matrix(coords)
  coords_mob:add_background_to_entries()
  coords_mob:move_to(bubble.content)
  bubble:set_z_index(55)
  coords_mob:set_z_index(56)

  for _, vect in ipairs({ S.b1, S.b2 }) do
    scene:play(m.ShowCreation(vect), m.Write(vect.label))
  end
  scene:wait()
  scene:play(m.ShowCreation(S.jenny_plane, { run_time = 3, lag_ratio = 0.5 }),
    m.ApplyMethod(jenny, function(c) c:change_mode('speaking'):look_at(m.ORIGIN) end),
    m.ShowCreation(bubble.shape), m.Write(bubble.content))
  scene:play(m.Blink(jenny))
  scene:play(m.FadeOut(bubble.content), m.FadeIn(coords_mob))
  J.show_linear_combination(S, coords, { S.b1, S.b2 }, coords_mob:get_entries():copy().submobjects,
    { show_sum_vect = true })
end
