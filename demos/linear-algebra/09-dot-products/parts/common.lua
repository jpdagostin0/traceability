-- Shared pieces of the chapter's scenes: chapter7.py's colours and
-- projection helpers, bold vector symbols, rows of separate TeX pieces and
-- the TeacherStudentsScene staging.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

C.V_COLOR = m.YELLOW
C.W_COLOR = m.MAROON_B
C.SUM_COLOR = m.PINK

C.FRAME_X_RADIUS = m.FRAME_WIDTH / 2
C.FRAME_Y_RADIUS = m.FRAME_HEIGHT / 2

--- A colour as `#RRGGBB` for `\textcolor`.
function C.hex(color)
  if type(color) == 'number' then return string.format('#%06X', color) end
  return color
end

--- `\vec{\textbf{s}}`.
function C.vec(s) return '\\vec{\\textbf{' .. s .. '}}' end

--- `$\hat{\imath}$` / `$\hat{\jmath}$` for TexText.
function C.hat(c) return '$\\hat{\\' .. c .. 'math}$' end

local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + (a[3] or 0) * (b[3] or 0) end
C.dot = dot

--- chapter7's get_projection: `vector_to_project` projected onto the line
--- of `stable_vector` (points).
function C.get_projection(vector_to_project, stable_vector)
  local v1, v2 = m.tovec(stable_vector), m.tovec(vector_to_project)
  return v1 * (dot(v1, v2) / dot(v1, v1))
end

--- chapter7's get_vect_mob_projection: a faded vector, the colour of
--- `vector_to_project`, along `stable_vector`.
function C.get_vect_mob_projection(vector_to_project, stable_vector, opts)
  opts = opts or {}
  local v = m.Vector(C.get_projection(vector_to_project:get_end(), stable_vector:get_end()),
    { color = opts.color or vector_to_project:get_color() })
  v:fade()
  return v
end

--- A row of separate Tex mobjects (each its own box, so braces and moves
--- fit them), bottoms aligned; `=`, `+`, `-` and `\cdot` sit on the axis.
function C.row(strings, opts)
  opts = opts or {}
  local g = m.VGroup()
  for _, s in ipairs(strings) do g:add(m.Tex(s, { font_size = opts.font_size })) end
  g:arrange(m.RIGHT, opts.buff or 0.1, { aligned_edge = m.DOWN })
  local k = (opts.font_size or 48) / 48
  for i, s in ipairs(strings) do
    if s == '=' or s == '+' or s == '-' or s == '\\cdot' or s == '>' or s == '<' then
      g[i]:shift(m.UP * 0.08 * k)
    end
  end
  return g
end

--- `L(v + w) = L(v) + L(w)` as a row, v and w coloured.
function C.additivity()
  local v, w = C.vec('v'), C.vec('w')
  local row = C.row({ 'L(', v, '+', w, ')=', 'L(', v, ')+', 'L(', w, ')' })
  for _, i in ipairs({ 2, 7 }) do row[i]:set_color(C.V_COLOR) end
  for _, i in ipairs({ 4, 10 }) do row[i]:set_color(C.W_COLOR) end
  return row
end

--- `L(c v) = c L(v)` as a row, v and c coloured.
function C.scaling()
  local v = C.vec('v')
  local row = C.row({ 'L(', 'c', v, ')=', 'c', 'L(', v, ')' })
  for _, i in ipairs({ 3, 7 }) do row[i]:set_color(C.V_COLOR) end
  for _, i in ipairs({ 2, 5 }) do row[i]:set_color(m.GREEN) end
  return row
end

--- A teacher and three students (TeacherStudentsScene) on a cleared scene.
function C.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

--- manim's random_blink(n): n blinks of the teacher.
function C.blinks(staging, n)
  for _ = 1, n or 1 do staging:blink() end
end

--- A copy of the scene's mobjects list.
function C.snapshot(scene)
  local out = {}
  for i, mob in ipairs(scene.mobjects) do out[i] = mob end
  return out
end

--- The mobjects in the scene that are not in `before`.
function C.added_since(scene, before)
  local had = {}
  for _, mob in ipairs(before) do had[mob] = true end
  local out = {}
  for _, mob in ipairs(scene.mobjects) do if not had[mob] then out[#out + 1] = mob end end
  return out
end

--- FadeOut of every mobject in `mobs` (one play), when there are any.
function C.fade_all(scene, mobs, opts)
  local anims = {}
  for _, mob in ipairs(mobs) do anims[#anims + 1] = m.FadeOut(mob) end
  if #anims == 0 then return end
  if opts then anims[#anims + 1] = opts end
  scene:play(unpack(anims))
end

--- A 2D VectorScene shot: a cleared scene with VectorScene's methods.
function C.vector_scene(scene)
  scene:setup_vector_scene()
  scene:clear()
  return scene
end

return C
