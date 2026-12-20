-- SetupSimpleSystemOfEquations as a helper: its CONFIG as defaults and one
-- function per method, taking a state table. ThinkOfPuzzleAsLinearCombination
-- and LookAtDotProducts replay it (skipping) to start where it ends.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

-- A fixed draw of the 7x7 system's random integers.
local BIG = {
  { 3, 2, -5, 7, 1, -8, 4 }, { -1, 2, 6, -3, 9, 2, -7 }, { 5, -6, 1, 8, -2, 3, 6 },
  { -4, 7, -9, 2, 5, -1, 3 }, { 8, -3, 4, -6, 1, 7, -2 }, { 2, 9, -7, 5, -8, 4, 1 },
  { -6, 1, 3, -2, 7, -5, 9 },
}
local BIG_OUT = { -4, -2, 7, -3, 5, 8, -6 }

--- The state of one run: `opts` over SetupSimpleSystemOfEquations' CONFIG.
function S.new(scene, opts)
  local st = {
    scene = scene, matrix = C.MATRIX, output_vect = C.OUTPUT,
    quit_before_final_transformation = false, array_scale_factor = 0.75,
    compare_to_big_system = true, transition_to_geometric_view = true,
  }
  for k, v in pairs(opts or {}) do st[k] = v end
  return st
end

--- construct(): the whole class.
function S.construct(st)
  S.remove_grid(st)
  S.introduce_system(st)
  S.from_system_to_matrix(st)
  S.show_geometry(st)
end

function S.remove_grid(st)
  st.scene:setup_linear_transformation()
  st.scene:clear()
end

