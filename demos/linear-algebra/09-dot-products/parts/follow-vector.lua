-- FollowVectorViaCoordinates: v = x i-hat + y j-hat, so L(v) = x L(i-hat) +
-- y L(j-hat); FollowVectorViaCoordinatesConcrete runs it for v = (4, 3) and
-- the transform taking i-hat to 1 and j-hat to -2.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.two-d-to-1d'

local F = {}

F.CONFIG = { t_matrix = { { 1, 0 }, { -2, 0 } }, v_coords = { 3, 3 }, written_v_coords = { 'x', 'y' },
  concrete = false }

-- get_scaling_anim_tuples: per basis vector, its label and a copy of the
-- array entry move beside the vector scaled by that coordinate.
local function scaling_steps(lts, s, labels, array, directions)
  local steps = {}
  local entries = array:get_entries()
  for i, basis in ipairs({ lts.i_hat, lts.j_hat }) do
    local scalar, label, entry = s.v_coords[i], labels[i], entries[i]
    basis:save_state()
    local scaled = m.Vector(basis:get_end() * scalar - basis:get_start() * (scalar - 1),
      { color = basis:get_color(), stroke_width = 6 })
    scaled:shift(basis:get_start() - scaled:get_start())
    local entry_target, label_target = entry:copy(), label:copy()
    local scaled_label = m.VGroup(entry_target, label_target)
    entry_target:next_to(label_target, m.LEFT)
    scaled_label:next_to(scaled, directions[i])
    steps[i] = { basis = basis, scaled = scaled, label = label, label_target = label_target,
      entry = entry, entry_target = entry_target }
  end
  return steps
end

local function play_step(scene, st)
  local entry_copy = st.entry:copy()
  scene:play(st.label:animate():move_to(st.label_target), m.Transform(entry_copy, st.entry_target),
    m.Transform(st.basis, st.scaled))
  return { st.label, entry_copy, st.basis }
end

function F.run(scene, cfg)
  local s = {}
  for k, v in pairs(F.CONFIG) do s[k] = v end
  for k, v in pairs(cfg or {}) do s[k] = v end
  local lts, number_line = P.setup(scene, { t_matrix = s.t_matrix })
  local v = m.Vector(s.v_coords, { color = m.YELLOW })
  local array = m.Matrix(s.concrete and s.v_coords or s.written_v_coords)
  array:get_entries():set_color_by_gradient(m.X_COLOR, m.Y_COLOR)
  array:add_background_rectangle()
  local v_label = C.row({ C.vec('v'), '=' })
  v_label[1]:set_color(m.YELLOW)
  v_label:next_to(v:get_end(), m.RIGHT)
  v_label:add_background_rectangle()
  array:next_to(v_label, m.RIGHT)

  local basis_labels = lts:get_basis_vector_labels({ direction = 'right' })
  local steps = scaling_steps(lts, s, { basis_labels[1], basis_labels[2] }, array, { m.DOWN, m.RIGHT })

  scene:play(m.Write(basis_labels[1]), m.Write(basis_labels[2]))
  scene:play(m.ShowCreation(v), m.Write(array), m.Write(v_label))
  lts:add_foreground_mobject(v_label, array)
  lts:add_vector(v, { animate = false })
  scene:wait()
  local to_fade = { basis_labels[1], basis_labels[2] }
  for i, st in ipairs(steps) do
    local movers = play_step(scene, st)
    to_fade[#to_fade + 1] = movers[1]
    to_fade[#to_fade + 1] = movers[2]
    if i == 2 then
      local anims = {}
      for _, mob in ipairs(movers) do anims[#anims + 1] = mob:animate():shift(m.RIGHT * s.v_coords[1]) end
      scene:play(unpack(anims))
    end
    scene:wait()
  end
  local anims = {}
  for _, mob in ipairs(to_fade) do anims[#anims + 1] = m.FadeOut(mob) end
  anims[#anims + 1] = m.Restore(lts.i_hat)
  anims[#anims + 1] = m.Restore(lts.j_hat)
  scene:play(unpack(anims))

  if s.sections and s.sections.transform then
    scene:section(s.sections.transform[1], { source = s.sections.transform[2] })
  end
  lts:apply_transposed_matrix(s.t_matrix)
  scene:play(m.Write(number_line:get_number_mobjects(), { run_time = 1 }))
  scene:play(lts.i_hat:animate():shift(m.UP * 0.5), lts.j_hat:animate():shift(m.DOWN))
  local new_labels
  if s.concrete then
    new_labels = { m.Tex(string.format('(%d)', s.t_matrix[1][1])), m.Tex(string.format('(%d)', s.t_matrix[2][1])) }
  else
    new_labels = { m.Tex('L(\\hat{\\imath})'), m.Tex('L(\\hat{\\jmath})') }
  end
  new_labels[1]:set_color(m.X_COLOR)
  new_labels[2]:set_color(m.Y_COLOR)
  new_labels[3] = m.Tex('L(' .. C.vec('v') .. ')'):set_color(m.YELLOW)
  for i, t in ipairs({ { lts.i_hat, m.UP }, { lts.j_hat, m.DOWN }, { v, m.UP } }) do
    new_labels[i]:next_to(t[1], t[2])
  end
  scene:play(m.Write(new_labels[1]), m.Write(new_labels[2]), m.Write(new_labels[3]))
  scene:wait()
  steps = scaling_steps(lts, s, new_labels, array, { m.UP, m.DOWN })
  local movers
  for _, st in ipairs(steps) do
    movers = play_step(scene, st)
    scene:wait()
  end
  local shift = m.RIGHT * lts.i_hat:get_end()[1]
  scene:play(m.VGroup(unpack(movers)):animate():shift(shift))
  scene:wait()
  if s.concrete then
    local final_label = m.Tex(tostring(math.floor(v:get_end()[1] + 0.5)))
    final_label:move_to(new_labels[3])
    final_label:set_color(new_labels[3]:get_color())
    scene:play(m.Transform(new_labels[3], final_label))
    scene:wait()
  end
end

return F
