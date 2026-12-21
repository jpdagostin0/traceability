-- NameColumnSpace, IHatShear, DiagonalDegenerate, ZeroMatirx, RankNumber: the column space is the span of the columns; its dimension is the rank.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local space = require 'parts.space'

--- A column of numbers in brackets.
local function column(values, colors)
  local col = m.Matrix(values)
  for i, e in ipairs(col:get_entries().submobjects) do
    if colors then e:set_color(colors[i] or colors[1]) end
  end
  return col
end

--- "Span(c1, c2, c3)" with column matrices, arranged in a row.
local function span_text(cols)
  local g = m.VGroup(m.TexText('Span'), m.Tex('\\Big('))
  for k, c in ipairs(cols) do
    g:add(c)
    if k < #cols then g:add(m.Tex(',')) end
  end
  g:add(m.Tex('\\Big)'))
  g:arrange(m.RIGHT, 0.2)
  g[2]:stretch_to_fit_height(g:get_height())
  g[g:len()]:stretch_to_fit_height(g:get_height())
  return g
end

--- replace_number_matrix: every entry of `cols` flips to new numbers.
local function replace_numbers(scene, cols, numbers)
  local anims = {}
  for j, col in ipairs(cols) do
    for i, e in ipairs(col:get_entries().submobjects) do
      local target = m.Tex(tostring(numbers[j][i]))
      target:move_to(e)
      target:set_color(e:get_color())
      anims[#anims + 1] = m.Transform(e, target, { path_arc = math.pi })
    end
  end
  scene:play(unpack(anims))
end

return function(scene)
  scene:section('Span of the columns', { source = 556 })
  scene:clear()
  local values = { { 1, 1, 0 }, { 0, 1, 1 }, { -1, -2, -1 } }
  local matrix = m.Matrix({ { 1, 0, -1 }, { 1, 1, -2 }, { 0, 1, -1 } })
  matrix:set_column_colors(C.X, C.Y, C.Z)
  matrix:to_corner(m.UL)
  local cols = {}
  for j = 1, 3 do cols[j] = column(values[j], { ({ C.X, C.Y, C.Z })[j] }) end
  local span = span_text(cols)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT):set_color(m.YELLOW_C) -- 2016 default
  local column_space = m.TexText('“Column space”')
  arrow:set_color(m.TEAL)
  column_space:set_color(m.TEAL)
  local text = m.VGroup(span, arrow, column_space)
  text:arrange(m.RIGHT)
  if text:get_width() > m.FRAME_WIDTH - 1 then text:set_width(m.FRAME_WIDTH - 1) end
  text:next_to(matrix, m.DOWN, 1, m.LEFT)

  scene:add(matrix)
  scene:wait()
  local anims = {}
  local matrix_cols = matrix:get_columns()
  for j = 1, 3 do anims[#anims + 1] = m.Transform(matrix_cols[j]:copy(), cols[j]:get_entries()) end
  scene:play(unpack(anims))
  local rest = m.VGroup(span[1], span[2], span[4], span[6], span[8])
  for j = 1, 3 do rest:add(cols[j]:get_brackets()) end
  scene:play(m.Write(rest))
  scene:play(m.ShowCreation(arrow), m.Write(column_space))
  scene:wait()
  scene:play(m.FadeOut(matrix))
  scene:clear()
  scene:add(text)

  local words = m.TexText('To solve', '$A' .. C.vec('x') .. ' = ' .. C.vec('v') .. '$,\\\\', '$' .. C.vec('v') .. '$',
    'must be in \\\\ the', 'column space.', { arg_separator = ' ' })
  words[3]:set_color(m.YELLOW)
  words[5]:set_color(m.TEAL)
  words:to_corner(m.UL)
  scene:play(m.Write(words))
  scene:wait(2)
  scene:play(m.FadeOut(words))

  scene:section('Rank is the dimension of the column space', { source = 563 })
  local brace = m.Brace(column_space, m.UP)
  local rank_words = m.TexText('Number of dimensions \\\\ is called', '“rank”', { arg_separator = ' ' })
  rank_words[2]:set_color(m.MAROON)
  rank_words:next_to(brace, m.UP, m.SMALL_BUFF)
  rank_words:shift_onto_screen()
  scene:play(m.GrowFromCenter(brace), m.Write(rank_words))
  scene:wait()

  -- cycle_through_span_possibilities, with the transformations the video
  -- cuts to between the matrices.
  replace_numbers(scene, cols, { { 1, 1, 0 }, { 0, 1, 1 }, { 1, 0, 1 } })
  C.cutaway(scene, function() space.rank_shot(scene, { { 1, 0, 1 }, { 1, 1, 0 }, { 0, 1, 1 } }, 3, 1.5) end)
  replace_numbers(scene, cols, { { 1, 1, 0 }, { 0, 1, 1 }, { -1, -2, -1 } })
  C.cutaway(scene, function() space.rank_shot(scene, space.PLANE, 2, 1.5) end)
  replace_numbers(scene, cols, { { 1, 2, 3 }, { 1, 2, 3 }, { 0, 0, 0 } })
  C.cutaway(scene, function() space.rank_shot(scene, { { 1, 1, 0 }, { 2, 2, 0 }, { 3, 3, 0 } }, 1, 1.5) end)
  replace_numbers(scene, cols, { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } })
  C.cutaway(scene, function() space.rank_shot(scene, space.POINT, 0, 1.5) end)
  scene:wait()
end
