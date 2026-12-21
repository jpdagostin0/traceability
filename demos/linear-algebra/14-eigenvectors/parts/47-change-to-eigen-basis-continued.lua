-- ChangeToEigenBasis, second half: the change of basis matrix and its inverse around A give a diagonal matrix, the eigenbasis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The change of basis matrix', { source = 905 })
  -- Waits below pace the steps to the video.
  scene:wait(3)
  scene:clear()
  scene:add(unpack(scene.saved_mobjects))
  local b1, b2 = scene.b1, scene.b2
  local to_fade = scene.to_fade
  for _, v in ipairs({ b1, b2 }) do
    v.coords = m.vector_coordinate_label(v)
    v.coords:set_color(v:get_color())
  end
  b1.coords:next_to(b1:get_end(), m.DR)
  b2.coords:next_to(b2:get_end(), m.LEFT)
  for _, v in ipairs({ b1, b2 }) do scene:play(m.Write(v.coords)) end
  scene:wait(3)
  local cob = C.matrix_of({ { 1, 0 }, { -1, 1 } }, { colors = false })
  cob:set_height(scene.matrix:get_height())
  cob:next_to(scene.matrix, m.RIGHT)
  local cob_mm = cob:get_mob_matrix()
  cob_mm[1][1]:set_color(b1:get_color()); cob_mm[2][1]:set_color(b1:get_color())
  cob_mm[1][2]:set_color(b2:get_color()); cob_mm[2][2]:set_color(b2:get_color())
  local brace = m.Brace(cob, m.DOWN)
  local brace_text = C.boxed(brace:get_text('Change of basis matrix'))
  brace_text:next_to(brace, m.DOWN, m.SMALL_BUFF, m.LEFT)
  local c1 = b1.coords:copy()
  local c2 = b2.coords:copy()
  scene:add(c1, c2)
  scene:play(m.Transform(c1:get_brackets(), cob:get_brackets()), m.Transform(c1:get_entries(), C.column(cob, 1)))
  scene:play(m.Transform(c2:get_entries(), C.column(cob, 2)), m.FadeOut(c2:get_brackets()))
  scene:remove(c1, c2)
  scene:add(cob)
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  for _, f in ipairs({ b1.coords, b2.coords, brace, brace_text }) do to_fade[#to_fade + 1] = f end
  scene:wait()

  scene:section('Sandwich the transformation', { source = 920 })
  local neg_1 = C.boxed(m.Tex('-1'))
  local inv_cob = cob:copy()
  local target = cob:copy()
  target:next_to(scene.matrix, m.LEFT, neg_1:get_width() + 2 * m.SMALL_BUFF)
  neg_1:next_to(target:get_corner(m.UR), m.RIGHT, 0.05)
  scene:play(m.Transform(inv_cob, target, { path_arc = -math.pi / 2 }), m.Write(neg_1))
  scene:wait(4)
  scene:add_foreground_mobject(cob, inv_cob, neg_1)
  local fades = {}
  for _, f in ipairs(to_fade) do fades[#fades + 1] = m.FadeOut(f) end
  scene:play(unpack(fades))
  scene:wait()
  -- The grid of the eigenbasis replaces the usual one.
  scene:play(m.FadeOut(scene.plane))
  scene:forget(scene.plane)
  local plane = m.NumberPlane({ x_range = { -14, 14, 1 }, y_range = { -14, 14, 1 },
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2 }, faded_line_ratio = 0 })
  plane:apply_matrix({ { 1, -1 }, { 0, 1 } })
  scene:add_transformable_mobject(plane)
  scene:remove(plane)
  scene:play(m.FadeIn(plane))
  local ghost = plane:copy():set_color(m.GREY):set_stroke(nil, 2)
  scene:add_background_mobject(ghost)
  scene:add(b1, b2)
  scene:wait(2)
  scene:apply_transposed_matrix(scene.t_matrix)

  scene:section('Diagonal in the eigenbasis', { source = 935 })
  local equals = C.boxed(m.Tex('=')):next_to(cob, m.RIGHT)
  local final = m.Matrix({ { 3, 0 }, { 0, 2 } })
  final:add_background_rectangle()
  local fmm = final:get_mob_matrix()
  fmm[1][1]:set_color(m.MAROON_B)
  fmm[2][2]:set_color(m.MAROON_B)
  final:next_to(equals, m.RIGHT)
  scene:wait(4)
  scene:play(m.Write(equals), m.Write(final))
  scene:add_foreground_mobject(equals, final)
  scene:wait()

  scene:section('An eigenbasis', { source = 955 })
  local eigenbasis = C.boxed(m.TexText('“Eigenbasis”'))
  eigenbasis:next_to(m.ORIGIN, m.DOWN)
  scene:wait(4.5)
  scene:play(m.Write(eigenbasis))
  scene:add_foreground_mobject(eigenbasis)
  scene:wait()

  -- ask_about_power
  scene:section('The 100th power', { source = 962 })
  local morty = m.Mortimer({ height = 2.2 })
  -- The stand-in faces left, so its bubble opens to the left: start further right.
  morty:to_edge(m.DOWN):shift(m.RIGHT * 3)
  local matrix_copy = scene.matrix:copy():scale(0.7)
  local hundred = m.Tex('100'):scale(0.7)
  hundred:next_to(matrix_copy:get_corner(m.UR), m.RIGHT)
  local compute = m.TexText('Compute')
  compute:next_to(matrix_copy, m.LEFT, m.MED_SMALL_BUFF)
  local words = m.VGroup(compute, matrix_copy, hundred)
  -- Sized like manim's 5 x 3 bubble, so the exponent stays inside it.
  local pad = m.Rectangle({ width = math.max(3.4, words:get_width() + 0.6),
    height = math.max(1.5, words:get_height() + 0.8), stroke_width = 0 }):move_to(words)
  local bubble = morty:get_bubble(m.VGroup(words, pad), { fill_opacity = 1 })
  scene:play(m.FadeIn(morty))
  morty:change_mode('speaking')
  scene:add_foreground_mobject(bubble.shape)
  scene:play(m.Create(bubble.shape), m.Write(words))
  scene:add_foreground_mobject(words)
  for _ = 1, 2 do
    scene:play(m.Blink(morty))
    scene:wait(2)
  end
end
