-- ShowQualitativeDotProductValues: w turns away from v; v . w goes from
-- positive (similar directions) to zero (perpendicular) to negative
-- (opposing directions).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local Q = {}

function Q.run(scene)
  C.vector_scene(scene)
  scene:lock_in_faded_grid()
  local ineq = C.row({ C.vec('v'), '\\cdot', C.vec('w'), '>', '0' })
  local v_sym, w_sym, comp = ineq[1], ineq[3], ineq[4]
  ineq:to_edge(m.UP)
  ineq:add_background_rectangle()
  comp:set_color(m.GREEN)
  local equals = m.Tex('='):set_color(m.PINK):move_to(comp)
  local less_than = m.Tex('<'):set_color(m.RED):move_to(comp)
  v_sym:set_color(C.V_COLOR)
  w_sym:set_color(C.W_COLOR)
  local words = {}
  for i, t in ipairs({ { 'Similar directions', comp, m.GREEN }, { 'Perpendicular', equals, m.PINK },
    { 'Opposing directions', less_than, m.RED } }) do
    local word = m.TexText(t[1])
    word:set_color(t[3])
    word:add_background_rectangle()
    word:next_to(ineq, m.DOWN, m.MED_SMALL_BUFF)
    words[i] = word
  end

  local v = m.Vector({ 1.5, 1.5 }, { color = C.V_COLOR })
  local w = m.Vector({ 2, 2 }, { color = C.W_COLOR })
  w:rotate(-math.pi / 6, { about_point = m.ORIGIN })
  local v_end, w_end = v:get_end(), w:get_end()
  local shadow_end = v_end * (C.dot(v_end, w_end) / C.dot(v_end, v_end))
  local shadow = m.Vector(shadow_end, { color = m.MAROON_E })
  local shadow_zero = m.Vector(shadow_end * 0.001, { color = m.MAROON_E })
  local shadow_opposite = m.Vector(shadow_end * -1, { color = m.MAROON_E })
  local line = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE })
  line:scale(C.FRAME_X_RADIUS)
  line:rotate(v:get_angle())
  local proj_line = m.Line(w_end, shadow_end, { color = m.GREY })

  local word = words[1]
  scene:add(ineq)
  for _, mob in ipairs({ v, w, line, proj_line }) do
    scene:play(m.ShowCreation(mob))
  end
  scene:play(m.TransformFromCopy(w, shadow))
  scene:play(m.FadeOut(proj_line))

  scene:play(m.Write(word, { run_time = 1 }))
  scene:wait()
  scene:play(m.Rotate(w, -math.pi / 3, { about_point = m.ORIGIN }), m.Transform(shadow, shadow_zero))
  scene:play(m.Transform(comp, equals), m.Transform(word, words[2]))
  scene:wait()
  scene:play(m.Rotate(w, -math.pi / 3, { about_point = m.ORIGIN }), m.Transform(shadow, shadow_opposite))
  scene:play(m.Transform(comp, less_than), m.Transform(word, words[3]))
  scene:wait()
end

return Q
