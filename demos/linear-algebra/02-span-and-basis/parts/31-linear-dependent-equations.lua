-- LinearDependentEquations: dependent means w = a v for some a, or
-- u = a v + b w for some a and b; independent means not equal for all.
-- The video lays these at half size in the upper left quarter: over the 3D
-- footage of u on the sheet (continuing 30), then over v and w in the
-- plane.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

--- Big words at the bottom, no wider than the frame.
local function low(...)
  local words = m.TexText(...)
  words:scale(2)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  words:to_edge(m.DOWN)
  return words
end

local function equation1(rel)
  local eq = m.Tex(C.w, rel, 'a', C.v)
  eq[1]:set_color(C.W_COLOR)
  eq[4]:set_color(C.V_COLOR)
  eq:scale(2)
  return eq
end

local function equation2(rel)
  local eq = m.Tex(C.u, rel, 'a', C.v, '+', 'b', C.w)
  eq[1]:set_color(m.RED)
  eq[7]:set_color(C.W_COLOR)
  eq[4]:set_color(C.V_COLOR)
  eq:scale(2)
  return eq
end

return function(scene)
  scene:section('Dependent: one is a combination', { source = 520 })
  local t0 = scene.time
  -- The 3D footage of part 30 goes on; its words make way for these.
  local title = m.TexText('“Linearly dependent”', { color = m.YELLOW })
  title:scale(2)
  title:to_edge(m.UP)

  local eq1 = equation1('=')
  local low_words1 = low('For some value of $a$')
  local arrow = C.arrows_to_letters(low_words1, eq1, { 0.68 })
  local eq2 = equation2('=')
  local low_words2 = low('For some values of a and b')
  local arrows = C.arrows_to_letters(low_words2, eq2, { 0.37, 0.80 })
  local new_title = m.TexText('“Linearly independent”', { color = m.GREEN })
  new_title:replace(title, 1)
  local new_low_words1 = low('For', ' all', ' values of a')
  local new_low_words2 = low('For', ' all', ' values of a and b')
  new_low_words1[2]:set_color(m.GREEN)
  new_low_words2[2]:set_color(m.GREEN)
  local neq1, neq2 = equation1('\\neq'), equation2('\\neq')
  local new_arrow1 = C.arrows_to_letters(new_low_words1, eq1, { 0.68 })
  local new_arrows2 = C.arrows_to_letters(new_low_words2, eq2, { 0.37, 0.80 })
  local all = m.VGroup(title, eq1, low_words1, arrow, eq2, low_words2, arrows, new_title, new_low_words1,
    new_low_words2, neq1, neq2, new_arrow1, new_arrows2)
  local box = C.into_quarter(all)
  for _, a in ipairs({ arrow, arrows, new_arrow1, new_arrows2 }) do a:set_stroke(nil, 3) end

  -- Clear the words of part 30 (kept: the footage under them).
  scene:remove(unpack(scene.dependent_overlay))
  scene:add(box, title)
  scene:play(m.Write(eq1))
  scene:play(m.ShowCreation(arrow), m.Write(low_words1))
  scene:wait()
  scene:play(m.Transform(eq1, eq2), m.Transform(low_words1, low_words2), m.Transform(arrow, arrows))
  scene:wait(math.max(0, t0 + 12 - scene.time))

  scene:section('Independent: none is', { source = 532 })
  t0 = scene.time
  -- v and w in the plane, pointing different ways.
  scene:stop_ambient_camera_rotation()
  span3d.cut_to_words(scene)
  scene:lock_in_faded_grid()
  local v = scene:add_vector(m.vec(1, 2, 0), { color = C.V_COLOR, animate = false })
  scene:add(box, title, eq1, low_words1, arrow)
  scene:play(
    m.Transform(title, new_title),
    m.Transform(eq1, neq1),
    m.Transform(arrow, new_arrow1),
    m.Transform(low_words1, new_low_words1)
  )
  local w = scene:add_vector(m.vec(3, -1, 0), { color = C.W_COLOR, run_time = 1 })
  scene:label_vector(v, C.v, { color = C.V_COLOR, animate = false })
  scene:label_vector(w, C.w, { color = C.W_COLOR, animate = false })
  scene:play(
    m.Transform(eq1, neq2),
    m.Transform(arrow, new_arrows2),
    m.Transform(low_words1, new_low_words2)
  )
  scene:wait(math.max(0, t0 + 14 - scene.time))
end
