-- The chapter's base classes: LinearCombinationScene (show_linear_combination)
-- and JenniferScene (Jennifer, You, her basis b1 = (2, 1), b2 = (-1, 1) and
-- her grid), plus get_small_bubble and the TeacherStudentsScene staging.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local J = {}

J.V_COLOR = m.YELLOW
J.B1, J.B2 = { 2, 1 }, { -1, 1 }
--- The change of basis matrix, rows first (columns are b1 and b2).
J.COB = { { 2, -1 }, { 1, 1 } }
--- The same, transposed as the 2016 code writes it (rows are b1 and b2).
J.T_COB = { { 2, 1 }, { -1, 1 } }

local CREATURE_Z, BUBBLE_Z = 60, 55

--- Jennifer (pink, lower left) and You (BLUE_E, lower right, facing left).
function J.jennifer()
  local c = m.PiCreature({ color = m.PINK, height = 2.4 }):to_corner(m.DL, 0.3)
  return c:set_z_index(CREATURE_Z)
end

function J.you()
  local c = m.PiCreature({ color = m.BLUE_E, height = 2.4, flip = true }):to_corner(m.DR, 0.3)
  return c:set_z_index(CREATURE_Z)
end

--- get_small_bubble: a thought bubble over `pi` with room for a column
--- vector; `J.add_content(bubble, mob)` puts a mobject in it.
function J.small_bubble(pi, opts)
  opts = opts or {}
  local holder = m.Rectangle({ width = opts.width or 1.9, height = opts.height or 1.6 })
  local left = pi:get_center()[1] < 0
  local b = m.SpeechBubble(holder, { kind = 'thought', fill_opacity = opts.fill_opacity or 0.8,
    direction = left and m.RIGHT or m.LEFT })
  -- Above the creature, kept in the frame (get_small_bubble).
  b:next_to(pi, m.UP, m.MED_SMALL_BUFF)
  b:shift_onto_screen()
  local shape = b.shape
  shape.content_center = holder:get_center()
  shape:set_z_index(BUBBLE_Z)
  return shape
end

--- bubble.add_content: centres `mob` in the bubble (in front of it).
function J.add_content(bubble, mob)
  mob:move_to(bubble.content_center)
  mob:set_z_index(BUBBLE_Z + 1)
  bubble.content = mob
  return mob
end

--- A Matrix whose entries sit on backings (add_background_to_entries).
function J.coords(entries, opts)
  local mat = m.Matrix(entries, opts)
  mat:add_background_to_entries()
  return mat
end

