-- WriteCrossProductProperties: v cross w = p is a vector, its length the
-- parallelogram's area, perpendicular to v and w; p grows out of the
-- parallelogram in the 3D shot.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.three-d'

local V_TEX, W_TEX, P_TEX = C.vect_tex('v', 'w', 'p')

return function(scene)
  scene:section('The cross product is a vector', { source = 327 })
  local cross_product = m.Tex(V_TEX, '\\times', W_TEX, '=', P_TEX)
  cross_product:set_color_by_tex(V_TEX, C.V_COLOR)
  cross_product:set_color_by_tex(W_TEX, C.W_COLOR)
  cross_product:set_color_by_tex(P_TEX, C.P_COLOR)
  cross_product:to_edge(m.UP, 0.3)
  local p_mob = m.Tex(P_TEX):set_color(C.P_COLOR):move_to(cross_product:get_right() + m.LEFT * 0.2)
  local brace = m.Brace(p_mob)
  brace:stretch(2, 1)
  local vector = brace:get_text('vector')
  vector:set_color(C.P_COLOR)
  local length_words = m.TexText('Length of', '$' .. P_TEX .. '$', '$=$', "(parallelogram's area)",
    { arg_separator = ' ' })
  length_words:set_color_by_tex('$' .. P_TEX .. '$', C.P_COLOR)
  length_words:set_color_by_tex("(parallelogram's area)", m.BLUE)
  length_words:set_width(m.FRAME_WIDTH / 2 - 0.5)
  length_words:next_to(m.VGroup(cross_product, vector), m.DOWN, m.MED_SMALL_BUFF)
  local perpendicular = m.TexText('Perpendicular to', '$' .. V_TEX .. '$', 'and', '$' .. W_TEX .. '$',
    { arg_separator = ' ' })
  perpendicular:set_color_by_tex('$' .. V_TEX .. '$', C.V_COLOR)
  perpendicular:set_color_by_tex('$' .. W_TEX .. '$', C.W_COLOR)
  perpendicular:set_width(m.FRAME_WIDTH / 2 - 1.5)
  perpendicular:next_to(length_words, m.DOWN, m.MED_SMALL_BUFF)
  local hud = m.VGroup(cross_product, brace, vector, length_words, perpendicular)
  local backing = m.BackgroundRectangle(hud)
  m.VGroup(backing, hud):fix_in_frame()

  local c = T.cross(C.ctx.v, C.ctx.w)
  local p_arrow, p_label = T.vector(c, C.P_COLOR, P_TEX)

  scene:play(m.FadeOut(C.ctx.area_words), m.FadeIn(backing), m.Write(cross_product))
  scene:play(m.GrowFromCenter(brace), m.Write(vector, { run_time = 1 }))
  scene:wait()
  scene:section('Its length is the area', { source = 331 })
  scene:play(m.GrowArrow(p_arrow, { run_time = 2 }), m.FadeIn(p_label))
  scene:play(m.Write(length_words, { run_time = 1 }))
  scene:wait()
  scene:section('Perpendicular to the parallelogram', { source = 337 })
  scene:play(m.Write(perpendicular))
  scene:wait()
  C.ctx.hud = m.VGroup(backing, hud)
  C.ctx.p, C.ctx.p_arrow, C.ctx.p_label = c, p_arrow, p_label
end
