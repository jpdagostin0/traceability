-- ThreeDCrossProductExample with LabelingExampleVectors over it: v = 2
-- k-hat, w = 2 j-hat, their square has area 4, and by the right hand rule
-- v cross w = -4 i-hat (the 3D class is empty in the source; drawn in 3D
-- here, the labels fade in and out at the top as LabelingExampleVectors).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.three-d'

local V_TEX, W_TEX = C.vect_tex('v', 'w')

--- LabelingExampleVectors.fade_in_out, with the label fixed in the frame.
local function fade_in_out(scene, mob, ...)
  mob:to_edge(m.UP, 0.3)
  C.hud(mob)
  scene:play(m.FadeIn(mob), ...)
  scene:wait()
  scene:play(m.FadeOut(mob))
end

local function equation(lhs, column, color)
  local parts = {}
  for _, p in ipairs(lhs) do parts[#parts + 1] = p end
  parts[#parts + 1] = '=' .. C.column_tex(column)
  local eq = m.Tex(unpack(parts))
  eq:set_color(color)
  return eq
end

return function(scene)
  scene:section('Example: v = 2 k-hat', { source = 368 })
  T.space(scene, { theta = -35 * m.DEGREES, zoom = 0.8, focus = { 0, 0, 2.4 } })
  local v_arrow, v_label = T.vector({ 0, 0, 2 }, C.U_COLOR, V_TEX)
  local w_arrow, w_label = T.vector({ 0, 2, 0 }, C.W_COLOR, W_TEX)
  local c = T.cross({ 0, 0, 2 }, { 0, 2, 0 })
  local p_arrow, p_label = T.vector(c, C.P_COLOR, V_TEX .. '\\times' .. W_TEX)
  local square = C.parallelogram({ 0, 0, 2 }, { 0, 2, 0 }, { color = m.BLUE, opacity = 0.45 })
  scene:begin_ambient_camera_rotation(0.05)
  fade_in_out(scene, equation({ V_TEX }, { '0', '0', '2' }, C.U_COLOR), m.GrowArrow(v_arrow), m.FadeIn(v_label))
  scene:section('w = 2 j-hat', { source = 372 })
  fade_in_out(scene, equation({ W_TEX }, { '0', '2', '0' }, C.W_COLOR), m.GrowArrow(w_arrow), m.FadeIn(w_label))
  scene:section('A square of area 4', { source = 377 })
  local area_words = m.TexText('Area', '=4')
  area_words[1]:set_color(m.BLUE)
  scene:add(square, v_arrow, w_arrow)
  fade_in_out(scene, area_words, m.DrawBorderThenFill(square))
  scene:wait(3)
  scene:section('The right hand rule: negative x', { source = 389 })
  scene:play(m.GrowArrow(p_arrow, { run_time = 2 }), m.FadeIn(p_label))
  scene:wait(3)
  scene:section('v cross w = -4 i-hat', { source = 396 })
  fade_in_out(scene, equation({ V_TEX, '\\times', W_TEX }, { '-4', '0', '0' }, C.P_COLOR))
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
end