--- The scene's mobjects except `keep` (manim's `self.get_mobjects()` minus some).
function J.others(scene, keep)
  local skip = {}
  for _, mob in ipairs(keep or {}) do
    for _, f in ipairs(mob:get_family()) do skip[f] = true end
  end
  local out = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob.copy and not skip[mob] then out[#out + 1] = mob end
  end
  return out
end

--- FadeOut/FadeIn of each mobject of a list.
function J.each(anim, list)
  local out = {}
  for _, mob in ipairs(list) do out[#out + 1] = anim(mob) end
  return out
end

--- `a` followed by the members of the lists `...` (it.chain).
function J.chain(...)
  local out = {}
  for _, list in ipairs({ ... }) do
    for _, x in ipairs(list) do out[#out + 1] = x end
  end
  return out
end

--- LinearCombinationScene.setup: a LinearTransformationScene without the
--- background plane, i-hat and j-hat labelled. Returns the scene state `S`.
function J.linear_combination_scene(scene, opts)
  opts = opts or {}
  scene:setup_linear_transformation({
    include_background_plane = false,
    foreground_plane_kwargs = opts.foreground_plane_kwargs or {
      x_radius = m.FRAME_X_RADIUS, y_radius = m.FRAME_X_RADIUS, secondary_line_ratio = 1,
    },
  })
  local S = { scene = scene, plane = scene.plane, i_hat = scene.i_hat, j_hat = scene.j_hat }
  S.i_hat.label = scene:get_vector_label(S.i_hat, '\\hat{\\imath}', { direction = 'right' })
  S.j_hat.label = scene:get_vector_label(S.j_hat, '\\hat{\\jmath}', { direction = 'left' })
  return S
end

--- JenniferScene.setup: LinearCombinationScene with the plane and i-hat,
--- j-hat removed, Jennifer and You, b1 and b2 with labels, and
--- `jenny_plane` (the plane moved by the change of basis matrix).
function J.jennifer_scene(scene)
  local S = J.linear_combination_scene(scene)
  scene:remove(S.plane, S.i_hat, S.j_hat)
  S.jenny, S.you = J.jennifer(), J.you()
  S.b1 = m.Vector(J.B1, { color = m.X_COLOR })
  S.b2 = m.Vector(J.B2, { color = m.Y_COLOR })
  for i, v in ipairs({ S.b1, S.b2 }) do
    local label = m.Tex('\\vec{\\textbf{b}}_' .. i)
    label:scale(0.7)
    label:set_color(v:get_color())
    label:add_background_rectangle()
    v.label = label
  end
  S.b1.label:next_to(S.b1:get_end() * 0.4, m.UL, m.SMALL_BUFF / 2)
  S.b2.label:next_to(S.b2:get_end(), m.DL, m.SMALL_BUFF)
  S.basis_vectors = m.VGroup(S.b1, S.b2, S.b1.label, S.b2.label)
  S.jenny_plane = S.plane:copy()
  S.jenny_plane:apply_function(scene:get_transposed_matrix_transformation(J.T_COB))
  -- Both grids stay under the vectors, labels and creatures.
  S.plane:set_z_index(-1)
  S.jenny_plane:set_z_index(-1)
  return S
end

local function round_direction(p)
  -- np.round(rotate_vector(p, pi/2)): the side a label without one goes.
  return m.vec(math.floor(-p[2] + 0.5), math.floor(p[1] + 0.5), 0)
end

--- LinearCombinationScene.show_linear_combination: each basis vector is
--- scaled by its coordinate (the coordinate moving beside its label), the
--- second slides tip to tail onto the first, optionally the sum vector is
--- drawn, and (`revert_to_original`, true) everything goes back. Returns
--- the sum vector when `show_sum_vect`.
function J.show_linear_combination(S, numerical_coords, basis_vectors, coord_mobs, opts)
  opts = opts or {}
  local scene = S.scene
  local revert = opts.revert_to_original ~= false
  for _, basis in ipairs(basis_vectors) do
    if not basis.label then
      basis.label = m.VectorizedPoint()
      basis.label:next_to(basis:get_center(), round_direction(basis:get_end()))
    end
    basis:save_state()
    basis.label:save_state()
  end
  if not coord_mobs then
    coord_mobs = {}
    for i, n in ipairs(numerical_coords) do
      coord_mobs[i] = m.Tex(m.format_number(n))
      coord_mobs[i]:set_opacity(0)
      coord_mobs[i]:next_to(basis_vectors[i].label, m.LEFT)
    end
  end
  local last
  for i, basis in ipairs(basis_vectors) do
    local coord, scalar = coord_mobs[i], numerical_coords[i]
    basis.target = basis:copy():scale(scalar, { about_point = m.ORIGIN })
    basis.label.target = basis.label:copy()
    coord.target = coord:copy()
    local new_label = m.VGroup(coord.target, basis.label.target)
    new_label:arrange(m.RIGHT, m.MED_SMALL_BUFF, { aligned_edge = m.DOWN })
    new_label:move_to(basis.label, basis:get_center() - basis.label:get_center())
    new_label:shift(basis.target:get_center() - basis:get_center())
    coord.target:next_to(basis.label.target, m.LEFT)
    coord.target:set_opacity(1)
    coord.target:set_color(basis:get_color())
    scene:play(m.MoveToTarget(coord), m.MoveToTarget(basis), m.MoveToTarget(basis.label))
    scene:wait()
    last = { coord, basis, basis.label }
  end
  local shift = basis_vectors[1]:get_end()
  local shifts = {}
  for _, mob in ipairs(last) do shifts[#shifts + 1] = mob:animate():shift(shift) end
  scene:play(unpack(shifts))
  local sum_vect
  if opts.show_sum_vect then
    sum_vect = m.Vector(basis_vectors[2]:get_end(), { color = opts.sum_vect_color or J.V_COLOR })
    scene:play(m.ShowCreation(sum_vect))
  end
  scene:wait(2)
  if revert then
    local anims = {}
    for _, basis in ipairs(basis_vectors) do
      anims[#anims + 1] = m.Restore(basis)
      anims[#anims + 1] = m.Restore(basis.label)
    end
    for _, coord in ipairs(coord_mobs) do anims[#anims + 1] = m.FadeOut(coord) end
    if sum_vect then anims[#anims + 1] = m.FadeOut(sum_vect) end
    scene:play(unpack(anims))
  end
  return sum_vect, coord_mobs
end

--- A teacher and three students (TeacherStudentsScene) on a cleared scene.
function J.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

local blinks = 0
--- manim's random_blink(n), deterministic: the creatures take turns.
function J.random_blink(staging, n)
  local all = { staging:get_teacher() }
  for _, s in ipairs(staging:get_students()) do all[#all + 1] = s end
  for _ = 1, n or 1 do
    blinks = blinks + 1
    staging.scene:play(m.Blink(all[(blinks * 3) % #all + 1]))
    staging.scene:wait()
  end
end

local function box_point(x, toward)
  if not (type(x) == 'table' and x.get_center) then return m.vec(x[1], x[2], x[3] or 0) end
  local c = x:get_center()
  local d = toward - c
  local w, h = x:get_width() / 2, x:get_height() / 2
  local t = math.min(math.abs(d[1]) > 1e-9 and w / math.abs(d[1]) or math.huge,
    math.abs(d[2]) > 1e-9 and h / math.abs(d[2]) or math.huge, 1)
  return c + d * t
end

local function center_of(x)
  if type(x) == 'table' and x.get_center then return x:get_center() end
  return m.vec(x[1], x[2], x[3] or 0)
end

--- manim's Arrow(a, b) between mobjects (or points): from the edge of one
--- box to the edge of the other.
function J.arrow(a, b, opts)
  local ca, cb = center_of(a), center_of(b)
  return m.Arrow(box_point(a, cb), box_point(b, ca), opts)
end

--- Swap(a, b) / CyclicReplace: each moves to the other's place along an arc.
function J.swap(a, b, opts)
  opts = opts or {}
  local arc = opts.path_arc or math.pi / 2
  local ta = a:copy():move_to(b)
  local tb = b:copy():move_to(a)
  return m.Transform(a, ta, { path_arc = arc }), m.Transform(b, tb, { path_arc = arc })
end

return J
