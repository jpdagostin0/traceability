-- MoreComplicatedExampleNumerically: the composition's columns from the
-- numbers alone, M2 times each column of M1.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local V = require 'parts.12-more-complicated-example-visually'
local S = require 'parts.stills'

local N = {}

local function numbers_result()
  -- (t_matrix1 . t_matrix2) transposed: columns (2, 1) and (0, -2).
  return { { m.Tex('2'), m.Tex('0') }, { m.Tex('1'), m.Tex('-2') } }
end

local function column(matrix, j)
  local mm = matrix:get_mob_matrix()
  return m.VGroup(mm[1][j], mm[2][j])
end

local SOURCES = {
  { 304, 317 }, { 334, 342 },
}

--- The original's construct, shared with GeneralMultiplication:
--- `get_matrices(scene)` builds and shows the matrices, `result` the entries.
function N.construct(scene, get_matrices, result, sources, t_matrices)
  local m1_mob, m2_mob, comp = get_matrices(scene)
  scene:add(m1_mob, m2_mob, m1_mob.label, m2_mob.label, comp)
  local colors = { m.X_COLOR, m.Y_COLOR }
  local cols = {}
  for j = 1, 2 do
    local col = column(m1_mob.matrix, j)
    col.target_color = colors[j]
    local circle = m.Circle()
    circle:stretch_to_fit_height(m1_mob:get_height())
    circle:stretch_to_fit_width(m1_mob:get_width() / 2.5)
    circle:set_color(col.target_color)
    circle:move_to(col)
    col.circle = circle
    cols[j] = col
  end

  for i, char in ipairs({ 'i', 'j' }) do
    local col, color = cols[i], colors[i]
    if sources and sources[i] then scene:section('Where ' .. char .. '-hat goes', { source = sources[i][1] }) end
    local start_state = {}
    for _, mob in ipairs(scene.mobjects) do start_state[mob] = true end
    -- The columns are M1's own entries (a play adds their groups to the
    -- scene): fading them out at the end emptied M1, which the video keeps.
    start_state[cols[1]], start_state[cols[2]] = true, true
    local question = m.TexText('Where does', '$\\hat{\\' .. char .. 'math}$', 'go?', { arg_separator = ' ' })
    question[2]:set_color(color)
    question:scale(1.2)
    question:shift(m.DOWN)
    local first = m.TexText('First here', { color = color })
    first:shift(m.DOWN + m.LEFT)
    local first_arrow = m.Arrow(first:get_top(), col.circle:get_bottom(), { color = color })
    local second = m.TexText('Then to whatever this is', { color = color })
    second:to_edge(m.RIGHT):shift(m.DOWN)

    local m2_copy = m2_mob:copy()
    local m2_target = m2_mob:copy()
    m2_target:next_to(m2_mob, m.DOWN, 1)
    local col_vect = m.MobjectMatrix({ { col[1]:copy() }, { col[2]:copy() } })
    col_vect:set_color(color)
    col_vect:next_to(m2_target, m.RIGHT, 0.1)
    local second_arrow = m.Arrow(second:get_left(), col_vect:get_right(), { color = color })

    local m2m = m2_mob.matrix:get_mob_matrix()
    local cv = col_vect:get_mob_matrix()
    local intermediate = m.VGroup(
      m.Tex('='),
      cv[1][1]:copy(),
      m.MobjectMatrix({ { m2m[1][1]:copy() }, { m2m[2][1]:copy() } }),
      m.Tex('+'),
      cv[2][1]:copy(),
      m.MobjectMatrix({ { m2m[1][2]:copy() }, { m2m[2][2]:copy() } }),
      m.Tex('=')
    )
    intermediate:arrange(m.RIGHT, 0.1)
    intermediate:next_to(col_vect, m.RIGHT)

    local product = m.MobjectMatrix({ { result[1][i]:copy() }, { result[2][i]:copy() } })
    product:next_to(intermediate, m.RIGHT)
    local comp_col = column(comp.matrix, i)

    -- The video cuts in MoreComplicatedExampleWithJustIHat/JHat at the lower
    -- right while "First here" is up: the one basis vector through M1, then M2.
    local tracker = m.ValueTracker(0)
    local inset = S.inset(tracker, t_matrices[1], t_matrices[2], i == 1 and { 1, 0 } or { 0, 1 }, color,
      { width = 4.6, height = 2.6, unit = 0.45 })
    scene:play(m.Write(question, { run_time = 1 }))
    scene:wait()
    scene:play(m.Transform(question, first), m.Create(first_arrow), m.Create(col.circle),
      m.ApplyMethod(col, function(c) c:set_color(col.target_color) end), m.FadeIn(inset))
    scene:play(m.ChangeValue(tracker, 1, { run_time = 1, rate_func = m.linear }))
    local col_copy = col:copy()
    scene:play(
      m.Transform(m2_copy, m2_target, { run_time = 2 }),
      m.ApplyMethod(col_copy, function(c) c:move_to(col_vect:get_entries()) end, { run_time = 2 }),
      m.Write(col_vect:get_brackets()),
      m.Transform(first_arrow, second_arrow),
      m.Transform(question, second),
      m.ChangeValue(tracker, 2, { run_time = 2, rate_func = m.linear }))
    scene:wait()
    if sources and sources[i] then scene:section('Multiply it out', { source = sources[i][2] }) end
    scene:play(m.FadeOut(question), m.FadeOut(first_arrow), m.FadeOut(inset))
    scene:play(m.Write(intermediate))
    scene:wait()
    scene:play(m.Write(product))
    scene:wait()
    local product_entries = product:get_entries()
    scene:play(m.ApplyMethod(comp_col, function(c) c:set_color(m.BLACK) end),
      product_entries:animate():move_to(comp_col))
    scene:wait()

    scene:remove(product)
    scene:add(product:get_brackets(), product_entries)
    local fades = {}
    for _, mob in ipairs(C.others(scene, { product_entries })) do
      if not start_state[mob] then fades[#fades + 1] = m.FadeOut(mob) end
    end
    if #fades > 0 then scene:play(unpack(fades)) end
    scene:wait()
  end
end

function N.run(scene)
  scene:section('Without the animations', { source = 294 })
  scene:clear()
  N.construct(scene, function() return V.get_matrices() end, numbers_result(), SOURCES, { V.t_matrix1, V.t_matrix2 })
end

return N
