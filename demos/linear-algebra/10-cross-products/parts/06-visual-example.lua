-- VisualExample: v = (3, 1), w = (1, -2) span a parallelogram of area 7;
-- v is on the left of w, so v cross w = -7.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.simple-define'

return function(scene)
  scene:section('An example: area 7', { source = 121 })
  scene:clear()
  local st = S.new(scene, { v_coords = { 3, 1 }, w_coords = { 1, -2 } })
  S.add_vectors(st)
  S.show_area(st)
  S.write_area_words(st)

  local result = st.v_coords[1] * st.w_coords[2] - st.v_coords[2] * st.w_coords[1]
  local val = m.Tex(tostring(math.abs(result))):scale(2)
  val:move_to(st.square:get_center())
  local arc = C.get_arc(st.v, st.w, 1)
  arc:set_color(m.RED)
  local minus = m.Tex('-'):set_color(m.RED)
  minus:scale(1.5)
  minus:move_to(st.area_words, m.LEFT)

  scene:play(m.Write(val))
  scene:wait()
  scene:play(m.Create(arc))
  scene:wait()
  scene:play(m.FadeOut(st.area_words))
  -- The arc shrinks into the minus sign (a Transform of the tipped arc into
  -- the glyph smears it into a bar).
  scene:play(m.FadeOut(arc), m.GrowFromPoint(minus, arc:get_center()), val:animate():next_to(minus, m.RIGHT))
  scene:wait()
end