function S.introduce_system(st)
  local scene = st.scene
  local system = C.get_system(st.matrix, st.output_vect)
  st.system = system
  local dim = #st.matrix

  local unknown_circles = m.VGroup()
  for _, term in ipairs(system.unknowns.submobjects) do
    local circle = m.Circle({ color = m.YELLOW, stroke_width = 2 })
    circle:replace(term, 2)
    circle:scale(1.5)
    circle:save_state()
    circle:scale(5)
    circle:fade(1)
    unknown_circles:add(circle)
  end
  local row_rects = m.VGroup()
  for _, row in ipairs(system.submobjects) do
    row_rects:add(m.SurroundingRectangle(row, { color = m.BLUE, stroke_width = 2 }))
  end

  scene:add(system)
  scene:wait()
  local restores = {}
  for _, c in ipairs(unknown_circles.submobjects) do restores[#restores + 1] = m.Restore(c) end
  restores[#restores + 1] = { lag_ratio = 0.7 }
  scene:play(m.LaggedStart(unpack(restores)))
  scene:play(m.FadeOut(unknown_circles))
  scene:play(m.LaggedStartMap(m.ShowCreation, row_rects, { run_time = 1, lag_ratio = 0.8 }))
  scene:play(m.FadeOut(row_rects))
  scene:wait()
  if st.compare_to_big_system then
    if st.section then scene:section('Larger systems', { source = 96 }) end
    local big_system = C.get_system(BIG, BIG_OUT)
    big_system:set_width(m.FRAME_WIDTH - 1)
    -- Where the two-unknown corner sits in the big system.
    scene:remove(system)
    scene:play(m.ReplacementTransform(system:copy(), big_system))
    scene:wait(2)
    local cutoff = 3 * dim - 1
    local anims = {}
    for i, big_row in ipairs(big_system.submobjects) do
      local n = #big_row.submobjects
      for k = 1, n do
        local piece = big_row[k]
        if i <= dim and k <= cutoff then
          anims[#anims + 1] = m.ReplacementTransform(piece, system[i][k])
        elseif i <= dim and k >= n - 1 then
          anims[#anims + 1] = m.ReplacementTransform(piece, system[i][k - n + #system[i].submobjects])
        else
          anims[#anims + 1] = m.FadeOut(piece)
        end
      end
    end
    scene:play(unpack(anims))
    scene:remove(big_system)
    scene:add(system)
  end
end

function S.from_system_to_matrix(st)
  local scene = st.scene
  local system_in_lines = st.system
  local matrix_system = C.LinearSystem(st.matrix, st.output_vect, { height = 2 })
  matrix_system:center()
  -- Three rows of equations reach lower: keep the matrix form clear of them.
  if #st.matrix > 2 then matrix_system:shift(m.DOWN * 1.2) end
  st.matrix_system = matrix_system

  local corner_rect = m.SurroundingRectangle(matrix_system, { buff = m.MED_SMALL_BUFF })
  corner_rect:set_stroke(m.BLACK, 0)
  corner_rect:set_fill(m.BLACK, 0.8)
  corner_rect:set_height(2)
  corner_rect:to_corner(m.UL, 0)
  st.corner_rect = corner_rect

  if st.section then scene:section('As a matrix', { source = 106 }) end
  scene:play(system_in_lines:animate():to_edge(m.UP))
  local copy = system_in_lines:copy()
  local function pieces(group_name)
    -- The copy's pieces in the same order as the original's lists.
    local out = m.VGroup()
    local index = {}
    for k, mob in ipairs(system_in_lines:get_family()) do index[mob] = k end
    local copied = copy:get_family()
    for _, mob in ipairs(system_in_lines[group_name].submobjects) do out:add(copied[index[mob]]) end
    return out
  end
  local mat_elems, out_elems, unknowns = pieces('matrix_elements'), pieces('output_vect_elements'), pieces('unknowns')
  local mm = matrix_system.matrix_mobject
  scene:play(
    m.ReplacementTransform(mat_elems, mm.elements),
    m.Write(mm.brackets),
    m.Write(matrix_system.output_vect_mob.brackets),
    m.Write(matrix_system.input_vect_mob.brackets),
    m.Write(matrix_system.equals)
  )
  scene:play(m.ReplacementTransform(out_elems, matrix_system.output_vect_mob.elements))
  local anims = {}
  local inputs = matrix_system.input_vect_mob.elements.submobjects
  for i, uk in ipairs(unknowns.submobjects) do
    anims[#anims + 1] = m.ReplacementTransform(uk, inputs[(i - 1) % #inputs + 1])
  end
  scene:play(unpack(anims))
  scene:wait()
  if st.transition_to_geometric_view then
    scene:play(
      m.Write(scene.background_plane),
      m.Write(scene.plane),
      m.FadeOut(system_in_lines),
      m.FadeIn(corner_rect),
      m.ApplyMethod(matrix_system, function(s)
        s:set_height(corner_rect:get_height() - m.MED_LARGE_BUFF)
        s:move_to(corner_rect)
      end)
    )
    scene:play(m.GrowArrow(scene.basis_vectors[1]), m.GrowArrow(scene.basis_vectors[2]))
    scene:add_foreground_mobject(corner_rect)
    scene:add_foreground_mobject(matrix_system)
  end
end

function S.show_geometry(st)
  local scene = st.scene
  local system = st.matrix_system
  local matrix_mobject = system.matrix_mobject
  local columns = m.VGroup(C.column(matrix_mobject, 1), C.column(matrix_mobject, 2))
  local A = st.matrix
  local first_half = { { A[1][1], 0 }, { A[2][1], 1 } }
  -- matrix * inverse(first_half): what takes the half-way grid to A's.
  local fd = first_half[1][1] * first_half[2][2] - first_half[1][2] * first_half[2][1]
  local finv = { { first_half[2][2] / fd, -first_half[1][2] / fd }, { -first_half[2][1] / fd, first_half[1][1] / fd } }
  local second_half = {
    { A[1][1] * finv[1][1] + A[1][2] * finv[2][1], A[1][1] * finv[1][2] + A[1][2] * finv[2][2] },
    { A[2][1] * finv[1][1] + A[2][2] * finv[2][1], A[2][1] * finv[1][2] + A[2][2] * finv[2][2] },
  }
  local sf = st.array_scale_factor
  local column_mobs = m.VGroup()
  for i = 1, 2 do
    local column_mob = m.IntegerMatrix({ A[1][i], A[2][i] })
    column_mob.elements:set_color(({ C.X_COLOR, C.Y_COLOR })[i])
    column_mob:scale(sf)
    column_mob:next_to(m.vec(A[1][i], A[2][i], 0), m.RIGHT)
    column_mob:add_background_rectangle()
    column_mobs:add(column_mob)
  end

  local output_vect_mob = scene:get_vector(st.output_vect, { color = C.OUTPUT_COLOR })
  local output_vect_label = system.output_vect_mob:copy()
  output_vect_label:add_background_rectangle()
  output_vect_label:generate_target()
  output_vect_label.target:scale(sf)
  output_vect_label.target:next_to(output_vect_mob:get_end(), m.LEFT, m.SMALL_BUFF)

  local input_vect = C.solve2(A, st.output_vect)
  local input_vect_mob = scene:get_vector(input_vect, { color = C.INPUT_COLOR })
  local q_marks = m.Tex('????')
  q_marks:set_color_by_gradient(C.INPUT_COLOR, C.OUTPUT_COLOR)
  q_marks:next_to(input_vect_mob:get_end(), m.DOWN, m.SMALL_BUFF)
  local q_marks_rect = m.SurroundingRectangle(q_marks, { color = m.WHITE })

  if st.section then scene:section('The output vector', { source = 115 }) end
  scene:play(m.GrowArrow(output_vect_mob), m.MoveToTarget(output_vect_label))
  scene:add_foreground_mobjects(output_vect_mob, output_vect_label)
  scene:wait()

  if st.section then scene:section('Columns', { source = 120 }) end
  for i, column in ipairs(columns.submobjects) do
    local rect = m.SurroundingRectangle(column, { color = m.WHITE })
    local color = ({ C.X_COLOR, C.Y_COLOR })[i]
    scene:play(
      m.ApplyMethod(column, function(c) c:set_color(color) end),
      m.ApplyMethod(system.input_vect_mob.elements, function(c) c:set_color(m.WHITE) end),
      m.ShowPassingFlash(rect)
    )
  end
  for i, column in ipairs(columns.submobjects) do
    local column_mob = column_mobs[i]
    column_mob:save_state()
    column_mob[1]:scale(0)
    column_mob[1]:move_to(matrix_mobject)
    column_mob.elements:become(column)
    column_mob.brackets:become(matrix_mobject.brackets)
    column_mob:set_z_index(101)
    scene:add_foreground_mobject(column_mob)
    scene:apply_matrix(({ first_half, second_half })[i], {
      added_anims = { m.Restore(column_mob, { path_arc = 90 * m.DEGREES }) },
    })
  end
  scene:wait()

  if st.section then scene:section('Which input?', { source = 130 }) end
  scene:forget(unpack(column_mobs.submobjects))
  scene:apply_inverse(A, { run_time = 1, added_anims = {
    m.ReplacementTransform(output_vect_mob:copy(), input_vect_mob),
    m.ReplacementTransform(output_vect_label.elements:copy(), q_marks),
    m.FadeOut(column_mobs),
  } })
  scene:play(m.ShowPassingFlash(q_marks_rect))
  scene:wait(2)
  if not st.quit_before_final_transformation then
    scene:apply_matrix(A, { added_anims = {
      m.FadeOut(q_marks),
      m.ReplacementTransform(input_vect_mob, output_vect_mob),
      m.FadeIn(column_mobs),
    } })
    scene:wait()
  end
  st.q_marks, st.input_vect_mob, st.output_vect_mob = q_marks, input_vect_mob, output_vect_mob
  st.output_vect_label, st.column_mobs = output_vect_label, column_mobs
end

--- Plays the class with skipping, to start a later class where it ends.
function S.fast_forward(scene, opts)
  local st = S.new(scene, opts)
  scene:force_skipping()
  S.construct(st)
  scene:revert_to_original_skipping_status()
  return st
end

return S
