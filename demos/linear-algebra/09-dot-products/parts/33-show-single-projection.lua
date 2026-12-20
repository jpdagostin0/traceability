-- ShowSingleProjection: a vector (x, y) projected onto the tilted line;
-- u-hat lives in the input space.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unit-numberline'

return function(scene)
  scene:section('Two coordinates in, one number out', { source = 499 })
  local s = U.setup(scene, { animate_setup = false, tilt_angle = math.pi / 5 })
  local vector = m.Vector({ 5, -1 }, { color = m.MAROON_B })
  local proj = C.get_vect_mob_projection(vector, s.u_hat)
  local proj_line = m.DashedLine(vector:get_end(), proj:get_end(), { color = vector:get_color() })
  local coords = m.Matrix({ 'x', 'y' })
  coords:get_entries():set_color(vector:get_color())
  coords:add_background_rectangle()
  coords:next_to(vector:get_end(), m.RIGHT)
  local u_label = m.Tex('\\hat{\\textbf{u}}')
  u_label:next_to(s.u_hat:get_end(), m.UP)
  u_label:add_background_rectangle()
  scene:add(u_label)

  scene:play(m.ShowCreation(vector))
  scene:play(m.Write(coords))
  scene:wait()
  scene:play(m.ShowCreation(proj_line))
  scene:play(m.TransformFromCopy(vector, proj))
  scene:wait()
end
