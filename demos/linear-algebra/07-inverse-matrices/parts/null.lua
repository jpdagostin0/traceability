-- NameNullSpace's setup and its line of vectors, shared by the null space
-- parts (NameNullSpace, NullSpaceSolveForVEqualsZero).
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local null = {}

null.t_matrix = { { 1, -1 }, { -1, 1 } }

--- get_vectors: 18 vectors along the line y = x, pink to yellow.
function null.get_vectors(offset)
  offset = offset or m.ORIGIN
  local vectors = m.VGroup()
  for k = 0, 17 do
    local a = -5 + 10 * k / 17
    vectors:add(m.Vector(m.vec(a, a, 0) + offset))
  end
  vectors:set_color_by_gradient(m.PINK, m.YELLOW)
  return vectors
end

--- The first half of NameNullSpace.construct: the vectors appear, collapse
--- to the origin, come back and become a line. Returns them, the line and
--- the dot.
function null.collapse_and_line(scene)
  local vectors = null.get_vectors()
  local dot = m.Dot(m.ORIGIN, { color = m.YELLOW })
  local line = m.Line(vectors[1]:get_end(), vectors[18]:get_end())
  line:set_color(m.YELLOW)
  scene:play(m.ShowCreation(vectors, { run_time = 3 }))
  scene:wait()
  vectors:save_state()
  scene.plane:save_state()
  scene:apply_transposed_matrix(null.t_matrix, { added_anims = { m.Transform(vectors, dot) }, path_arc = 0 })
  scene:wait()
  scene:play(m.Restore(vectors), m.Restore(scene.plane), { run_time = 2 })
  scene:play(m.Transform(vectors, line, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait()
  return vectors, line, dot
end

--- The second half: the names, then the collapse again.
function null.name_and_collapse(scene, vectors, dot)
  local null_label = m.TexText('“Null space”')
  local kernel_label = m.TexText('“Kernel”')
  -- At the end of the 14th vector, as in manim.
  local a = -5 + 10 * 13 / 17
  null_label:move_to(m.vec(a, a, 0), m.UL)
  kernel_label:next_to(null_label, m.DOWN)
  for _, mob in ipairs({ null_label, kernel_label }) do
    mob:set_color(m.YELLOW)
    mob:add_background_rectangle()
  end
  for _, label in ipairs({ null_label, kernel_label }) do
    scene:play(m.Write(label))
    scene:wait()
  end
  scene:apply_transposed_matrix(null.t_matrix, { path_arc = 0, added_anims = {
    m.Transform(vectors, dot),
    m.ApplyMethod(null_label, function(l) l:scale(0) end),
    m.ApplyMethod(kernel_label, function(l) l:scale(0) end),
  } })
  scene:wait()
end

return null
