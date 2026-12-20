-- HowToTranslateAMatrix: her vector, the change of basis matrix, our
-- transformation and the inverse change of basis, read right to left:
-- A^-1 M A is the rotation in her language.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local function colored_text(args)
  local parts = {}
  for i, s in ipairs(args) do parts[i] = s end
  parts[#parts + 1] = { arg_separator = ' ' }
  local text = m.TexText(unpack(parts))
  for _, s in ipairs(args) do
    if s == 'our' then text:set_color_by_tex('our', m.BLUE) end
    if s == 'her' then text:set_color_by_tex('her', m.MAROON_B) end
  end
  return text
end

--- Colours a matrix's left half `a` and right half `b` (the 2016 code's
--- gradient over the matrix sorted left to right).
local function two_tone(matrix, a, b)
  local brackets = matrix:get_brackets()
  local columns = matrix:get_columns()
  brackets[1]:set_color(a)
  columns[1]:set_color(m.interpolate_color(a, b, 0.33))
  columns[2]:set_color(m.interpolate_color(a, b, 0.67))
  brackets[2]:set_color(b)
end

return function(scene)
  scene:section('How to translate a matrix', { source = 620 })
  scene:clear()
  -- add_title
  local title = m.TexText('How to translate a matrix')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(h_line))
  scene:wait()

  local result = m.Matrix({ { '1/3', '-2/3' }, { '5/3', '-1/3' } }, { h_buff = 1.8 })
  local her_vector = m.Matrix({ -1, 2 })
  local cob_matrix = m.Matrix({ { 2, -1 }, { 1, 1 } })
  local transform = m.Matrix({ { 0, -1 }, { 1, 0 } })
  local inv_cob_core = m.Matrix({ { 2, -1 }, { 1, 1 } })
  local neg_1 = m.Tex('-1')
  neg_1:next_to(inv_cob_core:get_corner(m.UR), m.RIGHT)
  local inv_cob = m.VGroup(inv_cob_core, neg_1)
  local arrays = m.VGroup(result, her_vector, cob_matrix, transform, inv_cob)
  arrays:arrange(m.LEFT)
  arrays:to_edge(m.LEFT, m.LARGE_BUFF / 2)
  -- Room for two-line labels over the top braces, under the title.
  arrays:shift(m.DOWN * 0.6)
  for _, array in ipairs(arrays.submobjects) do
    array.brace = m.Brace(array)
    array.top_brace = m.Brace(m.VGroup(array, her_vector), m.UP)
  end
  her_vector:set_color(m.MAROON_B)
  two_tone(cob_matrix, m.BLUE, m.MAROON_B)
  transform:set_column_colors(m.X_COLOR, m.Y_COLOR)
  transform:get_brackets():set_color(m.BLUE)
  two_tone(inv_cob_core, m.MAROON_B, m.BLUE)
  neg_1:set_color(m.BLUE)
  result:set_column_colors(m.X_COLOR, m.Y_COLOR)
  result:get_brackets():set_color(m.MAROON_B)

  local final_top_brace = m.Brace(m.VGroup(cob_matrix, inv_cob), m.UP)

  local brace_text_pairs = {
    { her_vector.brace, { 'Vector in \\\\', "Jennifer's language" } },
    { cob_matrix.brace, { 'Change of basis \\\\', 'matrix' } },
    { cob_matrix.top_brace, { 'Same vector \\\\', 'in', 'our', 'language' } },
    { transform.brace, { 'Transformation matrix \\\\', 'in', 'our', 'language' } },
    { transform.top_brace, { 'Transformed vector \\\\', 'in', 'our', 'language' } },
    { inv_cob.brace, { 'Inverse \\\\', 'change of basis \\\\', 'matrix' } },
    { inv_cob.top_brace, { 'Transformed vector \\\\', 'in', 'her', 'language' } },
    { final_top_brace, { 'Transformation matrix \\\\', 'in', 'her', 'language' } },
  }
  for _, pair in ipairs(brace_text_pairs) do
    local brace, text = pair[1], colored_text(pair[2])
    text:next_to(brace, brace.brace_direction, m.SMALL_BUFF)
    brace.label = text
  end

  local brace = her_vector.brace
  local bottom_words = her_vector.brace.label
  local top_brace = cob_matrix.top_brace
  local top_words = cob_matrix.top_brace.label
  local function introduce(array)
    scene:play(m.Write(array), m.Transform(brace, array.brace), m.Transform(bottom_words, array.brace.label))
    scene:wait()
  end
  local function echo_introduce(array)
    scene:play(m.Transform(top_brace, array.top_brace), m.Transform(top_words, array.top_brace.label))
    scene:wait()
  end

  scene:section("A vector in Jennifer's language", { source = 623 })
  scene:play(m.Write(her_vector))
  scene:play(m.GrowFromCenter(brace), m.Write(bottom_words))
  scene:wait()
  scene:section('Translate it to our language', { source = 627 })
  introduce(cob_matrix)
  scene:play(m.GrowFromCenter(top_brace), m.Write(top_words))
  scene:wait()
  scene:section('Apply the transformation', { source = 643 })
  introduce(transform)
  echo_introduce(transform)
  scene:section('Back to her language', { source = 653 })
  introduce(inv_cob)
  echo_introduce(inv_cob)

  -- Generalize to single matrix
  scene:section('Any vector', { source = 664 })
  local v = m.Tex('\\vec{\\textbf{v}}')
  v:set_color(m.MAROON_B)
  v:move_to(her_vector, m.LEFT)
  scene:play(m.Transform(her_vector, v), m.FadeOut(bottom_words), m.FadeOut(brace))
  scene:wait()
  scene:play(m.Transform(top_brace, final_top_brace), m.Transform(top_words, final_top_brace.label))
  scene:wait()

  scene:section('The rotation in her language', { source = 686 })
  local equals = m.Tex('=')
  equals:replace(v)
  result:next_to(equals, m.RIGHT)
  scene:play(m.Transform(her_vector, equals), m.Write(result))
  scene:wait(2)

  local everything = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= result then everything[#everything + 1] = mob end
  end
  scene:play(m.FadeOut(m.VGroup(unpack(everything))), m.ApplyMethod(result, function(c) c:to_corner(m.UL) end))
  scene:add(result)
  scene:wait()
end
