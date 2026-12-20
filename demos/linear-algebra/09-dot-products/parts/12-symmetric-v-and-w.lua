-- SymmetricVAndW: for vectors of equal length the two projections are
-- mirror images; doubling v breaks the symmetry but doubles the dot product
-- either way.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function show_doubling(scene, v, w)
  local scalar = 2
  local new_v = m.Vector(v:get_end() * scalar, { color = C.V_COLOR })
  new_v.label = m.VGroup(m.Tex('2'), v.label:copy())
  new_v.label:arrange(m.RIGHT, 0.05, { aligned_edge = m.DOWN })
  new_v.label:next_to(new_v:get_end(), m.DR)
  new_v.proj = m.Vector(v.proj:get_end() * scalar, { color = C.V_COLOR })
  new_v.proj:fade()
  new_v.proj_line = m.Line(new_v:get_end(), new_v.proj:get_end(), { color = m.GREY })

  local v_tex, w_tex = C.vec('v'), C.vec('w')
  local equation = C.row({ '(', '2', v_tex, ')', '\\cdot', w_tex, '=', '2(', v_tex, '\\cdot', w_tex, ')' })
  for _, i in ipairs({ 3, 9 }) do equation[i]:set_color(C.V_COLOR) end
  for _, i in ipairs({ 6, 11 }) do equation[i]:set_color(C.W_COLOR) end
  equation:next_to(m.ORIGIN, m.DOWN):to_edge(m.RIGHT)

  local words = m.TexText('Symmetry is broken')
  words:next_to(m.ORIGIN, m.LEFT)
  words:to_edge(m.UP)

  v:save_state()
  v.proj:save_state()
  v.proj_line:save_state()
  scene:play(m.Transform(v, new_v), m.ReplacementTransform(v.label, new_v.label), { run_time = 2 })
  v.proj:become(new_v.proj)
  v.proj_line:become(new_v.proj_line)

  scene:play(m.Write(words))
  scene:wait()

  local two_v_parts = m.VGroup(equation[2], equation[3])
  local rest = m.VGroup()
  for i = 1, 12 do if i ~= 2 and i ~= 3 then rest:add(equation[i]) end end
  local written = false
  for k, t in ipairs({ { false, w, 'Project w onto 2v', 190 }, { true, v, 'Project 2v onto w', 209 } }) do
    local full_v, projector = t[1], t[2]
    scene:section(t[3], { source = t[4] })
    scene:play(m.TransformFromCopy(projector, projector.proj), m.ShowCreation(projector.proj_line))
    scene:wait()
    if not written then
      scene:play(m.Write(rest), m.TransformFromCopy(new_v.label, two_v_parts))
      scene:wait()
      written = true
    end
    local anims = { m.Restore(v, { rate_func = m.there_and_back }) }
    if full_v then
      anims[#anims + 1] = m.Restore(v.proj, { rate_func = m.there_and_back })
      anims[#anims + 1] = m.Restore(v.proj_line, { rate_func = m.there_and_back })
    end
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
    scene:wait()
    scene:play(m.FadeOut(projector.proj), m.FadeOut(projector.proj_line))
  end
end

return function(scene)
  scene:section('Equal lengths: a mirror image', { source = 155 })
  C.vector_scene(scene)
  scene:lock_in_faded_grid()
  local v = m.Vector({ 3, 1 }, { color = C.V_COLOR })
  local w = m.Vector({ 1, 3 }, { color = C.W_COLOR })
  for _, t in ipairs({ { v, 'v' }, { w, 'w' } }) do
    local vect = t[1]
    vect.label = m.Tex(C.vec(t[2]))
    vect.label:set_color(vect:get_color())
    vect.label:next_to(vect:get_end(), m.DR)
  end
  for _, pair in ipairs({ { v, w }, { w, v } }) do
    local v1, v2 = pair[1], pair[2]
    v1.proj = C.get_vect_mob_projection(v1, v2)
    v1.proj_line = m.Line(v1:get_end(), v1.proj:get_end(), { color = m.GREY })
  end
  local mean_angle = (v:get_angle() + w:get_angle()) / 2
  local line_of_symmetry = m.DashedLine(m.LEFT * C.FRAME_X_RADIUS, m.RIGHT * C.FRAME_X_RADIUS)
  line_of_symmetry:rotate(mean_angle)
  local words = m.TexText('Line of symmetry')
  words:add_background_rectangle()
  words:next_to(m.ORIGIN, m.UL)
  words:rotate(mean_angle, { about_point = m.ORIGIN })

  for _, vect in ipairs({ v, w }) do
    scene:play(m.ShowCreation(vect))
    scene:play(m.Write(vect.label, { run_time = 1 }))
  end
  scene:wait()
  local angle = (v:get_angle() - w:get_angle()) / 2
  scene:play(m.Rotate(w, angle, { about_point = m.ORIGIN }), m.Rotate(v, -angle, { about_point = m.ORIGIN }),
    { rate_func = m.there_and_back, run_time = 2 })
  scene:wait()
  scene:play(m.ShowCreation(line_of_symmetry), m.Write(words, { run_time = 1 }))
  scene:wait(0.5)
  scene:play(m.Uncreate(words))
  for _, vect in ipairs({ w, v }) do
    scene:play(m.ShowCreation(vect.proj_line))
    scene:play(m.TransformFromCopy(vect, vect.proj))
    scene:wait()
  end
  scene:play(m.FadeOut(v.proj), m.FadeOut(v.proj_line), m.FadeOut(w.proj), m.FadeOut(w.proj_line))
  scene:section('Scaling v by two', { source = 177 })
  show_doubling(scene, v, w)
end
