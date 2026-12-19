-- MultiplyToIdentity: A inverse times A is the transformation that does nothing.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Inverse times A', { source = 284 })
  scene:setup_linear_transformation()
  -- LinearTransformationScene's default t_matrix.
  local t_matrix = { { 3, 0 }, { 1, 2 } }
  local lhs = C.row({ 'A^{-1}', 'A', '=' })
  lhs:scale(1.5)
  local A_inv, A, eq = lhs[1], lhs[2], lhs[3]
  local identity = m.Matrix({ { 1, 0 }, { 0, 1 } })
  identity:set_column_colors(C.X, C.Y)
  identity:next_to(eq, m.RIGHT)
  m.VGroup(lhs, identity):center():to_corner(m.UR)
  for _, mob in ipairs({ A, A_inv, eq }) do mob:add_background_rectangle() end
  local background = m.BackgroundRectangle(identity)
  local cols = identity:get_columns()

  A.label_text = 'Transformation'
  A_inv.label_text = 'Inverse transformation'
  local product = m.VGroup(A_inv, A)
  product.label_text = 'Matrix multiplication'
  identity.label_text = 'The transformation \\\\ that does nothing'
  for _, mob in ipairs({ A, A_inv, product, identity }) do
    mob.brace = m.Brace(mob)
    mob.label = m.TexText(mob.label_text)
    mob.label:next_to(mob.brace, m.DOWN, m.SMALL_BUFF)
    mob.label:shift_onto_screen()
    mob.label:add_background_rectangle()
  end

  scene:add_foreground_mobject(A, A_inv)
  local brace, label = A.brace, A.label
  scene:play(m.GrowFromCenter(brace), m.Write(label), { run_time = 1 })
  scene:add_foreground_mobject(brace, label)
  scene:apply_transposed_matrix(t_matrix)
  scene:play(m.Transform(brace, A_inv.brace), m.Transform(label, A_inv.label))
  scene:apply_inverse_transpose(t_matrix)
  scene:wait()
  scene:play(m.Transform(brace, product.brace), m.Transform(label, product.label))
  scene:wait()
  scene:section('The identity', { source = 308 })
  scene:add_foreground_mobject(background)
  scene:play(m.FadeIn(background), m.Write(identity:get_brackets()), m.Write(eq),
    m.Transform(brace, identity.brace), m.Transform(label, identity.label))
  scene:add_foreground_mobject(identity:get_brackets())
  scene:wait()
  scene:play(m.Write(cols[1]))
  scene:add_foreground_mobject(cols[1])
  scene:wait()
  scene:play(m.Write(cols[2]))
  scene:add_foreground_mobject(cols[2])
  scene:wait()
end
