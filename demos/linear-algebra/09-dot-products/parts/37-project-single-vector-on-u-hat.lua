-- ProjectSingleVectorOnUHat: projecting v onto the line is v . u-hat.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unit-numberline'

return function(scene)
  scene:section('Dot product with a unit vector', { source = 619 })
  local s = U.setup(scene, { animate_setup = false })
  local v = m.Vector({ -3, 1 }, { color = m.PINK })
  local proj = C.get_vect_mob_projection(v, s.u_hat)
  local proj_line = m.DashedLine(v:get_end(), proj:get_end(), { color = v:get_color() })
  local v_tex, u_tex = C.vec('v'), '\\hat{\\textbf{u}}'
  local label = m.Tex(v_tex)
  label:set_color(v:get_color())
  label:next_to(v:get_end(), m.LEFT)
  local dot_product = C.row({ v_tex, '\\cdot', u_tex })
  dot_product[1]:set_color(v:get_color())
  dot_product[3]:set_color(s.u_hat:get_color())
  dot_product:next_to(m.ORIGIN, m.UP, m.MED_SMALL_BUFF)
  dot_product:rotate(s.tilt_angle, { about_point = m.ORIGIN })
  dot_product:shift(proj:get_end())
  dot_product:add_background_rectangle()
  label:add_background_rectangle()

  scene:play(m.ShowCreation(v), m.Write(label))
  scene:wait()
  scene:play(m.ShowCreation(proj_line), m.TransformFromCopy(v, proj))
  scene:wait()
  scene:play(m.FadeOut(v), m.FadeOut(proj_line), m.FadeOut(label), m.Write(dot_product))
  scene:wait()
end
